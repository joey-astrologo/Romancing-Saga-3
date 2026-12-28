; Copy participant statuses first, then target updates. Refresh affected poses.
.BANK 1 SLOT 0
.ORG $BAF7
.SECTION "ApplyPresentationResult" FORCE
ApplyPresentationResult:
    jsr.w ApplyParticipantStatuses
    jsr.w ApplyTargetStatuses
    jsr.w RefreshResultPoses
ApplyPresentationResultEnd:
.ENDS

; Restore base colors, redraw actors and upload the two tile groups.
.BANK 1 SLOT 0
.ORG $BB00
.SECTION "RebuildBattleDisplay" FORCE
RebuildBattleDisplay:
    jsr.w RefreshPartyBaseColors
    jsr.w FxPrimeActorColors
    jsr.w DrawAllBattleActors
    jsr.w UploadBattleSymbols
    jmp.w UploadStatusTiles
RebuildBattleDisplayEnd:
.ENDS

; Process every active member before the common display rebuild.
.BANK 1 SLOT 0
.ORG $BB0F
.SECTION "RefreshAllPartyPoses" FORCE
RefreshAllPartyPoses:
    jsr.w UpdateActivePoses
    bra RebuildBattleDisplay
RefreshAllPartyPosesEnd:
.ENDS

; Save registers, use D=0 DB=7E and reserve the first two sprites.
; Draw party and enemy status icons, then advance their timers.
.BANK 1 SLOT 0
.ORG $BB14
.SECTION "DrawBattleStatus" FORCE
DrawBattleStatus:
    php
    phx
    phy
    phb
    phd
    rep #$20
    pha
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    rep #$20
    lda.w #$0008
    sta.w wC1OamOffset
    lda.w #$0004
    sta.w wC1OamBits
    sep #$20
    jsr.w DrawPartyStatusIcons
    jsr.w DrawEnemyStatusIcons
    jsr.w TickStatusIcons
    rep #$20
    pla
    pld
    plb
    ply
    plx
    plp
    rts
DrawBattleStatusEnd:
.ENDS

; Visit participating party actors and party targets in that order.
.BANK 1 SLOT 0
.ORG $BB4B
.SECTION "RefreshResultPoses" FORCE
RefreshResultPoses:
    lda.w wBattlePacketCount
    cmp.b #$00
    beq RefreshResultPosesAt1D
    sta.w wC1PacketLeft
    ldx.w #$0000
RefreshResultPosesLoop0D:
    lda.w wBattlePacketActor,x
    bit.b #$80
    bne RefreshResultPosesAt17
    jsr.w RefreshPartyPose
RefreshResultPosesAt17:
    inx
    dec.w wC1PacketLeft
    bne RefreshResultPosesLoop0D
RefreshResultPosesAt1D:
    lda.w wC1Results
    cmp.b #$00
    bne RefreshResultPosesAt25
    rts
RefreshResultPosesAt25:
    sta.w wC1PacketLeft
    ldx.w #$0000
RefreshResultPosesLoop2B:
    lda.w wC1ResultTarget,x
    bit.b #$80
    bne RefreshResultPosesAt35
    jsr.w RefreshPartyPose
RefreshResultPosesAt35:
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    dec.w wC1PacketLeft
    bne RefreshResultPosesLoop2B
    rts
RefreshResultPosesEnd:
.ENDS

; A selects the party slot. Rebuild and queue its pose after checking status.
.BANK 1 SLOT 0
.ORG $BB90
.SECTION "RefreshPartyPose" FORCE
RefreshPartyPose:
    phx
    pha
    jsr.w LocatePartyImage
    ldy.w $0D64
    rep #$20
    lda.w wC1PartyStatus,y
    sta.w $0D64
    sep #$20
    jsr.w SelectStatusPose
    jsr.w ComposePartyPose
    pla
    jsr.w QueuePartyPose
    jsr.w TransferBattleFrame
    plx
    rts
RefreshPartyPoseEnd:
.ENDS

