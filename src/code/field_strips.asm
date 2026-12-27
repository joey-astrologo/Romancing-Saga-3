; Stage 35 words at B928. Restore source X and Y for the
; cell-mask pass before queuing one horizontal strip.
.BANK 0 SLOT 0
.ORG $952E
.SECTION "CopyPrimaryTop" FORCE
CopyPrimaryTop:
    lda.w wMapWidth
    sta.b dpStreamStride
    rep #$20
    lda.w wMapLayerOne
    sta.b dpStreamSource
    lda.w wLayerNW
    sta.b dpStreamVram
    lda.w #$B928
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerLeft
    sta.b dpStreamX
    lda.w wLayerTop
    sta.b dpStreamY
    lda.w wLayerRingLeft
    sta.b dpStreamPhase
    jsr.w ReadFieldStripRow
    rep #$20
    lda.w #$B928
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerLeft
    sta.b dpStreamX
    lda.w wLayerTop
    sta.b dpStreamY
    jsr.w OverlayPrimaryRow
    jsr.w QueueFieldStripRow
    rts
CopyPrimaryTopEnd:
.ENDS

; Use SW as the row start and patch the same scratch buffer.
.BANK 0 SLOT 0
.ORG $9572
.SECTION "CopyPrimaryBottom" FORCE
CopyPrimaryBottom:
    lda.w wMapWidth
    sta.b dpStreamStride
    rep #$20
    lda.w wMapLayerOne
    sta.b dpStreamSource
    lda.w wLayerSW
    sta.b dpStreamVram
    lda.w #$B928
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerLowerColumn
    sta.b dpStreamX
    lda.w wLayerBottom
    sta.b dpStreamY
    lda.w wLayerRingLowerX
    sta.b dpStreamPhase
    jsr.w ReadFieldStripRow
    rep #$20
    lda.w #$B928
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerLowerColumn
    sta.b dpStreamX
    lda.w wLayerBottom
    sta.b dpStreamY
    jsr.w OverlayPrimaryRow
    jsr.w QueueFieldStripRow
    rts
CopyPrimaryBottomEnd:
.ENDS

; Read 31 words from NW into B9FA, patch and queue.
.BANK 0 SLOT 0
.ORG $95B6
.SECTION "CopyPrimaryLeft" FORCE
CopyPrimaryLeft:
    lda.w wMapWidth
    sta.b dpStreamStride
    lda.w wMapHeight
    sta.b dpStreamHeight
    rep #$20
    lda.w wMapLayerOne
    sta.b dpStreamSource
    lda.w wLayerNW
    sta.b dpStreamVram
    lda.w #$B9FA
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerLeft
    sta.b dpStreamX
    lda.w wLayerTop
    sta.b dpStreamY
    lda.w wLayerRingTop
    sta.b dpStreamPhase
    jsr.w ReadFieldStripColumn
    rep #$20
    lda.w #$B9FA
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerLeft
    sta.b dpStreamX
    lda.w wLayerTop
    sta.b dpStreamY
    jsr.w OverlayPrimaryColumn
    jsr.w QueueFieldStripColumn
    rts
CopyPrimaryLeftEnd:
.ENDS

; Use NE, including the row stored for that corner.
.BANK 0 SLOT 0
.ORG $95FF
.SECTION "CopyPrimaryRight" FORCE
CopyPrimaryRight:
    lda.w wMapWidth
    sta.b dpStreamStride
    lda.w wMapHeight
    sta.b dpStreamHeight
    rep #$20
    lda.w wMapLayerOne
    sta.b dpStreamSource
    lda.w wLayerNE
    sta.b dpStreamVram
    lda.w #$B9FA
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerRight
    sta.b dpStreamX
    lda.w wLayerRightRow
    sta.b dpStreamY
    lda.w wLayerRingRightY
    sta.b dpStreamPhase
    jsr.w ReadFieldStripColumn
    rep #$20
    lda.w #$B9FA
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerRight
    sta.b dpStreamX
    lda.w wLayerRightRow
    sta.b dpStreamY
    jsr.w OverlayPrimaryColumn
    jsr.w QueueFieldStripColumn
    rts
CopyPrimaryRightEnd:
.ENDS

