; Tick the play clock via menu 0C. Wrap random index after 1024
; and consume a fresh NMI notification before checking interruption.
.BANK 62 SLOT 0
.ORG $C14E
.SECTION "WaitBattleFrame" FORCE
WaitBattleFrame:
    sep #$20
    lda.b #$0C
    sta.w $0600
    jsl.l CallMenuService
    ldx.b battleRandomIndex
    inx
    cpx.w #$0400
    bcc WaitBattleFrameAt16
    ldx.w #$0000
WaitBattleFrameAt16:
    stx.b battleRandomIndex
    lda.b battleFlags
    and.b #$FD
    sta.b battleFlags
WaitBattleFrameLoop1E:
    lda.b battleFlags
    bit.b #$02
    beq WaitBattleFrameLoop1E
    and.b #$FD
    sta.b battleFlags
    jsr.w InterruptBattleDemo
    rtl
WaitBattleFrameEnd:
.ENDS

; Consume the counter at 16. Zero returns without waiting.
.BANK 62 SLOT 0
.ORG $C17A
.SECTION "WaitBattleFrames" FORCE
WaitBattleFrames:
    lda.b feWait
    beq WaitBattleFramesAt0C
WaitBattleFramesLoop04:
    jsl.l WaitBattleFrame
    dec.b feWait
    bne WaitBattleFramesLoop04
WaitBattleFramesAt0C:
    rtl
WaitBattleFramesEnd:
.ENDS

; The option byte is shifted but the following immediate replaces
; the result. Wait sixty frames.
.BANK 62 SLOT 0
.ORG $C187
.SECTION "WaitBattleSecond" FORCE
WaitBattleSecond:
    lda.w wMenuRepeatOption
    asl a
    lda.b #$3C
    sta.b feWait
    jsl.l WaitBattleFrames
    rtl
WaitBattleSecondEnd:
.ENDS

; Wait for any controller bit, sampling once per frame.
.BANK 62 SLOT 0
.ORG $C194
.SECTION "AwaitBattlePress" FORCE
AwaitBattlePress:
    jsl.l WaitBattleFrame
    ldx.b battleConfirm
    beq AwaitBattlePress
    rtl
AwaitBattlePressEnd:
.ENDS

; Wait until all bits are clear.
.BANK 62 SLOT 0
.ORG $C19D
.SECTION "AwaitBattleRelease" FORCE
AwaitBattleRelease:
    jsl.l WaitBattleFrame
    ldx.b battleConfirm
    bne AwaitBattleRelease
    rtl
AwaitBattleReleaseEnd:
.ENDS

; With request bit 02 and flag 04 clear, any input sets 1318
; and abandons the current stack through the long exit.
.BANK 62 SLOT 0
.ORG $C1A6
.SECTION "InterruptBattleDemo" FORCE
InterruptBattleDemo:
    lda.w wBattleRequest
    bit.b #$02
    beq InterruptBattleDemoAt24
    lda.b $22
    bit.b #$04
    bne InterruptBattleDemoAt24
    ldx.b battleConfirm
    beq InterruptBattleDemoAt24
    lda.b $22
    ora.b #$04
    sta.b $22
    jsl.l FadeBattleOut
    lda.b #$01
    sta.w wOpeningAdvance
    jml.l LeaveBattleBank
InterruptBattleDemoAt24:
    rts
InterruptBattleDemoEnd:
.ENDS

; Display levels 1..15 for twelve frames each.
.BANK 62 SLOT 0
.ORG $C1CB
.SECTION "FadeBattleIn" FORCE
FadeBattleIn:
    lda.b #$01
    sta.b feDisplay
FadeBattleInLoop04:
    lda.b #$0C
    sta.b feWait
    jsl.l WaitBattleFrames
    lda.b feDisplay
    cmp.b #$0F
    beq FadeBattleInAt17
    inc a
    sta.b feDisplay
    bra FadeBattleInLoop04
FadeBattleInAt17:
    sta.b feDisplay
    rtl
FadeBattleInEnd:
.ENDS

; Display levels 15..1 for two frames each.
.BANK 62 SLOT 0
.ORG $C1E5
.SECTION "FadeBattleOut" FORCE
FadeBattleOut:
    lda.b #$0F
    sta.b feDisplay
