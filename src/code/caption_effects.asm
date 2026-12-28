; AA. Alternate between two requests using bit zero of AD.
.BANK 3 SLOT 0
.ORG $E750
.SECTION "ToggleCaptionSound" FORCE
ToggleCaptionSound:
    ldx.b captionCursor
    lda.b $AD
    bit.b #$01
    bne ToggleCaptionSoundAt15
    lda.l CaptionBank+1,x
    jsr.w PlayArmyEffect1A
    lda.b #$01
    tsb.b $AD
    bra ToggleCaptionSoundAt20
ToggleCaptionSoundAt15:
    lda.l CaptionBank+1,x
    jsr.w PlayArmyEffect19
    lda.b #$01
    trb.b $AD
ToggleCaptionSoundAt20:
    rts
ToggleCaptionSoundEnd:
.ENDS

; AB. Supply FD as the second port argument.
.BANK 3 SLOT 0
.ORG $E771
.SECTION "ToggleCaptionSoundFD" FORCE
ToggleCaptionSoundFD:
    lda.b #$FD
ToggleCaptionArgument:
    sta.l cpuMailboxParam
    ldx.b captionCursor
    lda.b $AD
    bit.b #$01
    bne ToggleCaptionSoundFDAt1B
    lda.l CaptionBank+1,x
    jsr.w PlayArmyEffect1AWithParam
    lda.b #$01
    tsb.b $AD
    bra ToggleCaptionSoundFDAt26
ToggleCaptionSoundFDAt1B:
    lda.l CaptionBank+1,x
    jsr.w PlayArmyEffect19WithParam
    lda.b #$01
    trb.b $AD
ToggleCaptionSoundFDAt26:
    rts
ToggleCaptionSoundFDEnd:
.ENDS

; AC. Use 02 with the same pair of entry points.
.BANK 3 SLOT 0
.ORG $E798
.SECTION "ToggleCaptionSound02" FORCE
ToggleCaptionSound02:
    lda.b #$02
    bra ToggleCaptionArgument
ToggleCaptionSound02End:
.ENDS

; AD. Point the party digits to B260 and hide the sprite.
.BANK 3 SLOT 0
.ORG $E79C
.SECTION "UseFirstPartyDigits" FORCE
UseFirstPartyDigits:
    ldx.w #$B260
    stx.w wCaptionDigitsA
    rep #$20
    lda.w #$0000
    sta.w $3E5B
    lda.w #$E001
    sta.w $3E59
    sep #$20
    rts
UseFirstPartyDigitsEnd:
.ENDS

; AD. Point the enemy digits to B260.
.BANK 3 SLOT 0
.ORG $E7B3
.SECTION "UseFirstEnemyDigits" FORCE
UseFirstEnemyDigits:
    ldx.w #$B260
    stx.w wCaptionDigitsB
    rep #$20
    lda.w #$0000
    sta.w $3E5F
    lda.w #$E001
    sta.w $3E5D
    sep #$20
    rts
UseFirstEnemyDigitsEnd:
.ENDS

; AE. Select B266 for the party.
.BANK 3 SLOT 0
.ORG $E7CA
.SECTION "UseSecondPartyDigits" FORCE
UseSecondPartyDigits:
    ldx.w #$B266
    stx.w wCaptionDigitsA
    rep #$20
    lda.w #$0000
    sta.w $3E5B
    lda.w #$E001
    sta.w $3E59
    sep #$20
    rts
UseSecondPartyDigitsEnd:
.ENDS

; AE. Select B266 for the enemy.
.BANK 3 SLOT 0
.ORG $E7E1
.SECTION "UseSecondEnemyDigits" FORCE
UseSecondEnemyDigits:
    ldx.w #$B266
    stx.w wCaptionDigitsB
    rep #$20
    lda.w #$0000
    sta.w $3E5F
    lda.w #$E001
    sta.w $3E5D
    sep #$20
    rts