; When NW has passed the split use the lower X and offset
; from the split address. Stage the row at B96E.
.BANK 0 SLOT 0
.ORG $9648
.SECTION "CopySecondaryTop" FORCE
CopySecondaryTop:
    lda.w wMapPlaneWidth
    sta.b dpStreamStride
    rep #$20
    lda.w wMapLayerTwo
    sta.b dpStreamSource
    lda.w wLayerNW2
    sta.b dpStreamVram
    lda.w #$B96E
    sta.b dpStreamBuffer
    sep #$20
    lda.w $0035
    beq CopySecondaryTopAt25
    lda.w wLayerTop2
    cmp.w $0035
    bcs CopySecondaryTopAt36
CopySecondaryTopAt25:
    lda.w wLayerLeft2
    sta.b dpStreamX
    lda.w wLayerTop2
    sta.b dpStreamY
    lda.w wLayerRingLeft2
    sta.b dpStreamPhase
    bra CopySecondaryTopAt6D
CopySecondaryTopAt36:
    lda.w wLayerTop2
    sec
    sbc.w $0035
    rep #$20
    pha
    lda.w wSplitNW
    and.w #$FC1F
    sta.b dpStreamVram
    pla
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w wSplitNW
    and.w #$03E0
    ora.b dpStreamVram
    sta.b dpStreamVram
    sep #$20
    lda.w wSplitRingLeft
    sta.b dpStreamPhase
    lda.w wSplitLeft
    sta.b dpStreamX
    lda.w wLayerTop2
    sta.b dpStreamY
CopySecondaryTopAt6D:
    jsr.w ReadFieldStripRow
    jsr.w QueueFieldStripRow
    rts
CopySecondaryTopEnd:
.ENDS

; Read the plane from SW into B96E.
.BANK 0 SLOT 0
.ORG $96BC
.SECTION "CopySecondaryBottom" FORCE
CopySecondaryBottom:
    lda.w wMapPlaneWidth
    sta.b dpStreamStride
    rep #$20
    lda.w wMapLayerTwo
    sta.b dpStreamSource
    lda.w wLayerSW2
    sta.b dpStreamVram
    lda.w #$B96E
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerLowerColumn2
    sta.b dpStreamX
    lda.w wLayerBottom2
    sta.b dpStreamY
    lda.w wLayerRingLowerX2
    sta.b dpStreamPhase
    jsr.w ReadFieldStripRow
    jsr.w QueueFieldStripRow
    rts
CopySecondaryBottomEnd:
.ENDS

; Transfer the NW column through BA38.
.BANK 0 SLOT 0
.ORG $96EA
.SECTION "CopySecondaryLeft" FORCE
CopySecondaryLeft:
    lda.w wMapPlaneWidth
    sta.b dpStreamStride
    lda.w wMapPlaneHeight
    sta.b dpStreamHeight
    rep #$20
    lda.w wMapLayerTwo
    sta.b dpStreamSource
    lda.w wLayerNW2
    sta.b dpStreamVram
    lda.w #$BA38
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerLeft2
    sta.b dpStreamX
    lda.w wLayerTop2
    sta.b dpStreamY
    lda.w wLayerRingTop2
    sta.b dpStreamPhase
    jsr.w ReadFieldStripColumn
    jsr.w QueueFieldStripColumn
    rts
CopySecondaryLeftEnd:
.ENDS

; Transfer the NE column through BA38.
.BANK 0 SLOT 0
.ORG $971D
.SECTION "CopySecondaryRight" FORCE
CopySecondaryRight:
    lda.w wMapPlaneWidth
    sta.b dpStreamStride
    lda.w wMapPlaneHeight
    sta.b dpStreamHeight
    rep #$20
    lda.w wMapLayerTwo
    sta.b dpStreamSource
    lda.w wLayerNE2
    sta.b dpStreamVram
    lda.w #$BA38
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerRight2
    sta.b dpStreamX
    lda.w wLayerRightRow2
    sta.b dpStreamY
    lda.w wLayerRingRightY2
    sta.b dpStreamPhase
    jsr.w ReadFieldStripColumn
    jsr.w QueueFieldStripColumn
    rts
CopySecondaryRightEnd:
.ENDS

