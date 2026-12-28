; AA 00.0. Clear HDMA channel flags 4, 5 and 6.
.BANK 1 SLOT 0
.ORG $664B
.SECTION "FxDisableLineEffects" FORCE
FxDisableLineEffects:
    lda.b #$70
    trb.w wC1HdmaMask
    rts
FxDisableLineEffectsEnd:
.ENDS

; AA 00.1. Reflect the target center X and take its bottom Y. Feed BG2 and BG3
; horizontal scroll from the same indirect channel table.
.BANK 1 SLOT 0
.ORG $6651
.SECTION "FxSetTwinScroll" FORCE
FxSetTwinScroll:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    lda.b #$FF
    sec
    sbc.w $0D64
    sta.w wC1EffectScratch
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w $0D81
    rep #$20
    stz.w $0D82
    lda.w #$00FF
    sta.w wC1WindowAX
    lda.w #$FFB8
    sta.w wC1WindowAY
    sep #$20
    lda.b #$F0
    sta.w $0C68
    sta.w $0C6B
    ldx.w #$A200
    stx.w $0C69
    ldx.w #$A2E0
    stx.w $0C6C
    stz.w $0C6E
    lda.b #$0F
    sta.l BBAD4
    lda.b #$11
    sta.l BBAD5
    lda.b #$42
    sta.l DMAP4
    sta.l DMAP5
    lda.b #$7E
    sta.l A1B4
    sta.l DASB4
    sta.l A1B5
    sta.l DASB5
    rep #$20
    lda.w #$0C68
    sta.l A1TL4
    sta.l A1TL5
    sep #$20
    lda.b #$30
    tsb.w wC1HdmaMask
    rts
FxSetTwinScrollEnd:
.ENDS

; AA 00.2. Set party status 1000 on the target.
.BANK 1 SLOT 0
.ORG $66D1
.SECTION "FxMarkPartyImage" FORCE
FxMarkPartyImage:
    lda.w wC1TrackTarget,y
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w $1140,x
    ora.b #$10
    sta.w $1140,x
    rts
FxMarkPartyImageEnd:
.ENDS

; AA 01.0. Start both windows 24 pixels before the leftmost active member.
.BANK 1 SLOT 0
.ORG $66E7
.SECTION "FxSetLeftWindows" FORCE
FxSetLeftWindows:
    jsr.w LeastPartyX
    lda.w $0D64
    sec
    sbc.b #$18
    rep #$20
    and.w #$00FF
    sta.w wC1WindowAX
    sta.w wC1WindowBX
    lda.w #$0028
    sta.w wC1WindowBY
    lda.w #$0108
    sta.w wC1WindowAY
    sep #$20
    rts
FxSetLeftWindowsEnd:
.ENDS

; AA 01.1. Offset both X values by -28 and separate the centers vertically by 40.
.BANK 1 SLOT 0
.ORG $670A
.SECTION "FxSetActorWindows" FORCE
FxSetActorWindows:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$001C
    sta.w wC1WindowAX
    sta.w wC1WindowBX
    lda.w $0D66
    sta.w wC1WindowBY
    clc
    adc.w #$0028
    sta.w wC1WindowAY
    sep #$20
    rts
FxSetActorWindowsEnd:
.ENDS

; Compare five active low X bytes against an initial FF.
.BANK 1 SLOT 0
.ORG $672F
.SECTION "LeastPartyX" FORCE
LeastPartyX:
    lda.b #$FF
    sta.w $0D64
    ldx.w #$0000
LeastPartyXLoop08:
    lda.w wC1PartyFlags,x
    bit.b #$80
    beq LeastPartyXAt1A
    lda.w wC1PartyX,x
    cmp.w $0D64
    bcs LeastPartyXAt1A
    sta.w $0D64
LeastPartyXAt1A:
    rep #$20
    txa
    clc
    adc.w #$0013
    tax
    sep #$20
    cpx.w #$005F
    bne LeastPartyXLoop08
    rts
LeastPartyXEnd:
.ENDS

; AA 02.0. Clear the effect maps. Derive a map offset from target home row and height.
.BANK 1 SLOT 0
.ORG $675B
.SECTION "FxSetTargetMapRow" FORCE
FxSetTargetMapRow:
    jsr.w FxClearEffectMaps
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne FxSetTargetMapRowAt27
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1PartyRow,x
    inc a
    inc a
    rep #$20
    and.w #$00FE
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w wC1Param1
    sep #$20
    jmp.w StampEffectPattern
FxSetTargetMapRowAt27:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyHeight,x
    asl a
    dec a
    dec a
    clc
    adc.w wC1EnemyRow,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w wC1Param1
    sep #$20
    jmp.w StampEffectPattern
FxSetTargetMapRowEnd:
.ENDS

; AA 03.0. Center at the target base, staggering phases by thirds of 1024.
.BANK 1 SLOT 0
.ORG $67A9
.SECTION "FxSeedWindowPhases" FORCE
FxSeedWindowPhases:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1WindowAX
    sta.w wC1WindowBX
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w wC1WindowAY
    sta.w wC1WindowBY
    lda.w #$0000
    sta.w $0CB9
    sta.w $0D00
    lda.w #$0155
    sta.w $0CC0
    sta.w $0D07
    lda.w #$02AA
    sta.w $0CC7
    sta.w $0CF9
    sep #$20
    stz.w $0CB8
    stz.w $0CBF
    stz.w $0CC6
    stz.w $0CF8
    stz.w $0CFF
    stz.w $0D06
    rts
FxSeedWindowPhasesEnd:
.ENDS

