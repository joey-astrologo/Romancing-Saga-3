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

.ORG $6280
Hook_battle_response_5E6280:
    bcc -16 ; to 5E6272

.ORG $69A6
Hook_caper_commands_5E69A6:
    cmp.w #$0005

.ORG $6BC9
Hook_brunnera_5E6BC9:
    bne 75 ; to 5E6C16

.ORG $6C56
Hook_dogwood_faye_5E6C56:
    bcc -106 ; to 5E6BEE

.ORG $6C68
Hook_dogwood_faye_5E6C68:
    bcc -104 ; to 5E6C02

.ORG $6C79
Hook_redwood_caldawing_5E6C79:
    ldx.w #$0424

.ORG $6EA3
Hook_cinnamon_actions_5E6EA3:
    bne 105 ; to 5E6F0E

.ORG $7056
Hook_hemlock_alias_digits_5E7056:
    bcs 66 ; to 5E709A

.ORG $709A
Hook_anise_menu_5E709A:
    cmp.w #$0008

.ORG $A103
Hook_saffron_actions_5EA103:
    bne 106 ; to 5EA16F

.ORG $C120
Hook_snow_leonid_5EC120:
    cpy.w #$5D10

.ORG $D303
Hook_redbud_wave_5ED303:
    bne 79 ; to 5ED354

.ORG $D37E
Hook_saffron_actions_5ED37E:
    ldx.w #$D600

.ORG $DBA6
Hook_sage_actions_5EDBA6:
    bne 33 ; to 5EDBC9

.ORG $DEA8
Hook_marigold_robin_5EDEA8:
    bne -47 ; to 5EDE7B

.ORG $EA03
Hook_parsley_battle_5EEA03:
    bne 18 ; to 5EEA17

.ORG $EA23
Hook_verbena_speed_5EEA23:
    bne 8 ; to 5EEA2D

.ORG $F905
Hook_orchid_5EF905:
    bit.w #$D411
