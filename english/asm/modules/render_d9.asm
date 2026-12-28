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
.DEFINE basil_actions_Call_5ED9A0 $5ED9A0
.DEFINE basil_actions_Call_FA5820 $FA5820

; basil_actions   $D9E150..$D9E17C
.ORG $E150
basil_actions_D9E150:
    cmp.w #$15A6
    bne Path_D9E15A
    cpy.w #$0005
    beq Path_D9E15E
Path_D9E15A:
    jml.l basil_actions_Call_5ED9A0
Path_D9E15E:
    ldx.w #$CB5F
    ldy.w #$8440
    lda.w #$003F
    mvn $E6,$7E
    ldx.w #$E4A4
    ldy.w #$8640
    lda.w #$003F
    mvn $EB,$7E
    ldx.w #$2AAF
    jml.l basil_actions_Call_FA5820
