; The command header uses 16-pixel cells and a separate frame from the
; weapon list. Both calls enter with A8, X/Y16 and direct page $0900.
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
.ORG $f800
Measure:
    phx
    phy
    lda.b $62
    pha
    jsr Width
    sta.b $64
    pla
    sta.b $62
    ply
    plx
    lda.b $64
    beq StockMeasure
    rtl
StockMeasure:
    jml $feb585

; A zero return delegates to stock. The original keyboard's highest
; selectable byte is E5, so require an uppercase English first letter.
Width:
    lda.b $ac
    cmp.b #$7e
    bne Invalid
    lda.b $4b
    cmp.b #8
    bne Invalid
    ldx.b $aa
    cpx.w #$f300
    bne Invalid
    lda.l $7ef300
    cmp.b #$e6
    bcc Invalid
    stz.b $62
    ldx.w #0
Next:
    lda.l $7ef300,x
    cmp.b #$50
    beq Padding
    cmp.b #$e6
    bcs Letter
    cmp.b #$51
    bcc Invalid
    cmp.b #$6b
    bcs Invalid
Letter:
    phx
    rep #$20
    and.w #$00ff
    tax
    lda.l $c52d00,x
    and.w #$00ff
    tax
    sep #$20
    lda.l $fa5a80,x
    clc
    adc.b $62
    sta.b $62
    plx
    inx
    cpx.w #8
    bcc Next
    bra Count
Padding:
    inx
    cpx.w #8
    beq Count
    lda.l $7ef300,x
    cmp.b #$50
    beq Padding
Invalid:
    lda.b #0
    rts
Count:
    ; Divide the advances by 16, allowing one more pixel for the outline.
    lda.b $62
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    cmp.b #3
    bcs Ready
    lda.b #3
Ready:
    rts

.ORG $f900
Draw:
    phx
    phy
    rep #$20
    lda.b $62
    pha
    lda.b $64
    pha
    lda.b $66
    pha
    lda.b $68
    pha
    lda.b $7e
    cmp.w #$0105
    bne FallBack
    sep #$20
    jsr Width
    cmp.b #0
    beq FallBack
    cmp.b $80
    bne FallBack
    phb
    lda.b #$7e
    pha
    plb
    rep #$20
    stz.b $68
    ldx.w #0
Glyph:
    lda.w $f300,x
    and.w #$00ff
    phx
    cmp.w #$0050
    bne Active
    ; Keep the same eight slots on short inputs. The blank dialogue mask
    ; leaves the first two tiles untouched and never widens the frame.
    lda.w #3
    sta.b $66
    ldy.w #0
    ldx.w #0
    bra Paint
Active:
    tax
    lda.l $c52d00,x
    and.w #$00ff
    tax
    lda.b $68
    and.w #$0007
    sta.b $66
    lda.b $68
    and.w #$00f8
    asl a
    tay
    lda.l $fa5a80,x
    and.w #$00ff
    clc
    adc.b $68
    sta.b $68
    txa
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
Paint:
    jsr Half
    tya
    clc
    adc.w #$01f0
    tay
    jsr Half
    plx
    inx
    cpx.w #8
    bcc Glyph
Done:
    plb
    sec
    bra Restore
FallBack:
    clc
Restore:
    rep #$20
    pla
    sta.b $68
    pla
    sta.b $66
    pla
    sta.b $64
    pla
    sta.b $62
    ply
    plx
    sep #$20
    bcc StockDraw
    rtl
StockDraw:
    jml $feaada

; One row of eight scanlines. Plane 0 is the union of ink and outline.
; Plane 1 keeps its checkerboard except where outline sets and ink clears it.
Half:
    lda.l $edd000,x
    sta.b $62
    lda.l $edd002,x
    phx
    clc
    ldx.b $66
    beq Shifted
Shift:
    lsr a
    lsr.b $62
    dex
    bne Shift
Shifted:
    ; A W starting at offset 7 can spill exactly one outline pixel into
    ; the third tile. The final mask shift leaves that bit in carry.
    bcc NoSpill
    pha
    lda.w $8460,y
    ora.w #$8080
    sta.w $8460,y
    pla
NoSpill:
    plx
    eor.w #$ffff
    sta.b $64
    sep #$20
    lda.b $63
    ora.w $8441,y
    and.b $65
    sta.w $8441,y
    lda.b $63
    ora.w $8440,y
    sta.w $8440,y
    lda.b $62
    ora.w $8451,y
    and.b $64
    sta.w $8451,y
    lda.b $62
    ora.w $8450,y
    sta.w $8450,y
    rep #$20
    inx
    inx
    inx
    inx
    iny
    iny
    tya
    and.w #$000f
    bne Half
    rts
