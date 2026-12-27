; Use row times four plus column. Codes 10 and above
; add one tile row. Bit 7 reverses the pair. Add 20 for
; the reflected half and mirror the column around 20.
.BANK 5 SLOT 0
.ORG $C98E
.SECTION "DrawBracketCell" FORCE
DrawBracketCell:
    phx
    stz.b $38
    lda.b menuTextLine
    asl a
    asl a
    clc
    adc.b menuTextColumn
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l BracketGrid,x
    cmp.b #$0A
    bcc DrawBracketCellAt23
    sec
    sbc.b #$0A
    pha
    lda.b #$01
    sta.b $38
    pla
DrawBracketCellAt23:
    asl a
    rep #$20
    and.w #$00FF
    tax
    lda.l BracketCells,x
    sta.b menuTextValue
    sep #$20
    lda.b $12
    bit.b #$80
    beq DrawBracketCellAt42
    and.b #$7F
    sta.b $12
    lda.b #$80
    ora.b $0F
    sta.b $0F
DrawBracketCellAt42:
    lda.b $12
    cmp.b #$14
    bcc DrawBracketCellAt5C
    sec
    sbc.b #$14
    sta.b $12
    lda.b #$40
    ora.b $0F
    sta.b $0F
    lda.b #$14
    sec
    sbc.b menuTextColumn
    sta.b menuTextColumn
    bra DrawBracketCellAt63
DrawBracketCellAt5C:
    lda.b #$0B
    clc
    adc.b menuTextColumn
    sta.b menuTextColumn
DrawBracketCellAt63:
    lda.b menuTextLine
    asl a
    clc
    adc.b $38
    adc.b #$03
    sta.b menuTextLine
    lda.b menuTextValue
    beq DrawBracketCellAt83
    lda.b $12
    rep #$20
    and.w #$00FF
    asl a
    asl a
    clc
    adc.b menuTextValue
    sta.b menuTextValue
    sep #$20
    bra DrawBracketCellAt85
DrawBracketCellAt83:
    stz.b $0F
DrawBracketCellAt85:
    lda.b #$01
    sta.b menuTextWidth
    ldx.w #$4400
    stx.b menuTextBase
    jsr.w QueueMenuText
    plx
    rts
DrawBracketCellEnd:
.ENDS

; Draw the two control strips from CAFB, then the eight
; name cells. Index 16 uses a fixed position and resolves
; the first active team before writing its label.
.BANK 5 SLOT 0
.ORG $CB2A
.SECTION "DrawBracketHighlight" FORCE
DrawBracketHighlight:
    sep #$20
    lda.b menuTextColumn
    sta.b $1A
    stz.b menuTextBase
    stz.b $0B
    cmp.b #$06
    bcc DrawBracketHighlightAt17
    lda.b #$14
    sta.b menuTextBase
    lda.b $1A
    sec
    sbc.b #$06
DrawBracketHighlightAt17:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$4400
    adc.b menuTextBase
    sta.b menuTextBase
    sep #$20
    lda.b $1A
    cmp.b #$10
    bne DrawBracketHighlightAt38
    ldy.w #$454A
    sty.b menuTextBase
DrawBracketHighlightAt38:
    ldy.w #$FFFF
    sty.b menuTextValue
    ldy.w #$CAFB
    sty.b bracketPointer
    lda.b #$C5
    sta.b bracketBank
    jsr.w QueueMenuText
    lda.b $1A
    cmp.b #$10
    bne DrawBracketHighlightAt52
    jsr.w FirstActiveTeam
DrawBracketHighlightAt52:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$009A
    sta.b menuTextValue
    sep #$20
    lda.b #$02
    sta.b menuTextColumn
    lda.b #$03
    sta.b menuTextLine
    lda.b #$08
    sta.b menuTextWidth
    jsr.w QueueMenuText
    rts
DrawBracketHighlightEnd:
.ENDS
