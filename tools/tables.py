"""Typed native tables. Admit only explicitly reviewed consumers and layouts."""
from . import army_tables, atlas_tables, battle_parameters, battle_rules, battle_tables, credits, effect_parameters, effect_tables, field_tables, legend_tables, menu_tables, trade_grid, trade_panels, trade_print, trade_rules
from .cartridge import BASE, bus, physical, require

# File start, slot count, consumer file offset, opcode, address bias, type.
LAYOUTS = {
    **credits.LAYOUTS,
    "ParticipantButtons": (0x4AFFC, 12, 0x4AFF7, 0xFC, -10, "bank-local calls"),
    "QualifiedButtons": (0x4B49A, 12, 0x4B495, 0xFC, -10, "bank-local calls"),
    "TradeServices": (0x4BBAC, 3, 0x4BB9C, 0xFC, 0, "bank-local calls"),
    "TradeTabLabels": (0x4C2A5, 3, 0x4C291, 0xFC, 0, "bank-local calls"),
    "TradePeriodButtons": (0x4C528, 12, 0x4C523, 0xFC, -10, "bank-local calls"),
    "TradeTargetButtons": (0x49BA2, 12, 0x49B9D, 0xFC, -10, "bank-local calls"),
    "HoldingsButtons": (0x47EA8, 12, 0x47EA3, 0xFC, -10, "bank-local calls"),
    "GroupReportButtons": (0x483B6, 12, 0x483B1, 0xFC, -10, "bank-local calls"),
    "TacticIndexButtons": (0x4889B, 12, 0x48896, 0xFC, -10, "bank-local calls"),
    "StandingsButtons": (0x48AFB, 12, 0x48AF6, 0xFC, -10, "bank-local calls"),
    "TradeAreaButtons": (0x49059, 12, 0x49054, 0xFC, -10, "bank-local calls"),
    "ProductButtons": (0x494A6, 12, 0x494A1, 0xFC, -10, "bank-local calls"),
    "TradeReportScreens": (0x498D4, 6, 0x4988D, 0xFC, 0, "bank-local calls"),
    "TradeReportHeaders": (0x49981, 6, 0x49971, 0xFC, 0, "bank-local calls"),
    "TradeAnimationButtons": (0x47AD9, 12, 0x47AD4, 0xFC, -10, "bank-local calls"),
    "TradeGridHandlers": (0x4599D, 25, 0x45999, 0xFC, 0, "bank-local calls"),
    "TradeGridButtons": (0x465A0, 12, 0x4659B, 0xFC, -10, "bank-local calls"),
    "TradeNoticeHandlers": (0x4477C, 18, 0x44753, 0xFC, 0, "bank-local calls"),
    "TradePixelLayouts": (0x43857, 2, 0x43853, 0xFC, 0, "bank-local calls"),
    "TradeRowModes": (0x43923, 2, 0x4391E, 0xFC, 0, "bank-local calls"),
    "TradeGlyphModes": (0x439EE, 3, 0x439E8, 0xFC, 0, "bank-local calls"),
    "TradeTacticEffects": (0x43179, 24, 0x43175, 0xFC, 0, "bank-local calls"),
    "TradeTacticModes": (0x43206, 4, 0x43202, 0xFC, 0, "bank-local calls"),
    "TradeDmaModes": (0x43470, 8, 0x43460, 0xFC, 0, "bank-local calls"),
    "TradeProductHandlers": (0x416B9, 5, 0x416AA, 0xFC, 0, "bank-local calls"),
    "TradeClusterHandlers": (0x417D5, 4, 0x4142C, 0xFC, 0, "bank-local calls"),
    **trade_rules.LAYOUTS,
    **trade_print.LAYOUTS,
    **trade_grid.LAYOUTS,
    **trade_panels.LAYOUTS,
    "TradePortraitPoses": (0x44076, 4, 0x43FD1, 0xBF, 0, "portrait poses"),
    "TradeLabelPositions": (0x43AF3, 49, 0x43AD2, 0xBF, 0, "trade label coordinates"),
    "TradeConditions": (0x40738, 11, 0x40704, 0xFC, 0, "bank-local calls"),
    **effect_tables.LAYOUTS,
    **effect_parameters.LAYOUTS,
    "ActionPrimaryExtras": (0x2C627, 8, 0x2C611, 0xFC, 0, "bank-local calls"),
    "ActionSecondaryExtras": (0x2C677, 8, 0x2C661, 0xFC, 0, "bank-local calls"),
    "PeriodicDamageHandlers": (0x2D554, 2, 0x2D49C, 0xFC, 0, "bank-local calls"),
    "PeriodicRecoveryHandlers": (0x2D693, 2, 0x2D5DB, 0xFC, 0, "bank-local calls"),
    "PartnerClassHandlers": (0x2B547, 3, 0x2B53D, 0xFC, 0, "bank-local calls"),
    "EffectStatHandlers": (0x269DF, 52, 0x26AA1, 0xFC, 0, "bank-local calls"),
    "EffectHandlers": (0x26E85, 52, 0x26E82, 0x7C, 0, "bank-local jumps"),
    "BattleSpecialtyOrders": (0x24A92, 9, 0x24A8F, 0x7C, 0, "bank-local jumps"),
    "ScenarioEnemyPatterns": (0x25533, 10, 0x25527, 0xFC, 0, "bank-local calls"),
    "EnemyTargetRules": (0x257AA, 5, 0x25796, 0xFC, 0, "bank-local calls"),
    "ActorPatternHandlers": (0x25E0C, 28, 0x25E09, 0x7C, 0, "bank-local jumps"),
    "PanelOperations": (0x200A7, 2, 0x20088, 0xFC, 0, "bank-local calls"),
    "PanelStatHandlers": (0x201E5, 4, 0x201CC, 0xFC, 0, "bank-local calls"),
    "PanelPowerHandlers": (0x201ED, 4, 0x201D0, 0xFC, 0, "bank-local calls"),
    "BattleSubstitutions": (0x20953, 3, 0x2094F, 0xFC, 0, "bank-local calls"),
    "EncounterParameterHandlers": (0x20A6C, 21, 0x20A68, 0x7C, 0, "bank-local jumps"),
    "EnemyGroupHandlers": (0x213C0, 21, 0x21399, 0xFC, 0, "bank-local calls"),
    "ScriptedBattleEnds": (0x3EDDF3, 7, 0x3EDDE2, 0xFC, 0, "bank-local calls"),
    "BattlePropertyChecks": (0x3EE136, 2, 0x3EE111, 0xFC, 0, "bank-local calls"),
    "BattleEnvironmentChanges": (0x3EE9A1, 7, 0x3EE987, 0xFC, 0, "bank-local calls"),
    "BattleDefenseScales": (0x3ECAFF, 8, 0x3ECAFB, 0x7C, 0, "bank-local jumps"),
    "BattleInkShifts": (0x3EB4BE, 7, 0x3EB02F, 0x7C, 0, "bank-local jumps"),
    "BattleSpillShifts": (0x3EB4CC, 7, 0x3EB285, 0x7C, 0, "bank-local jumps"),
    "BattleTextControls": (0x3EB796, 6, 0x3EB793, 0x7C, 0, "bank-local jumps"),
    **battle_parameters.LAYOUTS,
    **battle_rules.LAYOUTS,
    "CombinationHandlers": (0x17E52A, 64, 0x26DE6, 0xBF, 0, "bank-local jumps"),
    **battle_tables.LAYOUTS,
    **atlas_tables.LAYOUTS,
    **menu_tables.LAYOUTS,
    "GrayActorChannels": (0x3FBAF2, 16, 0x3FBB82, 0xBF, 0, "gray actor channels"),
    "TimedJobPrograms": (0x3FA6CF, 104, 0x3F9981, 0xBF, 0, "timed field directory"),
    "MapGroupModes": (0x3F91E1, 2, 0x3F91DE, 0x7C, 0, "bank-local jumps"),
    "TimedJobHandlers": (0x3FA5FF, 104, 0x3F9D2D, 0x7C, 0, "bank-local jumps"),
    **field_tables.LAYOUTS,
    **legend_tables.LAYOUTS,
    "LayoutCommandJumps": (0x3F0B7E, 13, 0x3F0746, 0x7C, 0, "bank-local jumps"),
    "BlockCommandJumps": (0x3F0F01, 4, 0x3F0EFD, 0x7C, 0, "bank-local jumps"),
    "FixedColorWave": (0xFED0, 16, 0xFDB6, 0xBF, 0, "fixed color bias"),
    "ArmyOrderStarts": (0x38A2E, 98, 0x366A4, 0xFC, 0, "bank-local calls"),
    "ArmyOrderSteps": (0x38AF2, 98, 0x35374, 0xFC, 0, "bank-local calls"),
    "PartyOrderOperations": (0x3B3D4, 7, 0x3B36C, 0xFC, 0, "bank-local calls"),
    "EnemyOrderOperations": (0x3B3E2, 7, 0x3B3BC, 0xFC, 0, "bank-local calls"),
    "ArmyPartyRanks": (0x379E0, 4, 0x37976, 0xFC, 0, "bank-local calls"),
    "ArmyLeaderPlacements": (0x379E8, 3, 0x379DC, 0xFC, 0, "bank-local calls"),
    "ArmyEnemyRanks": (0x37DDC, 4, 0x37D54, 0xFC, 0, "bank-local calls"),
    "ArmyPartyMetrics": (0x363B0, 5, 0x3638F, 0xFC, 0, "bank-local calls"),
    "ArmyEnemyMetrics": (0x364C4, 5, 0x364A3, 0xFC, 0, "bank-local calls"),
    "ArmyTerrainEffects": (0x36856, 11, 0x36843, 0xFC, 0, "bank-local calls"),
    **army_tables.LAYOUTS,
    "ArmyTextControls": (0x308E4, 35, 0x308AF, 0x7C, 0, "bank-local jumps"),
    "ArmyPanelCommands": (0x31628, 10, 0x31618, 0xFC, 0, "bank-local calls"),
    "RegionHorizontalWave": (0x33C5C, 16, 0x33B8A, 0xBF, 0, "region wave"),
    "RegionVerticalWave": (0x33C7C, 16, 0x33B9D, 0xBF, 0, "region wave"),
    "RegionEntryHandlers": (0x33A00, 5, 0x339FC, 0xFC, 0, "bank-local calls"),
    "RegionScrollHandlers": (0x33C9E, 4, 0x33BC5, 0xFC, -2, "bank-local calls"),
    "RegionExitHandlers": (0x33D04, 5, 0x33D00, 0xFC, 0, "bank-local calls"),
    "RegionDiagnosticMarks": (0x3418F, 5, 0x340F5, 0xFC, 0, "bank-local calls"),
    "RegionDiagnosticActions": (0x341DA, 5, 0x34159, 0x7C, 0, "bank-local jumps"),
    "ArmyPlaneOffsets": (0x32402, 4, 0x3236E, 0xBF, 0, "plane offsets"),
    "ArmyEffectHandlers": (0x3F42E, 30, 0x3F424, 0xFC, 0, "bank-local calls"),
    "PartyMarkHandlers": (0x3F9B2, 3, 0x3F9A4, 0xFC, 0, "bank-local calls"),
    "EnemyMarkHandlers": (0x3FA48, 3, 0x3FA3A, 0xFC, 0, "bank-local calls"),
    "TroopFieldHandlers": (0x3FA6D, 3, 0x3FAB3, 0xFC, 0, "bank-local calls"),
    "ArmyAreaHandlers": (0x3FBC4, 4, 0x3FBAC, 0xFC, 0, "bank-local calls"),
    "CaptionMapTargets": (0x3D39A, 6, 0x3D48E, 0xBF, 0, "caption transfer"),
    "CaptionChannelStarts": (0x3EBDA, 2, 0x3EBD6, 0x7C, 0, "bank-local jumps"),
    "CaptionChannelSteps": (0x3EC91, 2, 0x3EC8D, 0x7C, 0, "bank-local jumps"),
    "PartySpawnHandlers": (0x3C4E8, 11, 0x3C3F3, 0xFC, 0, "bank-local calls"),
    "EnemySpawnHandlers": (0x3C4FE, 11, 0x3C4BF, 0xFC, 0, "bank-local calls"),
    "ApuCommands": (0x60CC3, 8, 0x60171, 0x7C, 0, "bank-local jumps"),
    "ApuCachePolicies": (0x60CD3, 8, 0x601BD, 0xFC, 0, "bank-local calls"),
    "CaptionCommands": (0x3BC41, 217, 0x3BB38, 0xFC, 0, "caption programs"),
    "HeroFirstKeys": (0x585C9, 9, 0x58D21, 0xBF, 0, "name grid"),
    "HeroSecondKeys": (0x5862C, 9, 0x58D28, 0xBF, 0, "name grid"),
    "HeroRoster": (0x3E961B, 8, 0x58A85, 0xBF, 0, "grid roles"),
    "HeroSchools": (0x3E96EE, 6, 0x596A6, 0xBF, 0, "initial schools"),
    "HeroSpecialties": (0x3E9706, 9, 0x59658, 0xBF, 0, "initial specialty"),
    "ScenePlaneOffsets": (0x2AB242, 4, 0x2AB25B, 0xBF, 0, "scene bitplanes"),
    "SceneMotionHandlers": (0x2A8630, 6, 0x2A8651, 0xBF, 0, "bank-local jumps"),
    "TournamentOpenSlots": (0x5C256, 8, 0x5C31E, 0xBF, 0, "open positions"),
    "TournamentSeedSlots": (0x5C25E, 4, 0x5C36A, 0xBF, 0, "seeded positions"),
    "TournamentPairs": (0x5C51B, 4, 0x5C574, 0xBF, 0, "tournament rounds"),
    "TradeReportButtons": (0x49788, 12, 0x49783, 0xFC, -10, "bank-local calls"),
    "TradeThirdButtons": (0x4BAEC, 12, 0x4BAE7, 0xFC, -10, "bank-local calls"),
    "TradePeriodHandlers": (0x42245, 3, 0x42234, 0xFC, 0, "bank-local calls"),
    "TradeBidButtons": (0x468CC, 12, 0x468C7, 0xFC, -10, "bank-local calls"),
    "TradeFirstActions": (0x47494, 3, 0x4745D, 0xFC, 0, "bank-local calls"),
    "TradeSecondActions": (0x4749A, 3, 0x4747B, 0xFC, 0, "bank-local calls"),
    "TradeSessionButtons": (0x4C0BC, 12, 0x4C0B7, 0xFC, -10, "bank-local calls"),
    "TradeTabHandlers": (0x4C1B6, 3, 0x4C171, 0xFC, 0, "bank-local calls"),
    "TradeTabPositions": (0x4C423, 6, 0x4C0E0, 0xBF, 0, "trade tabs"),
    "ArmyScriptHandlers": (0x35792, 96, 0x3577E, 0xFC, 0, "bank-local calls"),
    "ArmyPropertyHandlers": (0x35DDC, 5, 0x35DCA, 0xFC, 0, "bank-local calls"),
    "ArmyGroupOffsets": (0x358E1, 16, 0x358B6, 0xBF, 0, "army groups"),
    "ArmyLeaderFields": (0x35D92, 12, 0x35D57, 0xBF, 0, "leader fields"),
    "SaveSlotOffsets": (0x5F321, 3, 0x5ED3A, 0xBF, 0, "SRAM slots"),
    "BattlePhaseHandlers": (0x20058, 6, 0x20033, 0xFC, 0, "bank-local calls"),
    "BattleResultHandlers": (0x20849, 16, 0x20846, 0x7C, 0, "bank-local jumps"),
    "GrowthThresholds": (0x3E31AA, 21, 0x3EE914, 0xBF, 0, "growth curve"),
    "GrowthAffinities": (0x3E31BF, 48, 0x2DEFA, 0xBF, 0, "growth affinity"),
    "GrowthOrders": (0x3E34BF, 8, 0x2DBFA, 0x69, 0, "growth order"),
    "MemberTemplates": (0x3E0600, 48, 0x5EB89, 0xBF, 4, "member templates"),
    "ActorTickHandlers": (0x7022, 68, 0x536A, 0x7C, 0, "bank-local jumps"),
    "ActorStartHandlers": (0x70AA, 68, 0x53CB, 0x7C, 0, "bank-local jumps"),
    "ActorTurns": (0x6500, 4, 0x64EA, 0xBF, 0, "turn pair"),
    "MapDirectory": (0x380500, 896, 0x3C71, 0xBF, 0, "F8 map offsets"),
    "CameraHeadings": (0x85B5, 28, 0x8591, 0x7C, 0, "bank-local jumps"),
    "CameraPaces": (0x82DD, 6, 0x8318, 0xBF, 0, "camera pace"),
    "SecondaryCameraPaces": (0x82F5, 6, 0x8347, 0xBF, 0, "camera pace"),
    "MenuDecimalPowers": (0x5CB9E, 5, 0x5CBE9, 0xBF, 0, "decimal divisors"),
    "ShopStock": (0x3E97C8, 40, 0x5A703, 0xBF, 0, "shop stock"),
    "ShopPrices": (0x3E9958, 256, 0x5B147, 0xBF, 0, "shop prices"),
    "FieldItemEffects": (0x3E9738, 32, 0x57826, 0xBF, 0, "field item"),
    "WindowTailHandlers": (0x18CE, 6, 0x161F, 0x7C, 0, "bank-local jumps"),
    "GlyphPhaseHandlers": (0x3F1FE7, 8, 0x3F1FE4, 0x7C, 0, "bank-local jumps"),
    "ChoiceGradient": (0x3BF2, 32, 0x387F, 0xBF, 0, "BGR555"),
    "EventHandlerTable": (0x3AD6, 48, 0x1BDA, 0x7C, 0, "bank-local jumps"),
    "ExtendedEventHandlers": (0x3B36, 94, 0x1C9C, 0x7C, 0, "bank-local jumps"),
    "ExtendedActionHandlers": (0xB0AB, 132, 0xB1C2, 0x7C, 0, "bank-local jumps"),
    "FieldActionHandlers": (0xB06B, 32, 0xB05D, 0x7C, 0, "bank-local jumps"),
    "C4TaskWords": (0x440AE, 12, 0x440A9, 0xFC, -2, "bank-local calls"),
    "PacketRowDestinations": (0x51D71, 5, 0x51E58, 0xBF, 0, "VRAM word"),
    "PacketRowSources": (0x51D7B, 5, 0x51E60, 0xBF, 0, "WRAM offset"),
}