; AA 03.1. Rotate two sets of three phases, decrementing each by eight.
.BANK 1 SLOT 0
.ORG $67F7
.SECTION "FxRotateWindowPhases" FORCE
FxRotateWindowPhases:
    rep #$20
    lda.w $0CB9
    clc
    adc.w #$FFF8
    pha
    lda.w $0CC0
    clc
    adc.w #$FFF8
    sta.w $0CB9
    lda.w $0CC7
    clc
    adc.w #$FFF8
    sta.w $0CC0
    pla
    sta.w $0CC7
    lda.w $0CF9
    clc
    adc.w #$FFF8
    pha
    lda.w $0D00
    clc
    adc.w #$FFF8
    sta.w $0CF9
    lda.w $0D07
    clc
    adc.w #$FFF8
    sta.w $0D00
    pla
    sta.w $0D07
    sep #$20
    rts
FxRotateWindowPhasesEnd:
.ENDS

; AA 04.0. Start at one.
.BANK 1 SLOT 0
.ORG $6844
.SECTION "FxStartRowCount" FORCE
FxStartRowCount:
    lda.b #$01
    sta.w wC1EffectScratch
    rts
FxStartRowCountEnd:
.ENDS

; AA 04.1. Start at 32.
.BANK 1 SLOT 0
.ORG $684A
.SECTION "FxSetFullRowCount" FORCE
FxSetFullRowCount:
    lda.b #$20
    sta.w wC1EffectScratch
    rts
FxSetFullRowCountEnd:
.ENDS

; AA 04.2. Process the current value then decrement.
.BANK 1 SLOT 0
.ORG $6850
.SECTION "FxCountRowsDown" FORCE
FxCountRowsDown:
    jsr.w ProcessActorTiles
    dec.w wC1EffectScratch
    rts
FxCountRowsDownEnd:
.ENDS

; AA 04.3. Process the current value then increment.
.BANK 1 SLOT 0
.ORG $6857
.SECTION "FxCountRowsUp" FORCE
FxCountRowsUp:
    jsr.w ProcessActorTiles
    inc.w wC1EffectScratch
    rts
FxCountRowsUpEnd:
.ENDS

; Choose the party tile origin from OBJ bits 0..6 and clear rows from the bottom.
.BANK 1 SLOT 0
.ORG $685E
.SECTION "ProcessActorTiles" FORCE
ProcessActorTiles:
    lda.w wC1TrackActor,y
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1PartyTile,x
    rep #$20
    and.w #$007F
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$6600
    tax
    sep #$20
    lda.w wC1EffectScratch
    jmp.w ClearPoseRows
ProcessActorTilesEnd:
.ENDS

; AA 05.0. Restore mode 69 and map pair 187C.
.BANK 1 SLOT 0
.ORG $6889
.SECTION "FxRestoreEffectMode" FORCE
FxRestoreEffectMode:
    rep #$20
    lda.w #$187C
    sta.w wC1Bg2Map
    sep #$20
    lda.b #$69
    sta.w wC1BgMode
    rts
FxRestoreEffectModeEnd:
.ENDS

; AA 05.1. Build per-column vertical offsets on either side of target X using E6:BE40.
.BANK 1 SLOT 0
.ORG $6899
.SECTION "FxWaveTargetColumns" FORCE
FxWaveTargetColumns:
    phy
    jsr.w FillColumnX
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    lsr a
    lsr a
    tay
    sep #$20
    phy
    lda.b #$80
    sta.l WRMPYA
    ldx.w #$00FF
FxWaveTargetColumnsLoop1E:
    lda.l romWaveHeights,x
    sta.l WRMPYB
    lda.b #$80
    sec
    sbc.l RDMPYH
    rep #$20
    and.w #$00FF
    clc
    adc.w wC1Bg2Y
    and.w #$03FF
    ora.w #$4000
    sta.w wC1ColumnY,y
    sep #$20
    dex
    dex
    dex
    dex
    dex
    dex
    dex
    dex
    dey
    dey
    cpy.w #$FFFE
    bne FxWaveTargetColumnsLoop1E
    ply
    iny
    iny
    ldx.w #$00FF
FxWaveTargetColumnsLoop56:
    lda.l romWaveHeights,x
    sta.l WRMPYB
    lda.b #$80
    sec
    sbc.l RDMPYH
    rep #$20
    and.w #$00FF
    clc
    adc.w wC1Bg2Y
    and.w #$03FF
    ora.w #$4000
    sta.w wC1ColumnY,y
    sep #$20
    dex
    dex
    dex
    dex
    dex
    dex
    dex
    dex
    iny
    iny
    cpy.w #$0040
    bne FxWaveTargetColumnsLoop56
    rep #$20
    lda.w #$7C19
    sta.w wC1Bg2Map
    sep #$20
    lda.b #$2A
    sta.w wC1BgMode
    ply
    rts
FxWaveTargetColumnsEnd:
.ENDS

; AA 05.2. Update BG2 scroll and request 128 bytes at VRAM 7C00.
.BANK 1 SLOT 0
.ORG $6932
.SECTION "FxUploadWaveColumns" FORCE
FxUploadWaveColumns:
    rep #$20
    lda.w wC1ColumnY
    inc a
    inc a
    sta.w wC1Bg2Y
    sep #$20
    jsr.w FillColumnX
    ldx.w #$AD1B
    stx.w wC1DmaSource
    ldx.w #$7C00
    stx.w wC1DmaVram
    ldx.w #$0080
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    lda.b #$80
    tsb.w wC1Transfer
    rts
FxUploadWaveColumnsEnd:
.ENDS

