; 17/49 retires before fading the plane.
.BANK 0 SLOT 0
.ORG $CE16
.SECTION "HideThirdPlaneAction" FORCE
HideThirdPlaneAction:
    ply
    jsr.w RemoveActionAtY
    jsr.w HideThirdPlane
    rts
HideThirdPlaneActionEnd:
.ENDS

; Cross-bank entry to the same fade.
.BANK 0 SLOT 0
.ORG $CE1E
.SECTION "HideThirdPlaneLong" FORCE
HideThirdPlaneLong:
    jsr.w HideThirdPlane
    rtl
HideThirdPlaneLongEnd:
.ENDS

; Darken all 16 records in 32 steps. Stop BG3 updates
; and reload text using queued transfers.
.BANK 0 SLOT 0
.ORG $CE22
.SECTION "HideThirdPlane" FORCE
HideThirdPlane:
    jsl.l LoadThirdChannels
    lda.b #$20
HideThirdPlaneLoop06:
    pha
    jsl.l DimThirdPlane
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    pla
    dec a
    bne HideThirdPlaneLoop06
    stz.w wBg3ScrollPending
    jsr.w RunFrameWithoutVm
    stz.w wScrollCycle
    inc.b dpAlternateVramClear
    jsr.w ClearBg3Vram
    jsl.l WaitForVBlank
    jsr.w LoadFieldTextTiles
    jsl.l WaitForVBlank
    stz.b dpAlternateVramClear
    rts
HideThirdPlaneEnd:
.ENDS

; 17/4A. Prepare dark colors, reconfigure TM, set the
; tilemap origin to 2800 and the far edges to (2,30).
; Populate the third map through the queued upload path.
.BANK 0 SLOT 0
.ORG $CE56
.SECTION "ShowThirdPlane" FORCE
ShowThirdPlane:
    ply
    jsr.w RemoveActionAtY
    lda.b #$20
    sta.w wBg3ScrollPending
    jsl.l LoadThirdChannels
    jsl.l BlackenThirdPlane
    inc.w wScrollCycle
    inc.b dpAlternateVramClear
    jsr.w ClearBg3Vram
    jsl.l WaitForVBlank
    lda.b #$13
    sta.l TM
    lda.w wFieldThirdGraphic
    jsl.l LoadThirdGraphicsLong
    jsl.l WaitForVBlank
    rep #$20
    lda.w #$2800
    sta.w wLayerNW3
    stz.w wScrollThirdX
    stz.w wScrollThirdY
    sep #$20
    lda.b #$00
    sta.w wLayerRingLeft3
    sta.w wLayerRingTop3
    lda.b #$02
    sta.w wLayerRingRight3
    lda.b #$00
    sta.w wLayerRingRightY3
    lda.b #$00
    sta.w wLayerRingLowerX3
    lda.b #$1E
    sta.w wLayerRingBottom3
    jsr.w DrawInitialThird
    jsl.l WaitForVBlank
    stz.b dpAlternateVramClear
    rts
ShowThirdPlaneEnd:
.ENDS

; 17/56 arms a sixteen-entry incremental brighten.
.BANK 0 SLOT 0
.ORG $CEBA
.SECTION "BeginThirdBrighten" FORCE
BeginThirdBrighten:
    ply
    jsr.w RemoveActionAtY
    lda.b #$80
    sta.b dpBrightenIndex
    lda.b #$80
    sta.b dpBrightenTimer
    rts
BeginThirdBrightenEnd:
.ENDS

; Advance every fourth counter value while decrementing by
; two. After 32 increments move to the next color.
.BANK 0 SLOT 0
.ORG $CEC7
.SECTION "TickThirdBrighten" FORCE
TickThirdBrighten:
    lda.b dpBrightenIndex
    beq TickThirdBrightenAt2A
    lda.b dpBrightenTimer
    bit.b #$03
    bne TickThirdBrightenAt12
    lda.b dpBrightenIndex
    and.b #$7F
    jsl.l BrightenThirdColor
TickThirdBrightenAt12:
    dec.b dpBrightenTimer
    dec.b dpBrightenTimer
    lda.b dpBrightenTimer
    bne TickThirdBrightenAt2A
    lda.b #$80
    sta.b dpBrightenTimer
    inc.b dpBrightenIndex
    lda.b dpBrightenIndex
    and.b #$7F
    cmp.b #$10
    bne TickThirdBrightenAt2A
    stz.b dpBrightenIndex
TickThirdBrightenAt2A:
    rts
TickThirdBrightenEnd:
.ENDS

; 17/47 uses entry 5 plus one for two ticks, then restores.
.BANK 0 SLOT 0
.ORG $CEF2
.SECTION "FlashPaletteFive" FORCE
FlashPaletteFive:
    ply
    jsr.w RemoveActionAtY
    lda.b #$01
    sta.b $93
    lda.b #$05
    jsr.w QueueFieldPalette
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    stz.b $93
    lda.b #$05
    jsr.w QueueFieldPalette
    rts
FlashPaletteFiveEnd:
.ENDS

; 17/48 does the same for entry 6.
.BANK 0 SLOT 0
.ORG $CF0D
.SECTION "FlashPaletteSix" FORCE
FlashPaletteSix:
    ply
    jsr.w RemoveActionAtY
    lda.b #$01
    sta.b $93
    lda.b #$06
    jsr.w QueueFieldPalette
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    stz.b $93
    lda.b #$06
    jsr.w QueueFieldPalette
    rts
FlashPaletteSixEnd:
.ENDS

; 17/52. Play cue 47, cycle the four-color block and
; queue timed sequence 03.
.BANK 0 SLOT 0
.ORG $CF28
.SECTION "DarkenForSequence03" FORCE
DarkenForSequence03:
    ply
    jsr.w RemoveActionAtY
    lda.b #$47
    jsr.w SendFieldCue
    jsr.w DarkenFieldCycle
    rep #$20
    lda.w #$031A
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    sep #$20
    rts
DarkenForSequence03End:
.ENDS

; 17/81 queues sequence 1E after the same transition.
.BANK 0 SLOT 0
.ORG $CF42
.SECTION "DarkenForSequence1E" FORCE
DarkenForSequence1E:
    ply
    jsr.w RemoveActionAtY
    lda.b #$47
    jsr.w SendFieldCue
    jsr.w DarkenFieldCycle
    rep #$20
    lda.w #$1E1A
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    sep #$20
    rts
DarkenForSequence1EEnd:
.ENDS

; 17/55. Initialize the first set of bands and set mode 0B.
.BANK 0 SLOT 0
.ORG $CF5C
.SECTION "SetLineModeEleven" FORCE
SetLineModeEleven:
    ply
    jsr.w RemoveActionAtY
    lda.b #$00
    jsr.w ResetFiveBands
    lda.b #$0B
    sta.w wFieldLineMode
    rts
SetLineModeElevenEnd:
.ENDS