; Transfer a BG3 row from NW through B9B4.
.BANK 0 SLOT 0
.ORG $9750
.SECTION "CopyThirdTop" FORCE
CopyThirdTop:
    lda.w wMapThirdWidth
    sta.b dpStreamStride
    rep #$20
    lda.w wMapLayerThree
    sta.b dpStreamSource
    lda.w wLayerNW3
    sta.b dpStreamVram
    lda.w #$B9B4
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerLeft3
    sta.b dpStreamX
    lda.w wLayerTop3
    sta.b dpStreamY
    lda.w wLayerRingLeft3
    sta.b dpStreamPhase
    jsr.w ReadFieldStripRow
    jsr.w QueueFieldStripRow
    rts
CopyThirdTopEnd:
.ENDS

; Transfer a BG3 row from SW through B9B4.
.BANK 0 SLOT 0
.ORG $977E
.SECTION "CopyThirdBottom" FORCE
CopyThirdBottom:
    lda.w wMapThirdWidth
    sta.b dpStreamStride
    rep #$20
    lda.w wMapLayerThree
    sta.b dpStreamSource
    lda.w wLayerSW3
    sta.b dpStreamVram
    lda.w #$B9B4
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerLowerColumn3
    sta.b dpStreamX
    lda.w wLayerBottom3
    sta.b dpStreamY
    lda.w wLayerRingLowerX3
    sta.b dpStreamPhase
    jsr.w ReadFieldStripRow
    jsr.w QueueFieldStripRow
    rts
CopyThirdBottomEnd:
.ENDS

; Stage the BG3 left edge at BA76.
.BANK 0 SLOT 0
.ORG $97AC
.SECTION "CopyThirdLeft" FORCE
CopyThirdLeft:
    lda.w wMapThirdWidth
    sta.b dpStreamStride
    lda.w wMapThirdHeight
    sta.b dpStreamHeight
    rep #$20
    lda.w wMapLayerThree
    sta.b dpStreamSource
    lda.w wLayerNW3
    sta.b dpStreamVram
    lda.w #$BA76
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerLeft3
    sta.b dpStreamX
    lda.w wLayerTop3
    sta.b dpStreamY
    lda.w wLayerRingTop3
    sta.b dpStreamPhase
    jsr.w ReadFieldStripColumn
    jsr.w QueueFieldStripColumn
    rts
CopyThirdLeftEnd:
.ENDS

; Stage the BG3 right edge at BA76.
.BANK 0 SLOT 0
.ORG $97DF
.SECTION "CopyThirdRight" FORCE
CopyThirdRight:
    lda.w wMapThirdWidth
    sta.b dpStreamStride
    lda.w wMapThirdHeight
    sta.b dpStreamHeight
    rep #$20
    lda.w wMapLayerThree
    sta.b dpStreamSource
    lda.w wLayerNE3
    sta.b dpStreamVram
    lda.w #$BA76
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerRight3
    sta.b dpStreamX
    lda.w wLayerRightRow3
    sta.b dpStreamY
    lda.w wLayerRingRightY3
    sta.b dpStreamPhase
    jsr.w ReadFieldStripColumn
    jsr.w QueueFieldStripColumn
    rts
CopyThirdRightEnd:
.ENDS

; Use WRMPYA/B for width times Y. Double the cell index
; for the 7F word array. Wrap within the same source row.
; The Y scratch byte becomes the 35-word counter.
.BANK 0 SLOT 0
.ORG $9812
.SECTION "ReadFieldStripRow" FORCE
ReadFieldStripRow:
    lda.b dpStreamStride
    sta.l WRMPYA
    lda.b dpStreamY
    sta.l WRMPYB
    rep #$20
    lda.b dpStreamX
    and.w #$00FF
    clc
    adc.l RDMPYL
    asl a
    tay
    sep #$20
    lda.b #$7F
    sta.b dpStreamBank
    lda.b #$23
    sta.b dpStreamY
    ldx.b dpStreamBuffer
ReadFieldStripRowLoop26:
    rep #$20
    lda [dpStreamSource],y
    sta.w $0000,x
    sep #$20
    inx
    inx
    iny
    iny
    inc.b dpStreamX
    lda.b dpStreamStride
    cmp.b dpStreamX
    bne ReadFieldStripRowAt4C
    stz.b dpStreamX
    rep #$20
    and.w #$00FF
    asl a
    sta.b dpStreamWrap
    tya
    sec
    sbc.b dpStreamWrap
    tay
    sep #$20
