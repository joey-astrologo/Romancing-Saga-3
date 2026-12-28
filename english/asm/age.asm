; Entry from FF:FA22. The roster has enqueued age and suffix for this
; row, copied the four name cells and saved X and Y. A16, DBR = 7E.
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
.ORG $0000
; FF:F0AA. Point the two age cells at the unused tail of the name row.
    ldx.b $10
    lda.b $68
    and.w #255
    xba
    lsr a
    lsr a
    adc.w #$226c
    sta.w $3fcf,x
    inc a
    inc a
    sta.w $3fd1,x
    inc a
    inc a
    sta.w $3fd3,x
    inc a
    inc a
    sta.w $3fd5,x
    lda.w #0
    ldy.w #0
Clear:
    sta.w $2c28,y
    sta.w $2c48,y
    sta.w $2c68,y
    sta.w $2c88,y
    sta.w $2ca8,y
    sta.w $2cc8,y
    sta.w $2ce8,y
    sta.w $2d08,y
    iny
    iny
    cpy.w #32
    bcc Clear
    ldy.w #0
    lda.b $47
    and.w #255
    sta.b $75
    asl a
    adc.b $75
    tax
    jml AgeCopy
.ORG $0056
; AgeCopy. The name source pointer at $75 is replaced by the title next.
    lda.l $fffa25,x
    sta.b $75
    lda.l $fffa26,x
    sta.b $76
    ldx.w #0
; Five upper and five lower scanlines in each of three tile columns.
Copy:
    .REPT 6 INDEX i
    lda.b [$75],y
    and.w #255
    .IF i == 0
    sta.w $2c7e,x
    .ELIF i == 1
    sta.w $2c98,x
    .ELIF i == 2
    sta.w $2cae,x
    .ELIF i == 3
    sta.w $2cc8,x
    .ELIF i == 4
    sta.w $2cbe,x
    .ELSE
    sta.w $2cd8,x
    .ENDIF
    iny
    .ENDR
    inx
    inx
    cpx.w #10
    bcc Copy
    ldy.w #$0200
    sty.b $06
    ply
    plx
    rtl
