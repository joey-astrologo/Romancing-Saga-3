"""Private single-field trials and a bounded two-record menu relocation."""
from argparse import ArgumentParser
from collections import defaultdict
from copy import deepcopy
from dataclasses import replace
import json

from ..cartridge import BASE, fixture, ledger, require, sha, verify
from ..resources import archive, colors, font, probe, runtime, strict
from ..resources import army_checks as army, combat_checks as combat, film_checks as film
from ..resources import gear_checks as gear, graphics_checks as graphics, map_checks as maps
from ..resources import market_checks as trade, party_checks as party
from ..resources.packing import word
from . import census, edit_dialogue, transaction

# Path, byte offset, permitted mask, demonstration value, minimum, maximum.
RULES = {
    "Encounters/0000": ("lead_scale",2,15,2,1,3),
    "Enemies/0020": ("hp",4,255,75,1,255),
    "PlayerAttacks/0001": ("power",1,255,3,1,100),
    "EnemyAttacks/0001": ("power",1,255,6,1,100),
    "MemberTemplates/0001": ("strength",6,255,17,1,30),
    "ChanceCurves/000A": ("normal",0,255,26,0,100),
    "Armor/0061": ("weight",8,63,5,0,63),
    "Troops/0003": ("defense",3,255,31,1,100),
    "Orders/0004": ("uses",0,240,2,1,9),
    "Firms/0001": ("weight",6,255,18,1,80),
    "StaffPositions/0001": ("x",1,255,10,9,12),
    "FieldPalettes/0000": ("rgb5.1.0",2,31,14,0,31),
    "BackdropMaps/0000": ("rows.0.0.tile",444,255,71,0,255),
    "MapCells/170BA6": ("flags.0.mask",2,254,10,0,254),
    "JapaneseFont/0350": ("glyphs.1.rows.0",16,128,1,1,1),
}


def changed(unit,value):
    path,offset,mask,default,lo,hi = RULES[unit.key]
    value = default if value is None else value
    require(type(value) is int and lo<=value<=hi,f"Expected {lo}..{hi} for {path}")
    keys = [int(k) if k.isdigit() else k for k in path.split(".")]
    fields = deepcopy(unit.fields)
    row = fields
    for k in keys[:-1]:
        row=row[k]
    if unit.family=="JapaneseFont":
        require(row[0]=="."*16,"Unexpected top row")
        value="#"+row[0][1:]
    row[keys[-1]]=value
    return replace(unit,fields=fields),offset,mask


def menu(u,data):
    label, = u.fields["tokens"]
    glyphs = {g["letter"]:font.bitmap(g["rows"][:8])+font.bitmap(g["rows"][8:])
              for v in data["JapaneseFont"].values() for g in v.fields["glyphs"]}
    (_,dest,n),pixels = runtime.render_menu(u.start&65535,[glyphs[c] for c in label])
    # Obtain the pointer through the stock directory, and save it next to the glyph staging area.
    code = f"""sep #$20
lda.b #$7E
pha
plb
lda.b #${u.slot:02X}
jsr.w $DD03
lda.b $77
sta.w $2B27
rep #$20
lda.b $75
sta.w $2B25
stz.b $0A
lda.w #${len(label):04X}
sta.b $06
ldx.w #${n-2:04X}
Blank{u.slot}:
stz.w $2B28,x
dex
dex
bpl Blank{u.slot}
jsr.w $DE03"""
    return (code,dest-3,n+3),{0:(BASE+u.start).to_bytes(3,"little")+pixels}


def run(cart,folder,bank,checks,edits):
    raw = probe.execute(cart,bank,[c for c,_ in checks],folder,edits=edits)
    selected = bytearray()
    for (_,_,size),fields in checks:
        for off,value in fields.items():
            blob = bytes([value]) if type(value) is int else value
            require(0<=off<off+len(blob)<=size and raw[off:off+len(blob)]==blob,
                    f"{folder} offset {off:X}, got {raw[off:off+len(blob)].hex()}, expected {blob.hex()}")
            selected.extend(blob)
        raw=raw[size:]
    require(not raw and selected,"Wrong snapshot length")
    return bytes(selected)