ReadFieldStripRowAt4C:
    dec.b dpStreamY
    bne ReadFieldStripRowLoop26
    rts
ReadFieldStripRowEnd:
.ENDS

; Convert width to byte stride and fetch 31 words. At the
; height boundary restart at offset 2*X.
.BANK 0 SLOT 0
.ORG $9863
.SECTION "ReadFieldStripColumn" FORCE
ReadFieldStripColumn:
    stz.b dpStreamStrideHi
    lda.b dpStreamStride
    sta.l WRMPYA
    lda.b dpStreamY
    sta.l WRMPYB
    rep #$20
    lda.b dpStreamX
    and.w #$00FF
    clc
    adc.l RDMPYL
    asl a
    tay
    asl.b dpStreamStride
    sep #$20
    lda.b #$7F
    sta.b dpStreamBank
    lda.b #$1F
    sta.b dpStreamCount
    ldx.b dpStreamBuffer
ReadFieldStripColumnLoop2A:
    rep #$20
    lda [dpStreamSource],y
    sta.w $0000,x
    tya
    clc
    adc.b dpStreamStride
    tay
    sep #$20
    inx
    inx
    inc.b dpStreamY
    lda.b dpStreamHeight
    cmp.b dpStreamY
    bne ReadFieldStripColumnAt4F
    stz.b dpStreamY
    lda.b dpStreamX
    rep #$20
    and.w #$00FF
    asl a
    tay
    sep #$20
ReadFieldStripColumnAt4F:
    dec.b dpStreamCount
    bne ReadFieldStripColumnLoop2A
    rts
ReadFieldStripColumnEnd:
.ENDS

; Split 70 bytes between pages using two six-byte commands.
; Mode 3 at 5800 and above redirects the second transfer
; to the starting address and shortens it to two bytes.
.BANK 0 SLOT 0
.ORG $98B7
.SECTION "QueueFieldStripRow" FORCE
QueueFieldStripRow:
    lda.b dpStreamPhase
    cmp.b #$1E
    bcs QueueFieldStripThree
    ldx.b dpQueue1400Cursor
    rep #$20
    lda.b dpStreamBuffer
    sta.b $03,x
    lda.b dpStreamVram
    sta.b $01,x
    and.w #$FFE0
    eor.w #$0400
    sta.b $07,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    sta.b $0B,x
    lda.b #$20
    sec
    sbc.b dpStreamPhase
    asl a
    sta.b $00,x
    sta.b dpStreamFirstBytes
    lda.b #$46
    sec
    sbc.b dpStreamFirstBytes
    sta.b $06,x
    stz.b $0C,x
    lda.b dpStreamFirstBytes
    rep #$20
    and.w #$00FF
    clc
    adc.b dpStreamBuffer
    sta.b $09,x
    txa
    clc
    adc.w #$000C
    sta.b dpQueue1400Cursor
    sep #$20
    lda.w wMapMode
    cmp.b #$03
    bne QueueFieldStripRowAt66
    rep #$20
    lda.b dpStreamVram
    cmp.w #$5800
    bcc QueueFieldStripRowAt64
    lda.b $01,x
    sta.b $07,x
    sep #$20
    lda.b #$02
    sta.b $06,x
QueueFieldStripRowAt64:
    sep #$20
QueueFieldStripRowAt66:
    rts
QueueFieldStripRowEnd:
.ENDS

; At columns 30 or 31, sandwich a full middle screen between
; two tails on the starting screen.
.BANK 0 SLOT 0
.ORG $991E
.SECTION "QueueFieldStripThree" FORCE
QueueFieldStripThree:
    ldx.b dpQueue1400Cursor
    rep #$20
    lda.b dpStreamBuffer
    sta.b $03,x
    lda.b dpStreamVram
    sta.b $01,x
    and.w #$FFE0
    sta.b $0D,x
    eor.w #$0400
    sta.b $07,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    sta.b $0B,x
    sta.b $11,x
    lda.b #$20
    sec
    sbc.b dpStreamPhase
    asl a
    sta.b $00,x
    sta.b dpStreamFirstBytes
    lda.b #$06
    sec
    sbc.b dpStreamFirstBytes
    sta.b $0C,x
    lda.b #$40
    sta.b $06,x
    stz.b $12,x
    lda.b dpStreamFirstBytes
    rep #$20
    and.w #$00FF
    clc
    adc.b dpStreamBuffer
    sta.b $09,x
    clc
    adc.w #$0040
    sta.b $0F,x
    txa
    clc
    adc.w #$0012
    sta.b dpQueue1400Cursor
    sep #$20
    rts
