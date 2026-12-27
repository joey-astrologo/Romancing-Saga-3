; Fifteen characters wide starting at tile (1,18).
.BANK 3 SLOT 0
.ORG $18DE
.SECTION "OpenBottomArmyPanel" FORCE
OpenBottomArmyPanel:
    lda.b #$0F
    sta.b armyTextLength
    lda.b #$01
    sta.b armyTextColumn
    sta.b armyTextX
    lda.b #$12
    sta.b armyTextRow
    sta.b armyTextY
    bra SetArmyPanelBackdrop
OpenBottomArmyPanelEnd:
.ENDS

; Eight characters wide at row five with BG3 shifted up.
.BANK 3 SLOT 0
.ORG $18F0
.SECTION "OpenTallArmyPanel" FORCE
OpenTallArmyPanel:
    lda.b #$08
    sta.b armyTextLength
    lda.b #$05
    sta.b armyTextRow
    sta.b armyTextY
    ldx.w $0014
    stx.w $0036
    ldx.w #$FFF8
    stx.w $0014
    bra OpenArmyPanelAt16
OpenTallArmyPanelEnd:
.ENDS

; Eight characters wide at row three by default.
.BANK 3 SLOT 0
.ORG $1908
.SECTION "OpenArmyPanel" FORCE
OpenArmyPanel:
    lda.b #$08
    sta.b armyTextLength
SetArmyWindowRow:
    lda.b #$03
    sta.b armyTextRow
    sta.b armyTextY
    ldx.w $0014
    stx.w $0036
    ldx.w #$0000
    stx.w $0014
OpenArmyPanelAt16:
    lda.b #$08
    sta.b armyTextColumn
    sta.b armyTextX
OpenArmyPanelEnd:
.ENDS

; Hide the layer and prepare fixed color math. Height is
; sixteen scanlines per row including one extra row.
.BANK 3 SLOT 0
.ORG $1924
.SECTION "SetArmyPanelBackdrop" FORCE
SetArmyPanelBackdrop:
    lda.b #$04
    trb.w $0022
    jsr.w WaitStrategyFrame
    lda.b #$00
    sta.w $0019
    lda.b #$32
    sta.w $001B
    lda.b #$20
    sta.w $0026
    lda.b #$43
    sta.w $0027
    lda.b #$00
    sta.b $31
    xba
    lda.w $0092
    inc a
    rep #$20
    asl a
    asl a
    asl a
    asl a
    sta.b $30
    sep #$20
    lda.b #$00
    xba
    lda.b armyTextRow
    dec a
    rep #$20
    asl a
    asl a
    asl a
    asl a
    tax
    stx.b $34
    sep #$20
    lda.b #$08
    trb.w $0042
    lda.w $0092
    cmp.b #$04
    bcs SetArmyPanelGradient
    lda.b armyTextLength
    cmp.b #$09
    bcs SetArmyPanelGradient
    jsr.w MaskArmyPanelRows
    jsr.w WaitStrategyFrame
SetArmyPanelBackdropEnd:
.ENDS

; Channel two writes fixed colors in two 112-line spans.
; Mirror the ramp at the lower edge unless a tail is requested.
.BANK 3 SLOT 0
.ORG $197C
.SECTION "SetArmyPanelGradient" FORCE
SetArmyPanelGradient:
    lda.b #$40
    sta.l DMAP2
    lda.b #$32
    sta.l BBAD2
    rep #$20
    lda.w #$108D
    sta.l A1TL2
    lda.w #$10E2
    sta.w $108E
    lda.w #$1152
    sta.w $1091
    sep #$20
    lda.b #$7F
    sta.l A1B2
    sta.l DASB2
    lda.b #$F0
    sta.w $108D
    lda.b #$F0
    sta.w $1090
    stz.w $1093
    ldx.w #$0000
    lda.w $0028
SetArmyPanelGradientLoop40:
    sta.w wArmyPanelColors,x
    sta.w $111A,x
    sta.w $1152,x
    sta.w $118A,x
    inx
    cpx.w #$0038
    bcc SetArmyPanelGradientLoop40
    rep #$20
    lda.b $34
    lsr a
    tax
    clc
    adc.b $30
    tay
    sty.b $36
    sep #$20
    lda.w $0028
    cmp.b #$30
    bne SetArmyPanelGradientAt73
    lda.b #$0F
    sta.b $32
    lda.w $0028
    sec
    sbc.b #$0F
    bra SetArmyPanelGradientAt7D
