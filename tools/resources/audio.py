"""C6 audio transport metadata. Never export, decode or synthesize compositions."""
from ..cartridge import BASE, bus, require, sha
from ..spc import vector
from .fixed import columns, table

BANK = 0x60000
BOOT = (0x2AAA,0x4AED,0x489C,0x4A9F,0x4AC5,0x4AD9)
DEST = (0x200,0x3100,0x4F00,0x2000,0x2180,0x2100)
EXTRAS = (0x4AED,0x68EF,0x86F1,0xA4F3)
SAMPLES = 0x6AA6B
SETS = 0xBA876
LIMIT = 0xCE9BB
IPL = "UploadInitialApuBlocks"


def directory(image,position,count,start,end):
    """Preserve logical order separately from the packed, cross-bank storage order."""
    slots = []
    for i in range(count):
        p = BANK+position+i*3
        addr = int.from_bytes(image[p:p+3],"little")-BASE
        require(start<=addr<end-2,"Audio directory pointer")
        slots.append((addr,addr+2+vector(image,addr)))
    cursor = start
    for p,q in sorted(slots):
        require(cursor==p and p+2<q<=end<=len(image),"Audio block overlap, truncation or gap")
        cursor = q
    require(cursor==end,"Audio directory terminal")
    return slots


def sample(image,p,q,loop):
    require(0<=p<q<=len(image) and (q-p)%9==loop%9==0 and 0<=loop<=q-p,
            "Unaligned sample boundary")
    require(all(bool(image[i]&1)==(i==q-9) for i in range(p,q,9)),"Invalid sample END flag")
    require(loop<q-p or not image[q-9]&2,"Invalid loop for repeating sample")


def blocks(image):
    for i,(src,dest) in enumerate(zip(BOOT,DEST)):
        p = BANK+src
        require(vector(image,BANK+16+2*i)==src and vector(image,BANK+28+2*i)==dest,
                "Unexpected IPL mapping")
        yield "Bootstrap",i,p,p+2+vector(image,p),IPL
    for i,src in enumerate(EXTRAS[1:],1):
        p = BANK+src
        yield "Extra",i,p,p+2+vector(image,p),"SendApuExtra"
    for i,(p,q) in enumerate(directory(image,0xCE4,82,SAMPLES,SETS),1):
        sample(image,p+2,q,vector(image,BANK+0xDDA+2*(i-1)))
        yield "Sample",i,p,q,"UploadApuSlot"
    for i,(p,q) in enumerate(directory(image,0xFC6,92,SETS,LIMIT)):
        yield "Set",i,p,q,"SendApuSet"


def inventory(image):
    cursor = BANK+BOOT[0]
    rows = []
    for family,slot,p,q,reader in sorted(blocks(image),key=lambda row:row[2]):
        require(p==cursor and p+2<q<=LIMIT,"Bad audio block extent")
        cursor = q
        n = q-p-2
        row = dict(family=family,slot=slot,header=bus(p),start=p+2,end=q,reader=reader,
                   sha256=sha(image[p+2:q]),stored=n)
        if family=="Bootstrap":
            row["aram"] = DEST[slot]
        if family=="Set":
            # BPL after three decrements, including zero. The additional reads
            # can overlap the next header and do not own any additional bytes.
            row["extra_reads"] = 3-n%3
        rows.append(row)
    require(cursor==LIMIT,"Last set boundary")
    return rows


def needed(row):
    empty = False
    for item in row.rows("slots",16):
        n = item.value("sample",2,82)
        require(not (empty and n),"Nonempty slot after empty requirement")
        empty = not n


def envelope(row):
    row.bits(attack=4,decay=3,adsr=1)
    row.bits(sustain_rate=5,sustain_level=3)


def preset(row):
    # ARAM F120. ApplyVoiceTriple indexes by three before SelectInstrument.
    for voice in row.rows("voices",12):
        voice.value("instrument",maximum=63)
        voice.value("selector")
        voice.value("level",maximum=127)


def bounds(row):
    start,loop = row.columns("start loop",2)
    require(0x4F00<=start<=loop<0x5101 and (start-0x4F00)%9==(loop-start)%9==0,
            "Resident sample range")


def extract(image):
    def group(name,p,n,size,schema,*readers,first=0):
        return table(image,"5M","Apu"+name,BANK+p,n,size,schema,*readers,first=first)

    # Length words only. No block contents are serialized into this family.
    for entry in inventory(image):
        p = entry["start"]-2
        yield from group(entry["family"]+"Size",p-BANK,1,2,columns("length",2),
                         entry["reader"],first=entry["slot"])
    yield from group("BootSource",0x10,6,2,columns("bank_offset",2),IPL)
    yield from group("BootDestination",0x1C,6,2,columns("aram",2),IPL)
    require(image[BANK+0xCE3]==92 and image[BANK+0x2A02]==10,"Invalid audio counts")
    yield from group("SetCount",0xCE3,1,1,columns("count"),"RequestApuSet")
    yield from group("SampleAddress",0xCE4,82,3,columns("bus_address",3),
                     "UploadApuSlot","CheckApuReplacement","CheckApuEffect",first=1)
    yield from group("Loop",0xDDA,82,2,columns("loop_bytes",2),"BuildApuDirectory",
                     "UpdateApuReplacement","SendApuEffectBounds",first=1)
    yield from group("Tuning",0xE7E,82,2,columns("scale",-2),"SendApuAttributes",
                     "UpdateApuReplacement","SendApuEffectAttribute",first=1)
    yield from group("Envelope",0xF22,82,2,envelope,"SendSecondApuAttributes",
                     "UpdateApuReplacement","SetApuEffectFlags",first=1)
    yield from group("SetAddress",0xFC6,92,3,columns("bus_address",3),"SendApuSet")
    yield from group("Requirements",0x10DA,92,32,needed,"CollectApuBlocks","ResetApuPacking")
    yield from group("VoicePresets",0x1C5A,92,36,preset,"SendApuSetTrailer")
    yield from group("Negotiation",0x294A,92,2,lambda row: (
        row.bits(reservation=4,ignored=4),row.value("port_two")),"NegotiateApuSet")
    yield from group("EffectCount",0x2A02,1,4,columns("count reserved1 reserved2 reserved3"),"CheckApuEffect")
    yield from group("Effect",0x2A06,9,4,lambda row: (
        row.value("sample",maximum=82,minimum=1),row.value("selector"),
        row.bits(rate_override=5,upper=3),row.value("level")),"CheckApuEffect","SendApuEffectDescriptor",first=1)
    require(sorted(image[BANK+0x2A2A:BANK+0x2AAA])==list(range(128)),"Bad APU permutation")
    yield from group("SetRemap",0x2A2A,128,1,columns("physical_id"),"RequestApuSet")
    yield from group("ResidentDirectory",0x4AA1,9,4,bounds,IPL)
    yield from group("ResidentEnvelope",0x4AC7,9,2,envelope,IPL)
    yield from group("ResidentTuning",0x4ADB,9,2,columns("scale",-2),IPL)
