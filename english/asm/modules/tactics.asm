; Bank 4E. The preparation menu uses 16x16 cells, plane 0 only.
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
.ORG $7420
; C5 supplies the cell count in $06 and offset into the transfer in $0A.
; The word list at X points to 32-byte cells. Leave Y intact.
Cells:
    phy
    ldy.b $0a
    lda.b $06
    sta.b $12
NextCell:
    lda.l $4e0000,x
    phx
    tax
    sep #$20
    .REPT 32 INDEX i
        lda.l $4e0000+i,x
        sta.w $2b28+i*2,y
    .ENDR
    rep #$20
    tya
    clc
    adc.w #64
    tay
    plx
    inx
    inx
    dec.b $12
    beq Done
    brl NextCell
Done:
    sty.b $06
    ply
    sep #$20
    rtl

.ORG $7560
; Native title selection passes 40..47. Compose the banner once before fade-in.
Title:
    rep #$20
    and.w #7
    asl a
    tax
    ldy.w #0
    lda.l $4e5084,x
    jsr AddString
    sep #$20
    lda.b $2b
    beq Other
    lda.w $f300
    cmp.b #$e6
    bcc DefaultName
    ldx.w #0
Edited:
    lda.w $f300,x
    sta.w $2e28,y
    iny
    inx
    cpx.w #8
    bcc Edited
Trim:
    dey
    lda.w $2e28,y
    cmp.b #$50
    beq Trim
    iny
    bra Possessive
Other:
    rep #$20
    lda.b $01
    and.w #$ff
    tax
    sep #$20
    lda.w $fac9,x
    bra Choose
DefaultName:
    lda.w $f000
Choose:
    rep #$20
    and.w #$ff
    cmp.w #96
    bcc Known
    lda.w #52
Known:
    asl a
    tax
    lda.l $4e5094,x
    jsr AddString
Possessive:
    rep #$20
    lda.l $4e5154
    jsr AddString
    sty.b $38
    ldx.w #$2fe
Clear:
    stz.w $2b28,x
    dex
    dex
    bpl Clear
    stz.b $3a
    ldy.w #0
Measure:
    jsr Glyph
    lda.l $4e0000,x
    and.w #$ff
    clc
    adc.b $3a
    sta.b $3a
    iny
    cpy.b $38
    bcc Measure
    lda.w #193
    sec
    sbc.b $3a
    lsr a
    sta.b $3a
    ldy.w #0
Draw:
    jsr Glyph
    phy
    lda.b $3a
    and.w #7
    sta.b $3c
    lda.b $3a
    and.w #$f0
    asl a
    asl a
    tay
    lda.b $3a
    bit.w #8
    beq LeftTile
    tya
    clc
    adc.w #16
    tay
LeftTile:
    lda.l $4e0000,x
    and.w #$ff
    clc
    adc.b $3a
    sta.b $3a
    lda.w #16
    sta.b $3e
Row:
    inx
    lda.l $4e0000,x
    and.w #$ff
    xba
    phx
    ldx.b $3c
    beq Aligned
Shift:
    lsr a
    dex
    bne Shift
Aligned:
    plx
    sep #$20
    pha
    xba
    ora.w $2b28,y
    sta.w $2b28,y
    tya
    bit.b #16
    beq Near
    pla
    ora.w $2b58,y
    sta.w $2b58,y
    bra NextRow
Near:
    pla
    ora.w $2b38,y
    sta.w $2b38,y
NextRow:
    rep #$20
    iny
    iny
    dec.b $3e
    beq NextLetter
    lda.b $3e
    cmp.w #8
    bne Row
    tya
    clc
    adc.w #16
    tay
    bra Row
NextLetter:
    ply
    iny
    cpy.b $38
    bcs Send
    brl Draw
Send:
    ; The next help transfer shares the staging buffer. Clear the
    ; title text from both planes before that first redraw.
    ldx.w #62
Wipe:
    stz.w $2e28,x
    dex
    dex
    bpl Wipe
    lda.w #$3d80
    sta.w $2b24
    lda.w #$300
    sta.w $2b26
    sep #$20
    rtl
Glyph:
    lda.w $2e28,y
    and.w #$ff
    asl a
    tax
    lda.l $4e5160,x
    tax
    rts
AddString:
    tax
    sep #$20
Copy:
    lda.l $4e0000,x
    beq EndString
    sta.w $2e28,y
    inx
    iny
    bra Copy
EndString:
    rep #$20
    rts

.ORG $7700
; Help 0..63 precedes the rank strings in the original directory.
; Reserved commands have no descriptions. Keep them out of the list table.
Lookup:
    rep #$20
    and.w #$ff
    cmp.w #64
    bcc Select
    lda.w #19
Select:
    asl a
    tax
    lda.l $4e4f60,x
    rtl