def stride(name):
    if name in trade_panels.FIELDS:
        return trade_panels.FIELDS[name][0]
    if name in trade_grid.SIZES:
        return trade_grid.SIZES[name]
    if name == "TradePortraitPoses":
        return 1
    if name == "TradeLabelPositions":
        return 4
    if name == "MarketRules":
        return 0x98B
    if name in effect_parameters.ROWS:
        return effect_parameters.stride(name)
    if name == effect_tables.COMMANDS:
        return 4
    if name in battle_parameters.ROWS:
        return battle_parameters.ROWS[name][2]
    if name in battle_rules.ROWS:
        return battle_rules.ROWS[name][4]
    if name in battle_tables.LAYOUTS:
        return battle_tables.stride(name)
    if name in atlas_tables.LAYOUTS:
        return atlas_tables.stride(name)
    if name in menu_tables.LAYOUTS:
        return menu_tables.stride(name)
    if name == "GrayActorChannels":
        return 5
    if name in legend_tables.LAYOUTS:
        return legend_tables.stride(name)
    if name in field_tables.LAYOUTS:
        return field_tables.stride(name)
    if name in army_tables.LAYOUTS:
        return army_tables.stride(name)
    if name == "CaptionCommands":
        return 8
    if name in ("HeroRoster", "HeroSchools", "CaptionMapTargets"):
        return 4
    if name in ("HeroFirstKeys", "HeroSecondKeys"):
        return 11
    if name in credits.FIELDS:
        return credits.stride(name)
    if name in ("TournamentOpenSlots", "TournamentSeedSlots", "GrowthThresholds", "FixedColorWave"):
        return 1
    if name in ("GrowthOrders", "GrowthAffinities"):
        return 16
    if name == "MemberTemplates":
        return 48
    if LAYOUTS[name][-1] == "camera pace":
        return 4
    return 10 if name == "ShopStock" else 2


