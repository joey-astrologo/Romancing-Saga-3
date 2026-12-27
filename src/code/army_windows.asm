; Shift through the request bits, advancing nine bytes
; per layer. Sum the transferred bytes at 48.
.BANK 3 SLOT 0
.ORG $2A63
.SECTION "TransferArmyLayers" FORCE
TransferArmyLayers:
    lda.w $0018
    sta.l VMAIN
    ldx.w #$0000
    stx.b $48
NextArmyLayer:
    lsr.w wArmyUploadMask
    bcs TransferArmyLayersAt15
    beq TransferArmyLayersAt5A
    bcc TransferArmyLayersAt4E
TransferArmyLayersAt15:
    rep #$20
    lda.w wArmyUploadAddress,x
    sta.l VMADDL
    lda.w wArmyUploadSource,x
    sta.l A1TL0
    lda.w wArmyUploadLength,x
    sta.l DASL0
    clc
    adc.b $48
    sta.b $48
    sep #$20
    lda.w wArmyUploadMode,x
    sta.l DMAP0
    lda.w wArmyUploadPort,x
    sta.l BBAD0
    lda.w wArmyUploadBank,x
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
TransferArmyLayersAt4E:
    rep #$20
    txa
    clc
    adc.w #$0009
    tax
    sep #$20
    bra NextArmyLayer
TransferArmyLayersAt5A:
    rts
TransferArmyLayersEnd:
.ENDS

; Fold a relative position into one quadrant, then search
; FA:B6F1 by the low-byte slope. Return the doubled angle
; at 96. The zero horizontal case keeps angle zero.
.BANK 3 SLOT 0
.ORG $2ABE
.SECTION "FindArmyAngle" FORCE
FindArmyAngle:
    phx
    rep #$20
    stz.b $30
    lda.b $2C
    sec
    sbc.b armyCenterX
    sta.b $2C
    bit.w #$8000
    beq FindArmyAngleAt1E
    lda.w #$0001
    tsb.b $30
    lda.w #$0000
    sec
    sbc.b $2C
    sta.b $2C
FindArmyAngleAt1E:
    lda.b $2E
    sec
    sbc.b armyCenterY
    sta.b $2E
    bit.w #$8000
    beq FindArmyAngleAt37
    lda.w #$0002
    tsb.b $30
    lda.w #$0000
    sec
    sbc.b $2E
    sta.b $2E
FindArmyAngleAt37:
    stz.b armyAngle
    sep #$20
    lda.b $2C
    beq FindArmyAngleAt9E
    sta.b armyFactor
    lda.b #$FF
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    stx.b armyDividend
    lda.b $2E
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    rep #$20
    ldx.w #$FFFE
    lda.b armyQuotient
SearchArmySlope:
    inx
    inx
    cmp.l $FAB6F1,x
    bcs SearchArmySlope
    stx.b $2C
    lda.b $30
    cmp.w #$0002
    beq FindArmyAngleAt99
    cmp.w #$0001
    beq FindArmyAngleAt83
    cmp.w #$0003
    beq FindArmyAngleAt8D
    lda.w #$0040
    sec
    sbc.b $2C
    clc
    adc.w #$0040
    sta.b $2C
    bra FindArmyAngleAt99
FindArmyAngleAt83:
    lda.w #$0080
    clc
    adc.b $2C
    sta.b $2C
    bra FindArmyAngleAt99
FindArmyAngleAt8D:
    lda.w #$0040
    sec
    sbc.b $2C
    clc
    adc.w #$00C0
    sta.b $2C
FindArmyAngleAt99:
    lda.b $2C
    asl a
    sta.b armyAngle
FindArmyAngleAt9E:
    plx
    rts
FindArmyAngleEnd:
.ENDS