; AA 05.3. Reverse BG1 vertical displacement every eight columns. Transfer to 1800.
.BANK 1 SLOT 0
.ORG $695E
.SECTION "FxAlternateColumnBands" FORCE
FxAlternateColumnBands:
    ldx.w #$0000
    stz.w $0D64
FxAlternateColumnBandsLoop06:
    lda.w $0D64
    bit.b #$08
    beq FxAlternateColumnBandsAt17
    rep #$20
    lda.w wC1Bg1Y
    and.w #$00FF
    bra FxAlternateColumnBandsAt26
FxAlternateColumnBandsAt17:
    rep #$20
    lda.w #$0000
    sec
    sbc.w wC1Bg1Y
    and.w #$00FF
    ora.w #$0100
FxAlternateColumnBandsAt26:
    ora.w #$2000
    sta.w wC1ColumnY,x
    lda.w #$0000
    sta.w wC1ColumnX,x
    sep #$20
    inx
    inx
    inc.w $0D64
    cpx.w #$0040
    bne FxAlternateColumnBandsLoop06
FxAlternateColumnBandsEnd:
.ENDS

; Request 128 bytes from AD1B to VRAM 1800.
.BANK 1 SLOT 0
.ORG $699C
.SECTION "UploadColumnOffsets" FORCE
UploadColumnOffsets:
    ldx.w #$AD1B
    stx.w wC1DmaSource
    ldx.w #$1800
    stx.w wC1DmaVram
    ldx.w #$0080
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    lda.b #$80
    tsb.w wC1Transfer
    rts
UploadColumnOffsetsEnd:
.ENDS

; Repeat BG2 X with bit 14 set across 32 columns.
.BANK 1 SLOT 0
.ORG $69B9
.SECTION "FillColumnX" FORCE
FillColumnX:
    rep #$20
    lda.w wC1Bg2X
    and.w #$03FF
    ora.w #$4000
    ldx.w #$0000
FillColumnXLoop0E:
    sta.w wC1ColumnX,x
    inx
    inx
    cpx.w #$0040
    bne FillColumnXLoop0E
    sep #$20
    rts
FillColumnXEnd:
.ENDS

; Repeat BG2 Y with bit 14 set across 32 columns.
.BANK 1 SLOT 0
.ORG $69D4
.SECTION "FillColumnY" FORCE
FillColumnY:
    rep #$20
    lda.w wC1Bg2Y
    and.w #$03FF
    ora.w #$4000
    ldx.w #$0000
FillColumnYLoop0E:
    sta.w wC1ColumnY,x
    inx
    inx
    cpx.w #$0040
    bne FillColumnYLoop0E
    sep #$20
    rts
FillColumnYEnd:
.ENDS

; AA 06.0. Place the center at (40,56) and initialize 0D60.
.BANK 1 SLOT 0
.ORG $69F1
.SECTION "FxSetNearMode7Center" FORCE
FxSetNearMode7Center:
    lda.b #$80
    sta.w wC1Mode7Select
    rep #$20
    lda.w #$0028
    sta.w wC1Mode7X
    lda.w #$0038
    sta.w wC1Mode7Y
    lda.w #$0500
    sta.w $0D60
    sep #$20
    rts
FxSetNearMode7CenterEnd:
.ENDS

; AA 07.0. Set the Mode 7 center to (80,96).
.BANK 1 SLOT 0
.ORG $6A0F
.SECTION "FxSetFarMode7Center" FORCE
FxSetFarMode7Center:
    lda.b #$80
    sta.w wC1Mode7Select
    rep #$20
    lda.w #$0050
    sta.w wC1Mode7X
    lda.w #$0060
    sta.w wC1Mode7Y
    sep #$20
    rts
FxSetFarMode7CenterEnd:
.ENDS

; AA 08.0. Start at column zero in the five-wide angle table.
.BANK 1 SLOT 0
.ORG $6A29
.SECTION "FxResetAngleIndex" FORCE
FxResetAngleIndex:
    rep #$20
    stz.w wC1EffectScratch
    sep #$20
    rts
FxResetAngleIndexEnd:
.ENDS

; AA 08.1. Select a row by result count and a table by actor side, then scale by four.
.BANK 1 SLOT 0
.ORG $6A31
.SECTION "FxNextResultAngle" FORCE
FxNextResultAngle:
    lda.w wC1Results
    dec a
    sta.l WRMPYA
    lda.b #$05
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    clc
    adc.w wC1EffectScratch
    tax
    sep #$20
    lda.w wC1TrackActor,y
    bit.b #$80
    bne FxNextResultAngleAt2B
    lda.l PartyAngles,x
    bra FxNextResultAngleAt2F
FxNextResultAngleAt2B:
    lda.l EnemyAngles,x
FxNextResultAngleAt2F:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    sta.w wC1TrackSigns,y
    inc.w wC1EffectScratch
    sep #$20
    rts
FxNextResultAngleEnd:
.ENDS

; AA 09.1. Center both windows ten pixels left and eight above the actor.
.BANK 1 SLOT 0
.ORG $6AAA
.SECTION "FxWindowAtOffsetActor" FORCE
FxWindowAtOffsetActor:
    phy
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    stz.w wC1EffectScratch
    lda.w $0D64
    sec
    sbc.w #$000A
    sta.w wC1WindowAX
    sta.w wC1WindowBX
    lda.w $0D66
    sec
    sbc.w #$0008
    sta.w wC1WindowAY
    sta.w wC1WindowBY
    sep #$20
    bra LoadFirstWindowPair
FxWindowAtOffsetActorEnd:
.ENDS

