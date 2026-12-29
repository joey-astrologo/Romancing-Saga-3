"""Production English inputs. The reference checkout is used only by the importer."""
import tempfile

from tools.cartridge import sha,require
from .build import ROOT,read,encoded
from .catalog import BASE,CATALOG,fingerprint,overrides

RESOURCE=BASE/"resources"
CHANGES=BASE/"resources-edits.json"
PUBLIC=ROOT/"translation"
ART=("labels","army","techniques","archives","lettering_art","partials","banners","windows",
     "preview","panels","art","bindings","commands","controls","detail","routes","directories")
ASSEMBLY=("render","dispatch","legacy","inline","operand")


def inventory(folder=RESOURCE):
    records={p.stem:sha(p.read_bytes())for p in folder.glob("*.json")}
    require(records==read(PUBLIC/"sources.json"),"Missing or altered English resources")
    return records


def dependencies():
    from tools.build import toolchain
    result={"catalog":fingerprint(CATALOG),"resources":inventory(),"compiler":toolchain(),
            "events":sha(encoded(overrides())),"edits":sha(encoded(changes()))}
    for folder,mask in (("english","*.py"),("english/asm","**/*.asm"),("translation","*.json"),("tools","**/*.py")):
        for path in (ROOT/folder).glob(mask):
            result[str(path.relative_to(ROOT))]=sha(path.read_bytes())
    return result


def changes():
    return read(CHANGES) if CHANGES.exists() else []


def apply(inputs,edits):
    """Replace only an attested existing text or pixel row. No address edits."""
    seen=set()
    for item in edits:
        require(set(item)=={"path","before","after","reason","evidence"} and
                all(isinstance(item[k],str) and item[k].strip() for k in item if k!="path"),
                "Resource edit requires old and new text, reason and evidence")
        path=item["path"]
        require(isinstance(path,list) and len(path)>=2 and path[0] in ART and
                all(type(k) is str or type(k)is int and k>=0 for k in path)and tuple(path) not in seen,
                "Duplicate or unknown resource key")
        seen.add(tuple(path))
        validate(path,item["before"],item["after"])
        obj=inputs
        for i,k in enumerate(path):
            require((isinstance(obj,dict)and k in obj) or
                    (isinstance(obj,list)and type(k)is int and k<len(obj)),"Unknown edit path")
            if i+1==len(path):
                require(obj[k]==item["before"]!=item["after"],"Stale or ineffective resource edit")
                obj[k]=item["after"]
            else:
                obj=obj[k]


def sources(edits):
    inventory()
    source={key:read(RESOURCE/f"{key}.json")for key in ART}
    # This command was absent from the archived translation. Keep its
    # production wording editable without modifying the attested export.
    source["windows"]["discard"]="Discard"
    apply(source,edits)
    source.update({key:read(PUBLIC/f"{key}.json")for key in ASSEMBLY})
    source["edges"]=True
    return source


def link(layout,events,edits,tools):
    from .sections import integrated,compose
    from . import relocations
    records=sources(edits)
    relocations.prepare(records)
    rows=list(integrated(layout.stock,read(RESOURCE/"metadata.json"),records,events,tools))
    mirrors=relocations.replicas(read(RESOURCE/"mirrors.json"))
    guards=list(relocations.protected(read(ROOT/"analysis/ownership.json")))
    image,ledger=compose(layout,rows,mirrors)
    for a,b in guards:
        require(image[a:b]==layout.stock[a:b],f"English placement overlaps stock resource {a:06X}")
    require(not any(row[3]=="control" for row in ledger),"Diagnostic control in production")
    return image,ledger


# Only authored lettering and pixels, never provenance, opcodes, allocator
# metadata or pointers. A # denotes a zero-based list index.
FIELDS="""
art # 4 #
controls inventory
controls names #
panels commander # 2
panels companies #
panels prompt
panels streak #
lettering_art # 2 # 3
windows labels # 3 # 1
windows discard
labels help # lines #
labels menu aliases #
labels menu bracket # 1
labels menu camp lines #
labels menu cast # 1
labels menu forms # 2 #
labels menu help # 1 lines #
labels menu items # 1
labels menu journal # 1
labels menu more
labels menu panels # 3 #
labels menu places #
labels menu staff # 5 #
labels menu stars # #
labels menu title
labels menu tournament
labels trade actions # 1 0
labels trade after
labels trade amounts # 1
labels trade call
labels trade companies # 1 1
labels trade extra # 1 1
labels trade messages # 1 1
labels trade money #
labels trade panels # 1 1
labels trade prefix
labels trade results # 1 0
labels trade sale
labels trade setup # 1
labels trade special # 1
labels trade suffix
labels trade town
labels trade towns # 1 1
labels army captains # 1 0
labels army forms # 1
labels army labels #
labels army labelsBySlot # 1
labels army names # 1
labels army orders # 1
labels army page
labels army ranks #
labels army soldiers
labels army suffix
labels army suffixes #
labels army text # 1
labels battle acquire
labels battle basic # 1 1
labels battle broken
labels battle growth # 0
labels battle lines # 1 1
labels battle loot # 1
labels battle moves # 1 1
labels battle receipt
labels battle targets # 1
labels battle ward
"""


def patterns():
    for line in FIELDS.strip().splitlines():
        yield [int(k)if k.isdigit()else k for k in line.split()]


def fields(inputs):
    def walk(obj,pattern,path):
        if not pattern:
            if isinstance(obj,str)and obj.strip():
                yield tuple(path),obj
            return
        k=pattern[0]
        if k=="#" and isinstance(obj,list):
            for i,v in enumerate(obj):
                yield from walk(v,pattern[1:],path+[i])
        elif ((isinstance(obj,list)and type(k)is int and k<len(obj))or
              (isinstance(obj,dict)and k in obj)):
            yield from walk(obj[k],pattern[1:],path+[k])
    for pattern in patterns():
        yield from walk(inputs,pattern,[])


def validate(path,before,after):
    import re
    require(any(len(path)==len(pattern) and
                all(type(k)is int if p=="#" else p==k for k,p in zip(path,pattern))
                for pattern in patterns()),"Not an editable resource field")
    require(re.findall(r"\{[^{}]*\}|\$[a-fA-F0-9]{2}|[{}\n]",before)==
            re.findall(r"\{[^{}]*\}|\$[a-fA-F0-9]{2}|[{}\n]",after),"Changed live controls")
    if path[0]=="art":
        require(len(before)==len(after) and set(after)<=set(".+#@"),"Invalid tile edit")
    if path[:3]==["labels","menu","places"]:
        require(path[-1]!=57,"Palace name uses field tiles")


if __name__=="__main__":
    import sys
    require(len(sys.argv)==2,"Supply a search term")
    for path,s in fields(sources(changes())):
        if sys.argv[1].casefold()in s.casefold():
            print(encoded(dict(path=path,before=s)).decode().strip())