; Resolve absolute sine and cosine, multiply by radius
; and restore the direction signs from 30.
.BANK 3 SLOT 0
.ORG $2B5E
.SECTION "ScaleArmyDirection" FORCE
ScaleArmyDirection:
    phx
    jsr.w FindArmyAngle
    lda.b armyAngle
    jsr.w AbsoluteArmyTrig
    sep #$20
    ldx.b armySine
    stx.b armyMultiplier
    lda.b armyRadius
    sta.b armyFactor
    jsr.w MultiplyArmyFactors
    lda.b armyProductHigh
    sta.b $2C
    stz.b $2D
    ldx.b armyCosine
    stx.b armyMultiplier
    lda.b armyRadius
    sta.b armyFactor
    jsr.w MultiplyArmyFactors
    lda.b armyProductHigh
    sta.b $2E
    stz.b $2F
    rep #$20
    lda.w #$0001
    bit.b $30
    beq ScaleArmyDirectionAt3E
    lda.w #$0000
    sec
    sbc.b $2C
    sta.b $2C
ScaleArmyDirectionAt3E:
    lda.w #$0002
    bit.b $30
    beq ScaleArmyDirectionAt4D
    lda.w #$0000
    sec
    sbc.b $2E
    sta.b $2E
ScaleArmyDirectionAt4D:
    sep #$20
    plx
    rts
ScaleArmyDirectionEnd:
.ENDS

; Sort the three Y values and remember vertex offsets.
; Use X order and slope to select the left edges. Set AB,
; BC and CA flags at 99..9B.
.BANK 3 SLOT 0
.ORG $2BAF
.SECTION "SortArmyVertices" FORCE
SortArmyVertices:
    stz.b armyEdgeAB
    stz.b armyEdgeBC
    stz.b armyEdgeCA
    rep #$20
    lda.b armyCenterY
    sta.b $2C
    lda.b armySecondY
    sta.b $2E
    lda.b armyThirdY
    sta.b $30
    stz.b $32
    lda.w #$0002
    sta.b $34
    lda.w #$0004
    sta.b $36
    lda.b $2C
    cmp.b $2E
    bcc SortArmyVerticesAt3C
    sta.b $3A
    lda.b $2E
    sta.b $2C
    lda.b $3A
    sta.b $2E
    lda.b $32
    sta.b $3A
    lda.b $34
    sta.b $32
    lda.b $3A
    sta.b $34
SortArmyVerticesAt3C:
    lda.b $2C
    cmp.b $30
    bcc SortArmyVerticesAt58
    sta.b $3A
    lda.b $30
    sta.b $2C
    lda.b $3A
    sta.b $30
    lda.b $32
    sta.b $3A
    lda.b $36
    sta.b $32
    lda.b $3A
    sta.b $36
SortArmyVerticesAt58:
    lda.b $2E
    cmp.b $30
    bcc SortArmyVerticesAt74
    sta.b $3A
    lda.b $30
    sta.b $2E
    lda.b $3A
    sta.b $30
    lda.b $34
    sta.b $3A
    lda.b $36
    sta.b $34
    lda.b $3A
    sta.b $36
SortArmyVerticesAt74:
    ldx.b $32
    lda.b armyCenterX,x
    sta.b $38
    ldx.b $34
    lda.b armyCenterX,x
    sta.b $3A
    ldx.b $36
    lda.b armyCenterX,x
    sta.b $3C
    lda.b $38
    cmp.b $3C
    bcs SortArmyVerticesAtE5
    cmp.b $3A
    bcc SortArmyVerticesAt93
    jmp.w SortArmyVerticesAt15A
SortArmyVerticesAt93:
    lda.b $3A
    cmp.b $3C
    bcc SortArmyVerticesAt9C
    jmp.w SortArmyVerticesAt134
SortArmyVerticesAt9C:
    lda.b $30
    sec
    sbc.b $2C
    inc a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b armyDividend
    lda.b $3C
    sec
    sbc.b $38
    sta.b armyMultiplier
    sep #$20
    jsr.w DivideArmyByte
    ldx.b armyQuotient
    stx.b $30
    rep #$20
    lda.b $2E
    sec
    sbc.b $2C
    inc a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b armyDividend
    lda.b $3A
    sec
    sbc.b $38
    inc a
    sta.b armyMultiplier
    sep #$20
    jsr.w DivideArmyByte
    ldx.b armyQuotient
    cpx.b $30
    bcs SortArmyVerticesAt15A
    bra SortArmyVerticesAt134
    rep #$20