; AA 09.3. Center both on the target and load the last pair of point sets.
.BANK 1 SLOT 0
.ORG $6AD4
.SECTION "FxWindowAtTarget" FORCE
FxWindowAtTarget:
    phy
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    stz.w wC1EffectScratch
    lda.w $0D64
    sta.w wC1WindowAX
    sta.w wC1WindowBX
    lda.w $0D66
    sta.w wC1WindowAY
    sta.w wC1WindowBY
    sep #$20
    ldx.w #TripleWindowA
    ldy.w #$0CB0
    jsr.w OffsetWindowPoints
    ldx.w #TripleWindowB
    ldy.w #$0CF0
    jsr.w OffsetWindowPoints
    ply
    rts
FxWindowAtTargetEnd:
.ENDS

; AA 09.0. Select one, two or three participant positions.
.BANK 1 SLOT 0
.ORG $6B08
.SECTION "FxWindowAtParticipants" FORCE
FxWindowAtParticipants:
    lda.w wBattlePacketCount
    cmp.b #$02
    beq WindowAtPair
    cmp.b #$03
    beq WindowAtTriple
    lda.w wBattlePacketActor
    phy
    jsr.w MeasureActorCenter
    rep #$20
    stz.w wC1EffectScratch
    lda.w $0D64
    sta.w wC1WindowAX
    sta.w wC1WindowBX
    lda.w $0D66
    sta.w wC1WindowAY
    sta.w wC1WindowBY
    sep #$20
FxWindowAtParticipantsEnd:
.ENDS

; Install the first pair of four-point sets.
.BANK 1 SLOT 0
.ORG $6B33
.SECTION "LoadFirstWindowPair" FORCE
LoadFirstWindowPair:
    ldx.w #SingleWindowA
    ldy.w #$0CB0
    jsr.w OffsetWindowPoints
    ldx.w #SingleWindowB
    ldy.w #$0CF0
    jsr.w OffsetWindowPoints
    ply
    rts
LoadFirstWindowPairEnd:
.ENDS

; Use separate centers for the first two participants.
.BANK 1 SLOT 0
.ORG $6B47
.SECTION "WindowAtPair" FORCE
WindowAtPair:
    phy
    lda.w wBattlePacketActor
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1WindowAX
    lda.w $0D66
    sta.w wC1WindowAY
    sep #$20
    lda.w wBattleEnemyList
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sta.w wC1WindowBX
    lda.w $0D66
    sta.w wC1WindowBY
    sep #$20
    ldx.w #PairWindowA
    ldy.w #$0CB0
    jsr.w OffsetWindowPoints
    ldx.w #PairWindowB
    ldy.w #$0CF0
    jsr.w OffsetWindowPoints
    ply
    rts
WindowAtPairEnd:
.ENDS

; Use the midpoint of the three participants' coordinate bounds.
.BANK 1 SLOT 0
.ORG $6B88
.SECTION "WindowAtTriple" FORCE
WindowAtTriple:
    phy
    lda.w wBattlePacketActor
    jsr.w MeasureActorCenter
    lda.w $0D64
    sta.w wC1EffectScratch
    lda.w $0D66
    sta.w $0D81
    lda.w wBattleEnemyList
    jsr.w MeasureActorCenter
    lda.w $0D64
    sta.w $0D82
    lda.w $0D66
    sta.w $0D83
    lda.w $0F03
    jsr.w MeasureActorCenter
    lda.w $0D64
    sta.w $0D84
    lda.w $0D66
    sta.w $0D85
    lda.w wC1EffectScratch
    cmp.w $0D82
    bcc WindowAtTripleAt42
    lda.w $0D82
WindowAtTripleAt42:
    cmp.w $0D84
    bcc WindowAtTripleAt4A
    lda.w $0D84
WindowAtTripleAt4A:
    sta.w $0D86
    lda.w wC1EffectScratch
    cmp.w $0D82
    bcs WindowAtTripleAt58
    lda.w $0D82
WindowAtTripleAt58:
    cmp.w $0D84
    bcs WindowAtTripleAt60
    lda.w $0D84
WindowAtTripleAt60:
    sta.w $0D87
    lda.w $0D81
    cmp.w $0D83
    bcc WindowAtTripleAt6E
    lda.w $0D83
WindowAtTripleAt6E:
    cmp.w $0D85
    bcc WindowAtTripleAt76
    lda.w $0D85
WindowAtTripleAt76:
    sta.w $0D88
    lda.w $0D81
    cmp.w $0D83
    bcs WindowAtTripleAt84
    lda.w $0D83
WindowAtTripleAt84:
    cmp.w $0D85
    bcs WindowAtTripleAt8C
    lda.w $0D85
WindowAtTripleAt8C:
    sta.w $0D89
    lda.w $0D87
    sec
    sbc.w $0D86
    lsr a
    clc
    adc.w $0D86
    sta.w wC1WindowAX
    sta.w wC1WindowBX
    stz.w $0CB1
    stz.w $0CF1
    lda.w $0D89
    sec
    sbc.w $0D88
    lsr a
    clc
    adc.w $0D88
    sta.w wC1WindowAY
    sta.w wC1WindowBY
    stz.w $0CB3
    stz.w $0CF3
    ldx.w #TripleWindowA
    ldy.w #$0CB0
    jsr.w OffsetWindowPoints
    ldx.w #TripleWindowB
    ldy.w #$0CF0
    jsr.w OffsetWindowPoints
    ply
    rts
WindowAtTripleEnd:
.ENDS

