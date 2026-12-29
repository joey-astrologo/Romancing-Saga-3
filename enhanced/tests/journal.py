"""Independent, strict reader for generated boards. No player file I/O."""
from struct import pack, unpack_from
from zlib import crc32

from tools import persistence
from tools.cartridge import require
from enhanced import MEDIA, rules
from enhanced.assembly import SCHEMA


def word(blob,p):
    return unpack_from("<H",blob,p)[0]


def require_profiles(raw):
    for i in range(33):
        a = 2788+32*i
        row = raw[a:a+32]
        require(row[0]==i and (row[1] in (0,1,3,4) or i==22 and row[1]==5),"Unknown profile")
        if row[1]==0:
            require(not any(row[2:]),"Nonempty absent character")
            continue
        require(rules.canonical(i)==i and max(row[2:14])<=50 and max(row[14:16])<=250,
                "Invalid character or development")
        require(sum(bool(x) for x in row[7:11])<=1 and sum(bool(x) for x in row[11:13])<=1,
                "Conflicting schools")
        book = row[16:24].rstrip(b"\xff")
        require(len(set(book))==len(book) and all(170<=n<212 and n not in (176,183,190,197)
                and row[7+(n-170)//7] for n in book),"Unsupported spell")
        require(all(not n or (row[1]!=4 and rules.equipment(n-1)==n and (j<4)==(n<=96))
                    for j,n in enumerate(row[24:])),"Unsupported equipment")
    for j,upper in enumerate(raw[0xf24:0xf33]):
        low = (raw[58+0x1e5+j//2]>>(4*(j%2)))&15
        require(not upper&15 and upper+low<=99,"Invalid wide count")
    require(max(raw[0xf04:0xf24])<=1 and max(raw[0xf33:0xf53])<16 and not any(raw[0xf74:4090]),"Unsupported extension")


def check_page(raw,i,side):
    require(len(raw)==4096 and raw[-2:]==b"\x5a\xa5" and
            crc32(raw[:4090])==unpack_from("<I",raw,4090)[0],"Uncommitted or damaged page")
    require(raw[:7]==b"RS3N"+bytes((SCHEMA,1,i)) and word(raw,8)^word(raw,10)==65535 and
            raw[12:20]==pack("<4H",58,2730,1056,246) and raw[21]==33 and not any(raw[28:58]),
            "Unsupported format or slot")
    require(raw[7] in (0,1) and raw[20]==255 and not any(raw[22:28]),"Unexpected origin")
    body = raw[58:2788]
    require(persistence.valid(body,i) and 1<=body[0x110]<=6 and body[2]<8 and
            word(body,0x111)<=10000,"Invalid packed save")
    roster = list(body[2:248:41]+body[0x2e3:0x6d3:48])
    present = [n for n in roster if n!=255]
    require(255 not in roster[:body[0x110]] and max(present)<47 and len(present)==len(set(present)),
            "Invalid roster")
    for j in range(0x121,0x161,2):
        n,count = body[j:j+2]
        require(count==0 if n==255 else 1<=count<=99,"Invalid bag")
    require(max(body[0x161:0x169]+body[0x1d5:0x1e5])<=99,"Invalid storage")
    require_profiles(raw)


def select(data):
    require(len(data)==MEDIA and data[0] in (0,96,255) and
            data[:8192]==data[:1]*8192,"Expected a dedicated 32 KiB Enhanced board")
    result = {}
    for i in range(3):
        pages = []
        for side in range(2):
            a = (i+1)*8192+side*4096
            raw = data[a:a+4096]
            if raw!=data[:1]*4096:
                check_page(raw,i,side)
                pages.append(raw)
        if len(pages)==2:
            a,b = pages
            delta = (word(b,8)-word(a,8))&65535
            require(delta in (1,65535),"Conflicting pages")
            result[i] = b if delta==1 else a
        elif pages:
            result[i] = pages[0]
    return result