SortArmyVerticesAtE5:
    cmp.b $3A
    bcc SortArmyVerticesAt134
    lda.b $3A
    cmp.b $3C
    bcc SortArmyVerticesAt15A
    lda.b $30
    sec
    sbc.b $2C
    inc a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b armyDividend
    lda.b $38
    sec
    sbc.b $3C
    sta.b armyMultiplier
    sep #$20
    jsr.w DivideArmyByte
    ldx.b armyQuotient
    stx.b $30
    rep #$20
    lda.b $2E
    sec
    sbc.b $2C
    inc a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b armyDividend
    lda.b $38
    sec
    sbc.b $3A
    inc a
    sta.b armyMultiplier
    sep #$20
    jsr.w DivideArmyByte
    ldx.b armyQuotient
    cpx.b $30
    bcc SortArmyVerticesAt15A
SortArmyVerticesAt134:
    sep #$20
    lda.b $32
    asl a
    asl a
    asl a
    asl a
    ora.b $36
    cmp.b #$02
    beq SortArmyVerticesAt152
    cmp.b #$20
    beq SortArmyVerticesAt152
    cmp.b #$04
    beq SortArmyVerticesAt156
    cmp.b #$40
    beq SortArmyVerticesAt156
    inc.b armyEdgeBC
    bra SortArmyVerticesAt186
SortArmyVerticesAt152:
    inc.b armyEdgeAB
    bra SortArmyVerticesAt186
SortArmyVerticesAt156:
    inc.b armyEdgeCA
    bra SortArmyVerticesAt186
SortArmyVerticesAt15A:
    sep #$20
    lda.b $32
    asl a
    asl a
    asl a
    asl a
    ora.b $36
    cmp.b #$02
    beq SortArmyVerticesAt17A
    cmp.b #$20
    beq SortArmyVerticesAt17A
    cmp.b #$04
    beq SortArmyVerticesAt180
    cmp.b #$40
    beq SortArmyVerticesAt180
    inc.b armyEdgeAB
    inc.b armyEdgeCA
    bra SortArmyVerticesAt186
SortArmyVerticesAt17A:
    inc.b armyEdgeBC
    inc.b armyEdgeCA
    bra SortArmyVerticesAt186
SortArmyVerticesAt180:
    inc.b armyEdgeAB
    inc.b armyEdgeBC
    bra SortArmyVerticesAt186
SortArmyVerticesAt186:
    rts
SortArmyVerticesEnd:
.ENDS

; Reorder endpoints by X. Walk one row per step with
; fractional X, clipping to the 256 by 224 screen. Store
; left or right according to bit zero.
.BANK 3 SLOT 0
.ORG $2D36
.SECTION "DrawArmyEdge" FORCE
DrawArmyEdge:
    ldx.b armyCenterX
    cpx.b armySecondX
    bcc DrawArmyEdgeAt1C
    stx.b $2C
    ldx.b armySecondX
    stx.b armyCenterX
    ldx.b $2C
    stx.b armySecondX
    ldx.b armyCenterY
    stx.b $2C
    ldx.b armySecondY
    stx.b armyCenterY
    ldx.b $2C
    stx.b armySecondY
DrawArmyEdgeAt1C:
    rep #$20
    lda.b armySecondX
    sec
    sbc.b armyCenterX
    sta.b $2E
    ldx.b armyCenterY
    cpx.b armySecondY
    bcs DrawArmyEdgeAt3A
    lda.w #$8000
    tsb.b armyEdgeFlags
    lda.b armySecondY
    sec
    sbc.b armyCenterY
    inc a
    sta.b $2C
    bra DrawArmyEdgeAt42
DrawArmyEdgeAt3A:
    lda.b armyCenterY
    sec
    sbc.b armySecondY
    inc a
    sta.b $2C
DrawArmyEdgeAt42:
    cmp.b $2E
    bcs DrawArmyEdgeAt5F
    sta.b armyMultiplier
    lda.b $2E
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b armyDividend
    sep #$20
    jsr.w DivideArmyByte
    ldx.b armyQuotient
    stx.b $2E
    bra DrawArmyEdgeAt82
DrawArmyEdgeAt5F:
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b armyDividend
    lda.b $2E
    sta.b armyMultiplier
    sep #$20
    jsr.w DivideArmyByte
    ldx.w #$FFFF
    stx.b armyDividend
    ldx.b armyQuotient
    stx.b armyDivisor
    jsr.w DivideArmyWords
    ldx.b armyQuotient
    stx.b $2E