FadeBattleOutLoop04:
    lda.b #$02
    sta.b feWait
    jsl.l WaitBattleFrames
    lda.b feDisplay
    cmp.b #$01
    beq FadeBattleOutAt17
    dec a
    sta.b feDisplay
    bra FadeBattleOutLoop04
FadeBattleOutAt17:
    sta.b feDisplay
    rtl
FadeBattleOutEnd:
.ENDS

; Map logical width to byte distance. Divide by sixteen and subtract one.
.BANK 62 SLOT 0
.ORG $C1FF
.SECTION "ComputeBattleBoxWidth" FORCE
ComputeBattleBoxWidth:
    lda.b feTextWidth
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l BattleColumnOffsets,x
    lsr a
    lsr a
    lsr a
    lsr a
    dec a
    sep #$20
    sta.b feBoxWidth
    rtl
ComputeBattleBoxWidthEnd:
.ENDS

; Convert the even part of the logical X via the D7 directory
; and leave room for the left border.
.BANK 62 SLOT 0
.ORG $C216
.SECTION "AlignBattleBoxOrigin" FORCE
AlignBattleBoxOrigin:
    lda.b feBoxX
    rep #$20
    and.w #$00FF
    lsr a
    asl a
    tax
    lda.l BattleColumnOffsets,x
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    inc a
    sep #$20
    sta.b feBoxX
    rtl
AlignBattleBoxOriginEnd:
.ENDS

; Destination 8200 + 512*row + displacement. Flag 01 selects
; cached pointer, 08 selects fixed pitch instead of the D7 offsets.
.BANK 62 SLOT 0
.ORG $C22F
.SECTION "LocateBattlePixels" FORCE
LocateBattlePixels:
    ldx.b battleDividend
    phx
    lda.b battleDivisor
    phx
    lda.b feTextFlags
    bit.b #$01
    beq LocateBattlePixelsAt12
    ldx.b feBufferNext
    stx.b feBufferAddress
    bra LocateBattlePixelsAt55
LocateBattlePixelsAt12:
    lda.b feColumn
    sta.b battleDividend
    lda.b feRow
    sta.b battleDivisor
    stz.b $C5
    stz.b $C7
    lda.b feTextFlags
    bit.b #$08
    beq LocateBattlePixelsAt2E
    rep #$20
    lda.b battleDividend
    asl a
    asl a
    asl a
    asl a
    bra LocateBattlePixelsAt3E
LocateBattlePixelsAt2E:
    sep #$20
    lda.b battleDividend
    rep #$20
    and.w #$00FF
    lsr a
    asl a
    tax
    lda.l BattleColumnOffsets,x
LocateBattlePixelsAt3E:
    sta.b battleDividend
    lda.b battleDivisor
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b battleDividend
    adc.w #$8200
    sta.b feBufferAddress
    sep #$20
LocateBattlePixelsAt55:
    plx
    stx.b battleDivisor
    plx
    stx.b battleDividend
    rts
LocateBattlePixelsEnd:
.ENDS

; Destination C200 + 64*row + 2*column or cached map pointer.
.BANK 62 SLOT 0
.ORG $C28B
.SECTION "LocateBattleMap" FORCE
LocateBattleMap:
    ldx.b battleDividend
    phx
    ldx.b battleDivisor
    phx
    lda.b feTextFlags
    bit.b #$02
    beq LocateBattleMapAt12
    ldx.b feMapNext
    stx.b feMapAddress
    bra LocateBattleMapAt37
LocateBattleMapAt12:
    lda.b feColumn
    sta.b battleDividend
    lda.b feRow
    sta.b battleDivisor
    stz.b $C5
    stz.b $C7
    rep #$20
    lda.b battleDividend
    asl a
    sta.b battleDividend
    lda.b battleDivisor
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b battleDividend
    adc.w #$C200
    sta.b feMapAddress
    sep #$20
LocateBattleMapAt37:
    plx
    stx.b battleDivisor
    plx
    stx.b battleDividend
    rts
LocateBattleMapEnd:
.ENDS

