"""Army messages keyed by cursor after fetch, parent script and commander."""
from struct import pack
from tools.cartridge import require
from .army import glyph, picture
from .layout import pointer
from .names import CODES

# Cursor tables supply 16-bit offsets to queue descriptors. Calls pass
# through the shared 8200 dispatch, including the centered report variant.
CALLS={0x561156:"Strategy",0x56401a:"Order",0x56452c:"Form",
       0x565d78:"AlternateOrder",0x566664:"AlternateForm",0x5880ec:"ReportOrder"}
REPORTS={0x580109:"Castle",0x580cab:"Variants",0x58264c:"Totals"}
CELLS={0x681700:"Formation",0x68bd00:"Ask",0x68ce00:"Choice",0x695200:"FD57",
       0x695800:"FD52",0x696e00:"Suffix",0x697000:"Banner",0x69ae00:"OrderName",0x69a700:"Develop"}
ATLAS={0x68ca00:4,0x696200:11,0x697600:1,0x69a900:5,0x69b700:2,0x69b900:2}
ACTORS=(0x580fb2,0x581e89,0x582409,0x587a21,0x587a31,0x588899)
BIAS={0x581e89:9*16,0x582409:3*16}
PARENTS={0x580907:"SuffixByParent",0x582d29:"TeamByParent",0x587821:"MatchParent"}


def tables(source,transfers):
    descriptors={r[0] for r in transfers["transfers"]}
    glyphs=set()
    for addr,grid in source["sheets"]:
        glyphs.update(addr+glyph(i) for i in range(8))
        require(addr>>16 in (0x54,0x68,0x69),"Army sheet bank")
        yield addr,f"Glyphs_{addr:06X}",picture(grid,True)
    yield 0x68a800,"Native",pack("<1024H",*(glyph(i)for i in range(1024)))
    yield 0x6bcc00,"Alphabet",bytes(int(k in CODES.values() and k!=107)for k in range(257))
    for pos,count,pairs in source["tables"]:
        words=[0]*count
        for slot,target in pairs:
            require(0<=slot<count and words[slot]==0,"Repeated cursor")
            if pos in CALLS or pos in REPORTS:
                require(target in descriptors and target>>16==(0x56 if pos in CALLS else 0x58),
                        f"Invalid queue pointer {target:06X}")
                word=target%65536+(0x8200 if pos in CALLS else 0)
            elif pos in CELLS or pos in ACTORS:
                if pos==0x69a700 and target in ("native","suffix"):
                    word=1 if target=="native" else 65535
                else:
                    require(target in glyphs and target>>16==(0x54 if pos in ACTORS else pos>>16),
                            f"Missing army cell {target:06X}")
                    word=target%65536-BIAS.get(pos,0)
            elif pos==0x582d29:
                require(target in ACTORS,"Commander lookup")
                word=target%65536
            elif pos==0x580907:
                require(0x6bab8c<=target<=0x6bbaa4 and (target-0x6bab8c)%1288==0,"Suffix atlas")
                word=target%65536
            else:
                require(pos==0x587821 and (target==1 and slot==0 or target%256==slot),"Parent hash")
                word=target
            require(0<word<=65535,"Invalid army pointer")
            words[slot]=word
        label={**CALLS,**REPORTS,**CELLS,**PARENTS}.get(pos,f"Team_{pos:06X}")
        yield pos,label,pack(f"<{count}H",*words)
    for pos,default,entries in source["flags"]:
        data=bytearray([default])*257
        for index,value in entries:
            require(0<=index<=256 and value!=default,"Duplicate parent control")
            data[index]=value
        yield pos,f"Filter_{pos:06X}",data


def render(source,transfers):
    for pos,name,data in tables(source,transfers):
        for index,(start,end) in enumerate(source["ranges"][str(pos)]):
            require(0<=start<end<=len(data),"Army table slice")
            yield f"Army{name}_{index}",pos+start,data[start:end],"army-tables","english/banners.py"