; AA 09.2. Add 16 to eight phase words in each of two lists with stride seven.
.BANK 1 SLOT 0
.ORG $6D09
.SECTION "FxAdvanceWindowPoints" FORCE
FxAdvanceWindowPoints:
    rep #$20
    ldx.w #$0000
FxAdvanceWindowPointsLoop05:
    lda.w $0CB9,x
    clc
    adc.w #$0010
    sta.w $0CB9,x
    lda.w $0CF9,x
    clc
    adc.w #$0010
    sta.w $0CF9,x
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    cpx.w #$0038
    bne FxAdvanceWindowPointsLoop05
    sep #$20
    rts
FxAdvanceWindowPointsEnd:
.ENDS

; Read count then seven-byte records. Add the center and replace X>=240 with 224.
.BANK 1 SLOT 0
.ORG $6D31
.SECTION "OffsetWindowPoints" FORCE
OffsetWindowPoints:
    rep #$20
    lda.w $0000,y
    sta.w $0D64
    lda.w $0002,y
    sta.w $0D66
    sep #$20
    lda.l $C10000,x
    sta.w $0D6F
OffsetWindowPointsLoop17:
    lda.l $C10001,x
    sta.w $0008,y
    rep #$20
    lda.l $C10002,x
    sta.w $0009,y
    lda.w $0D64
    clc
    adc.l $C10004,x
    cmp.w #$00F0
    bcc OffsetWindowPointsAt37
    lda.w #$00E0
OffsetWindowPointsAt37:
    sta.w $000B,y
    lda.w $0D66
    clc
    adc.l $C10006,x
    sta.w $000D,y
    sep #$20
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    dec.w $0D6F
    bne OffsetWindowPointsLoop17
    rts
OffsetWindowPointsEnd:
.ENDS

; AA 0A.0. Invert the high result bit used for vertical reflection.
.BANK 1 SLOT 0
.ORG $6D90
.SECTION "FxToggleResultFlip" FORCE
FxToggleResultFlip:
    lda.w wC1TrackFlip,y
    eor.b #$80
    sta.w wC1TrackFlip,y
    rts
FxToggleResultFlipEnd:
.ENDS

; AA 0A.1. Apply color 10 and update the actor mask starting at the second result.
.BANK 1 SLOT 0
.ORG $6D99
.SECTION "FxRecolorFollowers" FORCE
FxRecolorFollowers:
    lda.b #$0A
    sta.w wC1Param1
    lda.w wC1Results
    dec a
    bne FxRecolorFollowersAt0C
    rts
FxRecolorFollowersAt0C:
    ldx.w #$000E
    pha
    phx
    jsr.w RecolorRemainingResults
    lda.b #$01
    sta.w wC1Param1
    plx
    pla
    jmp.w FxUpdateActorMaskLoop12
FxRecolorFollowersEnd:
.ENDS

; AA 0B.0. Initialize 256 words to FF00 and clear two counters.
.BANK 1 SLOT 0
.ORG $6DBD
.SECTION "FxFillSplitScroll" FORCE
FxFillSplitScroll:
    phy
    rep #$20
    lda.w #$FF00
    ldx.w #$0000
FxFillSplitScrollLoop09:
    sta.w wC1ScrollLines,x
    inx
    inx
    cpx.w #$0200
    bne FxFillSplitScrollLoop09
    stz.w wC1EffectScratch
    stz.w $0D82
    sep #$20
    ply
    rts
FxFillSplitScrollEnd:
.ENDS

; AA 0B.1. Clear high bytes outward from the center, growing by two per pass.
.BANK 1 SLOT 0
.ORG $6DDA
.SECTION "FxExpandSplitScroll" FORCE
FxExpandSplitScroll:
    phy
    inc.w wC1EffectScratch
    inc.w wC1EffectScratch
    lda.w wC1EffectScratch
    sta.w $0D64
    lda.b #$00
    ldx.w #$00E0
    ldy.w #$00E0
FxExpandSplitScrollLoop15:
    sta.w $A201,x
    sta.w $A201,y
    dex
    dex
    iny
    iny
    dec.w $0D64
    bne FxExpandSplitScrollLoop15
    ply
    rts
FxExpandSplitScrollEnd:
.ENDS

; AA 0B.2. Multiply inverted E6 samples by amplitude and mirror negative offsets.
.BANK 1 SLOT 0
.ORG $6E00
.SECTION "FxShapeSplitScroll" FORCE
FxShapeSplitScroll:
    phy
    lda.w wC1TrackAmplitude,y
    sta.l WRMPYA
    ldx.w #$00CE
    ldy.w #$00EE
    rep #$20
    lda.w #$00FF
    sta.w $0D64
    sep #$20
FxShapeSplitScrollLoop18:
    phx
    ldx.w $0D64
    lda.b #$00
    sec
    sbc.l romWaveHeights,x
    sta.l WRMPYB
    dex
    dex
    dex
    stx.w $0D64
    plx
    lda.l RDMPYH
    rep #$20
    and.w #$00FF
    asl a
    sta.w $0D66
    lda.w #$0000
    sec
    sbc.w $0D66
    sta.w wC1ScrollLines,x
    sta.w wC1ScrollLines,y
    sep #$20
    dex
    dex
    iny
    iny
    cpy.w #$0190
    bne FxShapeSplitScrollLoop18
    ply
    rts
FxShapeSplitScrollEnd:
.ENDS

; AA 0C.0. Clear ten bytes and the pair index.
.BANK 1 SLOT 0
.ORG $6E5D
.SECTION "FxResetWindowRadii" FORCE
FxResetWindowRadii:
    rep #$20
    stz.w wC1EffectScratch
    ldx.w #$0000
    lda.w #$0000