def extent(name):
    if name in effect_parameters.ROWS:
        return effect_parameters.extent(name)
    if name in battle_parameters.ROWS:
        return battle_parameters.extent(name)
    if name in battle_rules.ROWS:
        return battle_rules.extent(name)
    if name == "SmallFramePeriods":
        return 131
    if name == "ArmyBonusChecks":
        return 13
    if name == "StaffCards":
        return 81
    if name in atlas_tables.LISTS:
        return 8*LAYOUTS[name][1]+1
    return 67 if name == "TournamentPairs" else stride(name)*LAYOUTS[name][1]


def tournament_pairs(data):
    """Decode FF-separated sides. Each match must feed one side in the next round."""
    require(data[:1] == b"\xf0" and data[-1:] == b"\xf4", "Tournament markers")
    rounds = []
    last = 1
    for n in range(4):
        end = data.find(bytes([241+n]), last)
        require(end >= last, "Missing tournament round")
        groups = [list(s) for s in data[last:end].split(b"\xff")]
        require(len(groups) == (8, 8, 4, 2)[n] and all(groups), "Tournament pair count")
        slots = sorted(i for g in groups for i in g)
        require(slots == ([1, 2, 3, 4, 7, 8, 9, 10] if not n else list(range(12))),
                "Tournament position partition")
        if n:
            expected = [sorted(a+b) for a, b in rounds[-1]]
            if n == 1:
                expected.extend([[0], [5], [6], [11]])
            require(sorted(sorted(g) for g in groups) == sorted(expected), "Tournament advancement")
        rounds.append(list(zip(groups[::2], groups[1::2])))
        last = end+1
    require(last == len(data), "Trailing tournament data")
    return rounds