; Test high status bits 6,5,3 then low bits 3..0, preserving the current pose on no match.
.BANK 1 SLOT 0
.ORG $BBB1
.SECTION "SelectStatusPose" FORCE
SelectStatusPose:
    lda.w $0D65
    bit.b #$40
    bne SelectStatusPoseAt41
    bit.b #$20
    bne SelectStatusPoseAt23
    bit.b #$08
    bne SelectStatusPoseAt29
    lda.w $0D64
    bit.b #$08
    bne SelectStatusPoseAt2F
    bit.b #$04
    bne SelectStatusPoseAt35
    bit.b #$02
    bne SelectStatusPoseAt3B
    bit.b #$01
    bne SelectStatusPoseAt41
    rts
SelectStatusPoseAt23:
    lda.b #$16
    sta.w wC1PartyPose,y
    rts
SelectStatusPoseAt29:
    lda.b #$15
    sta.w wC1PartyPose,y
    rts
SelectStatusPoseAt2F:
    lda.b #$07
    sta.w wC1PartyPose,y
    rts
SelectStatusPoseAt35:
    lda.b #$10
    sta.w wC1PartyPose,y
    rts
SelectStatusPoseAt3B:
    lda.b #$05
    sta.w wC1PartyPose,y
    rts
SelectStatusPoseAt41:
    lda.b #$04
    sta.w wC1PartyPose,y
    rts
SelectStatusPoseEnd:
.ENDS

; Traverse five records, incrementing the upload index only for active entries.
.BANK 1 SLOT 0
.ORG $BBF8
.SECTION "UpdateActivePoses" FORCE
UpdateActivePoses:
    stz.w wC1PacketLeft
    ldy.w #$0000
UpdateActivePosesLoop06:
    lda.w wC1PartyFlags,y
    bit.b #$80
    beq UpdateActivePosesAt10
    jsr.w UpdateSlotPose
UpdateActivePosesAt10:
    inc.w wC1PacketLeft
    rep #$20
    tya
    clc
    adc.w #$0013
    tay
    sep #$20
    cpy.w #$005F
    bne UpdateActivePosesLoop06
    rts
UpdateActivePosesEnd:
.ENDS

; Select pose for Y and request the corresponding half buffer.
.BANK 1 SLOT 0
.ORG $BC1B
.SECTION "UpdateSlotPose" FORCE
UpdateSlotPose:
    phy
    rep #$20
    lda.w wC1PartyStatus,y
    sta.w $0D64
    sep #$20
    jsr.w SelectStatusPose
    jsr.w ComposePartyPose
    lda.w wC1PacketLeft
    jsr.w QueuePartyPose
    jsr.w TransferBattleFrame
    ply
    rts
UpdateSlotPoseEnd:
.ENDS

; Decrement four independent countdowns. Increment the shared byte at 11CB.
.BANK 1 SLOT 0
.ORG $BC37
.SECTION "TickStatusIcons" FORCE
TickStatusIcons:
    dec.w wC1IconFourTicks
    bne TickStatusIconsAt08
    jsr.w TickFourFrameIcon
TickStatusIconsAt08:
    dec.w wC1IconThreeTicks
    bne TickStatusIconsAt10
    jsr.w TickThreeFrameIcon
TickStatusIconsAt10:
    dec.w wC1IconFiveTicks
    bne TickStatusIconsAt18
    jsr.w TickFiveFrameIcon
TickStatusIconsAt18:
    dec.w wC1IconEightTicks
    bne TickStatusIconsAt20
    jsr.w TickEightFrameIcon
TickStatusIconsAt20:
    inc.w $11CB
    rts
TickStatusIconsEnd:
.ENDS

; Cycle four frames at twelve ticks per frame.
.BANK 1 SLOT 0
.ORG $BC5B
.SECTION "TickFourFrameIcon" FORCE
TickFourFrameIcon:
    lda.b #$0C
    sta.w wC1IconFourTicks
    inc.w wC1IconFour
    lda.w wC1IconFour
    cmp.b #$04
    beq TickFourFrameIconAt10
    rts
TickFourFrameIconAt10:
    stz.w wC1IconFour
    rts
TickFourFrameIconEnd:
.ENDS

; Cycle three frames at twelve ticks per frame.
.BANK 1 SLOT 0
.ORG $BC6F
.SECTION "TickThreeFrameIcon" FORCE
TickThreeFrameIcon:
    lda.b #$0C
    sta.w wC1IconThreeTicks
    inc.w wC1IconThree
    lda.w wC1IconThree
    cmp.b #$03
    beq TickThreeFrameIconAt10
    rts