FxResetWindowRadiiLoop0B:
    sta.w wC1PlanarBytes,x
    inx
    inx
    cpx.w #$000A
    bne FxResetWindowRadiiLoop0B
    sep #$20
    rts
FxResetWindowRadiiEnd:
.ENDS

; AA 0C.1. Add one through five to successive paired boundaries.
.BANK 1 SLOT 0
.ORG $6E75
.SECTION "FxGrowWindowRadii" FORCE
FxGrowWindowRadii:
    lda.w $0A01
    inc a
    sta.w $0A01
    sta.w $0A02
    lda.w $0A03
    inc a
    inc a
    sta.w $0A03
    sta.w $0A04
    lda.w $0A05
    inc a
    inc a
    inc a
    sta.w $0A05
    sta.w $0A06
    lda.w $0A07
    clc
    adc.b #$04
    sta.w $0A07
    sta.w $0A08
    lda.w $0A09
    clc
    adc.b #$05
    sta.w $0A09
    rts
FxGrowWindowRadiiEnd:
.ENDS

; AA 0C.2. Apply the inverse boundary increments.
.BANK 1 SLOT 0
.ORG $6EAC
.SECTION "FxShrinkWindowRadii" FORCE
FxShrinkWindowRadii:
    lda.w $0A01
    dec a
    sta.w $0A01
    sta.w $0A02
    lda.w $0A03
    dec a
    dec a
    sta.w $0A03
    sta.w $0A04
    lda.w $0A05
    dec a
    dec a
    dec a
    sta.w $0A05
    sta.w $0A06
    lda.w $0A07
    sec
    sbc.b #$04
    sta.w $0A07
    sta.w $0A08
    lda.w $0A09
    sec
    sbc.b #$05
    sta.w $0A09
    rts
FxShrinkWindowRadiiEnd:
.ENDS

; AA 0C.3. Assign the next pair to windows B and A, wrapping at ten bytes.
.BANK 1 SLOT 0
.ORG $6EE3
.SECTION "FxCycleWindowRadii" FORCE
FxCycleWindowRadii:
    ldx.w wC1EffectScratch
    lda.w wC1PlanarBytes,x
    sta.w wC1WindowBRadius
    lda.w $0A01,x
    sta.w wC1WindowARadius
    lda.w wC1EffectScratch
    inc a
    inc a
    sta.w wC1EffectScratch
    cmp.b #$0A
    beq FxCycleWindowRadiiAt1C
    rts
FxCycleWindowRadiiAt1C:
    stz.w wC1EffectScratch
    rts
FxCycleWindowRadiiEnd:
.ENDS

; AA 0D.0. Offset BG2 by the difference between pivot and radius-eight position.
.BANK 1 SLOT 0
.ORG $6F05
.SECTION "FxOrbitBg2" FORCE
FxOrbitBg2:
    rep #$20
    lda.w wC1TrackPivotX,y
    sta.w wC1OrbitX
    lda.w wC1TrackPivotY,y
    sta.w wC1OrbitY
    lda.w wC1TrackSigns,y
    sta.w $0D64
    sep #$20
    lda.b #$08
    sta.w $0D66
    jsr.w CalculateOrbit
    rep #$20
    lda.w wC1OrbitX
    sec
    sbc.w $0D68
    clc
    adc.w wC1Bg2X
    sta.w wC1Bg2X
    lda.w wC1OrbitY
    sec
    sbc.w $0D6A
    clc
    adc.w wC1Bg2Y
    sta.w wC1Bg2Y
    sep #$20
    rts
FxOrbitBg2End:
.ENDS

; AA 0F.0. Clear tile priority for sixteen cells per row above the target.
.BANK 1 SLOT 0
.ORG $6F4C
.SECTION "FxLowerMapPriority" FORCE
FxLowerMapPriority:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    lda.w $0D66
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w $0D7A
    ldx.w #$0000
FxLowerMapPriorityLoop13:
    lda.b #$10
    sta.w $0D79
FxLowerMapPriorityLoop18:
    lda.w $9601,x
    and.b #$DF
    sta.w $9601,x
    inx
    inx
    dec.w $0D79
    bne FxLowerMapPriorityLoop18
    rep #$20
    txa
    clc
    adc.w #$0020
    tax
    sep #$20
    dec.w $0D7A
    bne FxLowerMapPriorityLoop13
    rts
FxLowerMapPriorityEnd:
.ENDS

; AA 0F.1. Start a radius-32 window with sweep lengths 64 and 4.
.BANK 1 SLOT 0
.ORG $6F83
.SECTION "FxSeedWindowSweep" FORCE
FxSeedWindowSweep:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D68
    sta.w wC1WindowAX
    sep #$20
    lda.b #$20
    sta.w wC1WindowARadius
    asl a
    sta.w wC1EffectScratch
    lsr a
    lsr a
    sta.w wC1TrackLoopCount,y
    lda.b #$04
    sta.w $0D81
    rts
FxSeedWindowSweepEnd:
.ENDS

; AA 0F.2. Clear a forward span of window bounds, reducing it by four.
.BANK 1 SLOT 0
.ORG $6FAB
.SECTION "FxShrinkWindowSweep" FORCE
FxShrinkWindowSweep:
    lda.b #$03
    sta.w wC1Param1
    jsr.w FxPlotSelectedWindow
    rep #$20
    txa
    clc
    adc.w $0D32
    sec
    sbc.w #$0090
    tax
    lda.w wC1EffectScratch
    and.w #$00FF
    sta.w $0D64
    lda.w #$00FF
