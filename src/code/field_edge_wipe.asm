; Set up alternate line descriptors and pivot one endpoint
; from the lower left across the top to the lower right.
; Restore both masks and disable the window on exit.
.BANK 63 SLOT 0
.ORG $BFE4
.SECTION "WipeFieldEdge" FORCE
WipeFieldEdge:
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    jsl.l WaitForVBlank
    lda.b #$03
    sta.l W34SEL
    lda.b #$17
    sta.l TMW
    sta.l TSW
    lda.b #$00
    sta.l WH0
    lda.b #$FF
    sta.l WH1
    lda.b #$00
    sta.w wPolyX1
    lda.b #$DF
    sta.w wPolyY1
    lda.b #$7C
    sta.w wPolyX2
    lda.b #$DF
    sta.w wPolyY2
    lda.b #$E4
    sta.w wWordLineTable
    lda.b #$25
    sta.w $C826
    lda.b #$C4
    sta.w $C827
    lda.b #$FC
    sta.w $C828
    lda.b #$ED
    sta.w $C829
    lda.b #$C4
    sta.w $C82A
    stz.w $C82B
    lda.b #$E4
    sta.w wWordLineOther
    lda.b #$25
    sta.w $C82E
    lda.b #$C4
    sta.w $C82F
    lda.b #$FC
    sta.w $C830
    lda.b #$ED
    sta.w $C831
    lda.b #$C4
    sta.w $C832
    stz.w $C833
    rep #$20
    ldx.w #$C425
    ldy.w #$C427
    lda.w #$FF00
    sta.w wWordScanlines
    lda.w #$01BD
    phb
    mvn $7E,$7E
    plb
    rep #$20
    stz.w wPolyBuffer
    sep #$20
WipeFieldEdgeLoopA7:
    jsl.l RunFieldFrameLong
    jsr.w DrawFieldEdge
    lda.w wPolyY1
    sec
    sbc.b #$08
    sta.w wPolyY1
    bcs WipeFieldEdgeLoopA7
    stz.w wPolyY1
WipeFieldEdgeLoopBC:
    jsl.l RunFieldFrameLong
    jsr.w DrawFieldEdge
    lda.w wPolyX1
    clc
    adc.b #$06
    sta.w wPolyX1
    bcc WipeFieldEdgeLoopBC
    lda.b #$FE
    sta.w wPolyX1
WipeFieldEdgeLoopD3:
    jsl.l RunFieldFrameLong
    jsr.w DrawFieldEdge
    lda.w wPolyY1
    clc
    adc.b #$08
    sta.w wPolyY1
    cmp.b #$DF
    bcc WipeFieldEdgeLoopD3
    lda.b #$DF
    sta.w wPolyY1
    jsl.l HideThirdPlaneLong
    jsl.l WaitForVBlank
    lda.b #$00
    sta.l W34SEL
    lda.b #$17
    sta.l TMW
    lda.b #$00
    sta.l TSW
    lda.b #$01
    sta.l WH0
    lda.b #$00
    sta.l WH1
    lda.b #$17
    sta.l TM
    sta.l TS
    sta.w wMainLayers
    sta.w wSubLayers
    lda.b #$00
    sta.l CGWSEL
    sta.w wColorWindow
    rtl
WipeFieldEdgeEnd:
.ENDS

; Toggle buffers at C425 and C625. Trace the edge, then
; correct leading FE entries if the endpoint is at X zero.
; Select channel one or zero for the next frame.
.BANK 63 SLOT 0
.ORG $C110
.SECTION "DrawFieldEdge" FORCE
DrawFieldEdge:
    rep #$20
    lda.w wPolyBuffer
    eor.w #$0200
    sta.w wPolyBuffer
    clc
    adc.w #$C425
    tax
    tay
    iny
    iny
    lda.w #$FFFE
    sta.w $0000,x
    lda.w #$01BD
    phb
    mvn $7E,$7E
    plb
    rep #$20
    lda.w wPolyX1
    sta.b dpEdgeStart
    lda.w wPolyX2
    sta.b dpEdgeEnd
    sep #$20
    jsl.l TraceFieldEdgeLong
    lda.w wPolyX1
    bne DrawFieldEdgeAt58
    rep #$20
    lda.w wPolyBuffer
    clc
    adc.w #$C425
    tax
    sep #$20
    lda.b #$E0
    sta.b $8D
DrawFieldEdgeLoop48:
    lda.w $0000,x
    cmp.b #$FE
    bne DrawFieldEdgeAt58
    stz.w $0000,x
    inx
    inx
    dec.b $8D
    bne DrawFieldEdgeLoop48
DrawFieldEdgeAt58:
    lda.w wPolyBufferHigh
    bne DrawFieldEdgeAt9C
    rep #$20
    lda.w wPolyBuffer
    clc
    adc.w #$C425
    sta.w $C826
    clc
    adc.w #$00C8
    sta.w $C829
    sep #$20
    lda.b #$02
    trb.b dpPendingHdma
    lda.b #$41
    sta.l $004310
    lda.b #$26
    sta.l $004311
    rep #$20
    lda.w #$C825
    sta.l $004312
    sep #$20
    lda.b #$7E
    sta.l $004314
    sta.l $004317
    lda.b #$02
    tsb.b dpPendingHdma
    rts
DrawFieldEdgeAt9C:
    rep #$20
    lda.w wPolyBuffer
    clc
    adc.w #$C425
    sta.w $C82E
    clc
    adc.w #$00C8
    sta.w $C831
    sep #$20
    lda.b #$01
    trb.b dpPendingHdma
    lda.b #$41
    sta.l DMAP0
    lda.b #$26
    sta.l BBAD0
    rep #$20
    lda.w #$C82D
    sta.l A1TL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    sta.l DASB0
    lda.b #$01
    tsb.b dpPendingHdma
    rts
DrawFieldEdgeEnd:
.ENDS
