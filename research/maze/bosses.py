"""Pinned evidence for bosses, checking each linked profile."""
from contextlib import closing
from pathlib import Path
import sqlite3
from struct import unpack
from research import checked,compare,managed,PRIVATE,require
from . import field,starts,trials
from .field import probe

CORE = ("hp strength dexterity speed endurance intelligence will charm weapon_level "
        "spell_level growth_level spark_level").split()
OTHER = "primary secondary pattern rank weapon_a weapon_b guard armor_a armor_b drop".split()
BOSSES = [(6576,252,"sphinx"),(6577,91,"nymph"),(6578,43,"taotie")]


def sweep(rng,sizes):
    """One eligible enemy, no first item, three real selectors and bag space."""
    require(len(rng)==1024 and len(sizes)==3 and min(sizes)>1,"Unexpected drop inputs")
    counts = [0]*4
    for start in range(len(rng)):
        for offset,size in enumerate(sizes):
            if rng[(start+offset)%len(rng)]%size==0:
                counts[1+offset] += 1
                break
        else:
            counts[0] += 1
    return counts


def constants():
    """Read the forced opening action and the actual drop-roll bounds."""
    pe,names,body = managed.reader()
    try:
        refs = {x.Field.row_index:x.Rva for x in pe.net.mdtables.FieldRva}
        def array(method,offset,token,n):
            require((offset,"ldtoken",0x4000000+token) in list(body(method)),"Changed constant array")
            return unpack(f"<{n}i",pe.get_data(refs[token],4*n))
        flat = array(10786,565,14348,28)
        opening = dict(zip(flat[::2],flat[1::2]))
        limits = array(4007,142,14167,3)
        require(len(opening)==14 and opening[252]==132 and limits==(16,32,64),"Changed boss data")
        # Only the small, decision-relevant assertions are retained.
        anchors = [(3711,387,"call","TinyDataTable.search_enemy_1_turns_act"),
                   (3711,935,"call","monster_act_ai_data.get_random_usable_skill"),
                   (3714,42,"call","monster_base_data.get_decide_ai_table"),
                   (10708,233,"int",-7),(10708,242,"int",1),
                   (10713,53,"call","DataTable.can_use_enemys_skill"),
                   (4007,1294,"int",1),(4007,1295,"add",None),(4007,1296,"call","Sys.Rand"),
                   (10804,32,"callvirt","Random.Next"),
                   (9979,247,"bgt","263"),(9979,256,"cgt",None),(9979,487,"brtrue","506")]
        for row,off,op,v in anchors:
            require((off,op,v) in list(body(row)),f"Changed decision at {row}+{off}")
        return dict(first=opening[252],roll_sizes=[x+1 for x in limits],
                    methods={row:names[0x06000000+row] for row,*_ in anchors})
    finally:
        pe.close()