DrawArmyEdgeAt82:
    stz.b $31
    rep #$20
    lda.b armyCenterY
    asl a
    ldx.b armyCenterX
    stx.b $32
EmitArmyEdgeRow:
    pha
    sec
    sbc.w #$0200
    bcc DrawArmyEdgeAtC1
    cmp.w #$01C0
    bcs DrawArmyEdgeAtC1
    tay
    lda.b $32
    sec
    sbc.w #$0100
    bcc DrawArmyEdgeAtAC
    cmp.w #$0100
    bcc DrawArmyEdgeAtAF
    lda.w #$00FF
    bra DrawArmyEdgeAtAF
DrawArmyEdgeAtAC:
    lda.w #$0000
DrawArmyEdgeAtAF:
    sep #$20
    pha
    lda.b armyEdgeFlags
    lsr a
    bcs DrawArmyEdgeAtBD
    pla
    sta.w $B95A,y
    bra DrawArmyEdgeAtC1
DrawArmyEdgeAtBD:
    pla
    sta.w wCaptionEdges,y
DrawArmyEdgeAtC1:
    rep #$20
    ply
    lda.b armyEdgeFlags
    asl a
    bcc DrawArmyEdgeAtCD
    iny
    iny
    bra DrawArmyEdgeAtCF
DrawArmyEdgeAtCD:
    dey
    dey
DrawArmyEdgeAtCF:
    lda.b $31
    clc
    adc.b $2E
    sta.b $31
    bcc DrawArmyEdgeAtDA
    inc.b $33
DrawArmyEdgeAtDA:
    tya
    dec.b $2C
    bne EmitArmyEdgeRow
    sep #$20
    rts
DrawArmyEdgeEnd:
.ENDS

; Use the same fixed point step on the second span buffer.
.BANK 3 SLOT 0
.ORG $2E18
.SECTION "DrawOtherArmyEdge" FORCE
DrawOtherArmyEdge:
    ldx.b armyCenterX
    cpx.b armySecondX
    bcc DrawOtherArmyEdgeAt1C
    stx.b $2C
    ldx.b armySecondX
    stx.b armyCenterX
    ldx.b $2C
    stx.b armySecondX
    ldx.b armyCenterY
    stx.b $2C
    ldx.b armySecondY
    stx.b armyCenterY
    ldx.b $2C
    stx.b armySecondY
DrawOtherArmyEdgeAt1C:
    rep #$20
    lda.b armySecondX
    sec
    sbc.b armyCenterX
    sta.b $2E
    ldx.b armyCenterY
    cpx.b armySecondY
    bcs DrawOtherArmyEdgeAt3A
    lda.w #$8000
    tsb.b armyEdgeFlags
    lda.b armySecondY
    sec
    sbc.b armyCenterY
    inc a
    sta.b $2C
    bra DrawOtherArmyEdgeAt42
DrawOtherArmyEdgeAt3A:
    lda.b armyCenterY
    sec
    sbc.b armySecondY
    inc a
    sta.b $2C
DrawOtherArmyEdgeAt42:
    cmp.b $2E
    bcs DrawOtherArmyEdgeAt5F
    sta.b armyMultiplier
    lda.b $2E
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b armyDividend
    sep #$20
    jsr.w DivideArmyByte
    ldx.b armyQuotient
    stx.b $2E
    bra DrawOtherArmyEdgeAt82
DrawOtherArmyEdgeAt5F:
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b armyDividend
    lda.b $2E
    sta.b armyMultiplier
    sep #$20
    jsr.w DivideArmyByte
    ldx.w #$FFFF
    stx.b armyDividend
    ldx.b armyQuotient
    stx.b armyDivisor
    jsr.w DivideArmyWords
    ldx.b armyQuotient
    stx.b $2E
DrawOtherArmyEdgeAt82:
    stz.b $31
    rep #$20
    lda.b armyCenterY
    asl a
    ldx.b armyCenterX
    stx.b $32