def menu_edit(cart,data,folder,labels=None):
    pair = [data["MenuStrings"][i] for i in (6,7)]
    if labels is None:
        a,b = (u.fields["tokens"][0] for u in pair)
        labels = [a[0]+b[0],a[1]+b[1]]
    trial = transaction.relocate(cart,pair,labels)
    start,_ = transaction.pair(pair,labels)
    moved = [replace(pair[0],fields=dict(tokens=[labels[0]]),end=start),
             replace(pair[1],fields=dict(tokens=[labels[1]]),start=start)]
    left,right = [data["MenuStrings"][i] for i in (5,8)]
    def capture(rows,edits,name):
        checks = [menu(u,data) for u in [left,*rows,right]]
        return run(cart,folder/name,0xC5,checks,edits)
    before = capture(pair,(),"before")
    after = capture(moved,trial.edits,"after")
    require(before[:131]==after[:131] and before[-131:]==after[-131:] and
            before[134:262]!=after[134:262] and before[265:393]!=after[265:393],
            "Unexpected relocation effect")
    trial.receipt.update(readers=["SelectMenuString","RenderMenuString"],changed_label_staging_bytes=4*64,
                         stock=sha(before),edited=sha(after))
    return trial


def population(cart):
    spans = ledger(census.ROOT/"analysis/ownership.json")
    units = list(archive.units(cart))
    require(archive.layout(units)==archive.owners(spans),"Unexpected private record layout")
    data = defaultdict(dict)
    for u in units+archive.views(cart,spans):
        data[u.family][u.slot]=u
    return data


def whole(case,expected):
    return case,{0:expected}


def checks(cart,u,data):
    kind,i,f = u.family,u.slot,u.fields
    if kind=="Enemies":
        pages = {k:r.pack(r.fields) for k,r in data["ActionPages"].items()}
        return 0xC2,[combat.enemy_case(u,pages)]
    if kind=="Encounters":
        return 0xC2,[combat.header_case(u,cart)]
    if kind in ("PlayerAttacks","EnemyAttacks"):
        return 0xC2,[combat.attack_case(u)]
    if kind=="Armor":
        return 0xC2,[gear.armor_case(u)]
    if kind=="MemberTemplates":
        return 0xC2,[party.member_case(u,n) for n in (0,255)]
    if kind=="ChanceCurves":
        code = combat.SETUP+"""lda.b #$14
sta.b $83
sta.b $84
stz.b $85
jsl.l $FEE8A7
sta.w $2000"""
        return 0xC2,[((code,0x2000,1),{0:f["normal"]})]
    if kind=="Orders":
        code = army.ENTER+f"rep #$20\nlda.w #${i:04X}\nsep #$20\njsr.w $7784\nsta.b $40"
        return 0xC3,[((code,0x340,1),{0:f["uses"]})]
    if kind=="Troops":
        code,p,v = army.troop(i,f)
        return 0xC3,[whole((army.ENTER+code,p,len(v)),v)]
    if kind=="Firms":
        cases = []
        for level in (3,10):
            code,p,v = trade.weight_case(u,level)
            cases.append(whole((code,p,1),v))
        return 0xC4,cases
    if kind=="StaffPositions":
        line = data["StaffCards"][0].fields["strings"][i]
        return 0xEB,[whole(*film.line_case(i,line,f,cart))]
    if kind=="JapaneseFont":
        return 0xC5,[menu(data["MenuStrings"][6],{**data,kind:{**data[kind],i:u}})]
    if kind=="FieldPalettes":
        cases = []
        for index in (7,9):
            ids = colors.field_rows(0,data["FieldColorSets"][index].fields)
            require(ids.count(i)==3,"Expected three shared palette rows")
            pixels = b"".join((u if k==i else data[kind][k]).pack(f if k==i else data[kind][k].fields)
                              for k in ids)
            code = graphics.BLANK+f"stz.w $D2D8\nlda.b #${index:02X}\njsl.l $FF0664"
            cases.append(whole((code,0x30020,224),pixels))
        return 0xC1,cases
    if kind=="BackdropMaps":
        pixels = b"".join(word(c["tile"]|c["palette"]<<10|c["h"]<<14|c["v"]<<15)
                          for row in f["rows"] for c in row)
        code = graphics.BLANK+"ldx.w #$2A00\nstx.w $0D64\nlda.b #$00\njsr.w $0C63"
        return 0xC1,[whole((code,0x2A00,2048),pixels)]
    require(kind=="MapCells","Unsupported reader")
    cases,ids = [],[]
    for r in data["Maps"].values():
        m = r.fields["map"]
        if m["cells"]!=u.start+BASE:
            continue
        ids.extend(r.fields["ids"])
        dim = cart[m["primary"]-BASE]
        w,h = (dim>>4)*32,(dim&15)*32
        # Use the actual operand in each descriptor, including optional plane pointers.
        addr = BASE+r.start+4+3*bool(m["layout"]&64)+3*bool(m["layout"]&32)
        require(int.from_bytes(cart[addr-BASE:addr-BASE+3],"little")==m["cells"],"Map cell pointer drift")
        cases.append(whole(maps.cell_case(u.start,w,h,addr),maps.grids(f,w,h)))
    require(sorted(ids)==[104,586] and len(cases)==2,"Map alias change")
    return 0xC1,cases


