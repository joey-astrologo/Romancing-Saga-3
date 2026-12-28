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
.DEFINE rowan_rescue_Call_ED5E7D $ED5E7D
.DEFINE camp_alder_Call_ED97C0 $ED97C0
.DEFINE camp_guard_Call_EDCE80 $EDCE80

; camp_alder   $7A5B00..$7A5B03
.ORG $5B00
camp_alder_7A5B00:
    jml.l camp_alder_Call_ED97C0

; camp_guard   $7A5B3C..$7A5B40
.ORG $5B3C
camp_guard_7A5B3C:
    jml.l camp_guard_Call_EDCE80
    nop

; rowan_rescue   $7A5E64..$7A5E71
.ORG $5E64
rowan_rescue_7A5E64:
    cpx.w #$2860
    beq Path_7A5E6E
    cpx.w #$2CD4
    bne -40 ; to $7A5E46
Path_7A5E6E:
    jml.l rowan_rescue_Call_ED5E7D