EmitOtherArmyEdgeRow:
    pha
    sec
    sbc.w #$0200
    bcc DrawOtherArmyEdgeAtC1
    cmp.w #$01C0
    bcs DrawOtherArmyEdgeAtC1
    tay
    lda.b $32
    sec
    sbc.w #$0100
    bcc DrawOtherArmyEdgeAtAC
    cmp.w #$0100
    bcc DrawOtherArmyEdgeAtAF
    lda.w #$00FF
    bra DrawOtherArmyEdgeAtAF
DrawOtherArmyEdgeAtAC:
    lda.w #$0000
DrawOtherArmyEdgeAtAF:
    sep #$20
    pha
    lda.b armyEdgeFlags
    lsr a
    bcs DrawOtherArmyEdgeAtBD
    pla
    sta.w $BB5A,y
    bra DrawOtherArmyEdgeAtC1
DrawOtherArmyEdgeAtBD:
    pla
    sta.w wCaptionOtherEdges,y
DrawOtherArmyEdgeAtC1:
    rep #$20
    ply
    lda.b armyEdgeFlags
    asl a
    bcc DrawOtherArmyEdgeAtCD
    iny
    iny
    bra DrawOtherArmyEdgeAtCF
DrawOtherArmyEdgeAtCD:
    dey
    dey
DrawOtherArmyEdgeAtCF:
    lda.b $31
    clc
    adc.b $2E
    sta.b $31
    bcc DrawOtherArmyEdgeAtDA
    inc.b $33
DrawOtherArmyEdgeAtDA:
    tya
    dec.b $2C
    bne EmitOtherArmyEdgeRow
    sep #$20
    rts
DrawOtherArmyEdgeEnd:
.ENDS

; Close the window and project three records at BF59,
; BF69 and BF79. Sort and draw all three edges.
.BANK 3 SLOT 0
.ORG $2EFA
.SECTION "DrawArmyTriangle" FORCE
DrawArmyTriangle:
    rep #$20
    ldx.w #$0000
    lda.w #$7F80
DrawArmyTriangleLoop08:
    sta.w wCaptionEdges,x
    sta.w $B9C9,x
    sta.w $BA39,x
    sta.w $BAA9,x
    inx
    inx
    cpx.w #$0070
    bcc DrawArmyTriangleLoop08
    sep #$20
    ldx.w wCaptionOriginX
    stx.b armyCenterX
    ldx.w wCaptionOriginY
    stx.b armyCenterY
    ldx.w wCaptionRadius
    stx.b armyRadius
    ldx.w wCaptionAngle
    stx.b armyAngle
    lda.w $BF65
    sta.b armyAspect
    jsr.w ProjectArmyPoint
    ldx.b armyScreenX
    stx.w $BF5D
    ldx.b armyScreenY
    stx.w $BF5F
    ldx.w $BF71
    stx.b armyCenterX
    ldx.w $BF73
    stx.b armyCenterY
    ldx.w $BF6B
    stx.b armyRadius
    ldx.w $BF69
    stx.b armyAngle
    lda.w $BF75
    sta.b armyAspect
    jsr.w ProjectArmyPoint
    ldx.b armyScreenX
    stx.w $BF6D
    ldx.b armyScreenY
    stx.w $BF6F
    ldx.w $BF81
    stx.b armyCenterX
    ldx.w $BF83
    stx.b armyCenterY
    ldx.w $BF7B
    stx.b armyRadius
    ldx.w $BF79
    stx.b armyAngle
    lda.w $BF85
    sta.b armyAspect
    jsr.w ProjectArmyPoint
    ldx.b armyScreenX
    stx.w $BF7D
    ldx.b armyScreenY
    stx.w $BF7F
    ldx.w $BF5D
    stx.b armyCenterX
    ldx.w $BF5F
    stx.b armyCenterY
    ldx.w $BF6D
    stx.b armySecondX
    ldx.w $BF6F
    stx.b armySecondY
    ldx.w $BF7D
    stx.b armyThirdX
    ldx.w $BF7F
    stx.b armyThirdY
    jsr.w SortArmyVertices
    lda.b armyEdgeAB
    sta.b armyEdgeFlags
    stz.b $83
    stz.b $36
    jsr.w DrawArmyEdge
    ldx.w $BF6D
    stx.b armyCenterX
    ldx.w $BF6F
    stx.b armyCenterY
    ldx.w $BF7D
    stx.b armySecondX
    ldx.w $BF7F
    stx.b armySecondY
    lda.b armyEdgeBC
    sta.b armyEdgeFlags
    stz.b $83
    stz.b $36
    jsr.w DrawArmyEdge
    ldx.w $BF7D
    stx.b armyCenterX
    ldx.w $BF7F
    stx.b armyCenterY
    ldx.w $BF5D
    stx.b armySecondX
    ldx.w $BF5F
    stx.b armySecondY
    lda.b armyEdgeCA
    sta.b armyEdgeFlags
    stz.b $83
    stz.b $36
    jsr.w DrawArmyEdge
    inc.b $81
    rts