def prove(cart,data,folder,key,value=None):
    name,slot = key.split("/")
    u = data[name][int(slot,16)]
    v,offset,mask = changed(u,value)
    trial = transaction.fixed(cart,u,v.fields,offset,mask)
    bank,stock = checks(cart,u,data)
    other,edited = checks(trial.cart,v,data)
    require(bank==other and [c for c,f in stock]==[c for c,f in edited],"Reader fixture drift")
    before = run(cart,folder/"before",bank,stock,())
    after = run(cart,folder/"after",bank,edited,trial.edits)
    delta = [i for i,(a,b) in enumerate(zip(before,after)) if a!=b]
    require(delta and len(before)==len(after),"No effect at the reader")
    expected = {"FieldPalettes":6,"MapCells":2,"BackdropMaps":1,"JapaneseFont":1}
    require(len(delta)==expected.get(name,len(delta)),"Unexpected shared change")
    trial.receipt.update(key=key,path=RULES[key][0],readers=u.readers,stock=sha(before),
                         edited=sha(after),tested=len(before),changed=delta)
    print(f"PASS {key} verified {len(delta)} changed output byte(s) across {len(stock)} reader case(s)")
    return trial


def store(folder,trial):
    """Never replace an existing file. Deliver both directions of the trial."""
    result = folder/"private"/trial.receipt["variant"]
    result.mkdir(exist_ok=True,parents=True)
    require(result.resolve()==result,"Unexpected variant output location")
    for name,blob in (("edited.sfc",trial.cart),("restored.sfc",transaction.reverse(trial.cart,trial.edits)),
                      ("receipt.json",(json.dumps(trial.receipt,indent=2,sort_keys=True)+"\n").encode())):
        path = result/name
        if not path.exists():
            with path.open("xb") as stream:
                stream.write(blob)
        require(not path.is_symlink() and path.read_bytes()==blob,"Conflicting variant file")
    verify((result/"restored.sfc").read_bytes())
    print(result.relative_to(census.ROOT))


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--list",action="store_true")
    parser.add_argument("--id",choices=[*RULES,"menu"])
    parser.add_argument("--value",type=int)
    parser.add_argument("--labels",nargs=2)
    parser.add_argument("--write",action="store_true")
    args = parser.parse_args()
    if args.list:
        for key,(path,_,_,sample,lo,hi) in RULES.items():
            print(f"{key:28} {path:20} {lo}..{hi}   sample {sample}")
        print("menu                         MenuStrings/0006 and /0007")
        return
    require(args.id or (args.value is None and not args.labels and not args.write),"Select one --id")
    require((args.id=="menu" or not args.labels) and (args.id in RULES or args.value is None),
            "Use --labels with menu and --value with fixed IDs")
    root = census.ROOT
    out = root/"build"
    folder = out/"phase6/workshop"
    folder.mkdir(parents=True,exist_ok=True)
    image = fixture()
    linked = (out/"rs3.sfc").read_bytes()
    require(image==linked,"Unexpected matching link")
    data = population(linked)
    if args.id:
        trial = (menu_edit(linked,data,folder/"menu",args.labels) if args.id=="menu" else
                 prove(linked,data,folder/args.id,args.id,args.value))
        print(json.dumps(trial.receipt,sort_keys=True,indent=2))
        if args.write:
            store(folder,trial)
    else:
        report = folder/"report.json"
        report.unlink(missing_ok=True)
        fixed = {k:prove(linked,data,folder/k,k).receipt for k in RULES}
        moved = menu_edit(linked,data,folder/"menu").receipt
        dialogue = edit_dialogue.check(root,out,folder,linked)
        require(all(r["restored"]==sha(image) for r in [*fixed.values(),moved,dialogue]),"Failed rollback")
        result = dict(fixed=fixed,relocation=moved,event401=dialogue)
        report.write_text(json.dumps(result,indent=2,sort_keys=True)+"\n")
        require(strict.same(strict.read(report),json.loads(json.dumps(result))),"Workshop receipt")
        print(f"PASS {len(fixed)} fixed edits, two-label relocation and event 401")
    require(image==fixture()==(out/"rs3.sfc").read_bytes(),"Stock changed")


if __name__=="__main__":
    main()
