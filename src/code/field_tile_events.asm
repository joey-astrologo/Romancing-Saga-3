; Preserve the ID while updating the 7F plane. Use the
; primary ring for timed mode 1, secondary otherwise.
.BANK 63 SLOT 0
.ORG $1B3C
.SECTION "DrawTimedStamp" FORCE
DrawTimedStamp:
    rep #$20
    and.w #$00FF
    pha
    sta.b dpLayoutStamp
    lda.b dpTimedArgument
    sta.b dpLayoutRow
    lda.b dpTimedMode
    and.w #$00FF
    cmp.w #$0001
    beq DrawTimedStampAt1D
    lda.w wMapLayerTwo
    sta.b dpMapDestination
    bra DrawTimedStampAt22
DrawTimedStampAt1D:
    lda.w wMapLayerOne
    sta.b dpMapDestination
DrawTimedStampAt22:
    stz.b dpLayoutOldColor
    sep #$20
    lda.b #$7F
    sta.b dpLayoutOutputBank
    phx
    jsr.w PutLayoutStamp
    plx
    rep #$20
    pla
    sta.b dpLayoutStamp
    sep #$20
    lda.b dpTimedArgument
    sta.b dpLayoutRow
    lda.b dpTimedMode
    cmp.b #$01
    beq DrawTimedStampAt6C
    lda.w wLayerLeft2
    sta.b dpPatchLeft
    lda.w wLayerRight2
    sta.b dpPatchRight
    lda.w wLayerRingLeft2
    sta.b dpPatchRingX
    lda.w wLayerTop2
    sta.b dpPatchTop
    lda.w wLayerBottom2
    sta.b dpPatchBottom
    lda.w wLayerRingTop2
    sta.b dpPatchRingY
    rep #$20
    lda.w wLayerNW2
    and.w #$FC00
    sta.b dpPatchPage
    sep #$20
    bra DrawTimedStampAt96
DrawTimedStampAt6C:
    lda.w wLayerLeft
    sta.b dpPatchLeft
    lda.w wLayerRight
    sta.b dpPatchRight
    lda.w wLayerRingLeft
    sta.b dpPatchRingX
    lda.w wLayerTop
    sta.b dpPatchTop
    lda.w wLayerBottom
    sta.b dpPatchBottom
    lda.w wLayerRingTop
    sta.b dpPatchRingY
    rep #$20
    lda.w wLayerNW
    and.w #$FC00
    sta.b dpPatchPage
    sep #$20
DrawTimedStampAt96:
    phx
    jsr.w PatchVisibleStamp
    plx
    rts
DrawTimedStampEnd:
.ENDS

; Stamp 2E, position 3206 and VRAM page 6800. Queue
; without the usual visible-bounds check.
.BANK 63 SLOT 0
.ORG $1BD8
.SECTION "DrawFixedStamp" FORCE
DrawFixedStamp:
    rep #$20
    lda.w #$002E
    sta.b dpLayoutStamp
    lda.w #$3206
    sta.b dpTimedArgument
    sta.b dpLayoutRow
    lda.w #$6800
    and.w #$FC00
    sta.b dpPatchPage
    sep #$20
    phx
    jsr.w QueueFixedStamp
    plx
    rts
DrawFixedStampEnd:
.ENDS

; Return for a stamp outside the animated range.
.BANK 63 SLOT 0
.ORG $1BF6
.SECTION "SkipAnimatedStamp" FORCE
SkipAnimatedStamp:
    rts
SkipAnimatedStampEnd:
.ENDS

; Examine both remap cutoffs. Search four-byte records
; beginning at D149 for the matching stamp.
.BANK 63 SLOT 0
.ORG $1BF7
.SECTION "CheckAnimatedStamp" FORCE
CheckAnimatedStamp:
    lda.w wBlockCutB
    beq SkipAnimatedStamp
    lda.w wBlockCutA
    beq CheckAnimatedStampAt1A
    cmp.w wBlockCutB
    bcs CheckAnimatedStampAt22
CheckAnimatedStampLoop0F:
    lda.w wBlockCutB
    cmp.b dpLayoutStamp
    beq CheckAnimatedStampAt38
    bcs SkipAnimatedStamp
    bra CheckAnimatedStampAt38
CheckAnimatedStampAt1A:
    lda.w wBlockCutB
    cmp.w wBlockCutA
    bcs CheckAnimatedStampLoop0F
