; English entry points, grouped by original program bank.
.MEMORYMAP
    DEFAULTSLOT 0
    SLOTSIZE $10000
    SLOT 0 $0000
.ENDME
.ROMBANKMAP
    BANKSTOTAL 1
    BANKSIZE $10000
    BANKS 1
.ENDRO
.BANK 0 SLOT 0
.DEFINE battle_loot_Entry_C20707_near $0707
.DEFINE rosemary_battle_Entry_C2FFCE_near $FFCE
.DEFINE battle_calls_Entry_52D800 $52D800
.DEFINE battle_calls_Entry_52D880 $52D880
.DEFINE battle_mastery_Entry_572800 $572800
.DEFINE battle_mastery_Entry_572840 $572840
.DEFINE redwood_formations_Entry_5A7000 $5A7000
.DEFINE ash_Entry_5E6000 $5E6000
.DEFINE ash_Entry_5E6100 $5E6100
.DEFINE battle_shortcuts_Entry_5E6800 $5E6800
.DEFINE battle_open_Entry_606200 $606200
.DEFINE battle_open_Entry_606220 $606220
.DEFINE battle_open_Entry_606280 $606280
.DEFINE battle_open_Entry_6062D0 $6062D0
.DEFINE battle_open_Entry_606350 $606350
.DEFINE battle_growth_Entry_606880 $606880
.DEFINE battle_growth_Entry_6068A0 $6068A0
.DEFINE battle_growth_Entry_6068E0 $6068E0
.DEFINE battle_growth_Entry_6068F0 $6068F0
.DEFINE battle_growth_Entry_606900 $606900
.DEFINE battle_streak_Entry_60A820 $60A820
.DEFINE battle_streak_Entry_60A829 $60A829
.DEFINE battle_lines_Entry_60B960 $60B960
.DEFINE battle_lines_Entry_60BC00 $60BC00
.DEFINE rosemary_battle_Entry_61D680 $61D680
.DEFINE coriander_growth_guard_Entry_61E2E8 $61E2E8
.DEFINE coriander_growth_guard_Entry_61E3E2 $61E3E2
.DEFINE battle_loot_Entry_638A00 $638A00
.DEFINE battle_loot_Entry_638A40 $638A40
.DEFINE commander_Entry_642B00 $642B00
.DEFINE battle_lists_Entry_642C00 $642C00
.DEFINE celandine_Entry_704200 $704200
.DEFINE celandine_Entry_704240 $704240
.DEFINE commander_Entry_708100 $708100
.DEFINE commander_Entry_708140 $708140
.DEFINE commander_Entry_708160 $708160
.DEFINE commander_Entry_708200 $708200
.DEFINE commander_Entry_708240 $708240
.DEFINE commander_Entry_708300 $708300
.DEFINE battle_targets_Entry_761E00 $761E00
.DEFINE battle_targets_Entry_761E40 $761E40
.DEFINE battle_targets_Entry_761F00 $761F00
.DEFINE battle_targets_Entry_761F60 $761F60
.DEFINE battle_targets_Entry_762000 $762000
.DEFINE battle_grove_Entry_D890C0 $D890C0
.DEFINE rowan_tables_Entry_E17F66 $E17F66
.DEFINE wallet_english_Entry_E6AFCA $E6AFCA
.DEFINE reward_willow_Entry_EFDE20 $EFDE20
.DEFINE action_linden_Entry_FA57E0 $FA57E0
.DEFINE aspen_hp_Entry_FDA88C $FDA88C
.DEFINE battle_names_Entry_FFF800 $FFF800

.ORG $065B
Hook_ash_02065B:
    jml.l ash_Entry_5E6100
    nop
    nop
    nop

.ORG $0C23
Hook_rosemary_battle_020C23:
    jml.l rosemary_battle_Entry_61D680

.ORG $278C
Hook_commander_02278C:
    lda.b #$07

.ORG $27BC
Hook_commander_0227BC:
    jsl.l commander_Entry_642B00