SetArmyPanelGradientAt73:
    lda.b #$1E
    sta.b $32
    lda.w $0028
    sec
    sbc.b #$1E
SetArmyPanelGradientAt7D:
    sta.w wArmyPanelColors,x
    lda.w $0093
    cmp.b #$01
    bcs SetArmyPanelGradientAt8D
    lda.w wArmyPanelColors,x
    sta.w wArmyPanelColors,y
SetArmyPanelGradientAt8D:
    lda.w wArmyPanelColors,x
    inc a
    inx
    dey
    dec.b $32
    bne SetArmyPanelGradientAt7D
    lda.b #$E0
    sta.w wArmyPanelColors
SetArmyPanelGradientEnd:
.ENDS

; Channel one drives horizontal bounds. Default 80..7F
; closes the window outside the panel.
.BANK 3 SLOT 0
.ORG $1A18
.SECTION "SetArmyPanelWindow" FORCE
SetArmyPanelWindow:
    lda.b #$41
    sta.l $004310
    lda.b #$26
    sta.l $004311
    rep #$20
    lda.w #$0E78
    sta.l $004312
    lda.w #$0ECD
    sta.w $0E79
    lda.w #$0FAD
    sta.w $0E7C
    sep #$20
    lda.b #$7F
    sta.l $004314
    sta.l $004317
    lda.b #$F0
    sta.w wArmyPanelHdma
    lda.b #$F0
    sta.w $0E7B
    stz.w $0E7E
    rep #$20
    ldx.w #$0000
    lda.w #$7F80
SetArmyPanelWindowLoop42:
    sta.w wArmyPanelEdges,x
    sta.w $0F3D,x
    sta.w $0FAD,x
    sta.w $101D,x
    inx
    inx
    cpx.w #$0070
    bcc SetArmyPanelWindowLoop42
    sep #$20
    lda.b armyTextColumn
    dec a
    asl a
    asl a
    asl a
    sta.b $32
    xba
    lda.b armyTextLength
    inc a
    asl a
    asl a
    asl a
    asl a
    bcc SetArmyPanelWindowAt70
    lda.b #$FF
    xba
    lda.b #$00
    bra SetArmyPanelWindowAt74
SetArmyPanelWindowAt70:
    clc
    adc.b $32
    xba
SetArmyPanelWindowAt74:
    ldx.b $34
    rep #$20
    sta.b $38
SetArmyPanelWindowLoop7A:
    sta.w wArmyPanelEdges,x
    inx
    inx
    dec.b $30
    bne SetArmyPanelWindowLoop7A
    txy
    sep #$20
    lda.b #$0D
    sta.b $34
    lda.b $38
    clc
    adc.l $FAAE79
    sta.b $38
    lda.b $39
    sec
    sbc.l $FAAE79
    sta.b $39
    lda.b $39
    sec
    sbc.b #$0C
    sta.b armyPanelInput
    stz.b $3B
    stz.b $39
    lda.w $0093
    cmp.b #$01
    bcc EnableArmyPanel
    beq AimArmyPartyTail
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs EnableArmyPanel
    ldx.w wArmyEnemyUnit
    rep #$20
    lda.w $000D,x
    clc
    adc.w #$0020
    bit.w #$8000
    bne SetArmyPanelWindowAtD2
    cmp.b $38
    bcc SetArmyPanelWindowAtD2
    cmp.b armyPanelInput
    bcs AimArmyPartyTailAt24
    sta.b $38
SetArmyPanelWindowAtD2:
    sep #$20
    jsr.w RoundArmyPanelCorners
    jsr.w DrawEnemyPanelTail
    bra EnableArmyPanel
SetArmyPanelWindowEnd:
.ENDS

; Clamp the party leader's horizontal position into the box.
; The opposing path adds 32 before clipping.
.BANK 3 SLOT 0
.ORG $1AF4
.SECTION "AimArmyPartyTail" FORCE
AimArmyPartyTail:
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs EnableArmyPanel
    ldx.w wArmyPartyUnit
    rep #$20
    lda.w $000D,x
    sec
    sbc.w #$0000
    bit.w #$8000
    bne SetArmyPanelWindowAtD2
    cmp.b $38
    bcc SetArmyPanelWindowAtD2
    cmp.b armyPanelInput
    bcs AimArmyPartyTailAt24
    sta.b $38
    bra AimArmyPartyTailAt28
AimArmyPartyTailAt24:
    lda.b armyPanelInput
    sta.b $38
AimArmyPartyTailAt28:
    sep #$20
    jsr.w RoundArmyPanelCorners
    jsr.w DrawPartyPanelTail
