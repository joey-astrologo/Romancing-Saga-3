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
.DEFINE juniper_columns_Call_ED5EE5 $ED5EE5
.DEFINE juniper_columns_Call_FE9FB9 $FE9FB9

; juniper_columns   $3FECDF..$3FECF5
.ORG $ECDF
juniper_columns_3FECDF:
    cpx.w #$80A4
    cpy.w #$0004
    bne -39 ; to $3FECC0
    ldy.b $9E
    cpy.w #$15A6
    bne -46 ; to $3FECC0
    jml.l juniper_columns_Call_ED5EE5
    jml.l juniper_columns_Call_FE9FB9
