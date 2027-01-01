"""Pinned table reads and IL landmarks. These are static checks, not a managed runtime."""
from struct import unpack

from research import checked, managed, require
from .native import ROM, SPELLS

# Decimal MethodDef and IL offsets in the supplied assembly. Check values as
# well as references so that the conclusions can be revisited independently.
LANDMARKS = {
    10718: {36: "_add_eff", 308: "_counter_skill_flag", 332: "_routine", 356: "_use_formation_point"},
    10743: {84: "_heat_contain_flag", 108: "_magic_contain_flag", 212: "_routine", 260: "_counter_skill_flag"},
    4775: {75: "_add_eff", 580: "_use_formation_point", 585: "_use_formation_point"},
    3699: {558: "can_FormSkill", 600: "point_use_form_skill", 2049: 49, 2075: "_add_eff",
           2080: "set_up", 2086: "worm_hole_flag"},
    3710: {1: "basic_commander_skill_flag", 17: "_use_formation_point", 29: "_current_form_point"},
    4812: {69: 8, 74: "_heat", 81: 4, 86: "_cold", 93: 2, 98: "_thunder", 105: 1, 110: "_magic"},
    4815: {85: "_heat", 103: "_cold", 121: "_thunder", 139: "_magic"},
    5431: {965: "_player_flag", 981: "_player_flag", 991: "worm_hole_flag", 1012: 23,
           1025: "_counter_skill_flag", 1051: "is_contain", 1067: "resister_invalid",
           1074: "set_is_continue", 1091: "worm_hole_counter_flag", 1120: "_worm_hole_act_num_at_this_turn"},
    5604: {247: "worm_hole_counter_flag", 275: 49, 293: 31, 295: "_routine", 311: 9, 319: "_ref_acter",
           327: "interrupt_by_counter", 371: "worm_hole_counter_flag"},
    3909: {12: "interrupt_by_counter"},
    3766: {37: "get__unit_id", 89: 0, 90: "_use_wp", 97: 0, 98: "_use_jp", 142: "Insert"},
    5552: {753: 49, 779: "get_all", 800: "Remove", 814: "AddRange", 825: 0, 826: "_add_eff",
           832: "exec_12_magic_attack_form"},
    5526: {74: "_target_list", 99: "can_target", 121: "setup_target", 132: "exec"},
    3682: {75: "_worm_hole_act_num_at_this_turn", 2137: "_worm_hole_act_num_at_this_turn",
           2151: "_act_end_flag", 2159: "_act_able_num", 2167: "_join_form_skill_flag",
           2175: "active_unit_resist", 2196: "worm_hole_flag", 3425: "worm_hole_flag"},
    3841: {59: 1, 60: 1, 62: "_mikiri_difficulty", 68: "calc_hirameki"},
    3843: {10: 0x04000000+14145, 20: "calc_table"},
    3838: {50: "Clamp", 73: "calc_table", 86: "hirameki_count", 162: 256, 167: "Rand"},
    5438: {554: "guard_judge", 624: "_guarder_flag", 668: "resister_invalid", 675: "set_is_continue"},
    5539: {189: "_use_act_table_id", 195: "setup"},
    5600: {169: 38, 177: 44, 187: 4, 265: 40, 275: 10, 346: "_tactics_flag", 417: "_tactics_flag"},
    5283: {6: "_tactics_flag", 12: 1, 20: "FormSkillList"},
    4004: {65: "player_lose", 76: "player_escape"},
    4990: {118: "_lp_damage", 129: "is_zero", 141: "set_hp"},
    5606: {24: "use_wp_calc", 42: "use_jp_calc", 65: "_no_use_point_flag",
           86: 31, 104: 37, 111: 0, 122: "wp_use", 134: "jp_use"},
}


def original(rom):
    fe = memoryview(rom)[0x3e0000:]
    moves = fe[0x1d00:0x2d00]
    require(len(moves) == 4096 and not any(v & 4 for v in moves[6::16]), "Enemy bit test")
    require(rom[0x2aa06:0x2aa0f] == bytes.fromhex("b7 b0 89 04 f0 07 20 ec 89"), "Counter gate")
    require(fe[0x7319] == 100 and fe[0x731c] == 15 and fe[0x7326] == 1, "Formation 49")
    attrs = {move: moves[move*16+4] for move in (*SPELLS.values(), 0x48)}
    require(attrs == {0xcd: 1, 0xc6: 8, 0xcf: 4, 0xc4: 2, 0x48: 64}, "Enemy attributes")
    require(fe[0x9451:0x9454] == bytes([0x48, 0x4b, 0x4c]) and
            [fe[0x3f4b+i] for i in (3, 37, 43, 9, 39)] == [3, 3, 9, 9, 9], "Delta aliases")
    require(moves[0x48e] == 0xf8 and fe[0x3d93] == 12 and
            [rom[0x17e63c+i] for i in (406, 391, 149)] == [0, 1, 99], "Roll controls")
    require(fe[0x9fb2:0x9fb8] == bytes([19, 29, 37, 47, 52, 255]), "Restore whitelist")
    return attrs, list(fe[0x3180:0x3195])


def candidate(enemy, mask):
    """Only the attribute and exclusion tests. Does not predict actual hit count."""
    attrs = sum(1 << (7-i) for i, flag in enumerate(enemy[5:13]) if flag)
    return bool(attrs & mask) and enemy[25] != 23 and not enemy[31]


def audit():
    attrs, chances = original(checked(ROM).read_bytes())
    pe, names, body = managed.reader()
    methods = {}
    for row, checks in LANDMARKS.items():
        fields = {p: v for p, _, v in body(row)}
        methods[row] = names[0x06000000+row]
        for offset, expected in checks.items():
            v = fields.get(offset)
            require((v.rsplit(".", 1)[-1] if isinstance(v, str) else v) == expected,
                    f"Review MethodDef {row} IL {offset}, found {v}")
    tables = managed.literals(body(10780), {"skill_formation_data", "skill_mikiri_data",
                                             "formation_base_data", "skill_enemy"})
    skill = tables["skill_formation_data"][49]
    require([skill[i] for i in (0, 3, 37, 40, 43)] == [100, 15, 1, 31, 2], "Managed Wormhole")
    require(44 in tables["formation_base_data"][26][17:31], "Open Delta tactics")
    require([72, 248, 12] in tables["skill_mikiri_data"], "Skull Splitter")
    address, = [x.Rva for x in pe.net.mdtables.FieldRva if x.Field.row_index == 14145]
    require(list(unpack("<21i", pe.get_data(address, 84))) == chances and chances[-3:] == [2, 1, 0],
            "Shared learning thresholds")
    enemies = tables["skill_enemy"]
    ids = [i for i, enemy in enumerate(enemies) if candidate(enemy, skill[3])]
    excluded = [i for i, enemy in enumerate(enemies) if any(enemy[9:13]) and i not in ids]
    require(len(enemies) == 256 and len(ids) == 106 and excluded == [172, 179, 194, 204, 230],
            "Managed attribute and routine filters")
    for move, attr in attrs.items():
        require(enemies[move][5:13] == [int(bool(attr & (128 >> i))) for i in range(8)] and
                (move in ids) == (move != 0x48), f"Managed attack {move}")
    return dict(sfc_gate_matches=0, rows=256, managed_candidates=ids, excluded=excluded,
                methods=methods, anchors=LANDMARKS, learned_thresholds=chances[-3:])