UseSecondEnemyDigitsEnd:
.ENDS

; AF. Use the nibbles of 6C as column and row. Advance
; from byte offset 0140, repeating a tile word.
.BANK 3 SLOT 0
.ORG $E7F8
.SECTION "FillCaptionMapRun" FORCE
FillCaptionMapRun:
    ldx.b captionCursor
    lda.b $6C
    and.b #$0F
    asl a
    sta.b $32
    stz.b $33
    lda.b #$00
    xba
    lda.b $6C
    and.b #$F0
    rep #$20
    asl a
    asl a
    clc
    adc.b $32
    sta.b $32
    lda.l CaptionBank+2,x
    sta.b armyCounter
    sep #$20
    lda.b #$7F
    sta.b captionSourceBank
    lda.l CaptionBank+4,x
    sta.b $30
    stz.b $31
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    rep #$20
    asl a
    asl a
    tax
    lda.l CaptionMapTargets,x
    clc
    adc.w #$0140
    clc
    adc.b $32
    sta.b captionSource
    ldy.w #$0000
    lda.b armyCounter
FillCaptionMapRunLoop4D:
    sta [captionSource],y
    iny
    iny
    dec.b $30
    bne FillCaptionMapRunLoop4D
    sep #$20
    rts
FillCaptionMapRunEnd:
.ENDS

; B0. Wrap the selector at six. Apply EF:D771 descriptors
; with intervening waits. Switch the layer shadows and sprites.
.BANK 3 SLOT 0
.ORG $E850
.SECTION "LoadArmyCaptionStage" FORCE
LoadArmyCaptionStage:
    lda.b #$40
    tsb.b armyMessageMode
    lda.b #$00
    xba
    lda.w $7F5C
    cmp.b #$06
    bcc LoadArmyCaptionStageAt13
    lda.b #$00
    sta.w $7F5C
LoadArmyCaptionStageAt13:
    asl a
    asl a
    tax
    phx
    lda.b #$00
    xba
    lda.l $EFD771,x
    jsr.w LoadArmyMap
    jsr.w WaitStrategyFrame
    lda.b #$7F
    sta.b captionSourceBank
    lda.b #$00
    xba
    lda.b #$01
    jsr.w TransferCaptionMap
    jsr.w WaitStrategyFrame
    plx
    phx
    lda.l $EFD772,x
    jsr.w LoadArmyMapColors
    jsr.w SaveCaptionColors
    jsr.w WaitStrategyFrame
    plx
    phx
    lda.b #$00
    xba
    lda.l $EFD774,x
    jsr.w LoadArmyTerrain
    jsr.w WaitStrategyFrame
    plx
    lda.b #$C0
    trb.w $0042
    lda.b #$40
    trb.b armyMessageMode
    lda.l $EFD773,x
    jsr.w PlaySecondaryCaption
    jsr.w WaitStrategyFrame
    lda.b #$40
    tsb.b armyMessageMode
    lda.b #$19
    sta.w $0003
    stz.w $0004
    jsr.w RevealCaptionDigits
    jsr.w SnapshotArmyScreen
    lda.b #$59
    sta.w $0003
    lda.b #$F3
    sta.w $0004
    jsr.w HideCaptionDigits
    rts
LoadArmyCaptionStageEnd:
.ENDS

; B1. Save four groups of 128 bytes to 3BFD.
.BANK 3 SLOT 0
.ORG $E8D5
.SECTION "SnapshotCaptionStage" FORCE
SnapshotCaptionStage:
    ldx.w #$0000
SnapshotCaptionStageLoop03:
    lda.w wCaptionPalette,x
    sta.w wCaptionSceneColors,x
    lda.w $367D,x
    sta.w $3C7D,x
    lda.w $36FD,x
    sta.w $3CFD,x
    lda.w $377D,x
    sta.w $3D7D,x
    inx
    cpx.w #$0080
    bcc SnapshotCaptionStageLoop03
    inc.b captionPaletteDirty
    rts
