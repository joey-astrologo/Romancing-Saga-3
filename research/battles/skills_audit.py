"""Read the private SFC and managed data. Never load the managed game."""
from collections import Counter
import sqlite3
import struct

from research import checked, managed, require
from . import evasion

# Decimal MethodDef and instruction offset. The two '-' fields in 4774
# and 3838 have different roles (ID base and inclusive random threshold).
ANCHORS = {
    4774:{579:"_mikiri_skill_id",584:1,585:"sub",586:"_mikiri_skill_id"},
    4777:{2:"_mikiri_skill_id",7:-1,8:"ceq"},
    4969:{2:"is_live",13:"_player_flag",24:"check_condition_bst_0",29:6,36:"_blindness_flag"},
    4927:{13:"_stone_flag",26:"_paralysis_flag",39:"_sleep_flag",52:"_nightmare_flag",65:"_stun_flag",77:6},
    5432:{18:"_player_flag",132:"get_can_mikiri",176:"can_mikiri",236:"find",
          263:"mikiri_success",296:"has_gokui",361:"has_null",422:"_hirameki_Lv",
          427:"mikiri_judge",460:"notice_mikiri_hirameki",466:"mikiri_success"},
    5087:{355:"_hirameki_Lv",360:"_hirameki_Lv"},10707:{160:"_hirameki_Lv"},
    5442:{61:"use_wp_calc",72:"_gokui_well_flag",77:"exec",89:"notice_mikiri"},
    10778:{25:"skill_mikiri_data_table",31:"<>m__0"},12040:{2:"_skill_id",13:"ceq"},
    3841:{19:"search_mikiri",46:"has_gokui",59:1,60:1,62:"_mikiri_difficulty",
          68:"calc_hirameki",129:"lean"},
    3838:{18:"hirameki_count",23:8,24:"blt",45:"sub",46:-10,48:10,50:"Clamp",
          55:10,65:0,73:"calc_table",85:8,86:"hirameki_count",91:"sub",92:"mul",
          93:8,94:"div",95:1,96:"sub",123:-1,162:256,167:"Rand",177:"clt",180:"ceq"},
    3843:{10:67123009,20:"calc_table"},
    10740:{140:"_all_flag",156:"_remote_flag",220:"_routine"},
    5523:{104:188,120:192,131:15,140:"_sleep_flag",268:30,277:"_paralysis_flag",
          447:208,458:20,467:"_blindness_flag"},
    5503:{301:"is_different_sex",364:"exec_badstatus_0"},5553:{62:"add_badstatus_calc_fascination_skill"},
    8722:{36:"search_armor",117:"_weight"},10786:{104:7,111:67123208,121:"formation_spd_correction"},
    4857:{60:"formation_spd_correction",67:"_spd_cor"},
    5055:{36:"_armor_weight",41:2,42:"div",47:4,48:"div",49:"form_hosei_active",
          70:"_spd_cor",81:"mul",82:"add"},
}


def reference():
    pe, names, body = managed.reader()
    for method, anchors in ANCHORS.items():
        ops = {offset:(op,value) for offset,op,value in body(method)}
        for offset,expected in anchors.items():
            op,v = ops[offset]
            got = v.rsplit(".",1)[-1] if isinstance(v,str) else v
            require(expected in (op,got),f"Recheck {names[0x6000000+method]} IL {offset}: {op} {v}")
    for method in (3839,3840,5446,3841,5432,5078):
        writes = [p for p,op,v in body(method) if op=="stsfld" and v=="BattleWork.hirameki_count"]
        require(bool(writes)==(method in (3839,3840,5446)),f"Counter writer {method}")

    def ints(field,count):
        rva, = [x.Rva for x in pe.net.mdtables.FieldRva if x.Field.row_index==field]
        return struct.unpack(f"<{count}i",pe.get_data(rva,4*count))

    require(ints(14145,21)==evasion.CHANCES,"Managed favored thresholds")
    t = managed.literals(body(10780),{"skill_enemy","skill_mikiri_data","skill_player",
                                      "formation_base_data","item_armor_data","monster_base_data"})
    t["speed"] = ints(14344,7)
    return t


def profiles(raw,stock,monsters):
    # Check the contiguous battle-local records in the linked image
    # without changing any of the original 320 global spark levels.
    levels = stock[0x3e3f9b:0x3e5ecb:25]
    require(len(monsters)==len(levels)==320 and levels==raw[0x3e3f9b:0x3e5ecb:25],
            "Global enemy spark levels")
    changed = [i for i,v in enumerate(levels) if v!=monsters[i][18]]
    require(changed==[43,91,169,219,252],"Enemy level differences")
    result = []
    for i in (252,91,43,219,169,12):
        r = monsters[i]
        data = struct.pack("<H11B",min(65535,r[7]),*r[8:19])
        if not result:
            base = raw.index(data,0x400000)-4
        p = base+len(result)*25
        require(raw[p+4:p+17]==data and raw[p+16]==r[18],f"Maze boss profile {i}")
        result.append(dict(id=i,stock=levels[i],managed=r[18],offset=p))
    return result