QueueFieldStripThreeEnd:
.ENDS

; Mode 81 steps by 32 VRAM words. At rows 0 and 1 the
; single command writes to the end, including a spare word at 0.
.BANK 0 SLOT 0
.ORG $9971
.SECTION "QueueFieldStripColumn" FORCE
QueueFieldStripColumn:
    lda.b dpStreamPhase
    cmp.b #$02
    bcs QueueWrappedFieldColumn
    ldx.b dpQueue0100Cursor
    lda.b #$81
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.b dpStreamBuffer
    sta.b $03,x
    lda.b dpStreamVram
    sta.b $01,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    lda.b #$20
    sec
    sbc.b dpStreamPhase
    asl a
    sta.b $06,x
    stz.b $07,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    rts
QueueFieldStripColumnEnd:
.ENDS

; Clear the VRAM row bits for the second command. The two
; lengths total 62 bytes.
.BANK 0 SLOT 0
.ORG $99A5
.SECTION "QueueWrappedFieldColumn" FORCE
QueueWrappedFieldColumn:
    ldx.b dpQueue0100Cursor
    lda.b #$81
    sta.b $00,x
    sta.b $08,x
    stz.b $10,x
    rep #$20
    lda.b dpStreamBuffer
    sta.b $03,x
    lda.b dpStreamVram
    sta.b $01,x
    and.w #$FC1F
    sta.b $09,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    sta.b $0D,x
    lda.b #$20
    sec
    sbc.b dpStreamPhase
    asl a
    sta.b $06,x
    sta.b dpStreamFirstBytes
    lda.b #$3E
    sec
    sbc.b dpStreamFirstBytes
    sta.b $0E,x
    stz.b $07,x
    stz.b $0F,x
    lda.b dpStreamFirstBytes
    rep #$20
    and.w #$00FF
    clc
    adc.b dpStreamBuffer
    sta.b $0B,x
    txa
    clc
    adc.w #$0010
    sta.b dpQueue0100Cursor
    sep #$20
    rts
QueueWrappedFieldColumnEnd:
.ENDS

; Compare the two plane bits in the cell map against D990
; after successive XORs. Replace unmatched words with an
; 8 by 8 pattern from CB9F plus 128 bytes per plane.
.BANK 0 SLOT 0
.ORG $99F1
.SECTION "OverlayPrimaryRow" FORCE
OverlayPrimaryRow:
    lda.w wMapLayerGate
    bne OverlayPrimaryRowAt08
    jmp.w OverlayPrimaryRowAt8C
OverlayPrimaryRowAt08:
    lda.w wMapWidth
    sta.l WRMPYA
    lda.b dpStreamY
    sta.l WRMPYB
    rep #$20
    lda.b dpStreamX
    and.w #$00FF
    clc
    adc.l RDMPYL
    tay
    sep #$20
    lda.b #$23
    sta.b dpStreamCount
    ldx.b dpStreamBuffer
OverlayPrimaryRowLoop2A:
    lda [dpMapCells],y
    and.b #$30
    cmp.w wMapLayerBits
    beq OverlayPrimaryRowAt70
    eor.b #$10
    cmp.w wMapLayerBits
    beq OverlayPrimaryRowAt70
    eor.b #$20
    cmp.w wMapLayerBits
    beq OverlayPrimaryRowAt70
    lda.b dpStreamX
    and.b #$07
    sta.b dpStreamSource
    lda.b dpStreamY
    and.b #$07
    asl a
    asl a
    asl a
    ora.b dpStreamSource
    rep #$20
    and.w #$00FF
    asl a
    sta.b dpStreamSource
    lda [dpMapCells],y
    and.w #$0030
    asl a
    asl a
    asl a
    clc
    adc.b dpStreamSource
    clc
    adc.w #$CB9F
    sta.b dpStreamSource
    lda (dpStreamSource)
    sta.w $0000,x
    sep #$20