SnapshotCaptionStageEnd:
.ENDS

; B2. Keep the first 32 colors and restore the rest.
.BANK 3 SLOT 0
.ORG $E8F9
.SECTION "RestoreCaptionStage" FORCE
RestoreCaptionStage:
    rep #$20
    ldx.w #$0040
RestoreCaptionStageLoop05:
    lda.w wCaptionSceneColors,x
    sta.w wCaptionPalette,x
    inx
    inx
    cpx.w #$0200
    bcc RestoreCaptionStageLoop05
    sep #$20
    inc.b captionPaletteDirty
    rts
RestoreCaptionStageEnd:
.ENDS

; B3. Save two positions. Hide two groups of six at E0.
.BANK 3 SLOT 0
.ORG $E910
.SECTION "HideCaptionDigits" FORCE
HideCaptionDigits:
    phy
    rep #$20
    lda.w $3E59
    sta.w $3E1D
    lda.w #$E101
    sta.w $3E59
    lda.w $3E5D
    sta.w $3E21
    lda.w #$E101
    sta.w $3E5D
    sep #$20
    ldx.w #$0004
    ldy.w #$001C
    lda.b #$06
    sta.b armyTemp
    lda.b #$E0
HideCaptionDigitsLoop29:
    sta.w $3E26,x
    sta.w $3E26,y
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec.b armyTemp
    bne HideCaptionDigitsLoop29
    ply
    rts
HideCaptionDigitsEnd:
.ENDS

; B4. Restore the two positions and move the groups to C8.
.BANK 3 SLOT 0
.ORG $E94D
.SECTION "RevealCaptionDigits" FORCE
RevealCaptionDigits:
    phy
    rep #$20
    lda.w $3E1D
    sta.w $3E59
    lda.w $3E21
    sta.w $3E5D
    sep #$20
    ldx.w #$0004
    ldy.w #$001C
    lda.b #$06
    sta.b armyTemp
    lda.b #$C8
RevealCaptionDigitsLoop1D:
    sta.w $3E26,x
    sta.w $3E26,y
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    dec.b armyTemp
    bne RevealCaptionDigitsLoop1D
    ply
    rts
RevealCaptionDigitsEnd:
.ENDS

; B5. Resolve a group of five rows at FA:AF41 through
; the scenario ID. Start at destination byte 0060.
.BANK 3 SLOT 0
.ORG $E97E
.SECTION "ApplyArmyPalettes" FORCE
ApplyArmyPalettes:
    phy
    ldx.b $54
    lda.l $EFC060,x
    sta.b armyFactor
    lda.b #$05
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    ldy.w #$0060
    lda.b #$05
    sta.b armyCounter
ApplyArmyPalettesLoop19:
    phx
    lda.b #$00
    xba
    lda.l $FAAF41,x
    jsr.w LoadCaptionColorRow
    plx
    inx
    dec.b armyCounter
    bne ApplyArmyPalettesLoop19
    ply
    rts
ApplyArmyPalettesEnd:
.ENDS

; B6. Saturating addition from the second palette snapshot.
.BANK 3 SLOT 0
.ORG $E9AA
.SECTION "LightenSavedCaption" FORCE
LightenSavedCaption:
    ldx.b captionCursor
    lda.l CaptionBank+3,x
    sta.b armyTemp
    stz.b armyParam
    lda.b #$00
    xba
    lda.w wCaptionLight,y
    rep #$20
    sta.b armyCounter
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $30
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $32
    lda.l CaptionBank+1,x
    tax
LightenSavedCaptionLoop27:
    lda.w wCaptionSavedColors,x
    and.w #$001F
    clc
    adc.b armyCounter
    cmp.w #$001F
    bcc LightenSavedCaptionAt38
    lda.w #$001F
