; Card print routine at EB:ED47. D=$0900, DB=$7e, A8, X/Y16.
; Keep the original vertical position and Mode 7 tile writer.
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
.ORG $ed47
    lda.b $7f
    sta.b $73
    rep #$20
    ; EB:ED2E just selected the row with X = 2 * row index.
    txa
    asl a
    tax
    lda.l $790780,x
    sta.b $6a
    sep #$20
    lda.l $790782,x
    sta.b $72
    lda.l $790783,x
    sta.b $64
Block:
    jsr $ed80
    inc.b $72
    inc.b $72
    ; The writer leaves the address of the last eight-byte quadrant.
    ldx.b $6a
    rep #$20
    txa
    clc
    adc.w #8
    sta.b $6a
    sep #$20
    dec.b $64
    bne Block
    rtl