CheckAnimatedStampAt22:
    lda.w wBlockCutA
    beq CheckAnimatedStampAt2F
    cmp.b dpLayoutStamp
    beq SkipAnimatedStamp
    bcs CheckAnimatedStampAt2F
    bra SkipAnimatedStamp
CheckAnimatedStampAt2F:
    lda.w wBlockCutB
    cmp.b dpLayoutStamp
    beq CheckAnimatedStampAt38
    bcs SkipAnimatedStamp
CheckAnimatedStampAt38:
    ldx.w #$0000
    lda.w wMapRanges
    sta.b dpSmallRepeat
CheckAnimatedStampLoop40:
    beq CheckAnimatedStampAt51
    lda.b dpLayoutStamp
    cmp.w wAnimationStamp,x
    beq RegisterAnimatedStamp
    inx
    inx
    inx
    inx
    dec.b dpSmallRepeat
    bra CheckAnimatedStampLoop40
CheckAnimatedStampAt51:
    rts
CheckAnimatedStampEnd:
.ENDS

; Allocate by byte offset D176. Record cue, attributes,
; base ID and palette substitution. If requested stagger the
; initial delay with D146 and optionally add 32 times phase.
.BANK 63 SLOT 0
.ORG $1C49
.SECTION "RegisterAnimatedStamp" FORCE
RegisterAnimatedStamp:
    ldy.w wAnimationCursor
    sta.w wSmallBase,y
    lda.b dpLayoutAttr
    and.b #$C0
    sta.w wSmallFlip,y
    rep #$20
    lda.b $B4
    sta.w wSmallFromPalette,y
    sep #$20
    lda.w wAnimationOnFrame,x
    sta.w wSmallOnFrame,y
    lda.w wAnimationCue,x
    sta.w wSmallCue,y
    tdc
    lda.w wAnimationType,x
    sta.w wAnimationFlags
    and.b #$7F
    sta.w wSmallSlots,y
    tax
    lda.l SmallFramePeriods,x
    and.b #$7F
    sta.w wSmallDelay,y
    sta.w wSmallPeriod,y
    lda.w wAnimationFlags
    bit.b #$80
    beq RegisterAnimatedStampAt71
    lda.w wSmallDelay,y
    sta.b dpSmallRepeat
    lda.w wAnimationPhase
RegisterAnimatedStampLoop4A:
    sec
    sbc.b dpSmallRepeat
    beq RegisterAnimatedStampAt51
    bcs RegisterAnimatedStampLoop4A
RegisterAnimatedStampAt51:
    clc
    adc.b dpSmallRepeat
    sta.w wSmallDelay,y
    lda.l SmallFramePeriods,x
    bit.b #$80
    beq RegisterAnimatedStampAt6E
    lda.w wAnimationPhase
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w wSmallDelay,y
    sta.w wSmallDelay,y
RegisterAnimatedStampAt6E:
    inc.w wAnimationPhase
RegisterAnimatedStampAt71:
    lda.b #$00
    sta.w wSmallFrame,y
    lda.b dpMapLayer
    sta.w wSmallLayer,y
    lda.b dpLayoutRow
    sta.w wSmallRow,y
    lda.b dpLayoutColumn
    sta.w wSmallColumn,y
    rep #$20
    lda.b $96
    sta.w wSmallPlane,y
    tya
    clc
    adc.w #$0010
    sta.w wAnimationCursor
    sep #$20
    rts
RegisterAnimatedStampEnd:
.ENDS

; Walk eight-byte records until the first byte is zero.
.BANK 63 SLOT 0
.ORG $1CE0
.SECTION "DrawMapChests" FORCE
DrawMapChests:
    ldx.w #$0000
DrawMapChestsLoop03:
    lda.w wChests,x
    beq DrawMapChestsAt0D
    jsr.w DrawInitialChest
    bra DrawMapChestsLoop03
DrawMapChestsAt0D:
    rts
DrawMapChestsEnd:
.ENDS

; Read the persistent bit. Add one to the default stamp
; for an opened chest. Draw to its selected 7F layer.
.BANK 63 SLOT 0
.ORG $1CEE
.SECTION "DrawInitialChest" FORCE
DrawInitialChest:
    lda.w wChestX,x
    sta.b dpLayoutColumn
    lda.w wChestY,x
    sta.b dpLayoutRow
    lda.w wChestStage
    sta.b dpLayoutStamp
    stz.b dpLayoutAttr
    stz.b $B4
    stz.b $B5
    lda.w wChestFlag,x
    jsr.w ReadChestFlag
    beq DrawInitialChestAt1F
    inc.b dpLayoutStamp
