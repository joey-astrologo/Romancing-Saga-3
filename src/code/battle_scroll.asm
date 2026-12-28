; Hide markers. Drive horizontal HDMA from 01FF down to 0100
; in steps of 32, leaving the header fixed.
.BANK 62 SLOT 0
.ORG $BF26
.SECTION "SlideBattleRowsLeft" FORCE
SlideBattleRowsLeft:
    jsl.l WaitBattleFrame
    lda.b #$E4
    sta.w wFeMarkerY
    sta.w wFeObjectY
    lda.b #$19
    sta.w wFeLayerThreeMap
    ldx.w #$01FF
    stx.w wFeScroll
    lda.b feHdmaMask
    ora.b #$02
    sta.b feHdmaMask
SlideBattleRowsLeftLoop1D:
    jsr.w SetBattleBodyOffsets
    jsl.l WaitBattleFrame
    rep #$20
    lda.w wFeScroll
    sec
    sbc.w #$0020
    cmp.w #$0100
    beq SlideBattleRowsLeftAt39
    bcc SlideBattleRowsLeftAt39
    sta.w wFeScroll
    bra SlideBattleRowsLeftLoop1D
SlideBattleRowsLeftAt39:
    lda.w #$0100
    sta.w wFeScroll
    jsr.w SetBattleBodyOffsets
    sep #$20
    rtl
SlideBattleRowsLeftEnd:
.ENDS

; Refresh and finish the scroll from 0100 to zero. Disable channel one.
.BANK 62 SLOT 0
.ORG $BF6B
.SECTION "RevealBattleRowsLeft" FORCE
RevealBattleRowsLeft:
    lda.b #$19
    sta.w wFeLayerThreeMap
    jsl.l QueueBattleTextUpload
    ldx.w #$0100
    stx.w wFeScroll
RevealBattleRowsLeftLoop0F:
    jsr.w SetBattleBodyOffsets
    jsl.l WaitBattleFrame
    rep #$20
    lda.w wFeScroll
    cmp.w #$0020
    bcc RevealBattleRowsLeftAt2B
    sec
    sbc.w #$0020
    sta.w wFeScroll
    sep #$20
    bra RevealBattleRowsLeftLoop0F
RevealBattleRowsLeftAt2B:
    sep #$20
    lda.b feHdmaMask
    and.b #$FD
    sta.b feHdmaMask
    rtl
RevealBattleRowsLeftEnd:
.ENDS

; Reverse slide from zero to 0100.
.BANK 62 SLOT 0
.ORG $BF9F
.SECTION "SlideBattleRowsRight" FORCE
SlideBattleRowsRight:
    jsl.l WaitBattleFrame
    lda.b #$E4
    sta.w wFeMarkerY
    sta.w wFeObjectY
    lda.b #$19
    sta.w wFeLayerThreeMap
    ldx.w #$0000
    stx.w wFeScroll
    lda.b feHdmaMask
    ora.b #$02
    sta.b feHdmaMask
SlideBattleRowsRightLoop1D:
    jsr.w SetBattleBodyOffsets
    jsl.l WaitBattleFrame
    rep #$20
    lda.w wFeScroll
    clc
    adc.w #$0020
    cmp.w #$0100
    bcs SlideBattleRowsRightAt37
    sta.w wFeScroll
    bra SlideBattleRowsRightLoop1D
SlideBattleRowsRightAt37:
    lda.w #$0100
    sta.w wFeScroll
    jsr.w SetBattleBodyOffsets
    sep #$20
    rtl
SlideBattleRowsRightEnd:
.ENDS

; Refresh and continue toward 0200, then clear the HDMA bit.
.BANK 62 SLOT 0
.ORG $BFE2
.SECTION "RevealBattleRowsRight" FORCE
RevealBattleRowsRight:
    lda.b #$19
    sta.w wFeLayerThreeMap
    jsl.l QueueBattleTextUpload
    ldx.w #$0100
    stx.w wFeScroll
RevealBattleRowsRightLoop0F:
    jsr.w SetBattleBodyOffsets
    jsl.l WaitBattleFrame
    rep #$20
    lda.w wFeScroll
    clc
    adc.w #$0020
    cmp.w #$0200
    bcs RevealBattleRowsRightAt2B
    sta.w wFeScroll
    sep #$20
    bra RevealBattleRowsRightLoop0F
RevealBattleRowsRightAt2B:
    sep #$20
    lda.b feHdmaMask
    and.b #$FD
    sta.b feHdmaMask
    rtl
RevealBattleRowsRightEnd:
.ENDS

; Scroll just the header and keep the display for 30 frames.
; Clear the layer and restore the normal FE:FC20 palette.
.BANK 62 SLOT 0
.ORG $C016
.SECTION "ShowBattleHeader" FORCE
ShowBattleHeader:
    lda.b #$19
    sta.w wFeLayerThreeMap
    jsl.l WaitBattleFrame
    lda.b feHdmaMask
    ora.b #$02
    sta.b feHdmaMask
    jsr.w SetBattleHeaderOffsets
    jsl.l QueueBattleTextUpload
    lda.b #$1E
    sta.b feWait
    jsl.l WaitBattleFrames
    jsl.l ResetBattleLayer
    lda.b feHdmaMask
    and.b #$FD
    sta.b feHdmaMask
    stz.w wFeLayerThreeX
    stz.w $191C
    ldx.w #$FC20
    stx.w wFePaletteOffset
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    jsl.l WaitBattleFrame
    rtl