def audit(raw,stock,t,menu,help_rows):
    require(tuple(raw[0x3e3180:0x3e3195])==evasion.CHANCES and len(t["skill_enemy"])==256,
            "SFC thresholds or enemy table")
    for a,b in [(0x3e1d00,0x3e2d00),(0x3e3d4b,0x3e3e4b),(0x2aa14,0x2aafc),
                (0x2c0d5,0x2c197),(0x17e63c,0x17ea3c)]:
        require(raw[a:b]==stock[a:b],f"Baseline evasion data changed at {a:x}")
    table = t["skill_mikiri_data"]
    require(len(table)==len({a for a,_,_ in table})==45 and len({b for _,b,_ in table})==29,
            "Learning table changed")
    lookup = {a:(b,c) for a,b,c in table}
    levels = sorted(set(raw[0x3e3f9b:0x3e5ecb:25]))
    require(levels[-1]==41, "Check enemy levels")
    db = sqlite3.connect(checked("private/reference/work/rs3.sqlite").resolve().as_uri()+"?mode=ro&immutable=1",uri=True)
    try:
        names = dict(db.execute("SELECT id,en FROM strings WHERE category='enemy_skills'"))
        skills = dict(db.execute("SELECT id,en FROM strings WHERE category='skills'"))
        text = dict(db.execute("SELECT id,en FROM strings WHERE category='skill_help'"))
        require(all(r["steam"]==text[r["k"]+1] for r in help_rows),"Remaster text changed")
    finally:
        db.close()
    require(names[73]=="Skull Splitter","Enemy label index")
    records,disabled,unused = [],[],[]
    for i,row in enumerate(t["skill_enemy"]):
        attack = raw[0x3e1d00+16*i:][:16]
        skill, difficulty = attack[14],raw[0x3e3d4b+i]
        require((skill if skill!=255 else -1)==row[39]-1 and
                (skill==255 or attack[6]&8),f"Equipment link {i}")
        if skill==255:
            if attack[6]&8:
                unused.append(i)
            require(i not in lookup and difficulty==255,f"Missing evasion {i}")
            continue
        if i not in lookup:
            disabled.append((i,skill,difficulty))
        else:
            require(lookup[i]==(skill,difficulty),f"Learning mismatch {i}")
        label = menu["techniques"][str(skill)][0][2] if skill!=249 else skills[skill+1]
        records.append(dict(id=i,attack=names[i+1],skill=skill,name=label,difficulty=difficulty))
    require(unused==[28,45,47,49],"Unused flags")
    require(disabled==[(29,241,255),(61,223,255),(74,228,255)],"Non-learning links")

    # Distinguish a count of accepted byte values from a count of table
    # positions. Neither is a measured encounter frequency.
    freq = Counter(raw[0x17e63c:0x17ea3c])
    slots = [sum(freq[x] for x in range(limit)) for limit in range(51)]
    grid = [[evasion.chances(gap,n) for n in range(9)] for gap in range(-10,11)]
    for gap,row in enumerate(grid,-10):
        for n,(old,boundary,scaled) in enumerate(row):
            require(sum(x+1<boundary for x in range(256))==old and
                    sum(x<=boundary*(8-n)//8-1 for x in range(256))==scaled,
                    f"Threshold mismatch {gap}, {n}")
    changes = []
    for count in range(9):
        diff = Counter()
        for _,_,d in table:
            for level in levels:
                a,_,b = evasion.chances(d-level,count)
                diff["more" if slots[b]>slots[a] else "less" if slots[b]<slots[a] else "same"] += 1
        changes.append({k:diff[k] for k in ("more","less","same")})
    return dict(records=records,unused=unused,levels=levels,positions=slots,grid=grid,changes=changes,
                bosses=profiles(raw,stock,t["monster_base_data"]))


def modifiers(raw,t,menu):
    from enhanced import accessories, ITEM_START, rules
    for pc in (0x5675c,0x56f26,0x21244):
        require(raw[pc:pc+4]==b"\xbf"+(ITEM_START+8).to_bytes(3,"little"),"Weight reader moved")
    armor = []
    items = dict(menu["items"])
    items.update((i,x[0]) for i,x in zip(rules.ACCESSORIES,accessories.ITEMS))
    for entry in t["item_armor_data"]:
        i = entry[0]
        p = ITEM_START+9*(i-96)
        defense,magic,weight = raw[p],raw[p+2],raw[p+8]&63
        require([defense,magic,weight]==[entry[3],entry[4],entry[40]],f"Armor {i}")
        armor.append(dict(id=i,name=items[i],defense=defense,magic=magic,weight=weight))
    require({a["id"] for a in armor}==set(range(96,224))|set(rules.ACCESSORIES), "Armor comparison")
    forms = []
    for i,name,*_ in menu["forms"]:
        row = t["formation_base_data"][i]
        active = [j for j in row[1:15:3] if j>=0]
        expected = [t["speed"][j] for j in active]
        p = 0x3e68cb+11*i+5
        values = [(-1 if x&4 else 1)*(x&3) for x in raw[p:p+len(active)]]
        require(active==row[1:3*len(active):3] and values==expected,f"Formation {name} {i}")
        forms.append(dict(id=i,name=name,steps=values))
    require(len(forms)==21,"Formation roster")
    return dict(armor=armor,forms=forms)