DrawArmyTriangleEnd:
.ENDS

; Project the other three records and clear the selector
; after the third edge.
.BANK 3 SLOT 0
.ORG $2FF6
.SECTION "DrawOtherArmyTriangle" FORCE
DrawOtherArmyTriangle:
    rep #$20
    ldx.w #$0000
    lda.w #$7F80
DrawOtherArmyTriangleLoop08:
    sta.w wCaptionOtherEdges,x
    sta.w $BBC9,x
    sta.w $BC39,x
    sta.w $BCA9,x
    inx
    inx
    cpx.w #$0070
    bcc DrawOtherArmyTriangleLoop08
    sep #$20
    ldx.w $BFA1
    stx.b armyCenterX
    ldx.w $BFA3
    stx.b armyCenterY
    ldx.w $BF9B
    stx.b armyRadius
    ldx.w $BF99
    stx.b armyAngle
    lda.w $BFA5
    sta.b armyAspect
    jsr.w ProjectArmyPoint
    ldx.b armyScreenX
    stx.w $BF9D
    ldx.b armyScreenY
    stx.w $BF9F
    ldx.w $BFB1
    stx.b armyCenterX
    ldx.w $BFB3
    stx.b armyCenterY
    ldx.w $BFAB
    stx.b armyRadius
    ldx.w $BFA9
    stx.b armyAngle
    lda.w $BFB5
    sta.b armyAspect
    jsr.w ProjectArmyPoint
    ldx.b armyScreenX
    stx.w $BFAD
    ldx.b armyScreenY
    stx.w $BFAF
    ldx.w $BFC1
    stx.b armyCenterX
    ldx.w $BFC3
    stx.b armyCenterY
    ldx.w $BFBB
    stx.b armyRadius
    ldx.w $BFB9
    stx.b armyAngle
    lda.w $BFC5
    sta.b armyAspect
    jsr.w ProjectArmyPoint
    ldx.b armyScreenX
    stx.w $BFBD
    ldx.b armyScreenY
    stx.w $BFBF
    ldx.w $BF9D
    stx.b armyCenterX
    ldx.w $BF9F
    stx.b armyCenterY
    ldx.w $BFAD
    stx.b armySecondX
    ldx.w $BFAF
    stx.b armySecondY
    ldx.w $BFBD
    stx.b armyThirdX
    ldx.w $BFBF
    stx.b armyThirdY
    jsr.w SortArmyVertices
    lda.b armyEdgeAB
    sta.b armyEdgeFlags
    stz.b $83
    jsr.w DrawOtherArmyEdge
    ldx.w $BFAD
    stx.b armyCenterX
    ldx.w $BFAF
    stx.b armyCenterY
    ldx.w $BFBD
    stx.b armySecondX
    ldx.w $BFBF
    stx.b armySecondY
    lda.b armyEdgeBC
    sta.b armyEdgeFlags
    stz.b $83
    jsr.w DrawOtherArmyEdge
    ldx.w $BFBD
    stx.b armyCenterX
    ldx.w $BFBF
    stx.b armyCenterY
    ldx.w $BF9D
    stx.b armySecondX
    ldx.w $BF9F
    stx.b armySecondY
    lda.b armyEdgeCA
    sta.b armyEdgeFlags
    stz.b $83
    jsr.w DrawOtherArmyEdge
    stz.b $81
    sep #$20
    rts
DrawOtherArmyTriangleEnd:
.ENDS