ShowBattleHeaderEnd:
.ENDS

; First 27 scroll words zero, then 195 words of displacement.
.BANK 62 SLOT 0
.ORG $C059
.SECTION "SetBattleBodyOffsets" FORCE
SetBattleBodyOffsets:
    rep #$20
    lda.w #$0000
    ldx.w #$0000
    ldy.w #$001B
    jsr.w FillBattleScroll
    lda.w wFeScroll
    ldx.w #$0036
    ldy.w #$00C3
    jsr.w FillBattleScroll
    sep #$20
    rts
SetBattleBodyOffsetsEnd:
.ENDS

; Reverse which part of the screen receives the displacement.
.BANK 62 SLOT 0
.ORG $C076
.SECTION "SetBattleHeaderOffsets" FORCE
SetBattleHeaderOffsets:
    rep #$20
    lda.w wFeScroll
    ldx.w #$0000
    ldy.w #$001B
    jsr.w FillBattleScroll
    lda.w #$0000
    ldx.w #$0036
    ldy.w #$00C3
    jsr.w FillBattleScroll
    sep #$20
    rts
SetBattleHeaderOffsetsEnd:
.ENDS

; Store Y words of A from byte offset X at 2580.
.BANK 62 SLOT 0
.ORG $C093
.SECTION "FillBattleScroll" FORCE
FillBattleScroll:
    rep #$20
FillBattleScrollLoop02:
    sta.w wFeScrollLines,x
    inx
    inx
    dey
    bne FillBattleScrollLoop02
    rts
FillBattleScrollEnd:
.ENDS

; Initialize 224 vertical offsets. Compute a half-height from
; four times the box height plus 13 and enable channel zero.
.BANK 62 SLOT 0
.ORG $C09E
.SECTION "SplitBattleWindow" FORCE
SplitBattleWindow:
    sep #$20
SplitBattleWindowFromCommand:
    rep #$20
    ldy.w #$00E0
    ldx.w #$0000
    lda.w #$0100
SplitBattleWindowLoop0D:
    sta.w wFeScrollLines,x
    inx
    inx
    dey
    bne SplitBattleWindowLoop0D
    sep #$20
    stz.w $0A73
    stz.w $0A75
    lda.b feBoxHeight
    asl a
    asl a
    clc
    adc.b #$0D
    sta.w wFeScrollBottom
    rep #$20
    lda.w #$01FF
    sec
    sbc.w wFeScrollBottom
    sta.w wFeScrollTop
    sep #$20
    lda.b #$1A
    sta.w wFeLayerThreeMap
    lda.b feHdmaMask
    ora.b #$01
    sta.b feHdmaMask
    rtl
SplitBattleWindowEnd:
.ENDS

; Starting at scanline sixteen fill the two halves with opposite
; offsets. Move by the chosen speed toward the endpoints.
.BANK 62 SLOT 0
.ORG $C0DF
.SECTION "AnimateBattleSplit" FORCE
AnimateBattleSplit:
    stz.b battleWorkA
    lda.w wFeScrollSpeed
    rep #$20
    and.w #$00FF
    sta.b battleWorkWord
    lda.w wFeScrollBottom
    sta.b battleTerm
AnimateBattleSplitLoop11:
    rep #$20
    ldy.b battleTerm
    ldx.w #$0020
    lda.w wFeScrollTop
AnimateBattleSplitLoop1B:
    sta.w wFeScrollLines,x
    inx
    inx
    dey
    bne AnimateBattleSplitLoop1B
    ldy.b battleTerm
    lda.w wFeScrollBottom
AnimateBattleSplitLoop28:
    sta.w wFeScrollLines,x
    inx
    inx
    dey
    bne AnimateBattleSplitLoop28
    lda.w wFeScrollTop
    clc
    adc.b battleWorkWord
    cmp.w #$0200
    bcs AnimateBattleSplitAt66
    sta.w wFeScrollTop
    lda.w wFeScrollBottom
    sec
    sbc.b battleWorkWord
    bmi AnimateBattleSplitAt66
    sta.w wFeScrollBottom
    sep #$20
    lda.b battleWorkA
    bne AnimateBattleSplitAt60
    ldx.b battleWorkWord
    cpx.w #$0001
    beq AnimateBattleSplitAt60
    inc.b battleWorkA
    lda.b #$02
    sta.b feWait
    jsl.l WaitBattleFrames
AnimateBattleSplitAt60:
    jsl.l WaitBattleFrame
    bra AnimateBattleSplitLoop11
AnimateBattleSplitAt66:
    sep #$20
    lda.b feHdmaMask
    and.b #$FE
    sta.b feHdmaMask
    rtl
AnimateBattleSplitEnd:
.ENDS