FxShrinkWindowSweepLoop20:
    sta.w $0000,x
    inx
    inx
    inx
    inx
    dec.w $0D64
    bne FxShrinkWindowSweepLoop20
    sep #$20
    dec.w wC1EffectScratch
    dec.w wC1EffectScratch
    dec.w wC1EffectScratch
    dec.w wC1EffectScratch
    rts
FxShrinkWindowSweepEnd:
.ENDS

; AA 0F.3. Clear a backward span, increasing it by four.
.BANK 1 SLOT 0
.ORG $6FE6
.SECTION "FxGrowWindowSweep" FORCE
FxGrowWindowSweep:
    lda.b #$03
    sta.w wC1Param1
    jsr.w FxPlotSelectedWindow
    rep #$20
    txa
    clc
    adc.w $0D32
    clc
    adc.w #$007C
    tax
    lda.w $0D81
    and.w #$00FF
    sta.w $0D64
    lda.w #$00FF
FxGrowWindowSweepLoop20:
    sta.w $0000,x
    dex
    dex
    dex
    dex
    dec.w $0D64
    bne FxGrowWindowSweepLoop20
    sep #$20
    inc.w $0D81
    inc.w $0D81
    inc.w $0D81
    inc.w $0D81
    rts
FxGrowWindowSweepEnd:
.ENDS

; AA 10.0. Select BG1 horizontal scroll and fall through to the common channel setup.
.BANK 1 SLOT 0
.ORG $7025
.SECTION "FxSetBandScroll" FORCE
FxSetBandScroll:
    lda.b #$0D
FxSetBandScrollEnd:
.ENDS

; Use two 112-line runs at A806 and A8E6 on HDMA channel 5.
.BANK 1 SLOT 0
.ORG $7027
.SECTION "InstallBandScroll" FORCE
InstallBandScroll:
    sta.l BBAD5
    lda.b #$42
    sta.l DMAP5
    lda.b #$7E
    sta.l A1B5
    sta.l DASB5
    rep #$20
    lda.w #$0C6F
    sta.l A1TL5
    sep #$20
    lda.b #$F0
    sta.w $0C6F
    sta.w $0C72
    ldx.w #$A806
    stx.w $0C70
    ldx.w #$A8E6
    stx.w $0C73
    stz.w $0C75
    rep #$20
    ldx.w #$0000
InstallBandScrollLoop3B:
    stz.w wC1Hdma5Values,x
    inx
    inx
    cpx.w #$0200
    bne InstallBandScrollLoop3B
    sep #$20
    lda.b #$20
    tsb.w wC1HdmaMask
    rts
InstallBandScrollEnd:
.ENDS

; AA 10.1. Move alternating 56-line bands by four pixels in opposite directions.
.BANK 1 SLOT 0
.ORG $7074
.SECTION "FxScrollOppositeBands" FORCE
FxScrollOppositeBands:
    ldx.w #$0000
FxScrollOppositeBandsLoop03:
    lda.w wC1Hdma5Values,x
    clc
    adc.b #$04
    sta.w wC1Hdma5Values,x
    sta.w $A8E6,x
    lda.w $A876,x
    sec
    sbc.b #$04
    sta.w $A876,x
    sta.w $A956,x
    inx
    inx
    cpx.w #$0070
    bne FxScrollOppositeBandsLoop03
    rts
FxScrollOppositeBandsEnd:
.ENDS

; AA 0E.0. Place at X zero and the indexed party row.
.BANK 1 SLOT 0
.ORG $709B
.SECTION "FxLineUpActor" FORCE
FxLineUpActor:
    phy
    lda.w wC1TrackActor,y
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    jsr.w LocatePartyImage
    ldy.w $0D64
    lda.b #$00
    sta.w wC1PartyX,y
    lda.l ActorLineRows,x
    sta.w wC1PartyY,y
    ply
    rts
FxLineUpActorEnd:
.ENDS

; AA 0E.1. Set low coordinates to (32,112).
.BANK 1 SLOT 0
.ORG $70BB
.SECTION "FxCenterLineActor" FORCE
FxCenterLineActor:
    phy
    lda.w wC1TrackActor,y
    jsr.w LocatePartyImage
    ldy.w $0D64
    lda.b #$20
    sta.w wC1PartyX,y
    lda.b #$70
    sta.w wC1PartyY,y
    ply
    rts
FxCenterLineActorEnd:
.ENDS

; AA 11.0. Clear 224 lines and reuse channel setup for BG2 vertical scroll.
.BANK 1 SLOT 0
.ORG $70DC
.SECTION "FxSetVerticalBands" FORCE
FxSetVerticalBands:
    lda.b #$F7
    sta.w wC1EffectScratch
    stz.w $0D81
    rep #$20
    ldx.w #$0000
FxSetVerticalBandsLoop0D:
    stz.w wC1Hdma5Values,x
    inx
    inx
    cpx.w #$01C0
    bne FxSetVerticalBandsLoop0D
    sep #$20
    lda.b #$10
    jmp.w InstallBandScroll
FxSetVerticalBandsEnd:
.ENDS

; AA 11.1. Change the divisor in 32-step phases and write opposing scroll ramps.
.BANK 1 SLOT 0
.ORG $70FA
.SECTION "FxScaleVerticalBands" FORCE
FxScaleVerticalBands:
    lda.w wC1EffectScratch
    sec
    sbc.b #$02
    sta.w wC1EffectScratch
    inc.w $0D81
    lda.w $0D81
    bit.b #$20
    beq FxScaleVerticalBandsAt1C
    lda.w wC1EffectScratch
    clc
    adc.b #$04
    sta.w wC1EffectScratch