def audit(ext,tables):
    stock = compare.stock(ext.stock)
    image = ext.raw
    linked = sum(n in ext.encounters for n in range(176,182))
    require(linked>=2 and all(n in ext.encounters for n in range(176,176+linked)),
            "Incomplete chapter boss sequence")
    p, = [a for a,b,k in ext.writes if k=="episode profiles" and b-a==25*linked]
    # Decode the linked copies with the production schema. Only this
    # temporary buffer sees them substituted for ordinary FE enemy records.
    scratch = bytearray(image)
    bosses = BOSSES+([(6579,219,"wanderlust")] if linked>=4 else [])+([(6580,169,"zahhak")] if linked>=5 else [])
    if linked==6:
        bosses.append((6581,12,"yama"))
    for i,(_,enemy,_) in enumerate(bosses[:linked]):
        a = 0x3e3f8b+25*enemy
        scratch[a:a+25] = image[p+25*i:p+25*i+25]
    live = compare.stock(bytes(scratch))
    original = bytearray(ext.stock[0x3e0000:0x3f0000])
    if linked>=4:
        from .atlas import pointer
        for offset in (0xd114,0xd124,0xd20d):
            original[offset:offset+4] = b"\x22"+pointer(ext.small)
    if linked==6:
        original[0xd1ae:0xd1b2] = b"\x22"+pointer(ext.summit_actions)
    require(image[0x3e0000:0x3f0000]==original,"Unexpected global FE edit")
    path = checked(PRIVATE/"reference/work/rs3.sqlite")
    with closing(sqlite3.connect(path.resolve().as_uri()+"?mode=ro&immutable=1",uri=True)) as db:
        _,names = compare.names(db)
    result = constants()
    result["sfc_roll_sizes"] = [x+1 for x in image[0x2e0d5:0x2e0d8]]
    require(result["sfc_roll_sizes"]==[16,32,64],"Unexpected SFC drop maxima")
    rng = image[0x17e63c:0x17ea3c]
    result["sfc_zero_counts"] = [sum(v%n==0 for v in rng) for n in result["sfc_roll_sizes"]]
    result["single_enemy_sweep"] = sweep(rng,result["sfc_roll_sizes"])
    require(all(a["effect"]==(tables["skill_enemy"][i][25]-1)%256 and
                a["evasion"]==(tables["skill_enemy"][i][39]-1)%256
                for i,a in live["EnemyAttacks"].items()),"Effect or evasion ID alignment changed")
    for script,enemy,key in bosses:
        base,actual = stock["Enemies"][enemy],live["Enemies"][enemy]
        row = tables["monster_base_data"][enemy]
        values = row[7:19]+row[20:24]+[row[j]%256 for j in (25,27)]+[(row[29]-int(row[29]!=-1))%256]+row[30:33]
        ref = dict(zip(CORE+OTHER,values))
        require(tables['sp_battle_data'][script-6400][0]==script and
                list(tables["orders"][script]["enemies"].values())==[enemy],"Wrong formation")
        def project(d):
            return {k:d[k] for k in ref}
        expected = ref.copy()
        if key=="yama":
            require(ref["hp"]==66666 and (ref["primary"],ref["secondary"])==(160,163),"Yama changed")
            expected["hp"] = 65535
        delta = compare.deltas(project(actual),expected)
        if script-6400 in ext.encounters:
            require(not delta and ext.encounters[script-6400]["ids"]==[enemy],"Local profile drift")
        pages,attacks = {},{}
        for page in (ref["primary"],ref["secondary"]):
            sfc = [s['action'] for s in live["ActionPages"][page]["slots"]]
            if key=="yama" and page==163:
                require(not any(sfc),"Expected unused native second page")
                sfc, = [list(image[a:b]) for a,b,label in ext.writes if label=="summit AI" and b-a==8]
            matches = [(i,r[1:]) for i,r in enumerate(tables["monster_act_ai_data"]) if r[0]==page]
            require(len(matches)==1 and matches[0][1]==sfc,"Unresolved AI page")
            pages[page] = dict(row=matches[0][0],slots=sfc)
            for action in set(sfc):
                a,r = live["EnemyAttacks"][action],tables["skill_enemy"][action]
                native = [a[k] for k in ("accuracy","power","attempts","scale","cost")]
                other = r[:4]+[max(0,r[35],r[36])]
                require([*native[:2],16*native[2]+native[3],native[4]]==
                        [*other[:2],16*other[2]+other[3],other[4]],"Attack projection differs")
                attacks[action] = dict(name=names["enemy_skills"].get(action,("",None))[1],
                    native=native,reference=other,effect=a["effect"],evasion=a["evasion"],
                    parameter=[a["parameter"],(r[4]-1)%256])
        drop = live["Rewards"][ref["drop"]]
        ids = [drop[k] for k in ("first","second","third","fourth")]
        require([0 if n==255 else n+1 for n in ids]+[drop["prize"]]==
                tables['monster_drop_item_data'][ref["drop"]],"Changed reward rule")
        result[key] = dict(script=script,enemy=enemy,reference=ref,ordinary=project(base),
            comparison="linked" if script-6400 in ext.encounters else "ordinary only",
            differences=delta,pages=pages,attacks=attacks,reward=drop,
            items=[names["items"][i][1] for i in ids if i!=255])
    return result


def observe(ext,vm,julian,report):
    body = Path(__file__).with_suffix(".lua").read_text()
    for name,start,keys,end,finish in [
            ("sphinx","sphinx",trials.CHALLENGE,7450,["380","3","0"]),
            ("nymph","khalid-member",trials.WISH+" 9360:11700:7a",11700,["385","1F","C0"])]:
        data = report[name]
        seed = starts.seed(julian,starts.cases(vm)[start])
        # Capture the first idle return. A roaming contact can start during
        # the remaining pulses, so exclude any later commands and drops.
        observe = ""
        if name=="nymph":
            observe = """
            if w(0xd0a7)==901 and b(0xf505)==31 and b(0x76)==0 then
                record("won",w(0xd0a7),b(0xf505),b(0xf507))
            end"""
        rows,after = probe.run("boss-"+start,end,trials.buttons(keys),body=body,raw=ext.raw,
            seed=seed,refresh=field.COLD,observe=observe,
            finish='record("end",w(0xd0a7),b(0xf505),b(0xf507))')
        if observe:
            stop = next((i for i,row in enumerate(rows) if row[0]=="won"),None)
            require(stop is not None,"No memory victory")
            rows = rows[:stop+1]
        require(seed==after and rows[-1][2:]==finish,"Unfinished battle observation")
        by_kind = {k:[[int(v,16) for v in row[2:]] for row in rows if row[0]==k]
                   for k in ("choose","proposal","command","roll","prize")}
        commands = by_kind["command"]
        require(len(commands)==len(by_kind["proposal"])==len(by_kind["choose"])>=2 and
                all(a[0:2]==[0x2000,0x8000+data['enemy']] for a in commands) and
                commands[0][4]==data["reference"]["hp"],"Command trace")
        if name=="sphinx":
            require(commands[0][6]==report["first"] and by_kind["choose"][0][3]&31==7 and
                    commands[0][3]&31==1,"Opening pattern")
        for _,_,_,_,_,_,action,_,_ in by_kind["proposal"]:
            require(action in data["attacks"],"Unexpected proposal")
        ids = [data["reward"][k] for k in ("second","third","fourth")]
        expected = [[i,n-1,item] for i,(n,item) in enumerate(zip(report["sfc_roll_sizes"],ids),1)]
        require(by_kind["roll"] and by_kind["roll"]==expected[:len(by_kind["roll"])],"Drop trace")
        data["trace"] = by_kind
        data["seed"] = probe.sha(seed)
