; Keyboard B. Grove has already loaded the English title and name plus
; the stock Japanese glyphs. Queue the surviving Japanese cells before
; the normal cursor update. A8 and Y16, DP $10 returned as queue length.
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
.ORG $ed08
Erase:
    ldy.w #0
    lda.w $f300
    cmp.b #$50
    beq Done
    cmp.b #$e6
    bcs Done
    lda.w $3d89
    dec a
    beq Done
    sta.w $3fe0
    phx
    rep #$20
    and.w #255
    tax
    lda.w #$4c67
    sta.w $3fde
    lda.w #$23de
    ldy.w #3
Next:
    sta.w $3fde,y
    inc a
    inc a
    sta.w $3fe0,y
    inc a
    inc a
    iny
    iny
    iny
    iny
    dex
    bne Next
    lda.w #$00ff
    sta.w $3fde,y
    ldx.w #4
Delay:
    dex
    bne Delay
    plx
    sep #$20
Done:
    sty.b $10
    rtl