LightenSavedCaptionAt38:
    sta.b $34
    lda.w wCaptionSavedColors,x
    and.w #$03E0
    clc
    adc.b $30
    cmp.w #$03E0
    bcc LightenSavedCaptionAt4B
    lda.w #$03E0
LightenSavedCaptionAt4B:
    ora.b $34
    sta.b $34
    lda.w wCaptionSavedColors,x
    and.w #$7C00
    clc
    adc.b $32
    cmp.w #$7C00
    bcc LightenSavedCaptionAt60
    lda.w #$7C00
LightenSavedCaptionAt60:
    ora.b $34
    sta.w wCaptionPalette,x
    inx
    inx
    dec.b armyTemp
    bne LightenSavedCaptionLoop27
    sep #$20
    inc.b captionPaletteDirty
    rts
LightenSavedCaptionEnd:
.ENDS

; B7. Saturating subtraction from the same snapshot.
.BANK 3 SLOT 0
.ORG $EA1A
.SECTION "DarkenSavedCaption" FORCE
DarkenSavedCaption:
    ldx.b captionCursor
    lda.l CaptionBank+3,x
    sta.b armyTemp
    stz.b armyParam
    lda.b #$00
    xba
    lda.w wCaptionLight,y
    rep #$20
    sta.b armyCounter
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $30
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $32
    lda.l CaptionBank+1,x
    tax
DarkenSavedCaptionLoop27:
    lda.w wCaptionSavedColors,x
    and.w #$001F
    sec
    sbc.b armyCounter
    bcs DarkenSavedCaptionAt35
    lda.w #$0000
DarkenSavedCaptionAt35:
    sta.b $34
    lda.w wCaptionSavedColors,x
    and.w #$03E0
    sec
    sbc.b $30
    bcs DarkenSavedCaptionAt45
    lda.w #$0000
DarkenSavedCaptionAt45:
    ora.b $34
    sta.b $34
    lda.w wCaptionSavedColors,x
    and.w #$7C00
    sec
    sbc.b $32
    bcs DarkenSavedCaptionAt57
    lda.w #$0000
DarkenSavedCaptionAt57:
    ora.b $34
    sta.w wCaptionPalette,x
    inx
    inx
    dec.b armyTemp
    bne DarkenSavedCaptionLoop27
    sep #$20
    inc.b captionPaletteDirty
    rts
DarkenSavedCaptionEnd:
.ENDS

; B8. Channel five. Write two 112-line values, zero and 32.
.BANK 3 SLOT 0
.ORG $EA81
.SECTION "SplitCaptionScroll" FORCE
SplitCaptionScroll:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.l BBAD5
    lda.b #$42
    sta.l DMAP5
    rep #$20
    lda.w #$16CC
    sta.l A1TL5
    lda.w #$1721
    sta.w $16CD
    lda.w #$1723
    sta.w $16D0
    stz.w $16D2
    lda.w #$0000
    sta.w wCaptionFirstBand
    lda.w #$0020
    sta.w wCaptionLastBand
    sep #$20
    lda.b #$7F
    sta.l A1B5
    sta.l DASB5
    lda.b #$70
    sta.w $16CC
    lda.b #$70
    sta.w $16CF
    lda.b #$20
    tsb.w $0042
    rts
SplitCaptionScrollEnd:
.ENDS

; B9. Add separate words to each band.
.BANK 3 SLOT 0
.ORG $EAD1
.SECTION "OffsetCaptionBands" FORCE
OffsetCaptionBands:
    ldx.b captionCursor
    rep #$20
    lda.w wCaptionFirstBand
    clc
    adc.l CaptionBank+1,x
    sta.w wCaptionFirstBand
    lda.w wCaptionLastBand
    clc
    adc.l CaptionBank+3,x
    sta.w wCaptionLastBand
    sep #$20
    rts
OffsetCaptionBandsEnd:
.ENDS