def offers(data):
    require(len(data) == 10, "Expected ten stock fields")
    ids = data.rstrip(bytes([255]))
    require(255 not in ids, "Offer after shop terminator")
    return list(ids)


def item_effect(word):
    if word == 0:
        return None
    amount, flags = divmod(word, 256)
    fields = [n for bit, n in ((8, 26), (16, 28), (32, 24)) if bit & flags]
    require(0 < amount <= 128 and fields and (flags & 0xC7) in (0xC1, 0xC2),
            "Invalid field item effect")
    return dict(single=bool(flags & 1), consume=bool(flags & 64), fields=fields,
                amount="full" if amount == 128 else amount)


def timed_jobs(handlers, programs, data, start):
    """Pair the dispatch and initialization tables without following disabled words."""
    require(len(handlers) == len(programs) and programs, "Timed table sizes")
    offsets = sorted(set(programs))
    require(offsets[0] == start and offsets[-1] < start+len(data), "Timed program range")
    limits = dict(zip(offsets, offsets[1:]+[start+len(data)]))
    jobs = []
    for handler, pc in zip(handlers, programs):
        block = data[pc-start:limits[pc]-start]
        tag = block[0]
        group = tag >> 6
        if tag >= 0xF6:
            require(not handler and len(block) == 1, "Setup-only field job")
            jobs.append(dict(setup=tag))
            continue
        require(handler and (tag & 63 or group == 1), "Missing timed handler or count")
        n = 0 if group == 1 else tag & 63
        require(len(block) >= n+3 and block[-1] == 255, "Timed payload or terminator")
        jobs.append(dict(program=pc, header=tag, operands=n, sequence=pc+n+1, handler=handler))
    return jobs


