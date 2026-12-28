"""Context-sensitive Rev 1 alphabets, fixed fields and bounded message pools."""
from functools import partial
import json
from pathlib import Path
from struct import unpack_from

from ..cartridge import require
from .archive import Unit
from .packing import Reader, word

FD = 0x3D0000
JP = {int(k,16):v for k,v in json.loads((Path(__file__).resolve().parents[2]/"analysis/japanese.json").read_text()).items()}
STAFF = {80+i:c for i,c in enumerate(
    "　ラクッーグプフンィデイタザトム"
    "ロマ田キャ井行小バエ一サェ谷高レ"
    "生中ド美メ友作藤治ル川浩信子ブ博"
    "林沢伊実ゲ泉孝誠ス野宮清水香コ＆"
    "リ木村岡新ュ橋真協力敏智穴樹音楽"
    "曲賢赤尾今日平石有長モ篠淳蛯裕上"
    "康之パ池守春辺幸玉陽渋員森迫弥ア"
    "祥朗外明ニワ園剛土哉倉志ウ栄宣三"
    "留純品質管理梶郎増宜敬松玲宏堀本"
    "司道製哲夫坂口鈴尚制総指揮シナオ"
    "河津秋")}
CODES = {name:{c:k.to_bytes(1 if k<256 else 2,"big") for k,c in mapping.items()}
         for name,mapping in (("staff",STAFF),("jp",JP))}
require(len(CODES["jp"]) == 1024 and len(CODES["staff"]) == 163 and
        JP.keys() == set(range(80,256)) | set(range(0x20B0,0x2400)), "Ambiguous font table")
SPACE = JP[80]

# FD:1480 and FD:5960 already have dedicated producers.
FIXED = (
    ("FormationNames",0x0000,10,64,"LocateBattleLabel"),
    ("ItemNames",0x0280,8,256,"LocateBattleItemName"),
    ("EnemyNames",0x0A80,8,320,"LocateBattleEnemyName"),
    ("Titles",0x1C80,10,32,"PrintEventTitle"),
    ("PlaceNames",0x1DC0,10,256,"PrintEventPlace"),
    ("ActionNames",0x27C0,10,256,"LocatePlayerActionName"),
    ("EnemyActions",0x31C0,10,256,"LocateBattleCommandName"),
    ("FormationActions",0x3BC0,10,64,"LocateSideCommandName"),
    ("FirmNames",0x3E40,14,256,"DrawTradeFirmName"),
    ("JournalEntries",0x4C40,26,64,"DrawJournalEntries"),
    ("ArmyOrders",0x52C0,12,96,"DrawArmyOrderList"),
    ("ArmyFormations",0x5740,12,32,"PrintArmyFormation"),
    ("BattleModes",0x58C0,10,16,"LocateBattleModeLabel"),
)
# Start, pool base, count INCLUDING boundary, exclusive end, alphabet and reader.
POOLS = (
    ("Descriptions",0x6000,0x6200,186,0x7284,"jp","SelectItemHelp"),
    ("TradeStrings",0x7800,0x7D00,537,0x9637,"jp","DrawTradeCaption"),
    ("BattleMessages",0x9800,0x9A00,71,0x9CAD,"battle","LocateBattleMessage"),
    ("StaffStrings",0xA800,0xA900,70,0xAB74,"staff","LocateStaffString"),
    ("TacticsHelp",0xB000,0xB094,74,0xB826,"jp","DrawPrepHelp"),
    ("ArmyMessages",0xC000,0xC200,256,0xD929,"army","SpeakArmyMessage"),
    ("MenuLabelsA",0xF800,0xF897,24,0xF8E3,"pageA","SelectPageStringA"),
    ("MenuLabelsB",0xF8E3,0xF943,14,0xF976,"pageB","SelectPageStringB"),
    ("MenuStrings",0xF976,0xFA08,73,0xFD46,"menu","SelectMenuString"),
)
ARMY = ("row delay open leader remainder first_count second_count formation order scroll end reset "
        "test_count side_count set_sound raise_group lower_group reset_sound effect continue option "
        "side_name pause sound_pause short_name signal tall tile wide turn current_order product "
        "value wait history").split()
BATTLE = "row delay name_zero name_one party_name name_two".split()
ARGUMENTS = dict(army={0x25,0x26,0x2B,0x2C,0x31,0x32,0x36,0x39,0x3A,0x3C,0x3E,0x3F,0x40},battle={0x25})
COMMANDS = {kind:{i+36:v for i,v in enumerate(names)} for kind,names in (("army",ARMY),("battle",BATTLE))}
COMMANDS["menu"] = {48+i:f"strip_{i}" for i in range(16)}