; BA. Assign one byte in the 7F44 array.
.BANK 3 SLOT 0
.ORG $EAEE
.SECTION "SetArmyCaptionRegister" FORCE
SetArmyCaptionRegister:
    phy
    ldx.b captionCursor
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    tay
    lda.l CaptionBank+2,x
    sta.w $7F44,y
    ply
    rts
SetArmyCaptionRegisterEnd:
.ENDS

; BB. Add modulo 256 in that array.
.BANK 3 SLOT 0
.ORG $EB02
.SECTION "AddArmyCaptionRegister" FORCE
AddArmyCaptionRegister:
    phy
    ldx.b captionCursor
    lda.b #$00
    xba
    lda.l CaptionBank+1,x
    tay
    lda.l CaptionBank+2,x
    clc
    adc.w $7F44,y
    sta.w $7F44,y
    ply
    rts
AddArmyCaptionRegisterEnd:
.ENDS

; BE. Configure indirect pointers and zero two overlapping
; 01C0-byte ranges at the supplied offset.
.BANK 3 SLOT 0
.ORG $EB1A
.SECTION "ClearCaptionChannel" FORCE
ClearCaptionChannel:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.b armyCounter
    stz.b $2F
    lda.l CaptionBank+2,x
    sta.b $30
    lda.l CaptionBank+5,x
    sta.b $34
    lda.l CaptionBank+6,x
    sta.b $36
    stz.b $37
    rep #$20
    lda.l CaptionBank+3,x
    sta.b $32
    ldx.b armyCounter
    lda.w #$0E78
    clc
    adc.b $32
    sta.l A1TL0,x
    sep #$20
    lda.b $34
    sta.l DMAP0,x
    lda.b $30
    sta.l BBAD0,x
    lda.b #$7F
    sta.l A1B0,x
    sta.l DASB0,x
    ldx.b $32
    lda.b #$F0
    sta.w $0E78,x
    sta.w $0E7B,x
    stz.w $0E7E,x
    rep #$20
    lda.w #$0ECD
    clc
    adc.b $32
    sta.w $0E79,x
    lda.w #$0FAD
    clc
    adc.b $32
    sta.w $0E7C,x
    lda.b $36
    bne ClearCaptionChannelAt78
    lda.w #$0F3D
    clc
    adc.b $32
    sta.w $0E7C,x
ClearCaptionChannelAt78:
    lda.w #$0ECD
    clc
    adc.b $32
    sta.b captionSource
    lda.w #$0FAD
    clc
    adc.b $32
    sta.b captionSecondPtr
    sep #$20
    lda.b #$7F
    sta.b captionSourceBank
    sta.b captionSecondBank
    ldy.w #$0000
    tya
ClearCaptionChannelLoop94:
    sta [captionSource],y
    sta [captionSecondPtr],y
    iny
    cpy.w #$01C0
    bcc ClearCaptionChannelLoop94
    rts
ClearCaptionChannelEnd:
.ENDS

; BF. Select a setup handler using the second word.
.BANK 3 SLOT 0
.ORG $EBB9
.SECTION "StartCaptionChannel" FORCE
StartCaptionChannel:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.b armyCounter
    clc
    adc.w #$0ECD
    sta.b captionSource
    lda.l CaptionBank+3,x
    sta.b $30
    tax
    sep #$20
    lda.b #$7F
    sta.b captionSourceBank
    jmp (CaptionChannelStarts,x)
StartCaptionChannelEnd:
.ENDS

; Repeat each value seven times. Increase by 10 hex
; for sixteen groups and reverse for the next sixteen.
.BANK 3 SLOT 0
.ORG $EBDE
.SECTION "MakeCaptionRamp" FORCE
MakeCaptionRamp:
    lda.b #$03
    sta.b $32
    ldy.w #$00E0
    lda.b #$10
    sta.b $36
MakeCaptionRampLoop0B:
    lda.b #$07
    sta.b $34
    lda.b $32
