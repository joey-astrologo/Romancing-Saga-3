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
.DEFINE camp_literal_Call_451080 $451080
.DEFINE camp_supplies_Call_451400 $451400
.DEFINE rowan_alder_Call_ED5C00 $ED5C00

; rowan_alder   $EF86C9..$EF86CC
.ORG $86C9
rowan_alder_EF86C9:
    jml.l rowan_alder_Call_ED5C00

; camp_supplies   $EF8C43..$EF8C54
.ORG $8C43
camp_supplies_EF8C43:
    cmp.w #$3105
    beq 117 ; to $EF8CBD
    cmp.w #$33C2
    beq 54 ; to $EF8C83
    cmp.w #$3233
    beq 5 ; to $EF8C57
    cmp.w #$3467

; camp_supplies   $EF8CAD..$EF8CB1
.ORG $8CAD
camp_supplies_EF8CAD:
    jml.l camp_supplies_Call_451400
    nop

; camp_supplies   $EF8D5D..$EF8D64
.ORG $8D5D
camp_supplies_EF8D5D:
    cmp.w #$3233
    beq 12 ; to $EF8D6E
    cmp.w #$3467

; camp_literal   $EF8D75..$EF8D78
.ORG $8D75
camp_literal_EF8D75:
    jml.l camp_literal_Call_451080
