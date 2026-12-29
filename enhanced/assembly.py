"""Assemble bank 4D, export qualified symbols and bind checked hook sites."""
from pathlib import Path
import re
from struct import pack
from tempfile import TemporaryDirectory

from english.assembler import assemble
from tools.cartridge import require
from . import HERE, START, STOP, labels as face, rules

UNITS = ("identity","slots","validate","service","commit","write","carry","title","party",
         "profiles","join","knowledge","forms","init","accessories")
FEATURES = ["identity","journal","rescue","development","equipment","independent_slots",
            "remaster_carry","first_use","workshop","cryptkeeper","accessories","native_new_game"]
SCHEMA = 5


def table():
    values = []
    for n in range(256):
        for _ in range(8):
            n = (n>>1)^(0xedb88320 if n&1 else 0)
        values.append(n)
    return b"".join(pack("<H",v>>shift & 65535) for shift in (0,16) for v in values)


def install_hooks(plan,labels):
    def hook(name,pc,old,target,suffix=""):
        before = bytes.fromhex(old)
        data = bytes.fromhex(suffix)
        if target:
            data = b"\x22"+labels[target].to_bytes(3,"little")+data
        plan.hook(name,pc,before,data,"enhanced/assembly.py",target or name,
                  shadow="mirror" if pc&0x8000 else None)
    # Shop 36 is filtered by completed recipes. Keep the original price
    # and Dragon Scale ingredient. The Rondache remains in shops 7 and 20.
    plan.hook("DevelopedShield",0xfe97c8+36*10+4,b"\x59",b"\x56","enhanced/assembly.py",
              "LoadShopOffers",shadow="mirror")
    # Change only weapon B. Drop selector FE and the weapon counter read
    # the live enemy. Leave the relic grant in event 06A intact.
    plan.hook("CryptkeeperWeapon",0xfe3f8b+70*25+20,b"\x2c",b"\x2d","enhanced/assembly.py",
              "ExpandEnemyTemplate")
    hook("BeginSession",0xff5b5d,"220300c5","TitleBoot")
    hook("SaveCursor",0xc57f23,"af016030","MenuCursor")
    hook("SavePermission",0xc58095,"a5dc0a85380a1865386905854c","PermitRow","f0072060f38275ffea")
    hook("SetupChoice",0xc580a2,"a5dc3a8507a9028506","QuestionRoute","f00d8506ea")
    # Keep transfer B idle while drawing the English question. The regular
    # SaveQuestion path and the first-use path both publish the low byte last.
    plan.hook("StageQuestion",0xc580bc,bytes.fromhex("a9c01d"),bytes.fromhex("a9ff1d"),
              "enhanced/assembly.py","SaveQuestion",owner="entries_c5_0580BC",shadow="Shadow_4580BC")
    hook("SetupLabel",0xc580d4,"2055f9a54c8508a912","SaveQuestion","eaeaeaeaea")
    hook("SetupMargin",0xc580f5,"a9108506a902850c","QuestionMargin","eaeaeaea")
    hook("DefaultAnswer",0xc58126,"6448",None,"eaea")
    hook("SetupCancel",0xc58236,"a5dc3a8506","CancelQuestion","ea")
    hook("LoadCursor",0xc58397,"af016030","MenuCursor")
    hook("SelectPreview",0xc5ed2a,"8ba930857a48ab","CheckPreview","f04e60")
    hook("LoadPage",0xc5eeb4,"08dac220a507","LoadSnapshot","60ea")
    hook("StorePage",0xc5ed20,"2057eea5078f016030","StoreSnapshot","60eaeaeaea")
    hook("VolatileCursor",0xc5ee4e,"a5078f016030","LoadWide","eaea")
    hook("TradeRestart",0xc4bbe4,"a97f00a2c02fa049fa547eef","TradeStart","ea"*8)
    hook("PropagateLoadStatus",0xc58515,"2055f96400",None,"85002055f9")
    hook("OpenNewGame",0xc00116,"220300c5","NewGameFlow")
    hook("RouteLoadScreen",0xc53795,"208383",None,"2031ed")
    hook("SourceHeader",0xc5845c,"a9058de64e","LoadHeading","ea")
    hook("SourceOrContinue",0xc5850e,"a900850620caec","SubmitLoad","eaeaea")
    hook("FreshHero",0xc0ee43,"a9ff9d61f5e8e0e004d0f59c60f560","BeginCarry","60"+"ea"*10)
    hook("MemberHistory",0xc0ef15,"186930858d","TrackMember","ea")
    hook("RememberHerman",0xc036a5,"b900ef878d","ChangeForm","ea")
    hook("NewMember",0xc0d530,"22376aff","JoinParty")
    hook("ScriptedMember",0xc0d4bf,"22376aff","JoinParty")


