; Summit's profile wrapper has prepared the first 11 cells. Expand the
; remaining cells into the separate second graphics buffer. A and X/Y 16.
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
.ORG $fb40
Lower:
    ldx.w #0
    ldy.w #0
Loop:
    lda.l $e3fd00,x
    and.w #255
    sta.w $372c,y
    iny
    iny
    inx
    cpx.w #$02c0
    bne Loop
    sty.w $372a
    lda.w #$1c00
    sta.w $3728
    lda.w #$1140
    rts