TickThreeFrameIconAt10:
    stz.w wC1IconThree
    rts
TickThreeFrameIconEnd:
.ENDS

; Cycle five frames at twenty-four ticks per frame.
.BANK 1 SLOT 0
.ORG $BC83
.SECTION "TickFiveFrameIcon" FORCE
TickFiveFrameIcon:
    lda.b #$18
    sta.w wC1IconFiveTicks
    inc.w wC1IconFive
    lda.w wC1IconFive
    cmp.b #$05
    beq TickFiveFrameIconAt10
    rts
TickFiveFrameIconAt10:
    stz.w wC1IconFive
    rts
TickFiveFrameIconEnd:
.ENDS

; Cycle eight frames at eighteen ticks per frame.
.BANK 1 SLOT 0
.ORG $BC97
.SECTION "TickEightFrameIcon" FORCE
TickEightFrameIcon:
    lda.b #$12
    sta.w wC1IconEightTicks
    inc.w wC1IconEight
    lda.w wC1IconEight
    cmp.b #$08
    beq TickEightFrameIconAt10
    rts
TickEightFrameIconAt10:
    stz.w wC1IconEight
    rts
TickEightFrameIconEnd:
.ENDS

; Traverse the first five party records and skip inactive entries.
.BANK 1 SLOT 0
.ORG $BCBF
.SECTION "DrawPartyStatusIcons" FORCE
DrawPartyStatusIcons:
    ldy.w #$0000
    ldx.w #$0000
DrawPartyStatusIconsLoop06:
    phx
    lda.w wC1PartyFlags,y
    bit.b #$80
    beq DrawPartyStatusIconsAt11
    jsr.w DrawPartyStatus
DrawPartyStatusIconsAt11:
    plx
    rep #$20
    tya
    clc
    adc.w #$0013
    tay
    sep #$20
    rep #$20
    txa
    clc
    adc.w #$0020
    tax
    sep #$20
    cpy.w #$005F
    bne DrawPartyStatusIconsLoop06
    rts
DrawPartyStatusIconsEnd:
.ENDS

; Position just right of party X and adjust Y for status 0800.
; Bit 0200 can precede a second icon. The remaining checks are exclusive.
.BANK 1 SLOT 0
.ORG $BCEB
.SECTION "DrawPartyStatus" FORCE
DrawPartyStatus:
    lda.w wC1PartyX,y
    clc
    adc.b #$04
    sta.w $0D79
    lda.w wC1PartyY,y
    sta.w $0D7A
    lda.w $1140,y
    bit.b #$08
    beq DrawPartyStatusAt1F
    lda.w $0D7A
    clc
    adc.b #$07
    sta.w $0D7A
DrawPartyStatusAt1F:
    lda.w $1140,y
    pha
    bit.b #$02
    beq DrawPartyStatusAt2A
    jsr.w EmitStatus0200
DrawPartyStatusAt2A:
    pla
    bit.b #$01
    beq DrawPartyStatusAt32
    jmp.w EmitStatus0100
DrawPartyStatusAt32:
    lda.w wC1PartyStatus,y
    bit.b #$80
    beq DrawPartyStatusAt3C
    jmp.w EmitPartyStatus0080
DrawPartyStatusAt3C:
    bit.b #$40
    beq DrawPartyStatusAt43
    jmp.w EmitStatus0040
DrawPartyStatusAt43:
    bit.b #$20
    beq DrawPartyStatusAt4A
    jmp.w EmitStatus0020
DrawPartyStatusAt4A:
    bit.b #$10
    beq DrawPartyStatusAt51
    jmp.w EmitStatus0010
DrawPartyStatusAt51:
    rts
DrawPartyStatusEnd:
.ENDS

; Traverse all five enemy records.
.BANK 1 SLOT 0
.ORG $BD3D
.SECTION "DrawEnemyStatusIcons" FORCE
DrawEnemyStatusIcons:
    ldy.w #$0000
