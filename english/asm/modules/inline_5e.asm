; English rendering and dispatch routines, grouped by original program bank.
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
.DEFINE battle_response_Call_5E6B80_local $6B80
.DEFINE hemlock_kick_Call_5E6EA0_local $6EA0
.DEFINE redwood_actions_Call_5EA100_local $A100
.DEFINE cinnamon_actions_Call_5EAA00_local $AA00
.DEFINE thyme_aligned_Call_5EDB01_local $DB01
.DEFINE orchid_Call_5EDEA0_local $DEA0
.DEFINE sage_actions_Call_5EEA40_local $EA40
.DEFINE fennel_knee_Call_5EF7E0_local $F7E0
.DEFINE marigold_robin_Call_5EF99E_local $F99E
.DEFINE snow_leonid_Call_5D1040 $5D1040
.DEFINE saffron_trial_Call_5D19B0 $5D19B0
.DEFINE dogwood_sylvan_Call_5EA180 $5EA180
.DEFINE haworthia_Call_5EDE80 $5EDE80
.DEFINE haworthia_Call_5EF919 $5EF919
.DEFINE thyme_aligned_Call_60D200 $60D200
.DEFINE oregano_battle_Call_60D608 $60D608
.DEFINE parsley_battle_Call_60EA00 $60EA00
.DEFINE caraway_commands_Call_6A9140 $6A9140
.DEFINE verbena_speed_Call_6DAE00 $6DAE00
.DEFINE marigold_robin_Call_6DB290 $6DB290
.DEFINE marigold_robin_Call_D9E57A $D9E57A
.DEFINE redwood_actions_Call_ED5E7D $ED5E7D
.DEFINE brunnera_Call_ED6220 $ED6220

; saffron_trial   $5E4228..$5E422B
.ORG $4228
saffron_trial_5E4228:
    jml.l saffron_trial_Call_5D19B0

; battle_response   $5E62CA..$5E62CC
.ORG $62CA
battle_response_5E62CA:
    jmp.w battle_response_Call_5E6B80_local

; thyme_aligned   $5E62DE..$5E62E4
.ORG $62DE
thyme_aligned_5E62DE:
    jmp.w thyme_aligned_Call_5EDB01_local
    jml.l thyme_aligned_Call_60D200

; caraway_commands   $5E6963..$5E6966
.ORG $6963
caraway_commands_5E6963:
    jsl.l caraway_commands_Call_6A9140

; redwood_actions   $5E6B8C..$5E6B8E
.ORG $6B8C
redwood_actions_5E6B8C:
    jmp.w redwood_actions_Call_5EA100_local

; dogwood_sylvan   $5E6C80..$5E6C9C
.ORG $6C80
dogwood_sylvan_5E6C80:
    beq -114 ; to $5E6C10
    cpx.w #$358A
    bcs Path_5E6C90
    cpx.w #$34CC
    bne -121 ; to $5E6C13
    jml.l dogwood_sylvan_Call_5EA180
Path_5E6C90:
    bne hemlock_kick_5E6D10
    cmp.b #$FD
    bne -125 ; to $5E6C19
    rep #$30
    pha
    lda.b $AC
    beq 32 ; to $5E6CBD

; hemlock_kick   $5E6D10..$5E6D12
.ORG $6D10
hemlock_kick_5E6D10:
    jmp.w hemlock_kick_Call_5E6EA0_local

; cinnamon_actions   $5E6F0E..$5E6F10
.ORG $6F0E
cinnamon_actions_5E6F0E:
    jmp.w cinnamon_actions_Call_5EAA00_local

; brunnera   $5EA16F..$5EA172
.ORG $A16F
brunnera_5EA16F:
    jml.l brunnera_Call_ED6220

; redwood_actions   $5EA180..$5EA184
.ORG $A180
redwood_actions_5EA180:
    nop
    jml.l redwood_actions_Call_ED5E7D

; snow_leonid   $5EC044..$5EC047
.ORG $C044
snow_leonid_5EC044:
    jml.l snow_leonid_Call_5D1040

; brunnera   $5ED32E..$5ED335
.ORG $D32E
brunnera_5ED32E:
    bra Path_5ED330
Path_5ED330:
    nop
    ldx.w #$053A
    bra 42 ; to $5ED360

; sage_actions   $5EDBC9..$5EDBCB
.ORG $DBC9
sage_actions_5EDBC9:
    jmp.w sage_actions_Call_5EEA40_local

; marigold_robin   $5EDE70..$5EDE76
.ORG $DE70
marigold_robin_5EDE70:
    jsr.w marigold_robin_Call_5EF99E_local
    jml.l marigold_robin_Call_6DB290

; marigold_robin   $5EDE91..$5EDE94
.ORG $DE91
marigold_robin_5EDE91:
    jml.l marigold_robin_Call_D9E57A

; parsley_battle   $5EEA17..$5EEA1F
.ORG $EA17
parsley_battle_5EEA17:
    cpx.w #$286A
    bne -8 ; to $5EEA14
    jml.l parsley_battle_Call_60EA00

; verbena_speed   $5EEA2D..$5EEA35
.ORG $EA2D
verbena_speed_5EEA2D:
    cpx.w #$2B6C
    bne -30 ; to $5EEA14
    jml.l verbena_speed_Call_6DAE00

; fennel_knee   $5EF808..$5EF80D
.ORG $F808
fennel_knee_5EF808:
    lda.w #$F86F
    jmp.w fennel_knee_Call_5EF7E0_local

; oregano_battle   $5EF810..$5EF813
.ORG $F810
oregano_battle_5EF810:
    jml.l oregano_battle_Call_60D608

; orchid   $5EF8E0..$5EF8E2
.ORG $F8E0
orchid_5EF8E0:
    jmp.w orchid_Call_5EDEA0_local

; haworthia   $5EF8F0..$5EF8F3
.ORG $F8F0
haworthia_5EF8F0:
    jml.l haworthia_Call_5EF919

; haworthia   $5EF8F5..$5EF8FF
.ORG $F8F5
haworthia_5EF8F5:
    nop
    nop
    jml.l haworthia_Call_5EDE80
    rep #$20
    lda.w #$28CE

; dill_actions   $5EF9F5..$5EF9F9
.ORG $F9F5
dill_actions_5EF9F5:
    rep #$20
    sta $03,s
    rts
