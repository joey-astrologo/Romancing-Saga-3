"""Research controls for the second block. Never add a map, battle or item."""
from contextlib import closing
import json
import sqlite3
from enhanced.tests import accessories
from english.catalog import CATALOG
from research import PRIVATE,checked,require
from . import ground


def reference():
    path = checked(PRIVATE/"reference/work/rs3.sqlite")
    with closing(sqlite3.connect(path.resolve().as_uri()+"?mode=ro&immutable=1",uri=True)) as db:
        commands = {n:cmd.split(";")[0].strip() for n,cmd in db.execute(
            "SELECT line, command FROM events WHERE line BETWEEN 19454 AND 39978") if cmd}
        name, = db.execute("SELECT en FROM strings WHERE category='characters' AND id=19").fetchone()
        messages = dict(db.execute("SELECT line,en FROM messages WHERE line BETWEEN 20906 AND 21788"))
    anchors = {
        19776:"mapJump d40in7,9,69,fade",19795:"checkFlag $<fnotabiss>$00",
        19798:"mapJump d40in11,44,13,fade",19804:"mapJump d40in12,7,79,fade",
        19921:"checkFlag $<fgate>$04",19922:"goto <djump02c>",19926:"setFlag $<fdfloor>$02",
        19940:"<djump02d>",19941:"<go_entrance2>",19947:"checkFlag $<fboyrem3>$11",
        19948:"goto __3200",19953:"mapJump e01out,16,22,0",19954:"<boyadd01>",
        19960:"setFlag $<fnotabiss>$01",19961:"checkFlag $<fdfloor>$28",19963:"setFlag $<fdfloor>$02",
        20050:"<go_entrance>",20051:"action npc 0,move_data04d",
        20907:"checkFlag $<ftatrem>$FF",20909:"checkFlag $<ftatrem>$22",
        20915:"checkFlag $<ftatjan>$AA",20916:"<dtat003>",20917:"<dtat003n>",
        21075:"mapJump d40ev2, 16,32",21111:"mapJump d40ev2, 16,32",
        21117:"checkFlag $<ftatjan>$AA",21118:"<dtat005>",21119:"<dtat005n>",
        21197:"mapJump d40ev2, 16,32",21223:"mapJump d40ev2, 16,32",
        21435:"goto __1237",21436:"goto __1236",21452:"setFlag $<ftatrem>$02",
        21454:"mapJump d40in11,44,46",21563:"setBit $<fbtlst1>$81",21565:"eventBattle 179",
        21697:"mapJump d40in11,44,46",21699:"checkFlag $<ftatjan>$AA",
        21726:"set2Byte $00#f701",21727:"getItem $00",21729:"sendWareHouse",
        21748:"setFlag $<ftatrem>$0F",21749:"bgEvent 44,8,ON",
        21759:"set2Byte $00#f701",21760:"getItem $00",21762:"sendWareHouse",
        21780:"setFlag $<ftatrem>$0F",21781:"bgEvent 44,8,ON",
        24528:"checkFlag $<fboy>$AA",24987:"checkFlag $<fsarah>$CC",25017:"checkFlag $<fboy>$AA",
        25116:"mapJump d40in12,7,79,up",25243:"mapJump d40in12,7,79,up",
        25203:"setFlag $<fnotabiss>$00",25271:"setFlag $<fnotabiss>$00",
        25204:"setFlag $<fboyrem3>$01",25272:"setFlag $<fboyrem3>$01",
        27365:"checkFlag $<fboyrem3>$00",27366:"setFlag $<fnotabiss>$01",
        34781:"inc $<fgate>",34883:"inc $<fgate>",34940:"inc $<fgate>",
        39694:"inc $<fgate>",39695:"checkFlag $<fgate>$11",39696:"inc $<fgate>"}
    for n,v in anchors.items():
        require(commands[n]==v,f"Changed reference at L{n}")
    require(len(messages)==73 and name=="Tatyana" and messages[21429].strip()=="Talk." and
            messages[21431].strip()=="Run away.","Changed family scene")
    # Verify the same double increment in the native Gwayne event.
    rows = json.loads((CATALOG/"events/6EB.json").read_text())['body']
    seq = [(pos,cmd[:2],args) for pos,cmd,*args in rows if 123<=pos<=128]
    require(seq==[(123,"37",[dict(flag=140)]),(125,"33",[dict(flag=140,minimum=1,maximum=1)]),
                  (128,"37",[dict(flag=140)])],"Flag 8C provenance changed")
    rooms = {}
    for key in ground.ROOMS[6:11]:
        g = ground.read(key)
        rooms[key] = dict(start=ground.STARTS[key],
                          symbols=sorted({a["event"] for a in g.nav["actors"] if a["event"]>=6500}))
    actor, = [a for a in g.nav["actors"] if a["event"]==3067]
    require(actor["xy"]==[44,45] and actor["picture"]==18 and
            (actor["condition"],actor["low"],actor["high"])==(257,0,14) and
            any(t["xy"]==[44,8] and t.get("action")==[12,4] for t in g.nav["triggers"]),
            "Floor 10 actor or seal")
    for pt in [(44,45),(44,46),(44,8),(44,13)]:
        g.check(pt)
    skipped = sorted(n for n,text in messages.items() if "[*nameTat]" in text)
    require(len(skipped)==12 and all(20920<=n<21054 or 21123<=n<21185 for n in skipped),
            "Review live name substitutions")
    return dict(anchors=sorted(anchors),messages=len(messages),rooms=rooms,flag=140,substitution=skipped)