OverlayPrimaryRowAt70:
    inx
    inx
    iny
    inc.b dpStreamX
    lda.w wMapWidth
    cmp.b dpStreamX
    bne OverlayPrimaryRowAt88
    stz.b dpStreamX
    rep #$20
    tya
    sec
    sbc.w wMapWidth
    tay
    sep #$20
OverlayPrimaryRowAt88:
    dec.b dpStreamCount
    bne OverlayPrimaryRowLoop2A
OverlayPrimaryRowAt8C:
    rts
OverlayPrimaryRowEnd:
.ENDS

; Apply the same comparisons with vertical source wrap.
.BANK 0 SLOT 0
.ORG $9A7E
.SECTION "OverlayPrimaryColumn" FORCE
OverlayPrimaryColumn:
    lda.w wMapLayerGate
    beq OverlayPrimaryRowAt8C
    lda.w wMapWidth
    sta.l WRMPYA
    lda.b dpStreamY
    sta.l WRMPYB
    rep #$20
    lda.b dpStreamX
    and.w #$00FF
    clc
    adc.l RDMPYL
    tay
    sep #$20
    lda.b #$1F
    sta.b dpStreamCount
    ldx.b dpStreamBuffer
OverlayPrimaryColumnLoop27:
    lda [dpMapCells],y
    and.b #$30
    cmp.w wMapLayerBits
    beq OverlayPrimaryColumnAt6D
    eor.b #$10
    cmp.w wMapLayerBits
    beq OverlayPrimaryColumnAt6D
    eor.b #$20
    cmp.w wMapLayerBits
    beq OverlayPrimaryColumnAt6D
    lda.b dpStreamX
    and.b #$07
    sta.b dpStreamSource
    lda.b dpStreamY
    and.b #$07
    asl a
    asl a
    asl a
    ora.b dpStreamSource
    rep #$20
    and.w #$00FF
    asl a
    sta.b dpStreamSource
    lda [dpMapCells],y
    and.w #$0030
    asl a
    asl a
    asl a
    clc
    adc.b dpStreamSource
    clc
    adc.w #$CB9F
    sta.b dpStreamSource
    lda (dpStreamSource)
    sta.w $0000,x
    sep #$20
OverlayPrimaryColumnAt6D:
    rep #$20
    tya
    clc
    adc.w wMapWidth
    tay
    sep #$20
    inx
    inx
    inc.b dpStreamY
    lda.w wMapHeight
    cmp.b dpStreamY
    bne OverlayPrimaryColumnAt8E
    stz.b dpStreamY
    lda.b dpStreamX
    rep #$20
    and.w #$00FF
    tay
    sep #$20
OverlayPrimaryColumnAt8E:
    dec.b dpStreamCount
    bne OverlayPrimaryColumnLoop27
    rts
OverlayPrimaryColumnEnd:
.ENDS

; Limit the first segment to split minus top. Skip nonpositive.
.BANK 0 SLOT 0
.ORG $9B11
.SECTION "CopyUpperRightEdge" FORCE
CopyUpperRightEdge:
    lda.w wMapPlaneWidth
    sta.b dpStreamStride
    lda.w wMapPlaneHeight
    sta.b dpStreamHeight
    rep #$20
    lda.w wMapLayerTwo
    sta.b dpStreamSource
    lda.w wLayerNE2
    sta.b dpStreamVram
    lda.w #$BA38
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerRight2
    sta.b dpStreamX
    lda.w wLayerRightRow2
    sta.b dpStreamY
    lda.b dpScrollSplitRow
    sec
    sbc.w wLayerTop2
    sta.b dpStreamPhase
    bmi CopyUpperRightEdgeAt39
    beq CopyUpperRightEdgeAt39
    jsr.w ReadPartialColumn
    jsr.w QueuePartialColumn
CopyUpperRightEdgeAt39:
    rts
CopyUpperRightEdgeEnd:
.ENDS

