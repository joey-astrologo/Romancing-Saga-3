"""Isolated verification of the actor snapshot union, including the task 3B lookbehind."""
from ..cartridge import require, sha
from ..resources import probe


def actor(i,task,link):
    row = bytearray(64)
    row[0]=1
    row[10:16]=bytes([0xB3,0x2A,0x15,0x42,0x33,0xFA])
    row[16:20]=bytes([0x48,1,0x81 if i==0 else 0x88,1])
    row[22:27]=bytes([0xDA,0xFF,0xAF,0x23,0x34])
    row[27:35]=bytes([0x45,0x56,0x11,1,task,3,0x24,4])
    row[45:47]=bytes([9,0x87])
    row[56:58]=bytes([0x54,0x65])
    row[58]=7
    row[63]=link
    return row


def pack(rows, guard, lock):
    """Restricted to already aligned test positions, map mode six and tasks 01/3B."""
    require(len(rows)==32 and len(guard)==2,"Bad snapshot input")
    out = bytearray([0xDE]*768)
    for i,row in enumerate(rows):
        require(len(row)==64,"Actor stride")
        a = i*24
        out[a]=row[0]
        if not row[0]:
            continue
        require(row[31] in (1,0x3B) and not row[16]&7 and (not i or not row[18]&7),"Actor shape")
        px = int.from_bytes(row[16:18],"little")//8
        py = int.from_bytes(row[18:20],"little")//8
        xy = (guard if not i else out[a-19:a-17]) if row[31]==0x3B else (px,py)
        out[a:a+24]=bytes([0 if row[63]==254 else row[0],row[12],row[13],row[11],
                           row[15]&7|(row[10]&31)<<3,*xy,row[22],row[23],row[24],*row[25:29],
                           row[29],row[32],row[33]&127|(row[30]&1)<<7,row[56],row[57],row[58],
                           row[63],row[45],row[46],row[31]])
    out[22]=lock
    return bytes(out)


def restore(packed,image):
    require(len(packed)==768,"Wrong snapshot extent")
    output = bytearray(2048)
    for i in range(32):
        s = packed[24*i:24*i+24]
        if not s[0]:
            continue
        r = bytearray(64)
        r[0]=s[0]
        pace = s[16]&15
        interval = image[0x3F65D4+pace]
        r[8:16]=bytes([(31-i)%interval+1,interval,s[4]>>3,s[3],s[1],s[2]|128,0,s[4]&7])
        r[16:18]=(s[5]*8).to_bytes(2,"little")
        r[18:20]=(s[6]*8).to_bytes(2,"little")
        r[22:35]=bytes([s[7],s[8]&0xF1,s[9],*s[10:15],1,s[23],s[15],s[16],pace])
        r[41]=image[0x3F65CC+pace]
        r[43]=r[44]=image[0x3F65C3+pace]
        r[45]=s[21]
        r[46]=s[22] if i else 0
        r[56:59]=s[17:20]
        r[63]=s[20]
        output[64*i:64*i+64]=r
    return bytes(output)


def cases(image):
    clear = "ldx.w #$07FE\nClear{}:\nstz.w $D99A,x\ndex\ndex\nbpl Clear{}"
    for k,task in enumerate((1,0x3B)):
        rows = [bytearray(64) for _ in range(32)]
        for i,t,link in ((0,task,1),(1,0x3B,2),(2,1,254),(31,1,3)):
            rows[i]=actor(i,t,link)
        guard,lock = bytes([11,21]),0x47
        packed = pack(rows,guard,lock)
        setup = ["sep #$20","lda.b #$7E","pha","plb","rep #$20",clear.format(k,k),
                 "ldx.w #$02FE","lda.w #$DEDE",f"Fill{k}:","sta.w $FB00,x","dex","dex",f"bpl Fill{k}"]
        for i,row in enumerate(rows):
            if row[0]:
                for j in range(0,64,2):
                    num = int.from_bytes(row[j:j+2],"little")
                    if num:
                        setup.extend(["lda.w #$%04X"%num,"sta.w $%04X"%(0xD99A+i*64+j)])
        setup.extend(["lda.w #$150B","sta.w $FAED","sep #$20","lda.b #$47","sta.b $75",
                      "lda.b #$06","sta.w $D2D7","stz.w $D019","jsr.w $EC6A"])
        yield ("\n".join(setup),0xFB00,768),packed
        yield ("lda.w $D9AC",0xD9AC,2),bytes([128,1])
        yield (clear.format(2+k,2+k)+"\nsep #$20\nstz.b $75\njsr.w $EAD9",0xD99A,2048),restore(packed,image)
        yield ("nop",0x75,1),bytes([lock])
        yield ("nop",0xFB16,1),bytes([0])


def verify(image,output):
    inputs,wanted = zip(*cases(image))
    expected = b"".join(wanted)
    for side,rom in (("original",image),("rebuilt",(output/"rs3.sfc").read_bytes())):
        # Default 6800 window would clobber the original SetObjectPace.
        got = probe.execute(rom,0xC0,inputs,output/"phase6/snapshots"/side,origin=0x8000)
        if got!=expected:
            raise ValueError(f"Snapshot mismatch {side} at "+
                             str([(i,a,b) for i,(a,b) in enumerate(zip(expected,got)) if a!=b][:10]))
    return dict(cases=2,bytes_per_image=len(expected),digest=sha(expected))
