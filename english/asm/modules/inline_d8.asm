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
.DEFINE pansy_Call_6D5000 $6D5000
.DEFINE rowan_rescue_Call_ED5E40 $ED5E40

; pansy   $D891A3..$D891A6
.ORG $91A3
pansy_D891A3:
    jml.l pansy_Call_6D5000

; rowan_rescue   $D8DB70..$D8DB73
.ORG $DB70
rowan_rescue_D8DB70:
    jml.l rowan_rescue_Call_ED5E40

; juniper_columns   $D8DED6..$D8DED9
.ORG $DED6
juniper_columns_D8DED6:
    lda.l $FCE93D,x
