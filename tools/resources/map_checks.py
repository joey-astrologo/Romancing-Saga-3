"""Independent map expansions and private Mesen comparisons."""
from copy import deepcopy
import json
from ..cartridge import BASE, require
from . import blocks, layouts, maps, world
from .graphics_checks import BLANK
from .packing import Reader
from .probe import execute
from .runtime import differences


def grids(fields,w,h):
    area = w*h
    flags = bytearray(area)
    for f in fields["flags"]:
        width,height = f["size"]
        for j in range(height):
            start = (j+f["y"])*w+f["x"]
            for i in range(start,min(start+width,area)):
                flags[i] ^= f["mask"]
    terrain = bytearray([fields["fill"]])*area
    alternate = fields["alternate"]
    active = fields["fill"] if fields["start_skip"] else alternate
    p = 0
    for item in fields["runs"]:
        if "change" in item:
            active = alternate = item["change"]
            continue
        end = min(p+item["count"],area)
        if active not in (fields["fill"],255):
            terrain[p:end] = bytes([active])*(end-p)
        active = alternate if active==fields["fill"] else fields["fill"]
        p = end
    return bytes(flags+terrain)


def cell_case(p,w,h,operand=None):
    area = w*h
    source = (f"""ldx.w #${p&65535:04X}
stx.b $8D
lda.b #${(p+BASE)>>16:02X}""" if operand is None else f"""rep #$20
lda.l ${operand:06X}
sta.b $8D
sep #$20
lda.l ${operand+2:06X}""")
    asm = BLANK+f"""ldx.w #$0000
stx.b $19
stx.w $D8F3
ldx.w #${area:04X}
stx.b $1C
ldx.w #${area*2:04X}
stx.w $D0D5
ldx.w #${w:04X}
stx.w $D0D1
lda.b #${h:02X}
sta.w $D0CD
{source}
sta.b $8F
jsl.l $FF0674
jsl.l $FF0678"""
    return asm,0x10000,area*2


def check(image,output,refresh=False):
    folder = output/"resources/maps"
    cases,expected = [],[]
    for unit in blocks.extract(image):
        if unit.family=="BlockSets":
            data = blocks.pool(unit.fields)
            cases.append((BLANK+f"lda.b #${unit.slot:02X}\njsl.l $FF0668",0x2400,len(data)))
            expected.append(data)
    result = execute(image,0xC1,cases,folder/"blocks",refresh)
    require(result==b"".join(expected),"Stamp pool disagrees with FF:0668")
    cases,expected = [],[]
    descriptors = list(maps.extract(image))
    dimensions = {}
    for u in descriptors:
        m = u.fields["map"]
        dim = image[m["primary"]-BASE]
        dimensions[m["cells"]-BASE] = (dim>>4<<5,(dim&15)<<5)
    layers = {u.start:u for u in layouts.extract(image,descriptors)}
    for p in sorted(dimensions):
        w,h = dimensions[p]
        cases.append(cell_case(p,w,h))
        expected.append(grids(layers[p].fields,w,h))
    for i in range(0,len(cases),96):
        actual = execute(image,0xC1,cases[i:i+96],folder/f"cells{i}",refresh)
        target = b"".join(expected[i:i+96])
        if actual!=target:
            pos = next(j for j,(x,y) in enumerate(zip(actual,target)) if x!=y)
            j = i
            while pos>=len(expected[j]):
                pos -= len(expected[j])
                j += 1
            raise ValueError(f"Grid {sorted(dimensions)[j]:06X} at {pos:04X}")

    # Bounded physical data stops at the next layer. Observe the CPU read extent
    # with the original primary dimensions as well as the patch dimensions.
    p = 0x34BDDE
    stream = Reader(image,p)
    extended = layouts.read_cells(stream,8192)
    require(stream.p==0x34BE98 and layers[p].end==0x34BE84,"Changed terrain overlap")
    cases = [cell_case(p,64,128),cell_case(p,64,64)]
    actual = execute(image,0xC1,cases,folder/"patch",refresh)
    require(actual==grids(extended,64,128)+grids(layers[p].fields,64,64),"Terrain overlay disagreement")

    # Target a rectangle mask on the stairs route, maintaining mask bit zero.
    start = next(u for u in descriptors if 0x256 in u.fields["ids"])
    cells = layers[start.fields["map"]["cells"]-BASE]
    fields = deepcopy(cells.fields)
    fields["flags"][0]["mask"] ^= 2
    edits,digest = differences(image,cells,fields,[cells.start+2])
    w,h = dimensions[cells.start]
    actual = execute(image,0xC1,[cell_case(cells.start,w,h)],folder/"edit",refresh,edits)
    require(actual==grids(fields,w,h) and actual!=grids(cells.fields,w,h),"Mask edit mismatch")

    # Reveal bits zero. The selected point's first eight bytes remain deterministic.
    regions = {u.slot:u.fields for u in world.extract(image) if u.family=="RegionPoints"}
    cases,expected = [],[]
    for i in range(27):
        p = int.from_bytes(image[0x390040+2*i:0x390042+2*i],"little")
        points = regions[p]["points"]
        asm = BLANK+f"""ldx.w #$001F
clearBits{i}:
stz.w $F46A,x
dex
bpl clearBits{i}
ldx.w #${2*i:04X}
jsr.w $38A7"""
        cases.append((asm,0x6A65,11*len(points)))
        expected.extend(bytes((r["x"],r["y"],8*r["width"],8*r["height"],0,r["name"],r["command"],
                               r["argument"])) for r in points)
    actual = execute(image,0xC3,cases,folder/"regions",refresh)
    require([actual[i:i+8] for i in range(0,len(actual),11)]==expected,"Region bindings")
    triggers(image,folder,descriptors,layers,dimensions,refresh)
    report = dict(sets=64,cells=len(dimensions),patch_read=20,regions=27,points=len(expected),
                  edited=cells.key,variant=digest)
    (folder/"report.json").write_text(json.dumps(report,sort_keys=True,indent=2)+"\n")
    print(f"PASS 64 stamp pools, {len(dimensions)} terrain grids, both overlay lengths, 27 regions and one mask edit")