MakeCaptionRampLoop11:
    sta [captionSource],y
    iny
    dec.b $34
    bne MakeCaptionRampLoop11
    clc
    adc.b #$10
    sta.b $32
    dec.b $36
    bne MakeCaptionRampLoop0B
    lda.b #$10
    sta.b $36
MakeCaptionRampLoop25:
    lda.b #$07
    sta.b $34
    lda.b $32
MakeCaptionRampLoop2B:
    sta [captionSource],y
    iny
    dec.b $34
    bne MakeCaptionRampLoop2B
    sec
    sbc.b #$10
    sta.b $32
    dec.b $36
    bne MakeCaptionRampLoop25
    rts
MakeCaptionRampEnd:
.ENDS

; Construct seven segments, with the last two using
; pointer 000A exactly as stored.
.BANK 3 SLOT 0
.ORG $EC1A
.SECTION "MakeCaptionBands" FORCE
MakeCaptionBands:
    ldx.b armyCounter
    lda.b #$10
    sta.w $0E78,x
    lda.b #$08
    sta.w $0E7B,x
    lda.b #$08
    sta.w $0E7E,x
    lda.b #$08
    sta.w $0E81,x
    lda.b #$08
    sta.w $0E84,x
    lda.b #$50
    sta.w $0E87,x
    lda.b #$70
    sta.w $0E8A,x
    stz.w $0E8D,x
    rep #$20
    lda.w #$0ECD
    clc
    adc.b armyCounter
    sta.w $0E79,x
    inc a
    inc a
    sta.w $0E7C,x
    inc a
    inc a
    sta.w $0E7F,x
    inc a
    inc a
    sta.w $0E82,x
    inc a
    inc a
    sta.w $0E85,x
    lda.w #$000A
    sta.w $0E88,x
    lda.w #$000A
    sta.w $0E8B,x
    sep #$20
    rts
MakeCaptionBandsEnd:
.ENDS

; C0. Use the second word as a byte offset in the update table.
.BANK 3 SLOT 0
.ORG $EC70
.SECTION "StepCaptionChannel" FORCE
StepCaptionChannel:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    sta.b armyCounter
    clc
    adc.w #$0ECD
    sta.b captionSource
    lda.l CaptionBank+3,x
    sta.b $30
    tax
    sep #$20
    lda.b #$7F
    sta.b captionSourceBank
    jmp (CaptionChannelSteps,x)
StepCaptionChannelEnd:
.ENDS

; Rotate the 448-byte buffer left by one.
.BANK 3 SLOT 0
.ORG $EC95
.SECTION "RotateCaptionRamp" FORCE
RotateCaptionRamp:
    ldy.w #$0000
    tyx
    lda [captionSource],y
    pha
    iny
RotateCaptionRampLoop08:
    phy
    lda [captionSource],y
    txy
    sta [captionSource],y
    ply
    iny
    inx
    cpy.w #$01BF
    bcc RotateCaptionRampLoop08
    pla
    txy
    sta [captionSource],y
    rts
RotateCaptionRampEnd:
.ENDS

; Four three-byte accumulators receive fixed increments.
; Copy the upper words into the display table.
.BANK 3 SLOT 0
.ORG $ECB0
.SECTION "AdvanceCaptionBands" FORCE
AdvanceCaptionBands:
    ldx.w #$0000
    txy
    rep #$20
    lda.w #$0004
    sta.b $32
AdvanceCaptionBandsLoop0B:
    lda.w $1C2B,x
    clc
    adc.l $C3ECDD,x
    sta.w $1C2B,x
    bcc AdvanceCaptionBandsAt1B
    inc.w $1C2D,x
AdvanceCaptionBandsAt1B:
    lda.w $1C2C,x
    sta.w $1B4D,y
    inx
    inx
    inx
    iny
    iny
    dec.b $32
    bne AdvanceCaptionBandsLoop0B
    sep #$20
    rts
AdvanceCaptionBandsEnd:
.ENDS
