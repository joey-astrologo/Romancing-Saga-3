; 8I3c review only. Called only from LearnBattleEvasion, A8 X16 D=0900.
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
.ORG $1380

Prepare:
    ldy.w #$0033
    lda.b ($B8),y
    sta.b $44
    stz.b $45
    rtl

; Reuse the native draw and the word at $8A. Leave the live counter,
; RNG cursor and work word alone. Compare after restoring X.
Decide:
    lda.w $143C
    cmp.b #8
    bcs Miss
    eor.b #7
    inc a
    phx
    rep #$20
    and.w #$00FF
    tax
    lda.w #0
Multiply:
    clc
    adc.b $8A
    dex
    bne Multiply
    lsr a
    lsr a
    lsr a
    sep #$20
    plx
    cmp.b $BF
    bcc Miss
    beq Miss
Hit:
    lda.b #0
    rtl
Miss:
    lda.b #$FF
    rtl