DrawEnemyStatusIconsLoop03:
    lda.w wC1EnemyFlags,y
    bit.b #$80
    beq DrawEnemyStatusIconsAt0D
    jsr.w DrawEnemyStatus
DrawEnemyStatusIconsAt0D:
    rep #$20
    tya
    clc
    adc.w #$0024
    tay
    sep #$20
    cpy.w #$00B4
    bne DrawEnemyStatusIconsLoop03
    rts
DrawEnemyStatusIconsEnd:
.ENDS

; Center horizontally on the enemy and test the shorter list of status flags.
.BANK 1 SLOT 0
.ORG $BD5A
.SECTION "DrawEnemyStatus" FORCE
DrawEnemyStatus:
    lda.w wC1EnemyWidth,y
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w wC1EnemyX,y
    sec
    sbc.b #$08
    sta.w $0D79
    lda.w wC1EnemyY,y
    sta.w $0D7A
    lda.w $1071,y
    bit.b #$01
    beq DrawEnemyStatusAt21
    jmp.w EmitStatus0100
DrawEnemyStatusAt21:
    lda.w wC1EnemyStatus,y
    bit.b #$80
    beq DrawEnemyStatusAt2B
    jmp.w EmitEnemyStatus0080
DrawEnemyStatusAt2B:
    bit.b #$20
    beq DrawEnemyStatusAt32
    jmp.w EmitStatus0020
DrawEnemyStatusAt32:
    bit.b #$10
    beq DrawEnemyStatusAt39
    jmp.w EmitStatus0010
DrawEnemyStatusAt39:
    rts
DrawEnemyStatusEnd:
.ENDS

; Use four frames at party X+2 and the adjusted Y+3.
.BANK 1 SLOT 0
.ORG $BD94
.SECTION "EmitStatus0200" FORCE
EmitStatus0200:
    ldx.w wC1IconFour
    lda.l FourFrameIcon,x
    ldx.w wC1OamOffset
    sta.w $CC02,x
    lda.b #$22
    sta.w $CC03,x
    lda.w wC1PartyX,y
    inc a
    inc a
    sta.w wC1Sprites,x
    lda.w $0D7A
    inc a
    inc a
    inc a
    sta.w $CC01,x
    inx
    inx
    inx
    inx
    stx.w wC1OamOffset
    rts
EmitStatus0200End:
.ENDS

; Use three frames at Y-10.
.BANK 1 SLOT 0
.ORG $BDBF
.SECTION "EmitStatus0100" FORCE
EmitStatus0100:
    ldx.w wC1IconThree
    lda.l ThreeFrameIcon,x
    ldx.w wC1OamOffset
    sta.w $CC02,x
    lda.b #$20
    sta.w $CC03,x
    lda.w $0D79
    sta.w wC1Sprites,x
    lda.w $0D7A
    sec
    sbc.b #$0A
    sta.w $CC01,x
    inx
    inx
    inx
    inx
    stx.w wC1OamOffset
    rts
EmitStatus0100End:
.ENDS

; Use five frames at party X-8 and Y-12.
.BANK 1 SLOT 0
.ORG $BDE8
.SECTION "EmitPartyStatus0080" FORCE
EmitPartyStatus0080:
    ldx.w wC1IconFive
    lda.l FiveFrameIcon,x
    ldx.w wC1OamOffset
    sta.w $CC02,x
    lda.b #$20
    sta.w $CC03,x
    lda.w wC1PartyX,y
    sec
    sbc.b #$08
    sta.w wC1Sprites,x
    lda.w $0D7A
    sec
    sbc.b #$0C
    sta.w $CC01,x
    inx
    inx
    inx
    inx
    stx.w wC1OamOffset
    rts
EmitPartyStatus0080End:
.ENDS

; Use the five frames at the enemy center offset.
.BANK 1 SLOT 0
.ORG $BE14
.SECTION "EmitEnemyStatus0080" FORCE
EmitEnemyStatus0080:
    ldx.w wC1IconFive
    lda.l FiveFrameIcon,x
    ldx.w wC1OamOffset
    sta.w $CC02,x
    lda.b #$20
    sta.w $CC03,x
    lda.w $0D79
    sta.w wC1Sprites,x
    lda.w $0D7A
    sec
    sbc.b #$0C
    sta.w $CC01,x
    inx
    inx
    inx
    inx
    stx.w wC1OamOffset
    rts
