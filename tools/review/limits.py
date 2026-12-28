"""Native consumer checks at newly classified boundaries and disputed records."""
import json
from .census import ROOT, offset
from .edge_cases import BANK, paired
from .. import routes
from ..cartridge import BASE, bus, fixture, require, sha
from ..resources import conditional, encounters, maps, layouts
from ..resources.map_checks import cell_case, grids
from ..resources.packing import Reader, word


def replay(output, image, probe, case, fixture=False, room=False):
    for side, cart in (("original",image),("rebuilt",(output/"rs3.sfc").read_bytes())):
        seed = routes.room_state(ROOT,output,cart,side) if room else None
        trace = routes.replay(ROOT,output,cart,side,probe,case,fixture=fixture,seed=seed)
        rows = [s.split() for s in trace.splitlines()]
        require(rows[-1][0]=="DONE" and rows[-1][-1]==case,f"Incomplete {probe}")
        yield rows[:-1]


def inheritance(output, image):
    unit, = conditional.extract(image)
    _,mapping = conditional.compile_stream(unit.fields,0x3000)
    results = []
    for rows in replay(output,image,"inheritance","pair",True):
        require([r[0] for r in rows]==["before","after","display"] and
                rows[0][2:5]==["7ED8","F400","52B6"], "Scene order or unpack arguments")
        before,after,vram = [bytes.fromhex(r[-1]) for r in rows]
        expected = bytes(x if x>=0 else before[-1-x] for x in mapping)+before[len(mapping):]
        require(len(before)==0x3000 and expected==after==vram, "Scene inheritance or upload")
        results.append(dict(before=sha(before),uploaded=sha(vram),written=len(mapping),
                            changed=sum(x!=y for x,y in zip(before,after)),
                            inherited=sum(v<0 for v in mapping),untouched=len(before)-len(mapping)))
    require(results[0]==results[1], "Scene input or output differs")
    return results[0]