def trigger_case(m):
    lines = [BLANK,"stz.w $D148","rep #$20","stz.w $D8F3","stz.w $D176","sep #$20"]
    for key,dest in (("primary",0xD0A9),("secondary",0xD0AC),("third",0xD0AF),("cells",0xD0B2)):
        if key in m:
            lines.extend((f"ldx.w #${m[key]&65535:04X}",f"stx.w ${dest:04X}",
                          f"lda.b #${m[key]>>16:02X}",f"sta.w ${dest+2:04X}"))
    for key,dest in (("layout",0xD2D8),("options",0xD2F3)):
        lines.extend((f"lda.b #${m[key]:02X}",f"sta.w ${dest:04X}"))
    lines.extend((f"lda.b #${m['blocks']:02X}","jsl.l $FF0668","jsr.w $4838","jsl.l $FF06A4"))
    return "\n".join(lines),0xD2FF,64


def triggers(image,folder,descriptors,layers,dimensions,refresh):
    links,tests,expected = {},[],[]
    for u in descriptors:
        m = u.fields["map"]
        p = m["cells"]-BASE
        w,h = dimensions[p]
        cells = grids(layers[p].fields,w,h)[:w*h]
        points = [(i%w,i//w) for i,b in enumerate(cells) if b&8]
        commands = m["actions"]
        over = [(i,a["argument"]) for i,a in enumerate(commands)
                if a["command"]==16 and a["argument"]>=len(u.fields["exits"])]
        if over:
            tests.append(trigger_case(m))
            expected.append(b"".join(map(bytes,points)).ljust(64,b"\xff"))
        links[u.key] = dict(ids=u.fields["ids"],base_points=points,actions=len(commands),
                            patches=len(m.get("cells_patches",[])),outside=over)
    require(len(tests)==6 and sum(len(v["outside"]) for v in links.values())==10,"Exit exceptions")
    actual = execute(image,0xC0,tests,folder/"triggers",refresh)
    require(actual==b"".join(expected),"Base trigger positions")
    (folder/"triggers.json").write_text(json.dumps(links,sort_keys=True,indent=2)+"\n")