; Above the split, advance the staging offset and shorten
; the count. Below it, advance VRAM within its page.
.BANK 0 SLOT 0
.ORG $9B4B
.SECTION "CopyLowerRightEdge" FORCE
CopyLowerRightEdge:
    lda.w wMapPlaneWidth
    sta.b dpStreamStride
    lda.w wMapPlaneHeight
    sta.b dpStreamHeight
    rep #$20
    lda.w wMapLayerTwo
    sta.b dpStreamSource
    sep #$20
    lda.w wLayerRightRow2
    sec
    sbc.b dpScrollSplitRow
    bcs CopyLowerRightEdgeAt46
    eor.b #$FF
    inc a
    sta.b dpStreamY
    lda.b #$1F
    sec
    sbc.b dpStreamY
    sta.b dpStreamPhase
    rep #$20
    lda.b dpStreamY
    and.w #$00FF
    asl a
    clc
    adc.w #$BA38
    sta.b dpStreamBuffer
    lda.w wSplitNE
    sta.b dpStreamVram
    sep #$20
    lda.w wLayerRightRow2
    clc
    adc.b dpStreamY
    sta.b dpStreamY
    bra CopyLowerRightEdgeAt77
CopyLowerRightEdgeAt46:
    sta.b dpStreamY
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    pha
    lda.w wSplitNE
    and.w #$5C00
    sta.b dpStreamVram
    pla
    clc
    adc.w wSplitNE
    and.w #$03FF
    ora.b dpStreamVram
    sta.b dpStreamVram
    lda.w #$BA38
    sta.b dpStreamBuffer
    sep #$20
    lda.b #$1F
    sta.b dpStreamPhase
    lda.w wLayerRightRow2
    sta.b dpStreamY
CopyLowerRightEdgeAt77:
    lda.w wSplitRight
    sta.b dpStreamX
    jsr.w ReadPartialColumn
    jsr.w QueuePartialColumn
    rts
CopyLowerRightEdgeEnd:
.ENDS

; Restrict the left column to the positive upper span.
.BANK 0 SLOT 0
.ORG $9BCE
.SECTION "CopyUpperLeftEdge" FORCE
CopyUpperLeftEdge:
    lda.w wMapPlaneWidth
    sta.b dpStreamStride
    lda.w wMapPlaneHeight
    sta.b dpStreamHeight
    rep #$20
    lda.w wMapLayerTwo
    sta.b dpStreamSource
    lda.w wLayerNW2
    sta.b dpStreamVram
    lda.w #$BA38
    sta.b dpStreamBuffer
    sep #$20
    lda.w wLayerLeft2
    sta.b dpStreamX
    lda.w wLayerTop2
    sta.b dpStreamY
    lda.b dpScrollSplitRow
    sec
    sbc.w wLayerTop2
    sta.b dpStreamPhase
    bmi CopyUpperLeftEdgeAt39
    beq CopyUpperLeftEdgeAt39
    jsr.w ReadPartialColumn
    jsr.w QueuePartialColumn
CopyUpperLeftEdgeAt39:
    rts
CopyUpperLeftEdgeEnd:
.ENDS

; Use the split NW address and independent lower left column.
.BANK 0 SLOT 0
.ORG $9C08
.SECTION "CopyLowerLeftEdge" FORCE
CopyLowerLeftEdge:
    lda.w wMapPlaneWidth
    sta.b dpStreamStride
    lda.w wMapPlaneHeight
    sta.b dpStreamHeight
    rep #$20
    lda.w wMapLayerTwo
    sta.b dpStreamSource
    sep #$20
    lda.w wLayerTop2
    sec
    sbc.b dpScrollSplitRow
    bcs CopyLowerLeftEdgeAt46
    eor.b #$FF
    inc a
    sta.b dpStreamY
    lda.b #$1F
    sec
    sbc.b dpStreamY
    sta.b dpStreamPhase
    rep #$20
    lda.b dpStreamY
    and.w #$00FF
    asl a
    clc
    adc.w #$BA38
    sta.b dpStreamBuffer
    lda.w wSplitNW
    sta.b dpStreamVram
    sep #$20
    lda.w wLayerRightRow2
    clc
    adc.b dpStreamY
    sta.b dpStreamY
    bra CopyLowerLeftEdgeAt77