def encode_text(text, alphabet="jp"):
    table = CODES[alphabet]
    require(type(text) is str and all(c in table for c in text), "Unmapped character")
    return b"".join(table[c] for c in text)


def message(data, mode):
    if mode.startswith("page"):
        # PageTileNumber uses zero for blank and the first glyph at 10 hex.
        bound = 57 if mode == "pageA" else 38
        require(all(b == 0 or 16 <= b < 16+bound for b in data), "Invalid menu page glyph")
        return dict(glyphs=[b-16 if b else None for b in data])
    reader = Reader(data)
    tokens = []
    alphabet = STAFF if mode == "staff" else JP
    while reader.p < reader.end:
        b = reader.byte()
        if b in COMMANDS.get(mode,{}):
            entry = dict(op=COMMANDS[mode][b])
            if b in ARGUMENTS.get(mode,()):
                entry["value"] = reader.byte()
            tokens.append(entry)
        else:
            code = b*256+reader.byte() if 32 <= b <= 35 else b
            require(code in alphabet, f"Unexpected {mode} code {code:04X}")
            if not tokens or type(tokens[-1]) is not str:
                tokens.append("")
            tokens[-1] += alphabet[code]
    if mode == "army":
        require(tokens and tokens[-1] == {"op":"end"} and {"op":"end"} not in tokens[:-1],
                "Army string boundary")
    return dict(tokens=tokens)


def pack_message(fields, mode):
    if mode.startswith("page"):
        data = bytes(0 if v is None else v+16 for v in fields["glyphs"])
    else:
        commands = {v:k for k,v in COMMANDS.get(mode,{}).items()}
        out = bytearray()
        for token in fields["tokens"]:
            if type(token) is str:
                out.extend(encode_text(token, "staff" if mode == "staff" else "jp"))
            else:
                require(type(token) is dict and token.get("op") in commands, f"Unsupported {mode} operation")
                b = commands[token["op"]]
                out.append(b)
                if b in ARGUMENTS.get(mode,()):
                    require(type(token.get("value")) is int, "Missing text operand")
                    out.append(token["value"])
        data = bytes(out)
    require(message(data,mode) == fields, "Noncanonical message fields")
    return data


def fixed(data):
    text, = message(data,"jp")["tokens"]
    short = text.rstrip(SPACE)
    return dict(text=short, padding=len(text)-len(short))


def pack_fixed(fields, width):
    n = fields["padding"]
    require(type(n) is int and 0 <= n <= width, "Invalid slot padding")
    data = encode_text(fields["text"])+bytes([80])*n
    require(len(data)==width and fixed(data)==fields, "Fixed slot width or padding")
    return data


def pack_offsets(fields, lengths):
    require(fields["lengths"] == lengths and all(type(v) is int and v >= 0 for v in lengths),
            "Changed message boundaries")
    out = bytearray(word(0))
    offset = 0
    for length in lengths:
        offset += length
        out.extend(word(offset))
    return bytes(out)


def pools(image):
    for family,d,base,count,end,mode,reader in POOLS:
        offsets = unpack_from(f"<{count}H",image,FD+d)
        require(offsets[0]==0 and base+offsets[-1]==end and d+count*2<=base, "Invalid text directory")
        sizes = [b-a for a,b in zip(offsets,offsets[1:])]
        require(min(sizes)>=0 and sizes.count(0) == {"TradeStrings":19,"BattleMessages":4,
                "TacticsHelp":1}.get(family,0), "Message lengths or empty slots")
        if mode != "battle":
            yield Unit(family+"Index",0,FD+d,FD+d+count*2,dict(lengths=sizes.copy()),
                       partial(pack_offsets,lengths=sizes),(reader,),"5C")
        for i,n in enumerate(sizes):
            if n:
                p = FD+base+offsets[i]
                yield Unit(family,i,p,p+n,message(image[p:p+n],mode),partial(pack_message,mode=mode),
                           (reader,),"5C")


def extract(image):
    for name,base,width,count,reader in FIXED:
        for i in range(count):
            p = FD+base+i*width
            yield Unit(name,i,p,p+width,fixed(image[p:p+width]),partial(pack_fixed,width=width),(reader,),"5C")
    for i,(base,size,count) in enumerate(((0xF830,102,57),(0xF8FF,67,38))):
        p = FD+base
        fields = message(image[p:p+size],"menu")
        require(sum(len(t) if isinstance(t,str) else 1 for t in fields["tokens"]) == count, "Menu atlas size")
        yield Unit("MenuAlphabet",i,p,p+size,fields,partial(pack_message,mode="menu"),
                   ("UploadMenuStaging","RenderMenuGlyph"),"5C")
    yield from pools(image)