def graphics(output,image):
    for rows in replay(output,image,"atlas_upload","auto_atlas",True,True):
        require([r[2] for r in rows]==["C5046B","C5046F","C50475"], "Atlas setup")
        before,immediate,after = [bytes.fromhex(r[-1]) for r in rows]
        require(before==immediate!=after==image[0x19C400:0x19DAA0], "Atlas OBJ transfer")
    # Mark the last word first to distinguish a 65535-byte fixed source from a full clear.
    asm = """sep #$20
lda.b #$80
sta.l $002100
sta.l $002115
rep #$20
lda.w #$7FFF
sta.l $002116
lda.w #$A55A
sta.l $002118
sep #$20
jsl.l $EBF097"""
    data = paired(output,image,0xC1,[(asm,0x20000,65535),("nop",0x2FFFF,1)],label="staff")
    require(data==bytes(65535)+b"\xa5", "Staff fixed DMA extent")
    return dict(atlas=sha(after),tiles=len(after)//32,staff_clear=65535)


def arts(output,image):
    cases = [(f"lda.w #${i:04X}\njsr.w $46C5\nsty.b $50",0x50,2) for i in (9,0xD4,0xD7,0xFF)]
    # Use a missing action ID to tag the last local test. Observe the returned Y.
    for mods in ([],[(0x3E392A,255,9)]):
        s = paired(output,image,0xC5,cases,mods,label="art"+str(len(mods)))
        stops = [0x37FE+int.from_bytes(s[i:i+2],"little") for i in range(0,len(s),2)]
        require(stops==[0x392A if mods else 0x39A4,0x38D2,0x38D5,0x38D6],"FindArtClass overrun")
    return dict(local=90,borrowed=122,skipped="FE38CF")


def exits(output,image,descriptors):
    # Enter through a real saved Y as on the field stack. Stop before starting the fade.
    cases,summary,expected = [],[],bytearray()
    for u in descriptors:
        f = u.fields
        for cmd in f["map"]["actions"]:
            index = cmd["argument"]
            if cmd["command"]!=16 or index<len(f["exits"]):
                continue
            p = u.start+f["prefix_bytes"]
            q = p+((5*index)&255)
            next_map, = [v for v in descriptors if v.start<=q<v.end]
            i = len(cases)
            asm = BANK+f"""
    lda.w #${p&65535:04X}
    sta.b $28
    lda.w #$00FF
    sta.w $D6BF
    sep #$20
    lda.b #$F8
    sta.b $2A
    lda.b #${index:02X}
    sta.w $D6BE
    ldy.w #$0000
    jsr.w InvokeExit{i}
    lda.w $D0A6
    sta.b $2E
    bra Resume{i}
InvokeExit{i}:
    phy
    jmp.w $C1DF
Resume{i}:
"""
            cases.append((asm,0x2B,4))
            expected.extend(word(q&65535)+bytes([248,image[q]]))
            summary.append(dict(key=u.key,index=index,at=bus(q),owner=next_map.key,
                                destination=int.from_bytes(image[q+1:q+3],"little")&1023,
                                position=list(image[q+3:q+5])))
    require(len(cases)==10 and paired(output,image,0xC0,cases,[(0xC22B,0x9C,0x60)],"exits")==expected,
            "Exit spill address or movement flags")
    return summary


def terrain(output,image):
    descriptors = list(maps.extract(image))
    u, = [v for v in descriptors if v.slot==0x775F]
    m = u.fields["map"]
    p = 0x34BDDE
    require(m["cells_patches"]==[dict(source=BASE+p)] and image[m["primary"]-BASE]==0x24 and
            image[m["primary_patches"][0]["source"]-BASE]==0x22, "Map dimensions or patch changed")
    data = []
    for h in (64,128):
        reader = Reader(image,p)
        fields = layouts.read_cells(reader,64*h)
        require(reader.p==(0x34BE84 if h==64 else 0x34BE98),"Changed cell read extent")
        data.append(grids(fields,64,h))
    result = paired(output,image,0xC1,[cell_case(p,64,h) for h in (64,128)],label="terrain")
    require(result==b"".join(data), "Paired patch geometry")
    runs = []
    for rows in replay(output,image,"map_patch","stairs",True,True):
        reads = [offset(r[2]) for r in rows if r[0]=="stream"]
        steps = [r[2:] for r in rows if r[0]=="cells"]
        require([r[2] for r in rows if r[0]=="from"]==["256"] and
                all(r[1:4]==["175","40","80"] and r[-1]=="F8775F" for r in steps) and
                [r[4] for r in steps if r[0] in ("C04451","C04463")]==["F4BDDE"]*2 and
                set(reads)==set(range(p,0x34BE98)), "Staged patch readers")
        runs.append((reads,steps))
    require(runs[0]==runs[1], "Staged patch mismatch")
    return dict(ids=u.fields["ids"],overread=20,exits=exits(output,image,descriptors))


def waves(output,image):
    units = {u.slot:u for u in encounters.extract(image) if u.family=="Encounters"}
    f,g,h = (units[i] for i in range(242,245))
    require(f.end==g.start==0x3E8BD0 and g.end==h.start==0x3E8BD8, "F2 spill moved")
    expected = g.pack(g.fields)+h.pack(h.fields)[:4]+word(0x8BDC)
    # Compare the normal title-loop encounter, including an additional count
    # read past the end of the twelve bytes checked in the isolated fixture.
    paired_rows = []
    for rows in replay(output,image,"wave","loop"):
        require([r[2] for r in rows if r[0]=="request"]==["FC0CB9","FC0CBB","FC0CBD","FC0CBF","FC0CC1"],
                "Attract encounter order")
        sources = [offset(r[2]) for r in rows if r[0]=="source"]
        require(sorted(sources)==list(range(f.start,h.start+5)) and sources[-1]==0x3E8BDC,
                "Missing F2 read or unexpected wave stage")
        sites = [r for r in rows if r[0]=="wave"]
        require([r[2] for r in sites]==["C20000","C209F4","C20AFE","C20B2F","C25338","C253D5","C253DB"]
                and all(r[3]=="F2" for r in sites) and all(r[4:6]==["E","8BC5"] for r in sites[2:])
                and all(bytes.fromhex(r[6])==expected for r in sites[3:])
                and sites[-1][7]=="FFFF" and image[0x3E8BDC]==0, "Wave selector or script changed")
        paired_rows.append([r[2:] for r in sites[2:]])
    require(paired_rows[0]==paired_rows[1],"Attract wave state differs")
    return dict(mode=14,borrowed={g.key:8,h.key:5},count=0,script="FFFF")


def effects(output,image):
    from ..resources.tracks import SHARED, discover, descriptors
    groups,_ = discover(image,descriptors(image))
    require({p:(groups[p][0]-p,n) for p,n in SHARED.items()}==
            {0x295DF7:(15,1),0x2967BE:(15,1),0x29C89B:(5,20),0x2AC226:(5,4)}, "Changed shared extents")
    # Dispatch only the fourth spawned track. The control bit permits the
    # E9:0124 stop embedded inside a different instruction's operand.
    cases = []
    for p in (0x29C89B,0x2AC226):
        n = image[p]
        setup = BANK+f"""
    stz.w $AD9C
    stz.w $0D64
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    lda.w #${p&65535:04X}
    sta.w $11B4
    sep #$20
    jsr.w ${0x38E8 if p<0x2A0000 else 0x3957:04X}
    """
        start = 0xAD9E+31*(n-1)
        if p==0x29C89B:
            start -= 62
            setup += "ldy.w #$005D\njsr.w $3A66\n"
        cases.append((setup,start,4))
    controls = paired(output,image,0xC1,cases,label="stops",origin=0x6000)  # Keep C1:4D58 and B2CB intact.
    require(image[0x290124]==36 and image[0x29C8A8:0x29C8AC]==bytes.fromhex("24 01 af c8")
            and controls==bytes.fromhex("24 01 2f c8 28 11 00 29"),"Spawn overlap dispatch")
    # Check the complete list size and selected command and actor for every
    # appended row, without crediting unrelated scratch bytes.
    cases,expected = [],bytearray()
    for i in (0x4D,0xF3):
        p = 0x290000+int.from_bytes(image[0x26C635+2*i:0x26C637+2*i],"little")
        for actor in (255,3):
            asm = BANK+f"""
    sep #$20
    stz.w $0F1C
    stz.w $0F1D
    stz.w $0F01
    lda.b #$80
    sta.w $0F0C
    sta.w $0FC4
    lda.b #${actor:02X}
    sta.w $0FB9
    lda.b #$02
    sta.w $0F00
    lda.b #${i:02X}
    sta.w $0F1B
    jsr.w $3027
    rep #$20
    lda.w $AD9C
    sta.b $40
    """
            count = 2 if actor==255 else 3
            expected.extend(word(31*(10+count)))
            for j in range(count):
                off = 0xAD9E+31*(10+j)
                q = p+1+5*j
                v = 0 if image[q+4]==0 else actor
                expected.extend(image[q:q+4]+bytes([v]))
                dest = 0x42+5*j
                asm += f"""rep #$20
    lda.w ${off:04X}
    sta.b ${dest:02X}
    lda.w ${off+2:04X}
    sta.b ${dest+2:02X}
    sep #$20
    lda.w ${off+23:04X}
    sta.b ${dest+4:02X}
    """
            cases.append((asm,0x40,2+5*count))
    observed = paired(output,image,0xC1,cases,label="actors")
    require(observed==expected, f"B8 actor or command mismatch at {next((j for j,(a,b) in enumerate(zip(observed,expected)) if a!=b),None)}")
    return dict(shared=len(SHARED),forced_stop="E90124",queued=[12,13,12,13])


def strips(output,image):
    cases,expected = [],bytearray()
    for i in range(16):
        asm = BANK+f"""
    lda.w #$A5A5
    ldx.w #$007E
FillStrip{i}:
    sta.w $2B28,x
    dex
    dex
    bpl FillStrip{i}
    stz.b $06
    ldy.w #$0000
    lda.w #${48+i:04X}
    jsr.w $DE62"""
        cases.append((asm,0x2B28,128))
        p = 0x2DC240+64*i
        expected.extend(v for x in image[p:p+128:2] for v in (x,165))
    require(paired(output,image,0xC5,cases,label="strips")==expected,"Extended menu glyph stride")
    return dict(forced=16,source_stride=64,read_stride=2,last_byte="EDC67E")


def pieces(output,image):
    from struct import unpack_from
    cases,expected = [],bytearray()
    for p in (0x212D4D,0x212DF6):
        n = image[p]
        for flip in range(4):
            for invert in (False,True):
                # Position the object to expose each of the two aliased pieces
                # separately. Their signed offsets otherwise clip them.
                for focus in ([None,28,29] if n==30 else [None]):
                    dx,dy = (0,0) if focus is None else unpack_from("<hh",image,p+1+focus*6)
                    sx,sy = 96-dx,96+(dy if invert else -dy)
                    asm = BANK+f"""
    lda.w #${(p+1)&65535:04X}
    sta.b $93
    lda.w #${sx&65535:04X}
    sta.b $8D
    lda.w #${sy&65535:04X}
    sta.b $90
    stz.b $96
    lda.w #${flip<<14:04X}
    sta.b $99
    sta.b $A5
    lda.w #$2200
    sta.b $BA
    lda.w #$2280
    sta.b $BD
    ldx.w #$0086
ClearOam{len(cases)}:
    stz.w $2200,x
    dex
    dex
    bpl ClearOam{len(cases)}
    sep #$20
    lda.b #$01
    sta.b $BF
    lda.b #$FC
    sta.b $BC
    lda.b #$E1
    sta.b $95
    lda.b #${n:02X}
    sta.b $98
    jsr.w ${0x75EB if invert else 0x7531:04X}"""
                    cases.append((asm,0x2200,136))
                    buf = bytearray(136)
                    slot = 0
                    for j in range(n):
                        x,y,t,flags = unpack_from("<hhBB",image,p+1+6*j)
                        x = (x+sx)&65535
                        y = (sy-y+1-24*(flags&1) if invert else sy+y-1)&65535
                        if not (x<256 or x>=65505) or not (y<224 or y>=65504):
                            require(j!=focus,"Focused OAM piece clipped")
                            continue
                        attr = ((flags&192)|(flip<<6))^(128 if invert else 0)
                        buf[4*slot:4*slot+4] = bytes([x&255,y&255,t,attr])
                        buf[128+slot//4] |= ((x>>8&1)+2*(flags&1))<<(2*(slot%4))
                        slot += 1
                    expected.extend(buf)
    data = paired(output,image,0xC0,cases,label="pieces",origin=0x9000)
    require(data==expected,f"OAM alias mismatch near {next((i for i,(x,y) in enumerate(zip(data,expected)) if x!=y),None)}")
    return dict(cases=len(cases),shared=12)


def caption(output,image):
    from ..resources import streams
    from ..resources.runtime import interleave
    u, = [u for u in streams.extract(image) if u.start==0x2FE010]
    lanes = [streams.expand(x) for x in u.fields["planes"]]
    require(list(map(len,lanes))==[2050,2048,2048,2048],"Changed caption planes")
    asm = """lda.w #$E010
    sta.b $5B
    sep #$20
    lda.b #$EF
    sta.b $5D
    lda.b #$7F
    pha
    plb
    rep #$20
    lda.w #$A5A5
    sta.w $B959
    sta.w $B95B
    sep #$20
    ldx.w #$9959
    jsr.w $235F"""
    transform = """lda.w #$1010
    sta.b $2C
    stz.b $2E
    sep #$20
    jsl.l $EFD800"""
    raw = paired(output,image,0xC3,[(asm,0x19959,8196),(transform,0x1B959,16384)],label="caption")
    a,b = lanes[0][-2:]
    require(raw[:8196]==interleave(lanes)+bytes([a,165,b,165]),"Caption overflow writes")
    expected = bytearray()
    for tile in range(256):
        for i in range(8):
            for shift in reversed(range(8)):
                pixel = sum(((plane[8*tile+i]>>shift)&1)<<j for j,plane in enumerate(lanes))
                expected.append((pixel+image[0x3AB30F+tile])&255)
    require(raw[8196:]==expected,"Caption overlay did not replace inherited writes")
    return dict(touched=["7FB959","7FB95B"],replaced=len(expected))


def check(output,image):
    result = {fn.__name__:fn(output,image) for fn in (inheritance,graphics,arts,terrain,waves,effects,strips,pieces,caption)}
    (output/"phase6/limits.json").write_text(json.dumps(result,sort_keys=True,indent=2)+"\n")
    print("PASS third scene, atlas, staff, art, terrain, ten exit spill cases, F2 and four track overlaps")


if __name__=="__main__":
    check(ROOT/"build",fixture())