DrawInitialChestAt1F:
    rep #$20
    lda.w wChests,x
    and.w #$00C0
    asl a
    asl a
    xba
    asl a
    phx
    tax
    lda.w $D2D7,x
    plx
    sta.b $96
    sep #$20
    lda.b #$7F
    sta.b $98
    phx
    jsr.w PutLayoutStamp
    plx
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    sep #$20
    rts
DrawInitialChestEnd:
.ENDS

; Preserve X and Y. Divide the byte index by eight and
; return bit (index & 7) from the packed table at F4EA.
.BANK 63 SLOT 0
.ORG $1D37
.SECTION "ReadChestFlag" FORCE
ReadChestFlag:
    phx
    phy
    rep #$20
    and.w #$00FF
    pha
    lsr a
    lsr a
    lsr a
    tax
    pla
    and.w #$0007
    pha
    lda.l wChestBits,x
    ply
    beq ReadChestFlagAt1C
ReadChestFlagLoop18:
    ror a
    dey
    bne ReadChestFlagLoop18
ReadChestFlagAt1C:
    sep #$20
    ply
    plx
    and.b #$01
    rts
ReadChestFlagEnd:
.ENDS

; Shift a one by the bit number and OR it into the byte.
.BANK 63 SLOT 0
.ORG $1D5A
.SECTION "SetChestFlag" FORCE
SetChestFlag:
    phx
    pha
    lda.b #$01
    sta.b $8D
    pla
    pha
    and.b #$07
    beq SetChestFlagAt11
SetChestFlagLoop0C:
    asl.b $8D
    dec a
    bne SetChestFlagLoop0C
SetChestFlagAt11:
    tdc
    pla
    rep #$20
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l wChestBits,x
    ora.b $8D
    sta.l wChestBits,x
    plx
    rts
SetChestFlagEnd:
.ENDS

; Rotate FE with carry set and apply the resulting mask.
.BANK 63 SLOT 0
.ORG $1D81
.SECTION "ClearChestFlag" FORCE
ClearChestFlag:
    phx
    pha
    lda.b #$FE
    sta.b $8D
    pla
    pha
    and.b #$07
    beq ClearChestFlagAt12
ClearChestFlagLoop0C:
    sec
    rol.b $8D
    dec a
    bne ClearChestFlagLoop0C
ClearChestFlagAt12:
    tdc
    pla
    rep #$20
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l wChestBits,x
    and.b $8D
    sta.l wChestBits,x
    plx
    rts
ClearChestFlagEnd:
.ENDS

; Apply cutoff B and project onto the fixed page. Decode
; each packed cell without the usual viewport clipping.
.BANK 63 SLOT 0
.ORG $1DA9
.SECTION "QueueFixedStamp" FORCE
QueueFixedStamp:
    lda.b dpLayoutStamp
    sec
    sbc.w wBlockCutB
    clc
    adc.w wBlockBaseB
    sta.b dpLayoutStamp
    tdc
    lda.b dpLayoutStamp
    rep #$20
    asl a
    tax
    lda.w wBlockDirectory,x
    clc
    adc.w #$2400
    sta.b dpLayoutList
    sep #$20
    ldy.w #$0000
    lda (dpLayoutList),y
    sta.b dpLayoutLeft
QueueFixedStampLoop25:
    iny
    iny
    iny
    lda (dpLayoutList),y
    sta.b dpLayoutOffset
    lda.b dpLayoutOffset
    and.b #$0F
    clc
    adc.b dpLayoutRow
    sta.b dpPatchY
    sta.l WRMPYA
    lda.w wMapColumns
    sta.l WRMPYB
    lda.b dpLayoutOffset
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.b dpLayoutColumn
    sta.b dpPatchX
    lda.b dpPatchX
    sta.b dpPatchVisibleX
    lda.b dpPatchY
    sta.b dpPatchVisibleY
    rep #$20
    lda.b dpPatchPage
    sta.b dpPatchVram
    sep #$20
    lda.b dpPatchVisibleX
    cmp.b #$20
    bcc QueueFixedStampAt6D
    cmp.b #$40
    bcs QueueFixedStampAt6D
    pha
    lda.b dpPatchVramHi
    eor.b #$04
    sta.b dpPatchVramHi
    pla