def packed_gate(raw):
    """Read both native nibbles at the proposed gate address without running a story event."""
    code = []
    for i in range(16):
        code.append(f"""lda.b #{i*16+15-i}
sta.w $f4b0
lda.b #140
jsr.w $370d
sta.w {0x3010+i}
lda.b #141
jsr.w $370d
sta.w {0x3020+i}""")
    w = accessories.readers(bytes(131072),0xc0,"\n".join(code),origin=0x8000,raw_base=raw)
    require(w[0x3010:0x3030]==bytes(range(16))+bytes(reversed(range(16))),"Flag pair orientation")
    return list(w[0x3010:0x3020])


def native(raw):
    """Controlled calls on disposable Enhanced copies. No story or map edits."""
    require(raw[0x3e9ea2:0x3e9eac]==bytes([0,100,43]+[255]*7),"Pattern unlock row")
    rng = raw[0x17e63c:0x17ea3c]
    assign = accessories.assign
    unlock,rolls = [],[]
    # The original roster routine compares the enemy ID before its roll.
    for enemy,prior in [(42,0),(43,0),(43,32)]:
        code = (assign(0x2000,[enemy,128])+assign(0x934,[1])+assign(0xf4da,[prior])+
                assign(0x914,[0,0])+"jsr.w $c18b")
        w = accessories.combat(code)
        unlock.append([enemy,prior,w[0xf4da]])
    require(unlock==[[42,0,0],[43,0,32],[43,32,32]],f"Workshop bit {unlock}")
    # FindBattleDrop returns success in A. The item scratch is populated
    # even on a failed roll. Begin directly at column four, not a whole kill.
    for residue in (0,1):
        index = next(i for i,v in enumerate(rng) if v%64==residue)
        code = (assign(0x2000,[43,128,0,0,0,0,0,128])+assign(0x204f,[19])+
                assign(0x934,[1])+assign(0xa3a,[3,63])+assign(0x914,index.to_bytes(2,'little'))+
                "jsr.w $e0d8\nsta.w $3010")
        w = accessories.combat(code)
        require(w[0x946]==214 and w[0x3010]==(0 if residue else 255),"Myst selector")
        rolls.append([index,w[0x946],w[0x3010]])
    accessories.pool()
    return dict(unlock=unlock,selector=rolls,ring="Enhanced 8F2 accessory controls",gate=packed_gate(raw))


def workshop():
    """Reuse the verified 8F trials without depending on a prior hero file."""
    from unittest.mock import patch
    from enhanced.tests import availability,media
    from .field import probe
    availability.combat()
    _,seed = media.start(7)
    with patch.object(availability,"fixture",return_value=seed):
        availability.develop(204)
        for funds,buy in [(7999,False),(8000,"cancel"),(8000,True)]:
            availability.shop((204,1,funds,[],buy))
    return dict(seed=probe.sha(seed),recipe=39,shop=36,price=8000)


def rare(rooms,tables,raw):
    """Compare fourth-selector opportunities, including live weapon indirection."""
    from research import compare
    from tools.resources import enemies
    path = checked(PRIVATE/"reference/work/rs3.sqlite")
    with closing(sqlite3.connect(path.resolve().as_uri()+"?mode=ro&immutable=1",uri=True)) as db:
        _,names = compare.names(db)
    native = {u.slot:u.fields for u in enemies.extract(raw) if u.family=="Enemies"}
    result = {}
    for floor,room in rooms.items():
        for script in room["symbols"]:
            fixed = tables["orders"][script]
            require(fixed["method"]==3870 and tables["sp_battle_data"][script-6400][0]==script,
                    "Unexpected fixed group")
            opportunities = {}
            for enemy in set(fixed["enemies"].values()):
                m = tables["monster_base_data"][enemy]
                selector = tables["monster_drop_item_data"][m[32]][3]
                require(-2<=selector<=256,"Unknown drop selector")
                item = {-1:m[25],-2:m[27],0:-1}.get(selector,selector-1)
                n = native[enemy]
                source = raw[0x3e678b+5*n["drop"]+3]
                actual = {253:n["weapon_a"],254:n["weapon_b"]}.get(source,source)
                opportunities[enemy] = dict(rule=m[32],selector=selector,reference=item,
                    enhanced=actual if actual!=255 else -1,name=names['items'].get(item,("",None))[1])
            result[script] = dict(floor=floor,slots=fixed["enemies"],fourth=opportunities)
    require(len(result)==18 and result[6569]["fourth"][70]["reference"]==45,"Cryptkeeper mapping")
    return result
