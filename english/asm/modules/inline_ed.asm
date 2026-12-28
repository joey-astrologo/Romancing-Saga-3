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
.DEFINE rowan_alder_Call_ED5C39_local $5C39
.DEFINE aspen_expansion_Call_415800 $415800
.DEFINE tavern_84c_Call_542100 $542100
.DEFINE dogwood_sylvan_Call_CEFFB0 $CEFFB0
.DEFINE dogwood_sylvan_Call_D9BFB0 $D9BFB0
.DEFINE dogwood_sylvan_Call_D9E150 $D9E150
.DEFINE camp_advance_Call_E15900 $E15900
.DEFINE rowan_alder_Call_EF8D30 $EF8D30
.DEFINE dogwood_sylvan_Call_F902A0 $F902A0

; rowan_alder   $ED5C30..$ED5C32
.ORG $5C30
rowan_alder_ED5C30:
    jmp.w rowan_alder_Call_ED5C39_local

; rowan_alder   $ED5CB3..$ED5CB6
.ORG $5CB3
rowan_alder_ED5CB3:
    jml.l rowan_alder_Call_EF8D30

; dogwood_sylvan   $ED5E9B..$ED5EB9
.ORG $5E9B
dogwood_sylvan_ED5E9B:
    bne Path_ED5EA4
    nop
    nop
    nop
    jml.l dogwood_sylvan_Call_D9E150
Path_ED5EA4:
    cpx.w #$3260
    bne Path_ED5EAD
    jml.l dogwood_sylvan_Call_D9BFB0
Path_ED5EAD:
    cpx.w #$2860
    bne Path_ED5EB6
    jml.l dogwood_sylvan_Call_CEFFB0
Path_ED5EB6:
    jml.l dogwood_sylvan_Call_F902A0

; tavern_84c   $ED97C4..$ED97C7
.ORG $97C4
tavern_84c_ED97C4:
    jml.l tavern_84c_Call_542100

; aspen_expansion   $EDFE06..$EDFE11
.ORG $FE06
aspen_expansion_EDFE06:
    cmp.b #$44
    beq 15 ; to $EDFE19
    cmp.b #$43
    beq 18 ; to $EDFE20
    jml.l aspen_expansion_Call_415800

; camp_advance   $EDFE74..$EDFE77
.ORG $FE74
camp_advance_EDFE74:
    jml.l camp_advance_Call_E15900