EmitEnemyStatus0080End:
.ENDS

; Use the three-frame sequence with attributes 26.
.BANK 1 SLOT 0
.ORG $BE3D
.SECTION "EmitStatus0040" FORCE
EmitStatus0040:
    ldx.w wC1IconThree
    lda.l ThreeFrameIcon,x
    ldx.w wC1OamOffset
    sta.w $CC02,x
    lda.b #$26
    sta.w $CC03,x
    lda.w $0D79
    sta.w wC1Sprites,x
    lda.w $0D7A
    sec
    sbc.b #$0A
    sta.w $CC01,x
    inx
    inx
    inx
    inx
    stx.w wC1OamOffset
    rts
EmitStatus0040End:
.ENDS

; Use eight frames at Y-13.
.BANK 1 SLOT 0
.ORG $BE66
.SECTION "EmitStatus0020" FORCE
EmitStatus0020:
    ldx.w wC1IconEight
    lda.l EightFrameIcon,x
    ldx.w wC1OamOffset
    sta.w $CC02,x
    lda.b #$28
    sta.w $CC03,x
    lda.w $0D79
    sta.w wC1Sprites,x
    lda.w $0D7A
    sec
    sbc.b #$0D
    sta.w $CC01,x
    inx
    inx
    inx
    inx
    stx.w wC1OamOffset
    rts
EmitStatus0020End:
.ENDS

; Use the three-frame sequence with attributes 28.
.BANK 1 SLOT 0
.ORG $BE8F
.SECTION "EmitStatus0010" FORCE
EmitStatus0010:
    ldx.w wC1IconThree
    lda.l ThreeFrameIcon,x
    ldx.w wC1OamOffset
    sta.w $CC02,x
    lda.b #$28
    sta.w $CC03,x
    lda.w $0D79
    sta.w wC1Sprites,x
    lda.w $0D7A
    sec
    sbc.b #$0A
    sta.w $CC01,x
    inx
    inx
    inx
    inx
    stx.w wC1OamOffset
    rts
EmitStatus0010End:
.ENDS

; Rebuild the first five palette slots, skipping inactive members.
.BANK 1 SLOT 0
.ORG $BEB8
.SECTION "RefreshPartyBaseColors" FORCE
RefreshPartyBaseColors:
    ldx.w #$0000
    ldy.w #$0000
RefreshPartyBaseColorsLoop06:
    lda.w wC1PartyFlags,x
    bit.b #$80
    beq RefreshPartyBaseColorsAt10
    jsr.w SetStatusColors
RefreshPartyBaseColorsAt10:
    rep #$20
    txa
    clc
    adc.w #$0013
    tax
    sep #$20
    rep #$20
    tya
    clc
    adc.w #$0020
    tay
    sep #$20
    cpx.w #$005F
    bne RefreshPartyBaseColorsLoop06
    rts
RefreshPartyBaseColorsEnd:
.ENDS

; Copy the base image palette and select an override by high status bits.
.BANK 1 SLOT 0
.ORG $BEE2
.SECTION "SetStatusColors" FORCE
SetStatusColors:
    rep #$20
    lda.w wC1PartyImage,x
    sta.w $0D64
    sep #$20
    jsr.w CopyPartyBasePalette
    lda.w $1140,x
    bit.b #$40
    bne ReplacePartyColorTail
    bit.b #$04
    bne ReplacePartyAccents
    rts
SetStatusColorsEnd:
.ENDS

; Replace colors 4..15 from E2:7D88.
.BANK 1 SLOT 0
.ORG $BEFB
.SECTION "ReplacePartyColorTail" FORCE
ReplacePartyColorTail:
    phx
    phy
    ldx.w #$7D80
    lda.b #$18
    sta.w $0D6F
ReplacePartyColorTailLoop0A:
    lda.l $E20008,x
    sta.w $CB08,y
    inx
    iny
    dec.w $0D6F
    bne ReplacePartyColorTailLoop0A
    ply
    plx
    rts
ReplacePartyColorTailEnd:
.ENDS