AimArmyPartyTailEnd:
.ENDS

; Turn on the two HDMA channels before showing BG3.
.BANK 3 SLOT 0
.ORG $1B24
.SECTION "EnableArmyPanel" FORCE
EnableArmyPanel:
    lda.b #$06
    tsb.w $0042
    lda.b armyOrderLock
    bit.b #$02
    bne EnableArmyPanelAt0F
    lda.b #$02
    tsb.b armyPanelOpen
EnableArmyPanelAt0F:
    jsr.w WaitStrategyFrame
    lda.b #$04
    tsb.w $0022
    jsr.w ResetArmyTypesetter
    rts
EnableArmyPanelEnd:
.ENDS

; Small boxes use channel three to show BG3 only in the
; middle span. Three run lengths add to 224.
.BANK 3 SLOT 0
.ORG $1B3F
.SECTION "MaskArmyPanelRows" FORCE
MaskArmyPanelRows:
    lda.b #$40
    sta.l DMAP3
    lda.b #$2C
    sta.l BBAD3
    rep #$20
    lda.w #$12A2
    sta.l A1TL3
    lda.w #$12F7
    sta.w $12A3
    lda.w #$12F8
    sta.w $12A6
    lda.w #$12F9
    sta.w $12A9
    sep #$20
    lda.b #$7F
    sta.l A1B3
    sta.l DASB3
    lda.b armyTextRow
    asl a
    asl a
    asl a
    sta.w $12A2
    lda.b #$70
    sec
    sbc.w $12A2
    sta.w $12A5
    lda.b #$70
    sta.w $12A8
    stz.w $12AB
    lda.w $0022
    sta.b $32
    lda.b #$04
    trb.b $32
    lda.b $32
    sta.w wArmyPanelLayers
    sta.w $12F9
    lda.w $0022
    ora.b #$04
    sta.w $12F8
    lda.b #$08
    tsb.w $0042
    rts
MaskArmyPanelRowsEnd:
.ENDS

; Inset both edges for eight rows, mirrored 64 rows apart.
.BANK 3 SLOT 0
.ORG $1BAA
.SECTION "RoundArmyPanelCorners" FORCE
RoundArmyPanelCorners:
    phy
    rep #$20
    tya
    sec
    sbc.w #$0080
    sta.b armyPanelDigits
    sep #$20
    dey
    dey
    ldx.w #$0000
    lda.b #$08
    sta.b armyPanelInput
RoundArmyPanelCornersLoop15:
    lda.w wArmyPanelEdges,y
    clc
    adc.l $FAAE79,x
    sta.w wArmyPanelEdges,y
    lda.w $0ECE,y
    sec
    sbc.l $FAAE79,x
    sta.w $0ECE,y
    rep #$20
    phy
    lda.w wArmyPanelEdges,y
    ldy.b armyPanelDigits
    sta.w wArmyPanelEdges,y
    ply
    sep #$20
    inx
    dey
    dey
    rep #$20
    inc.b armyPanelDigits
    inc.b armyPanelDigits
    sep #$20
    dec.b armyPanelInput
    bne RoundArmyPanelCornersLoop15
    ply
    rts
RoundArmyPanelCornersEnd:
.ENDS

; Thirteen pairs of offsets at FA:AE81.
.BANK 3 SLOT 0
.ORG $1BF4
.SECTION "DrawEnemyPanelTail" FORCE
DrawEnemyPanelTail:
    ldx.w #$0000
DrawEnemyPanelTailLoop03:
    lda.l $FAAE81,x
    clc
    adc.b $38
    sta.w wArmyPanelEdges,y
    lda.l $FAAE82,x
    clc
    adc.b $38
    sta.w $0ECE,y
    inx
    inx
    iny
    iny
    dec.b $34
    bne DrawEnemyPanelTailLoop03
    rts
DrawEnemyPanelTailEnd:
.ENDS

; Alternate thirteen pairs at FA:AE9B.
.BANK 3 SLOT 0
.ORG $1C14
.SECTION "DrawPartyPanelTail" FORCE
DrawPartyPanelTail:
    ldx.w #$0000
DrawPartyPanelTailLoop03:
    lda.l $FAAE9B,x
    clc
    adc.b $38
    sta.w wArmyPanelEdges,y
    lda.l $FAAE9C,x
    clc
    adc.b $38
    sta.w $0ECE,y
    inx
    inx
    iny
    iny
    dec.b $34
    bne DrawPartyPanelTailLoop03
    rts
DrawPartyPanelTailEnd:
.ENDS