.ORG $27FF
Hook_commander_0227FF:
    jsl.l commander_Entry_708200

.ORG $289A
Hook_commander_02289A:
    jsl.l commander_Entry_708100

.ORG $28F8
Hook_commander_0228F8:
    jsl.l commander_Entry_708240

.ORG $324E
Hook_commander_02324E:
    lda.b #$06

.ORG $3255
Hook_commander_023255:
    lda.b #$04

.ORG $326F
Hook_commander_02326F:
    jsl.l commander_Entry_708160

.ORG $342F
Hook_commander_02342F:
    jsl.l commander_Entry_708140

.ORG $344F
Hook_commander_02344F:
    lda.b #$08

.ORG $3490
Hook_commander_023490:
    lda.b #$04

.ORG $34BB
Hook_commander_0234BB:
    jsl.l commander_Entry_708160

.ORG $35F2
Hook_commander_0235F2:
    jsl.l commander_Entry_708140

.ORG $37A5
Hook_battle_names_0237A5:
    jsl.l battle_names_Entry_FFF800

.ORG $37CB
Hook_battle_grove_0237CB:
    jsl.l battle_grove_Entry_D890C0

.ORG $380B
Hook_battle_lists_02380B:
    lda.b $7A
    sta.b $7E
    jsl.l battle_lists_Entry_642C00
    lda.b $1E
    and.b #$EF

.ORG $384B
Hook_battle_lists_02384B:
    jsl.l commander_Entry_642B00

.ORG $3C48
Hook_battle_shortcuts_023C48:
    jsl.l battle_shortcuts_Entry_5E6800

.ORG $3C79
Hook_commander_023C79:
    jsl.l commander_Entry_708300

.ORG $3CD9
Hook_battle_open_023CD9:
    jsl.l battle_open_Entry_606350

.ORG $3D1A
Hook_battle_lists_023D1A:
    jsl.l battle_lists_Entry_642C00

.ORG $44C1
Hook_battle_targets_0244C1:
    jsl.l battle_targets_Entry_761E00

.ORG $44D6
Hook_dahlia_fix_0244D6:
    cmp.b #$00

.ORG $44DB
Hook_battle_targets_0244DB:
    jsl.l battle_targets_Entry_761E40

.ORG $C972
Hook_battle_targets_02C972:
    jsl.l battle_targets_Entry_761F00

.ORG $C9D8
Hook_battle_targets_02C9D8:
    jsl.l battle_targets_Entry_761F60

.ORG $C9E2
Hook_battle_targets_02C9E2:
    jsl.l battle_targets_Entry_762000

.ORG $CA85
Hook_battle_lines_02CA85:
    jsl.l battle_lines_Entry_60BC00

.ORG $CBC7
Hook_ash_02CBC7:
    jml.l ash_Entry_5E6000
    nop

.ORG $CBFF
Hook_battle_calls_02CBFF:
    jsl.l battle_calls_Entry_52D800

.ORG $CC1A
Hook_battle_calls_02CC1A:
    jsl.l battle_calls_Entry_52D880

.ORG $CC41
Hook_battle_open_02CC41:
    jsl.l battle_open_Entry_606220

.ORG $CC78
Hook_battle_open_02CC78:
    jsl.l battle_open_Entry_606280

.ORG $CC85
Hook_action_linden_02CC85:
    jsl.l action_linden_Entry_FA57E0

.ORG $CCA8
Hook_battle_open_02CCA8:
    jsl.l battle_open_Entry_606200

.ORG $CCD2
Hook_battle_open_02CCD2:
    jsl.l battle_open_Entry_6062D0

.ORG $CD06
Hook_battle_growth_02CD06:
    jsl.l battle_growth_Entry_6068A0

.ORG $CD85
Hook_battle_growth_02CD85:
    jsl.l battle_growth_Entry_6068E0
    bra 23 ; to C2CDA2