; Replace three words beginning at color six.
.BANK 1 SLOT 0
.ORG $BF16
.SECTION "ReplacePartyAccents" FORCE
ReplacePartyAccents:
    phx
    phy
    rep #$20
    lda.w #$6237
    sta.w $CB0C,y
    lda.w #$4DD4
    sta.w $CB0E,y
    lda.w #$3D2F
    sta.w $CB10,y
    sep #$20
    ply
    plx
    rts
ReplacePartyAccentsEnd:
.ENDS

; Iterate fourteen-byte results, selecting the actor array by target bit 7.
.BANK 1 SLOT 0
.ORG $BF31
.SECTION "ApplyTargetStatuses" FORCE
ApplyTargetStatuses:
    lda.w wC1Results
    cmp.b #$00
    bne ApplyTargetStatusesAt08
    rts
ApplyTargetStatusesAt08:
    sta.w $0D6F
    ldx.w #$0000
ApplyTargetStatusesLoop0E:
    lda.w wC1ResultTarget,x
    bit.b #$80
    bne ApplyTargetStatusesAt1A
    jsr.w CopyPartyTargetStatus
    bra ApplyTargetStatusesAt1D
ApplyTargetStatusesAt1A:
    jsr.w CopyEnemyTargetStatus
ApplyTargetStatusesAt1D:
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    dec.w $0D6F
    bne ApplyTargetStatusesLoop0E
    rts
ApplyTargetStatusesEnd:
.ENDS

; Store the result word at +3 in the party record.
.BANK 1 SLOT 0
.ORG $BF5E
.SECTION "CopyPartyTargetStatus" FORCE
CopyPartyTargetStatus:
    jsr.w LocatePartyImage
    ldy.w $0D64
    rep #$20
    lda.w wC1ResultNewStatus,x
    sta.w wC1PartyStatus,y
    sep #$20
    rts
CopyPartyTargetStatusEnd:
.ENDS

; Store the same field in the enemy record.
.BANK 1 SLOT 0
.ORG $BF6F
.SECTION "CopyEnemyTargetStatus" FORCE
CopyEnemyTargetStatus:
    jsr.w LocateEnemyImage
    ldy.w $0D64
    rep #$20
    lda.w wC1ResultNewStatus,x
    sta.w wC1EnemyStatus,y
    sep #$20
    rts
CopyEnemyTargetStatusEnd:
.ENDS

; Pair actor bytes at 0F01 with parallel words at 0F11.
.BANK 1 SLOT 0
.ORG $BF80
.SECTION "ApplyParticipantStatuses" FORCE
ApplyParticipantStatuses:
    lda.w wBattlePacketCount
    cmp.b #$00
    bne ApplyParticipantStatusesAt08
    rts
ApplyParticipantStatusesAt08:
    sta.w $0D6F
    ldx.w #$0000
    ldy.w #$0000
ApplyParticipantStatusesLoop11:
    lda.w wBattlePacketActor,x
    bit.b #$80
    phx
    bne ApplyParticipantStatusesAt1E
    jsr.w CopyPartyActionStatus
    bra ApplyParticipantStatusesAt21
ApplyParticipantStatusesAt1E:
    jsr.w CopyEnemyActionStatus
ApplyParticipantStatusesAt21:
    plx
    inx
    iny
    iny
    dec.w $0D6F
    bne ApplyParticipantStatusesLoop11
    rts
ApplyParticipantStatusesEnd:
.ENDS

; Update the party record for this participant.
.BANK 1 SLOT 0
.ORG $BFAB
.SECTION "CopyPartyActionStatus" FORCE
CopyPartyActionStatus:
    jsr.w LocatePartyImage
    ldx.w $0D64
    rep #$20
    lda.w wC1ParticipantStatus,y
    sta.w wC1PartyStatus,x
    sep #$20
    rts
CopyPartyActionStatusEnd:
.ENDS

; Update the enemy record for this participant.
.BANK 1 SLOT 0
.ORG $BFBC
.SECTION "CopyEnemyActionStatus" FORCE
CopyEnemyActionStatus:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    rep #$20
    lda.w wC1ParticipantStatus,y
    sta.w wC1EnemyStatus,x
    sep #$20
    rts
CopyEnemyActionStatusEnd:
.ENDS