def inspect(span, image, instructions):
    require(span.name in LAYOUTS, f"Unknown table {span.name}")
    start, count, reader, opcode, bias, kind = LAYOUTS[span.name]
    require(span.start == start and span.size == extent(span.name), f"Incorrect extent for {span.name}")
    width = 2 if opcode in (0xFC, 0x7C, 0x69, 0xA2, 0xA9) else 3
    ref = start+bias+BASE
    pointer = int.from_bytes(image[reader+1:reader+1+width], "little")
    require(instructions.get(reader) == width+1 and image[reader] == opcode and
            pointer == ref % (1 << (8*width)), "Table reader or base changed")
    record = dict(name=span.name, reader=bus(reader), type=kind, slots=count)
    if span.name in trade_panels.LAYOUTS:
        return dict(record, rows=trade_panels.inspect(span.name, image, instructions, image[start:span.end]))
    if span.name in trade_grid.LAYOUTS:
        return dict(record, rows=trade_grid.inspect(span.name, image, instructions, image[start:span.end]))
    if span.name in trade_rules.LAYOUTS:
        return dict(record, rows=trade_rules.inspect(span.name, image, instructions))
    if span.name in effect_parameters.LAYOUTS:
        return dict(record, rows=effect_parameters.inspect(span.name, image, instructions, image[start:span.end]))
    if span.name in effect_tables.LAYOUTS:
        return dict(record, rows=effect_tables.inspect(span.name, image, instructions, image[start:span.end]))
    if span.name in battle_parameters.LAYOUTS:
        return dict(record, rows=battle_parameters.inspect(span.name, image, instructions, image[start:span.end]))
    if span.name in battle_rules.LAYOUTS:
        return dict(record, rows=battle_rules.inspect(span.name, image, instructions, image[start:span.end]))
    if span.name in battle_tables.LAYOUTS:
        return dict(record, rows=battle_tables.inspect(span.name, image, instructions, image[start:span.end]))
    if span.name in atlas_tables.LAYOUTS:
        return dict(record, rows=atlas_tables.inspect(span.name, image, instructions, image[start:span.end]))
    if span.name in menu_tables.LAYOUTS:
        return dict(record, rows=menu_tables.inspect(span.name, image, instructions, image[start:span.end]))
    if span.name == "GrayActorChannels":
        import struct
        colors = list(struct.iter_unpack("<BHH", image[start:span.end]))
        packed = struct.unpack_from("<16H", image, span.end)
        require(instructions.get(0x3FBBD5) == 4 and image[0x3FBBD5:0x3FBBD9] == image[reader:reader+4]
                and all(0 <= r <= 31 and g == r*32 and b == r*4 and w == r*0x421
                        for (r, g, b), w in zip(colors, packed)), "Gray palette readers or packing")
        return dict(record, channels=colors)
    if span.name in ("TimedJobPrograms", "TimedJobHandlers"):
        from struct import unpack_from
        handlers = unpack_from("<104H", image, 0x3FA5FF)
        programs = unpack_from("<104H", image, 0x3FA6CF)
        jobs = timed_jobs(handlers, programs, image[0x3FA79F:0x3FB1CF], 0xA79F)
        require(sorted(j["setup"] for j in jobs if "setup" in j) == list(range(246, 256))
                and all(0x3F0000+h in instructions for h in handlers if h), "Timed job partition")
        if span.name == "TimedJobPrograms":
            return dict(record, jobs=jobs)
        return dict(record, targets=[dict(address=bus(0x3F0000+h), reviewed=True) if h else None
                                     for h in handlers])
    if span.name in legend_tables.LAYOUTS:
        return dict(record, rows=legend_tables.inspect(span.name, image, instructions, image[start:span.end]))
    if span.name in field_tables.LAYOUTS:
        return dict(record, rows=field_tables.inspect(span.name, image, instructions, image[start:span.end]))
    if span.name in army_tables.LAYOUTS:
        return dict(record, rows=army_tables.inspect(span.name, image, instructions, image[start:span.end]))
    if span.name in credits.LAYOUTS:
        return dict(record, rows=credits.inspect(span.name, image[start:span.end], image))
    if kind == "fixed color bias":
        steps = list(image[start:span.end])
        require(steps == list(range(8))+list(range(6, -1, -1))+[0], "Fixed color phase order")
        return dict(record, steps=steps)
    if kind == "plane offsets":
        require(image[start:span.end] == bytes.fromhex("0000010010001100")
                and image[0x32459:0x3245D] == image[reader:reader+4], "Army plane order")
        return dict(record, offsets=[0, 1, 16, 17])
    if kind == "caption transfer":
        import struct
        rows = list(struct.iter_unpack("<HH", image[start:span.end]))
        require(rows[:3] == rows[3:] and all(p+2048 <= 65536 and v == 0x7400+(i%3)*1024
                                            for i, (p, v) in enumerate(rows)), "Caption maps")
        require(image[0x3D497:0x3D49B] == bytes.fromhex("BF9CD3C3"), "Caption VRAM word")
        return dict(record, buffers=rows)
    if kind == "caption programs":
        import struct
        rows = []
        targets = []
        for pc, offset in ((0x3BB3D, 2), (0x3BBE9, 0), (0x3BB42, 4), (0x3BB4A, 5),
                           (0x3BBEE, 4), (0x3BBF6, 5)):
            size = 3 if offset < 4 else 4
            require(instructions.get(pc) == size and image[pc] == (0xFC if size == 3 else 0xBF)
                    and image[pc+1:pc+size] == (ref+offset).to_bytes(3, "little")[:size-1],
                    "Caption command reader")
        for a, b, step, flags, reserved in struct.iter_unpack("<HHBBH", image[start:span.end]):
            require(0xC309 <= min(a, b) <= max(a, b) <= 0xEFFF and 1 <= step <= 11
                    and not flags & ~3 and reserved == 0, "Caption command record")
            addresses = [0x30000+a, 0x30000+b]
            rows.append(dict(step=step, persist=bool(flags & 2), yields=bool(flags & 1),
                             handlers=[bus(v) for v in addresses]))
            targets.extend(dict(address=bus(t), reviewed=t in instructions) for t in addresses)
        require(len({t["address"] for t in targets}) == 241 and all(t["reviewed"] for t in targets),
                "Caption handlers must remain instruction starts")
        return dict(record, rows=rows, targets=targets)
    if span.name.startswith("Hero"):
        n = stride(span.name)
        rows = [list(image[p:p+n]) for p in range(start, span.end, n)]
        if kind == "name grid":
            cells = sorted(c for r in rows for c in r if c != 255)
            require(cells == list(range(70 if span.name == "HeroFirstKeys" else 81))
                    and all(255 in r and r[0] != 255 for r in rows), "Name grid holes")
        elif kind == "grid roles":
            require(sorted(r[1] for r in rows) == list(range(8))
                    and instructions.get(0x59C43) == 4 and image[0x59C43:0x59C47] == image[reader:reader+4],
                    "Protagonist grid")
        elif kind == "initial schools":
            require(sorted(r[3] for r in rows) == list(range(6)) and
                    all(r[0] == 8 and r[2] in (64, 128, 192) for r in rows), "Initial schools")
        else:
            require(all(r[0] < 5 for r in rows[:8]) and rows[-1] == [11, 0], "Weapon level selector")
        return dict(record, rows=rows)
    if kind == "tournament rounds":
        for addr in (0x5C57D, 0x5C5AF):
            require(instructions.get(addr) == 4 and image[addr:addr+4] == image[reader:reader+4],
                    "Tournament group reader")
        return dict(record, rounds=tournament_pairs(image[start:span.end]))
    if kind in ("open positions", "seeded positions"):
        pos = list(image[start:span.end])
        require(pos == ([0, 5, 6, 11] if count == 4 else [1, 2, 3, 4, 7, 8, 9, 10]),
                "Tournament draw slots")
        return dict(record, positions=pos)
    if kind == "growth curve":
        curve = list(image[start:span.end])
        require(curve == sorted(curve, reverse=True) and curve[0] == 100 and curve[-1] == 0,
                "Growth curve endpoints or order")
        return dict(record, thresholds=curve)
    if kind in ("growth order", "growth affinity"):
        rows = [list(image[i:i+16]) for i in range(start, span.end, 16)]
        if kind == "growth order":
            require(image[0x2DC01:0x2DC05] == bytes.fromhex("A9FE85B2") and
                    all(sorted(row) == list(range(16)) for row in rows), "Growth permutation")
        else:
            require(instructions.get(0x2DEA5) == 4 and image[0x2DEA5:0x2DEA9] == bytes.fromhex("BFCE31FE")
                    and all(r[11] == 255 and all(v <= 8 or v == 255 for v in r) for r in rows),
                    "Growth affinities or HP reader")
        return dict(record, rows=rows)
    if kind == "member templates":
        from .members import template, hp
        for pc, displacement in ((0x557D1, 43), (0x557D8, 44)):
            require(instructions.get(pc) == 4 and image[pc] == 0xBF and
                    int.from_bytes(image[pc+1:pc+4], "little") == BASE+start+displacement,
                    "Equipment class template reader")
        for pc in (0x5EBC5, 0x5EBE2, 0x5EC18):
            require(instructions.get(pc) == 4 and image[pc:pc+4] == bytes.fromhex("BF0D06FE"),
                    "Growth template reader")
        require(instructions.get(0x3F6A4A) == 3 and image[0x3F6A4A:0x3F6A4D] == bytes.fromhex("A90006")
                and image[0x3F6A55:0x3F6A57] == bytes.fromhex("A9FE"), "Template base")
        rows = [template(image, i) for i in range(count)]
        require(all(hp(r, 3) & 0x7C00 == 0 for r in rows) and rows[33:41] == [rows[33]]*8,
                "HP flags or shared variants")
        record["members"] = [dict(id=i, type=r[0], hp=hp(r, 3) & 1023, scales=bool(r[4] & 128),
                                  lp=r[5], stats=list(r[6:13]), equipment=list(r[31:39]))
                             for i, r in enumerate(rows)]
        return record
    if kind == "turn pair":
        require(instructions.get(0x64BE) == 4 and image[0x64BE:0x64C2] == bytes.fromhex("BF0465C0"),
                "Actor turn reader")
        left, right = image[start:start+4], image[start+4:span.end]
        require(list(left) == [2, 3, 1, 0] and all(right[v] == i for i, v in enumerate(left)),
                "Invalid inverse directions")
        return dict(record, left=list(left), right=list(right))
    if kind == "shop stock":
        require(instructions.get(0x5A711) == 4 and image[0x5A711:0x5A715] == image[reader:reader+4],
                "Missing filtered shop reader")
        record["shops"] = [offers(image[p:p+10]) for p in range(start, span.end, 10)]
        return record
    values = [int.from_bytes(image[i:i+2], "little") for i in range(start, span.end, 2)]
    if span.name in trade_print.LAYOUTS:
        return dict(record, **trade_print.inspect(span.name, image, instructions, values))
    if kind == "scene bitplanes":
        require(values == [0, 1, 16, 17] and instructions.get(0x2AB2D9) == 2
                and image[0x2AB2D9:0x2AB2DB] == bytes((0xC9, 4)), "Scene plane offsets or bound")
        return dict(record, offsets=values)
    if kind == "portrait poses":
        poses = list(image[start:span.end])
        require(poses == [0, 1, 2, 1], "Invalid portrait cycle")
        return dict(record, poses=poses)
    if kind == "trade label coordinates":
        require(instructions.get(0x43AD8) == 4 and image[0x43AD8:0x43ADC] == bytes.fromhex("bff53ac4"),
                "Missing label Y reader")
        require(all(x < 1024 and y <= 112 and y % 16 == 0 for x, y in zip(values[::2], values[1::2])),
                "Invalid trade label position")
        return dict(record, coordinates=list(zip(values[::2], values[1::2])))
    if kind == "trade tabs":
        require(values == [base+5*i for base in (137, 105) for i in range(3)]
                and instructions.get(0x4C113) == 4 and image[0x4C113:0x4C117] == image[reader:reader+4],
                "Trade tab positions or reset reader")
        record["tile_offsets"] = values
    elif kind == "region wave":
        signed = [v-65536 if v >= 32768 else v for v in values]
        expected = [2*min(i, 15-i) for i in range(16)] if start == 0x33C5C else [
            abs(i % 10 - 3)-3 if i % 10 <= 8 else 1 for i in range(16)]
        require(signed == expected, "Unexpected scroll pattern")
        record.update(pixels=signed, bands=14)
    elif kind == "army groups":
        require(values == [19*i for i in range(16)] and instructions.get(0x358D0) == 4
                and image[0x358D0:0x358D4] == image[reader:reader+4], "Army group reader or stride")
        record.update(stride=19, offsets=values)
    elif kind == "leader fields":
        require(values == [side+256*field for side in (0, 1) for field in (6, 7, 8, 9, 17, 255)]
                and instructions.get(0x35D4F) == 4 and image[0x35D4F:0x35D53] == bytes.fromhex("BF935DC3"),
                "Army leader selector")
        record["fields"] = [dict(enemy=bool(v & 1), offset=v >> 8) for v in values]
    elif kind == "SRAM slots":
        require(values == [i*2730 for i in range(3)] and 2+values[-1]+2730 == 8192, "Save extent")
        for site in (0x5EE62, 0x5EEBF):
            require(instructions.get(site) == 4 and image[site:site+4] == image[reader:reader+4],
                    "Slot copy offset reader")
        record["slots"] = [dict(offset=2+v, size=2730) for v in values]
    elif kind == "camera pace":
        readers = (0x8318, 0x8368, 0x844C, 0x8541) if start == 0x82DD else (0x8347, 0x8393, 0x8481, 0x8572)
        for addr, gap in zip(readers, (16, 16, 19, 19) if start == 0x82DD else (7,)*4):
            for site, target in ((addr, ref), (addr+gap, ref+2)):
                require(instructions.get(site) == 4 and image[site] == 0xBF and
                        int.from_bytes(image[site+1:site+4], "little") == target, "Camera reader")
        record["pace"] = [dict(mask=m, step=d) for m, d in zip(values[::2], values[1::2])]
    elif kind == "decimal divisors":
        require(values == [10**i for i in range(count)], "Incorrect decimal power")
    elif kind == "F8 map offsets":
        require(instructions.get(0x3C77) == 4 and image[0x3C77:0x3C7B] == bytes.fromhex("BF0205F8"),
                "Missing adjacent map word read")
        require(min(values) == span.end % 65536 and len(set(values)) == 662 and
                all(image[0x380000+v] & 128 for v in values), "Map directory target")
        backward = [i for i, (a, b) in enumerate(zip(values, values[1:])) if b < a]
        require(len(backward) == 50, "Map order")
        record.update(distinct=len(set(values)), backward=backward)
    elif kind == "shop prices":
        require(values[-1] == 65535 and all(0 < v <= 10000 for v in values[:-1]), "Shop price bounds")
        record["prices"] = [dict(buy=v, sell=v//2) for v in values[:-1]]
    elif kind in ("bank-local calls", "bank-local jumps"):
        if span.name in battle_rules.UNUSED:
            values = battle_rules.dispatch(span.name, values, image, instructions)
            record["unused"] = list(battle_rules.UNUSED[span.name])
        if span.name in battle_tables.SHIFT_TABLES:
            values = battle_tables.shifts(values, battle_tables.SHIFT_TABLES[span.name])
            require(all(0x3E0000+v in instructions for v in values), "Missing shift entry")
            record["unused"] = [1, 3, 5]
        if span.name == "BattleEnvironmentChanges":
            require(instructions.get(0x3EE99D) == 3 and image[0x3EE99D:0x3EE9A0] == bytes.fromhex("FCA7E9"),
                    "Battle high-field reader")
        if span.name == "ActorStartHandlers":
            require(instructions.get(0x53FF) == 3 and image[0x53FF:0x5402] == image[reader:reader+3],
                    "Lead task reader")
        if span.name in ("ActorStartHandlers", "ActorTickHandlers"):
            require(all(v in instructions and 0x5E1F <= v <= 0x7021 for v in values),
                    "Unreviewed actor task")
        if span.name == "CameraHeadings":
            require(instructions.get(0x85B2) == 3 and image[0x85B2:0x85B5] == image[reader:reader+3],
                    "Explicit heading reader")
        targets = [physical(((BASE+reader) & 0xFF0000) | v) for v in values]
        require(all(not span.start <= v < span.end for v in targets), "Target inside table")
        if span.name in ("ScriptedBattleEnds", "BattleDefenseScales", "BattlePropertyChecks",
                         "BattleEnvironmentChanges"):
            expected = {"ScriptedBattleEnds": 4, "BattleDefenseScales": 7}.get(span.name, count)
            require(len(set(targets)) == expected and all(v in instructions for v in targets),
                    "Battle dispatch targets")
        if span.name in ("ArmyPartyMetrics", "ArmyEnemyMetrics"):
            # Both metric handlers use party defense. Contact uses the defender's own modifier.
            for at, entry in ((0x363EF, 0x6B80), (0x36503, 0x6B80),
                              (0x34FDE, 0x6BA4), (0x3510E, 0x6B80)):
                require(instructions.get(at) == 3 and image[at] == 32 and
                        int.from_bytes(image[at+1:at+3], "little") == entry,
                        "Army defense modifier changed")
            alt = reader-9
            require(instructions.get(alt) == 3 and image[alt] == 252 and
                    int.from_bytes(image[alt+1:alt+3], "little") == (start+8) % 65536,
                    "Alternate position reader")
        if span.name in ("ArmyOrderStarts", "ArmyOrderSteps"):
            distinct, opposite = (64, 0x37DD4) if span.name == "ArmyOrderStarts" else (30, 0x353F1)
            require(instructions.get(opposite) == 3 and image[opposite] == 252 and
                    int.from_bytes(image[opposite+1:opposite+3], "little") == start % 65536 + 2
                    and all(t in instructions for t in targets) and len(set(targets)) == distinct,
                    "Order dispatch pair")
        if span.name in ("PartyOrderOperations", "EnemyOrderOperations"):
            require(all(t in instructions for t in targets), "Missing troop operation")
        if span.name == "ArmyLeaderPlacements":
            require(instructions.get(0x37DBA) == 3 and image[0x37DBA:0x37DBD] == image[reader:reader+3],
                    "Enemy leader insertion call")
        if span.name in ("ArmyPartyMetrics", "ArmyEnemyMetrics", "ArmyTerrainEffects",
                         "ArmyLeaderPlacements", "ArmyPartyRanks", "ArmyEnemyRanks"):
            require(all(t in instructions for t in targets), "Unresolved army dispatch")
        if span.name.startswith("Region") or span.name in ("BattleTextControls", "ArmyPanelCommands", "ArmyTextControls", "ArmyScriptHandlers", "ArmyPropertyHandlers", "SceneMotionHandlers"):
            require(len(set(targets)) == count and all(t in instructions for t in targets),
                    "Dispatch needs distinct reviewed entries")
        record["targets"] = [{"address": bus(t), "reviewed": t in instructions} for t in targets]
    elif kind == "field item":
        for addr, offset in ((0x573F9, 0), (0x5742D, 1), (0x5645B, 0)):
            require(instructions.get(addr) == 4 and image[addr] == 0xBF and
                    int.from_bytes(image[addr+1:addr+4], "little") == ref+offset, "Item reader")
        record["items"] = {f"{i:02X}": item_effect(v) for i, v in enumerate(values, 224)}
    elif kind == "BGR555":
        require(values == [31 + i*0x420 for i in range(32)], "Incorrect choice gradient")
        record.update(red=31, green="index", blue="index")
    else:
        base = 0x7400 if kind == "VRAM word" else 0x2740
        require(values == [base+0xC0*i for i in range(count)], "Nonlinear transfer series")
        record.update(base=base, stride=0xC0)
    return record