def program():
    unit = "\n".join((HERE/"asm"/(k+".asm")).read_text() for k in UNITS)
    with TemporaryDirectory() as tmp:
        source = Path(tmp)/"enhanced.asm"
        source.write_text("\n".join(face.definitions())+"\n"+unit+"\n")
        data,listing,symbols = assemble(source,[])
    labels = {name:0x4d0000+int(word,16) for word,name in
              re.findall(r"^00:([a-fA-F0-9]{4}) (\S+)",symbols,re.M)}
    require(labels["EnhancedIdentity"]==START and START+len(data)<=STOP and
            data[:8]==b"RS3E"+SCHEMA.to_bytes(2,"little")+b"\x00\x80","Wrong feature header")
    require(all(START<=p<=START+len(data) for p in labels.values()),"Unmapped symbol")
    # WLALINK writes local wall time on its second line. Preserve every other
    # byte of the listing, including the linker version and instruction rows.
    listing = re.sub(r"\A(; WLALINK [^\n]+\n); \d{4}-\d\d-\d\d \d\d:\d\d:\d\d\n",
                     r"\1",listing,count=1)
    return data,labels,listing


def install(plan,stock):
    data,labels,listing = program()
    plan.place("EnhancedModule",START,data,"enhanced/asm","Enhanced identity and services",256)
    plan.symbols.update(labels)
    from english.catalog import CATALOG, Font, read
    from english.menus import cells
    font = Font(read(CATALOG/"bold.json"))
    plan.place("FormatQuestion",0x4d3b80,cells(font,"No saves found. Erase all data?",12,True),
               "enhanced/assembly.py","SaveQuestion",64)
    plan.place("Formations",0x4d3d00,rules.formations(stock),"enhanced/rules.py","TrackMember",256)
    plan.place("Loadouts",0x4d3e00,rules.loadouts(stock),"enhanced/rules.py","ResetGear",256)
    plan.place("Dormant",0x4d3f00,rules.defaults(stock),"enhanced/rules.py","Develop",256)
    plan.place("Locked",0x4d4200,rules.fixed(stock),"enhanced/rules.py","SaveGear",256)
    plan.place("Equipment",0x4d4300,bytes(map(rules.equipment,range(256))),"enhanced/rules.py","SaveGear",256)
    plan.place("OutsideGrowth",0x4d4400,rules.growth(stock),"enhanced/rules.py","Develop",256)
    plan.place("Identities",0x4d4600,bytes(map(rules.canonical,range(47))),
               "enhanced/rules.py","Canonical",256)
    plan.place("Spells",0x4d4640,rules.magic(stock),"enhanced/rules.py","SpellSchool",64)
    plan.place("Heroes",0x4d4680,rules.heroes(stock),"enhanced/rules.py","MergeLevels",64)
    plan.place("CRC32",0x4d5000,table(),"enhanced/assembly.py","Feed",512)
    plan.place("NewGameText",face.INK,face.render(font),"enhanced/labels.py","NewLine",256)
    face.bridge(plan,stock,labels)
    plan.place("GoodsLimits",0x4d4700,bytes(map(rules.cap,range(256))),"enhanced/rules.py","Project",256)
    plan.place("ArtMask",0x4d46e0,rules.mastery(),"enhanced/rules.py","Project",32)
    install_hooks(plan,labels)
    from .accessories import install as install_items
    install_items(plan,stock,labels,font)
    return listing


def symbols(plan):
    out = ["[information]","version 3","wlasymbol true","","[labels]"]
    for k,v in sorted(plan.symbols.items(),key=lambda kv:(kv[1],kv[0])):
        out.append(f"{v>>16:02x}:{v&65535:04x} {k}")
    return ("\n".join(out)+"\n").encode()