; Use the cached source or the FE tile ID scaled by sixteen.
; Flag 20 adds 40 before calculating the offset.
.BANK 62 SLOT 0
.ORG $C2C9
.SECTION "LocateBattleFrameTile" FORCE
LocateBattleFrameTile:
    lda.b feTextFlags
    bit.b #$04
    beq LocateBattleFrameTileAt0C
    ldx.b feGlyphNext
    stx.b feGlyphOffset
    bra LocateBattleFrameTileAt3B
LocateBattleFrameTileAt0C:
    stz.b feGlyphPage
    lda.b battleNoticeFlags
    bit.b #$20
    beq LocateBattleFrameTileAt1E
    rep #$20
    lda.b feGlyphId
    clc
    adc.w #$0040
    sta.b feGlyphId
LocateBattleFrameTileAt1E:
    rep #$20
    lda.b feGlyphId
    and.w #$FFF0
    asl a
    asl a
    asl a
    asl a
    sta.b feGlyphOffset
    lda.b feGlyphId
    and.w #$000F
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b feGlyphOffset
    sta.b feGlyphOffset
    sep #$20
LocateBattleFrameTileAt3B:
    rts
LocateBattleFrameTileEnd:
.ENDS

; For EC data, multiply the high thirteen bits by 256
; and the remaining three by sixteen.
.BANK 62 SLOT 0
.ORG $C305
.SECTION "LocateBattleFontTile" FORCE
LocateBattleFontTile:
    rep #$20
    lda.b feGlyphId
    and.w #$FFF8
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b feGlyphOffset
    lda.b feGlyphId
    and.w #$0007
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b feGlyphOffset
    sta.b feGlyphOffset
    sep #$20
    rts
LocateBattleFontTileEnd:
.ENDS

; Choose a D7 descriptor by (column/2) modulo four. The right
; quadrant advances the pointer two more bytes.
.BANK 62 SLOT 0
.ORG $C324
.SECTION "SelectBattleShift" FORCE
SelectBattleShift:
    lda.b feColumn
    rep #$20
    lsr a
    and.w #$0003
    asl a
    tax
    lda.l BattleShiftPairs,x
    sta.b feShiftOffset
    sep #$20
    lda.b feTextFlags
    bit.b #$10
    beq SelectBattleShiftAt1E
    ldx.b feShiftOffset
    inx
    inx
    stx.b feShiftOffset
SelectBattleShiftAt1E:
    rts
SelectBattleShiftEnd:
.ENDS

; Fixed spacing adds 32, otherwise read the next step from D7:E607.
.BANK 62 SLOT 0
.ORG $C343
.SECTION "AdvanceBattlePixels" FORCE
AdvanceBattlePixels:
    lda.b feTextFlags
    bit.b #$08
    beq AdvanceBattlePixelsAt14
    rep #$20
    lda.b feBufferNext
    clc
    adc.w #$0020
    sta.b feBufferNext
    sep #$20
    bra AdvanceBattlePixelsAt2F
AdvanceBattlePixelsAt14:
    lda.b feColumn
    rep #$20
    and.w #$00FF
    lsr a
    tax
    sep #$20
    lda.l BattleColumnSteps,x
    rep #$20
    and.w #$00FF
    clc
    adc.b feBufferNext
    sta.b feBufferNext
    sep #$20
AdvanceBattlePixelsAt2F:
    rts
AdvanceBattlePixelsEnd:
.ENDS

; Save direct page and DBR, then switch to D=0900 and DBR=7E.
.BANK 62 SLOT 0
.ORG $C373
.SECTION "EnterBattleBank" FORCE
EnterBattleBank:
    sep #$20
    rep #$10
    phd
    plx
    stx.w wFeSavedD
    phb
    pla
    sta.w wFeSavedDB
    ldx.w #$0900
    phx
    pld
    lda.b #$7E
    pha
    plb
    rtl
EnterBattleBankEnd:
.ENDS

; Combine the result nibble and side at F4A3.
.BANK 62 SLOT 0
.ORG $C38B
.SECTION "PublishBattleOutcome" FORCE
PublishBattleOutcome:
    lda.b battleOutcome
    asl a
    asl a
    asl a
    asl a
    ora.b battleOutcomeSide
    sta.w $F4A3
    rtl
PublishBattleOutcomeEnd:
.ENDS
