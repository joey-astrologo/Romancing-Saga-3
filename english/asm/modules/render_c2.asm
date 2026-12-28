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
.DEFINE rosemary_battle_Call_C20714_local $0714
.DEFINE rosemary_battle_Call_61C200 $61C200

; rosemary_battle   $C2FFCE..$C2FFE1
.ORG $FFCE
rosemary_battle_C2FFCE:
    lda.b $7B
    and.b #$EF
    cmp.b #$05
    bne Path_C2FFDA
    jml.l rosemary_battle_Call_61C200
Path_C2FFDA:
    rep #$20
    lda.w #$005E
    jmp.w rosemary_battle_Call_C20714_local