QueueFixedStampAt6D:
    and.b #$1F
    sta.b dpPatchVram
    lda.b dpPatchVisibleY
    rep #$20
    and.w #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.b dpPatchVram
    ldx.b dpQueue1900Cursor
    sta.b $00,x
    dey
    dey
    lda.b dpLayoutStamp
    and.w #$DC00
    eor (dpLayoutList),y
    sta.b $02,x
    inx
    inx
    inx
    inx
    stz.b $00,x
    stx.b dpQueue1900Cursor
    iny
    iny
    sep #$20
    lda.b dpLayoutLeft
    beq QueueFixedStampAtA3
    dec.b dpLayoutLeft
    jmp.w QueueFixedStampLoop25
QueueFixedStampAtA3:
    rts
QueueFixedStampEnd:
.ENDS

; Fill 32 coordinate pairs with FFFF, then append X,Y
; for each primary cell with bit 08 set. No output bound
; check in this loop.
.BANK 63 SLOT 0
.ORG $1E4D
.SECTION "FindFieldTriggers" FORCE
FindFieldTriggers:
    phy
    ldx.w #$0000
    rep #$20
    lda.w #$FFFF
FindFieldTriggersLoop09:
    sta.w wTriggerCells,x
    inx
    inx
    cpx.w #$0040
    bne FindFieldTriggersLoop09
    sep #$20
    ldy.w #$0000
    ldx.w #$0000
    stz.b $8F
FindFieldTriggersLoop1D:
    stz.b $8E
FindFieldTriggersLoop1F:
    lda [dpMapCells],y
    bit.b #$08
    bne FindFieldTriggersAt3A
FindFieldTriggersLoop25:
    iny
    inc.b $8E
    lda.b $8E
    cmp.w wMapWidth
    bne FindFieldTriggersLoop1F
    inc.b $8F
    lda.b $8F
    cmp.w wMapHeight
    bne FindFieldTriggersLoop1D
    ply
    rts
FindFieldTriggersAt3A:
    rep #$20
    lda.b $8E
    sta.w wTriggerCells,x
    inx
    inx
    sep #$20
    bra FindFieldTriggersLoop25
FindFieldTriggersEnd:
.ENDS

; Compare the larger absolute tile offset from the lead
; to the stamp center (+8,+8). At distances 0,8,16 and
; 24 use levels FF,96,50 and 20. Skip at 32 or beyond.
.BANK 63 SLOT 0
.ORG $1E94
.SECTION "PlayNearbyStampCue" FORCE
PlayNearbyStampCue:
    pha
    rep #$20
    lda.b dpSmallLocation
    clc
    adc.w #$0808
    sta.b dpSmallLocation
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    sta.b dpSmallLeadX
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sep #$20
    sec
    sbc.b dpSmallY
    bcs PlayNearbyStampCueAt23
    eor.b #$FF
    inc a
PlayNearbyStampCueAt23:
    sta.b dpSmallY
    lda.b dpSmallLeadX
    sec
    sbc.b dpSmallLocation
    bcs PlayNearbyStampCueAt2F
    eor.b #$FF
    inc a
PlayNearbyStampCueAt2F:
    cmp.b dpSmallY
    bcs PlayNearbyStampCueAt35
    lda.b dpSmallY
PlayNearbyStampCueAt35:
    cmp.b #$08
    bcc PlayNearbyStampCueAt53
    cmp.b #$10
    bcc PlayNearbyStampCueAt4F
    cmp.b #$18
    bcc PlayNearbyStampCueAt4B
    cmp.b #$20
    bcc PlayNearbyStampCueAt47
    bra PlayNearbyStampCueAt5F
PlayNearbyStampCueAt47:
    lda.b #$20
    bra PlayNearbyStampCueAt55
PlayNearbyStampCueAt4B:
    lda.b #$50
    bra PlayNearbyStampCueAt55
PlayNearbyStampCueAt4F:
    lda.b #$96
    bra PlayNearbyStampCueAt55
PlayNearbyStampCueAt53:
    lda.b #$FF
PlayNearbyStampCueAt55:
    jsl.l SendFieldLevelLong
    pla
    jsl.l SendFieldCueLong
    rts
PlayNearbyStampCueAt5F:
    pla
    rts
PlayNearbyStampCueEnd:
.ENDS
