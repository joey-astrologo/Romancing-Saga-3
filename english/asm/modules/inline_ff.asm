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
.DEFINE ash_spells_Call_FFE63D_local $E63D
.DEFINE ash_spells_Call_5B5080 $5B5080
.DEFINE ash_spells_Call_5B5380 $5B5380
.DEFINE laurel_wide_Call_5BDA80 $5BDA80
.DEFINE juniper_columns_Call_5E6C20 $5E6C20
.DEFINE juniper_columns_Call_5EA540 $5EA540
.DEFINE clove_actions_Call_5EB300 $5EB300
.DEFINE juniper_columns_Call_ED5EE5 $ED5EE5
.DEFINE juniper_columns_Call_FE9FB9 $FE9FB9
.DEFINE enemy_spruce_Call_FFECB6 $FFECB6

; laurel_wide   $FFE130..$FFE133
.ORG $E130
laurel_wide_FFE130:
    jml.l laurel_wide_Call_5BDA80

; ash_spells   $FFE6AE..$FFE6D6
.ORG $E6AE
ash_spells_FFE6AE:
    bne Path_FFE6D3
    lda.b $7E
    cmp.w #$0604
    bne -122 ; to $FFE63D
    phx
    ldx.w #$008E
Path_FFE6BB:
    lda.l $FFE700,x
    sta.l $7E8E30,x
    lda.l $FFE790,x
    sta.l $7E9030,x
    dex
    dex
    bpl Path_FFE6BB
    plx
    jmp.w ash_spells_Call_FFE63D_local
Path_FFE6D3:
    jml.l ash_spells_Call_5B5380

; rowan_rescue   $FFECB6..$FFECBA
.ORG $ECB6
rowan_rescue_FFECB6:
    cpx.w #$1178
    bcs Path_FFECFA

; clove_actions   $FFECC0..$FFECC3
.ORG $ECC0
clove_actions_FFECC0:
    jml.l clove_actions_Call_5EB300

; juniper_columns   $FFECEE..$FFECFD
.ORG $ECEE
juniper_columns_FFECEE:
    jml.l juniper_columns_Call_ED5EE5
    jml.l juniper_columns_Call_FE9FB9
    jml.l juniper_columns_Call_5E6C20
Path_FFECFA:
    jml.l juniper_columns_Call_5EA540

; ash_spells   $FFEE90..$FFEE93
.ORG $EE90
ash_spells_FFEE90:
    jml.l ash_spells_Call_5B5080

; enemy_spruce   $FFFB0E..$FFFB11
.ORG $FB0E
enemy_spruce_FFFB0E:
    jml.l enemy_spruce_Call_FFECB6