CopyLowerLeftEdgeAt46:
    sta.b dpStreamY
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    pha
    lda.w wSplitNW
    and.w #$5C00
    sta.b dpStreamVram
    pla
    clc
    adc.w wSplitNW
    and.w #$03FF
    ora.b dpStreamVram
    sta.b dpStreamVram
    lda.w #$BA38
    sta.b dpStreamBuffer
    sep #$20
    lda.b #$1F
    sta.b dpStreamPhase
    lda.w wLayerRightRow2
    sta.b dpStreamY
CopyLowerLeftEdgeAt77:
    lda.w wSplitLeft
    sta.b dpStreamX
    jsr.w ReadPartialColumn
    jsr.w QueuePartialColumn
    rts
CopyLowerLeftEdgeEnd:
.ENDS

; As for the full strip, with the height to copy in 9E.
.BANK 0 SLOT 0
.ORG $9C8B
.SECTION "ReadPartialColumn" FORCE
ReadPartialColumn:
    stz.b dpStreamStrideHi
    lda.b dpStreamStride
    sta.l WRMPYA
    lda.b dpStreamY
    sta.l WRMPYB
    rep #$20
    lda.b dpStreamX
    and.w #$00FF
    clc
    adc.l RDMPYL
    asl a
    tay
    asl.b dpStreamStride
    sep #$20
    lda.b #$7F
    sta.b dpStreamBank
    lda.b dpStreamPhase
    sta.b dpStreamCount
    ldx.b dpStreamBuffer
ReadPartialColumnLoop2A:
    rep #$20
    lda [dpStreamSource],y
    sta.w $0000,x
    tya
    clc
    adc.b dpStreamStride
    tay
    sep #$20
    inx
    inx
    inc.b dpStreamY
    lda.b dpStreamHeight
    cmp.b dpStreamY
    bne ReadPartialColumnAt4F
    stz.b dpStreamY
    lda.b dpStreamX
    rep #$20
    and.w #$00FF
    asl a
    tay
    sep #$20
ReadPartialColumnAt4F:
    dec.b dpStreamCount
    bne ReadPartialColumnLoop2A
    rts
ReadPartialColumnLoop54:
    rts
ReadPartialColumnEnd:
.ENDS

; Recover destination row from bits 5..9. Split the requested
; count at 32 and append a second mode 81 command only if needed.
.BANK 0 SLOT 0
.ORG $9CE0
.SECTION "QueuePartialColumn" FORCE
QueuePartialColumn:
    lda.b dpStreamPhase
    bmi ReadPartialColumnLoop54
    sta.b dpStreamHead
    stz.b dpStreamTail
    rep #$20
    lda.b dpStreamVram
    and.w #$03E0
    asl a
    asl a
    asl a
    xba
    sep #$20
    sta.b dpStreamHeight
    clc
    adc.b dpStreamPhase
    cmp.b #$21
    bcc QueuePartialColumnAt2C
    lda.b #$20
    sec
    sbc.b dpStreamHeight
    sta.b dpStreamHead
    lda.b dpStreamPhase
    sec
    sbc.b dpStreamHead
    sta.b dpStreamTail
QueuePartialColumnAt2C:
    ldx.b dpQueue0100Cursor
    lda.b #$81
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.b dpStreamBuffer
    sta.b $03,x
    lda.b dpStreamVram
    sta.b $01,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    lda.b dpStreamHead
    asl a
    sta.b $06,x
    stz.b $07,x
    lda.b dpStreamTail
    bne QueuePartialColumnAt5B
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    rts
QueuePartialColumnAt5B:
    lda.b #$81
    sta.b $08,x
    stz.b $10,x
    rep #$20
    lda.b dpStreamHead
    and.w #$00FF
    asl a
    clc
    adc.b dpStreamBuffer
    sta.b $0B,x
    lda.b dpStreamVram
    and.w #$FC1F
    sta.b $09,x
    sep #$20
    lda.b #$7E
    sta.b $0D,x
    lda.b dpStreamTail
    asl a
    sta.b $0E,x
    stz.b $0F,x
    rep #$20
    txa
    clc
    adc.w #$0010
    sta.b dpQueue0100Cursor
    sep #$20
    rts
QueuePartialColumnEnd:
.ENDS