.ORG $CD9B
Hook_rosemary_battle_02CD9B:
    jsr.w rosemary_battle_Entry_C2FFCE_near

.ORG $CD9E
Hook_aspen_hp_02CD9E:
    jsl.l aspen_hp_Entry_FDA88C

.ORG $CDC2
Hook_battle_growth_02CDC2:
    jsl.l battle_growth_Entry_6068F0
    bra 26 ; to C2CDE2

.ORG $CDD7
Hook_coriander_growth_guard_02CDD7:
    lda.b #$11
    sta.b $65
    ldx.w #$0022
    jsl.l coriander_growth_guard_Entry_61E3E2

.ORG $CE01
Hook_battle_growth_02CE01:
    jsl.l battle_growth_Entry_606880
    bra 10 ; to C2CE11

.ORG $CE26
Hook_battle_growth_02CE26:
    jsl.l battle_growth_Entry_606900
    bra 19 ; to C2CE3F

.ORG $CE34
Hook_coriander_growth_guard_02CE34:
    lda.b #$11
    sta.b $65
    ldx.w #$0022
    jsl.l coriander_growth_guard_Entry_61E2E8

.ORG $CE7D
Hook_battle_loot_02CE7D:
    jsl.l battle_loot_Entry_638A00

.ORG $CEC0
Hook_battle_loot_02CEC0:
    pla
    bra 21 ; to C2CED8
    nop

.ORG $CED8
Hook_coriander_battle_clock_02CED8:
    ldx.w #$0604
    stx.b $7E
    pla
    sta.b $65

.ORG $CEE0
Hook_battle_loot_02CEE0:
    nop
    nop
    nop
    jsr.w battle_loot_Entry_C20707_near
    jsl.l battle_loot_Entry_638A40

.ORG $CF4B
Hook_reward_willow_02CF4B:
    jsl.l reward_willow_Entry_EFDE20

.ORG $CFAA
Hook_rowan_tables_02CFAA:
    jsl.l rowan_tables_Entry_E17F66

.ORG $CFBD
Hook_wallet_english_02CFBD:
    jsl.l wallet_english_Entry_E6AFCA

.ORG $D053
Hook_battle_streak_02D053:
    lda.b #$08
    nop
    sta.b $80
    lda.b #$04

.ORG $D074
Hook_battle_streak_02D074:
    jsl.l battle_streak_Entry_60A820

.ORG $D09C
Hook_battle_streak_02D09C:
    nop
    nop
    nop
    nop

.ORG $D0AF
Hook_battle_streak_02D0AF:
    jsl.l battle_streak_Entry_60A829

.ORG $D0E9
Hook_battle_mastery_02D0E9:
    jsl.l battle_mastery_Entry_572800

.ORG $D112
Hook_battle_mastery_02D112:
    bra 12 ; to C2D120
    nop
    nop

.ORG $D134
Hook_battle_mastery_02D134:
    bra 2 ; to C2D138
    nop
    nop

.ORG $D146
Hook_battle_mastery_02D146:
    jsl.l battle_mastery_Entry_572840

.ORG $D1DC
Hook_battle_lines_02D1DC:
    jsl.l battle_lines_Entry_60B960

.ORG $E66E
Hook_redwood_formations_02E66E:
    jsl.l redwood_formations_Entry_5A7000

.ORG $E71B
Hook_redwood_formations_02E71B:
    jsl.l redwood_formations_Entry_5A7000

.ORG $E77C
Hook_redwood_formations_02E77C:
    jsl.l redwood_formations_Entry_5A7000

.ORG $EAD8
Hook_commander_02EAD8:
    jsl.l commander_Entry_708100

.ORG $EF3E
Hook_celandine_02EF3E:
    jsl.l celandine_Entry_704200

.ORG $EF60
Hook_celandine_02EF60:
    jsl.l celandine_Entry_704240

.ORG $EFA6
Hook_commander_02EFA6:
    jsl.l commander_Entry_708160
