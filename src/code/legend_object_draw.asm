; Reset Y of all 128 OAM slots to F0. Clear the high
; table and zero the byte cursor.
.BANK 63 SLOT 0
.ORG $8538
.SECTION "ClearLegendObjects" FORCE
ClearLegendObjects:
    pha
    ldx.w #$AD00
    lda.b #$F0
ClearLegendObjectsLoop06:
    inx
    sta.w $0000,x
    inx
    inx
    inx
    cpx.w #$AF00
    bne ClearLegendObjectsLoop06
    rep #$20
    lda.w #$0010
ClearLegendObjectsLoop17:
    stz.w $0000,x
    inx
    inx
    dec a
    bne ClearLegendObjectsLoop17
    stz.b dpLegendObjectCursor
    sep #$20
    pla
    rts
ClearLegendObjectsEnd:
.ENDS

; Layout B reads width and height followed by tile words
; from the FF:8609 directory. FFFF leaves a hole. Clip
; against the wrapped X and Y limits before writing OAM.
.BANK 63 SLOT 0
.ORG $855D
.SECTION "DrawLegendOverlay" FORCE
DrawLegendOverlay:
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l LegendOverlayLayouts,x
    sta.b dpLegendObjectTable
    sep #$20
    lda.b #$FF
    sta.b dpLegendObjectBank
    ldy.w #$0000
    lda [dpLegendObjectTable],y
    sta.b dpLegendObjectWidth
    iny
    lda [dpLegendObjectTable],y
    sta.b dpLegendObjectRows
    iny
    rep #$20
    stz.b dpLegendDeltaY
    sep #$20
    ldx.b dpLegendObjectCursor
DrawLegendOverlayLoop28:
    lda.b dpLegendObjectWidth
    sta.b dpLegendCellsLeft
    rep #$20
    stz.b dpLegendDeltaX
    sep #$20
DrawLegendOverlayLoop32:
    rep #$20
    lda.b dpLegendObjectX
    clc
    adc.b dpLegendDeltaX
    cmp.w #$FFE0
    bcc DrawLegendOverlayAt3E
DrawLegendOverlayAt3E:
    cmp.w #$0100
    bcs DrawLegendOverlayAt84
    sep #$20
    sta.w wOamShadow,x
    rep #$20
    lda [dpLegendObjectTable],y
    inc a
    beq DrawLegendOverlayAt84
    lda.b dpLegendObjectY
    clc
    adc.b dpLegendDeltaY
    cmp.w #$FFF0
    bcc DrawLegendOverlayAt5D
    clc
    adc.w #$0100
DrawLegendOverlayAt5D:
    cmp.w #$0100
    bcs DrawLegendOverlayAt84
    sep #$20
    sta.w $AD01,x
    rep #$20
    lda [dpLegendObjectTable],y
    ora.b dpLegendObjectFlags
    sta.w $AD02,x
    inx
    inx
    inx
    inx
    sep #$20
    lda.b $99
    rol a
    rol.b $99
    rol a
    rol.b $99
    bcc DrawLegendOverlayAt84
    rep #$20
    inc.b $9C
DrawLegendOverlayAt84:
    rep #$20
    lda.b dpLegendDeltaX
    clc
    adc.w #$0008
    sta.b dpLegendDeltaX
    sep #$20
    iny
    iny
    dec.b dpLegendCellsLeft
    bne DrawLegendOverlayLoop32
    rep #$20
    lda.b dpLegendDeltaY
    clc
    adc.w #$0008
    sta.b dpLegendDeltaY
    sep #$20
    dec.b dpLegendObjectRows
    beq DrawLegendOverlayAtA9
    jmp.w DrawLegendOverlayLoop28
DrawLegendOverlayAtA9:
    stx.b dpLegendObjectCursor
    rts
DrawLegendOverlayEnd:
.ENDS
