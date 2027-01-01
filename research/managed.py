"""Read constant initializer arguments, never execute managed code.

MethodDef and Field row IDs are local to the pinned assembly. Offsets are
decimal bytes from method body start (including the tiny/fat header).
"""
from struct import unpack

from . import PRIVATE, checked, require


def literals(ops, wanted):
    """Accept only flat literal arrays of records. Refuse expressions and gaps."""
    tables = {}
    active = None
    args = None
    pending = False
    last = None
    for _, op, value in ops:
        if op == "newarr" and value in wanted:
            require(active is None and value not in tables and isinstance(last, int), "Unexpected array")
            active, size = value, last
            rows = tables[active] = []
        elif active:
            if pending:
                require(op == "stelem.ref" or (op == "stobj" and value == active), "Missing element store")
                pending = False
                args = None
            elif op == "dup":
                require(args is None, "Incomplete record")
                args = []
            elif op == "stsfld":
                require(args is None and len(rows) == size, f"Short array {active}")
                active = None
            elif args is None:
                raise ValueError("Missing array index")
            elif op == "ldelema" and value == active:
                require(args == [len(rows)], "Unexpected row address")
            elif op == "newobj" and value == active + "..ctor":
                require(args and args.pop(0) == len(rows), f"Unexpected {active} row index")
                require(not rows or len(args) == len(rows[0]), f"Ragged {active}")
                rows.append(args)
                pending = True
            elif op == "ldc.r8":
                args.append(float(value))
            elif op in ("int", "ldstr"):
                args.append(value)
            elif op == "ldsfld" and value == "String.Empty":
                args.append("")
            else:
                raise ValueError(f"Unsupported expression {op} in {active}")
        last = value if op == "int" else None
    require(not active and tables.keys() == set(wanted), "Incomplete constant arrays")
    return tables


def orders(ops):
    """Recognize straight-line constant writes guarded by script ID."""
    result = {}
    for i, (offset, op, v) in enumerate(ops):
        if (op, v) != ("ldfld", "sp_battle_data._script_id"):
            continue
        if ops[i+1][1] != "int" or ops[i+2][1] != "bne.un":
            continue
        key, stop = ops[i+1][2], int(ops[i+2][2])
        slots = {}
        for j in range(i+3, len(ops)):
            pos, code, name = ops[j]
            if pos >= stop:
                break
            if code == "stfld" and name.startswith("sp_battle_data._main_monster_id_"):
                require(ops[j-1][1] == "int", "Computed enemy")
                slots[int(name[-1])] = ops[j-1][2]
        if slots:
            require(key not in result and 0 in slots, "Ambiguous orders")
            # Some four-unit groups write slots 0,1,2,4. Never fill a hole.
            result[key] = dict(offset=offset, enemies=slots)
    return result


def reader():
    import dnfile
    from dncil.cil.body.reader import read_method_body_from_bytes
    from dncil.clr.token import Token

    pe = dnfile.dnPE(str(checked(PRIVATE / "remaster/Managed/Assembly-CSharp.dll")))
    md = pe.net.mdtables
    names = {}
    for index, t in enumerate(md.TypeDef, 1):
        names[0x02000000 + index] = str(t.TypeName)
        for base, entries in [(0x06000000, t.MethodList), (0x04000000, t.FieldList)]:
            for entry in entries:
                names[base + entry.row_index] = f"{t.TypeName}.{entry.row.Name}"
    for index, member in enumerate(md.MemberRef, 1):
        names[0x0A000000 + index] = f"{getattr(member.Class.row, 'TypeName', '?')}.{member.Name}"

    def body(row):
        raw = pe.get_data(md.MethodDef[row - 1].Rva, 500000)
        for ins in read_method_body_from_bytes(raw).instructions:
            op, v = ins.opcode.name, ins.operand
            if op.startswith("ldc.i4"):
                v = v if v is not None else int(op[7:].replace("m1", "-1"))
                op = "int"
            elif op == "ldstr":
                v = str(pe.net.user_strings.get(v.value & 0xffffff))
            elif isinstance(v, Token):
                v = names.get(v.value, str(v.value)) if op != "ldtoken" else v.value
            else:
                v = str(v) if v is not None else None
            yield ins.offset, op, v

    return pe,names,body


def extract():
    pe,names,body = reader()
    md = pe.net.mdtables
    tables = literals(body(10780), {
        "monster_base_data", "monster_act_ai_data", "monster_drop_item_data", "sp_battle_data",
        "item_basic_data", "item_weapon_data", "item_shield_data", "item_armor_data",
        "skill_player", "skill_enemy", "formation_base_data", "player_grow_correction_data",
    })
    tables.update(literals(body(10783), {"PlayerWorkDefault"}))
    tables["orders"] = {}
    for method in (3855, 3870):
        for key, record in orders([op for op in body(method) if method == 3870 or op[0] >= 1308]).items():
            require(key not in tables["orders"], "Duplicate override")
            tables["orders"][key] = dict(record, method=method)
    refs = {x.Field.row_index: x.Rva for x in md.FieldRva}
    inheritance = list(body(9471))
    tokens = [v for _, op, v in inheritance if op == "ldtoken"]
    require(tokens == [0x04000000 + k for k in (14311, 14312)], "Unexpected NG+ filters")
    policy = {}
    for token, n, key in zip(tokens, [4, 23], ["spells", "items"]):
        raw = pe.get_data(refs[token & 0xffffff], 4 * n)
        policy[key] = list(unpack(f"<{n}i", raw))
    policy["trade_start"] = list(unpack("<4i", pe.get_data(refs[14360], 16)))
    for row, prefix in [(8843, "MenuSaveLoadCheck"), (9471, "PartyWork"), (9562, "PlayerCleate"),
                        (9563, "PlayerCleate"), (9564, "PlayerCleate"), (10932, "TradeManager"),
                        (9421, "PartyWork"), (8727, "MenuManager"), (8844, "MenuSaveLoadCheck"),
                        (8832, "MenuSaveLoadSelect"), (8835, "MenuSaveLoadSelect"),
                        (5957, "GameCore"), (9098, "MenuTitleMode"), (9463, "PartyWork")]:
        owner = names[0x06000000 + row]
        require(owner.startswith(prefix + "."), "Unexpected call site")
        policy[owner] = {off: f"{op} {v}" for off, op, v in body(row)
                         if op in ("stfld", "call", "callvirt", "stsfld", "stelem.i4")}
    require(policy["MenuSaveLoadCheck.SaveLoadEnd"][252] == "callvirt PartyWork.Inheritance",
            "Missing inheritance edge")
    # Compact, text-free authority index for the other decisions cited in the guides.
    ids = (3682, 3699, 3836, 3855, 3870, 4007, 4997, 4998, 5087, 5105, 5431, 5442, 5604, 5613, 5694, 5963,
           6789, 6793, 8726, 8831, 8895, 9083, 9425, 9426, 9427, 9431, 9662, 9953)
    policy["methods"] = {i: names[0x06000000 + i] for i in ids}
    policy["wormhole"] = {i: {off: f"{op} {v}" for off, op, v in body(i) if "worm_hole" in str(v)}
                          for i in (3682, 3699, 5431, 5604)}
    require(policy["wormhole"][3699][2086] == "stsfld BattleWork.worm_hole_flag" and
            policy["wormhole"][5604][247] == "ldsfld BattleWork.worm_hole_counter_flag",
            "Unexpected counter handling")
    pe.close()
    return tables, policy