FxScaleVerticalBandsAt1C:
    rep #$20
    lda.w #$FFFF
    sta.l WRDIVL
    sep #$20
    lda.w wC1EffectScratch
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    lda.l RDDIVL
    sta.w $0D64
    stz.w $0D65
    phy
    rep #$20
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    ldx.w #$0100
    ldy.w #$0100
FxScaleVerticalBandsLoop50:
    lda.w $0D66
    clc
    adc.w $0D64
    sta.w $0D66
    lda.w $0D67
    sta.w wC1Hdma5Values,x
    lda.w #$0000
    sec
    sbc.w $0D67
    sta.w wC1Hdma5Values,y
    iny
    iny
    dex
    dex
    bne FxScaleVerticalBandsLoop50
    sep #$20
    ply
    rts
FxScaleVerticalBandsEnd:
.ENDS

; AA 11.2. Accumulate an angle-dependent displacement backward from target bottom.
.BANK 1 SLOT 0
.ORG $716E
.SECTION "FxSlopeAboveTarget" FORCE
FxSlopeAboveTarget:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D66
    clc
    adc.w $0D68
    asl a
    tax
    lda.w $0D68
    asl a
    sta.w $0D6A
    phx
    lda.w wC1TrackSigns,y
    and.w #$01FF
    tax
    lda.l romArcA,x
    and.w #$00FF
    asl a
    asl a
    sta.w $0D64
    stz.w $0D66
    stz.w $0D68
    plx
FxSlopeAboveTargetLoop33:
    lda.w $0D66
    sec
    sbc.w $0D64
    sta.w $0D66
    lda.w $0D68
    sbc.w #$0000
    sta.w $0D68
    lda.w $0D67
    sta.w wC1Hdma5Values,x
    dex
    dex
    bne FxSlopeAboveTargetLoop33
    sep #$20
    rts
FxSlopeAboveTargetEnd:
.ENDS

; AA 12.0. Set Y=80 and align left of the actor.
.BANK 1 SLOT 0
.ORG $71C9
.SECTION "FxPlaceHighRow" FORCE
FxPlaceHighRow:
    rep #$20
    lda.w #$0050
    sta.w wC1TrackY,y
    sep #$20
    bra AlignLeftOfActor
FxPlaceHighRowEnd:
.ENDS

; AA 12.1. Set Y=128 with the same X anchor.
.BANK 1 SLOT 0
.ORG $71D5
.SECTION "FxPlaceMiddleRow" FORCE
FxPlaceMiddleRow:
    rep #$20
    lda.w #$0080
    sta.w wC1TrackY,y
    sep #$20
    bra AlignLeftOfActor
FxPlaceMiddleRowEnd:
.ENDS

; AA 12.2. Set Y=176 with the same X anchor.
.BANK 1 SLOT 0
.ORG $71E1
.SECTION "FxPlaceLowRow" FORCE
FxPlaceLowRow:
    rep #$20
    lda.w #$00B0
    sta.w wC1TrackY,y
    sep #$20
FxPlaceLowRowEnd:
.ENDS

; Subtract 32 from actor center X.
.BANK 1 SLOT 0
.ORG $71EB
.SECTION "AlignLeftOfActor" FORCE
AlignLeftOfActor:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0020
    sta.w wC1TrackX,y
    sep #$20
    rts
AlignLeftOfActorEnd:
.ENDS

; AA 13.0. Select coordinate pair zero.
.BANK 1 SLOT 0
.ORG $7208
.SECTION "FxUseFirstPoint" FORCE
FxUseFirstPoint:
    ldx.w #$0000
    bra LoadTargetPoint
FxUseFirstPointEnd:
.ENDS

; AA 13.1. Select pair one.
.BANK 1 SLOT 0
.ORG $720D
.SECTION "FxUseSecondPoint" FORCE
FxUseSecondPoint:
    ldx.w #$0002
    bra LoadTargetPoint
FxUseSecondPointEnd:
.ENDS

; AA 13.2. Select pair two.
.BANK 1 SLOT 0
.ORG $7212
.SECTION "FxUseThirdPoint" FORCE
FxUseThirdPoint:
    ldx.w #$0004
    bra LoadTargetPoint
FxUseThirdPointEnd:
.ENDS

; AA 13.3. Select pair three.
.BANK 1 SLOT 0
.ORG $7217
.SECTION "FxUseFourthPoint" FORCE
FxUseFourthPoint:
    ldx.w #$0006
    bra LoadTargetPoint
FxUseFourthPointEnd:
.ENDS

; AA 12.3. Select pair four from the preceding group.
.BANK 1 SLOT 0
.ORG $721C
.SECTION "FxUseFifthPoint" FORCE
FxUseFifthPoint:
    ldx.w #$0008
FxUseFifthPointEnd:
.ENDS

; Use ten bytes per target and clear both high position bytes.
.BANK 1 SLOT 0
.ORG $721F
.SECTION "LoadTargetPoint" FORCE
LoadTargetPoint:
    lda.w wC1TrackTarget,y
    and.b #$07
    sta.l WRMPYA
    lda.b #$0A
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    txa
    clc
    adc.l RDMPYL
    tax
    sep #$20
    lda.l TargetPoints,x
    sta.w wC1TrackX,y
    lda.l TargetPoints+$1,x
    sta.w wC1TrackY,y
    lda.b #$00
    sta.w wC1TrackXHigh,y
    sta.w wC1TrackYHigh,y
    rts
LoadTargetPointEnd:
.ENDS
