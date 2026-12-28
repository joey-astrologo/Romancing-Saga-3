; Counts held by the scheduler are byte offsets. Reaction slots occupy
; the first ten entries, leaving at most fifty appended tracks.
.DEFINE TrackStride $001F
.DEFINE ReactionBytes $0136
.DEFINE TrackCapacityBytes $0744
.DEFINE TrackActive $80
.DEFINE TrackUsesEA $10
.DEFINE CommandPartyOnly $01
.DEFINE CommandEnemyOnly $02
.DEFINE CommandWaitForTransfer $40
.DEFINE CommandYield $80
.DEFINE PacketAction $02
.DEFINE PacketMagic $03
.DEFINE PacketFive $05
.DEFINE TrackBankE9 $E90000
.DEFINE TrackBankEA $EA0000

; Choose one of three E6 directories by packet type. For each five-byte E9
; entry use byte 4 to select an actor and equipment. Skip actor FF.
.BANK 1 SLOT 0
.ORG $3027
.SECTION "QueueActionTracks" FORCE
QueueActionTracks:
    jsr.w ClearBattleTracks
    jsr.w ReserveReactionTracks
    lda.w wC1PictureSelector
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.w wBattleMessage
    cmp.b #PacketAction
    beq FindActionTracks
    cmp.b #PacketMagic
    beq FindMagicTracks
    cmp.b #PacketFive
    beq FindPacketFiveTracks
    rts
FindActionTracks:
    rep #$20
    lda.l romActionTracks,x
    tax
    sep #$20
    bra ReadActionTrackCount
FindMagicTracks:
    rep #$20
    lda.l romMagicTracks,x
    tax
    sep #$20
    bra ReadActionTrackCount
FindPacketFiveTracks:
    rep #$20
    lda.l romPacketFive,x
    tax
    sep #$20
ReadActionTrackCount:
    lda.l TrackBankE9,x
    sta.w $0D7B
    ldy.w wC1TrackBytes
    inx
BindActionParticipant:
    phx
    lda.l TrackBankE9+$4,x
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wBattlePacketEquipment,x
    sta.w $0D64
    lda.w wBattlePacketActor,x
    plx
    cmp.b #$FF
    beq AdvanceActionDescriptor
    sta.w wC1TrackActor,y
    lda.w wC1ResultTarget
    sta.w wC1TrackTarget,y
    lda.w $0D64
    jsr.w SelectWeaponAnimation
    sta.w wC1TrackWeapon,y
    rep #$20
    lda.l TrackBankE9,x
    sta.w wC1TrackPc,y
    lda.l TrackBankE9+$2,x
    sta.w wC1TrackControl,y
    lda.w #$0000
    sta.w wC1TrackX,y
    lda.w #$00E0
    sta.w wC1TrackY,y
    lda.w #$DC30
    sta.w wC1TrackTile,y
    sep #$20
    lda.w wC1Results
    cmp.b #$00
    beq CommitActionTrack
    phx
    lda.w wC1ResultTarget
    sta.w $0D65
    ldx.w #$0000
    jsr.w PackTrackResult
    lda.w $0D66
    sta.w wC1TrackFlip,y
    plx
CommitActionTrack:
    rep #$20
    tya
    clc
    adc.w #TrackStride
    tay
    sep #$20
AdvanceActionDescriptor:
    inx
    inx
    inx
    inx
    inx
    dec.w $0D7B
    bne BindActionParticipant
    sty.w wC1TrackBytes
    rts
QueueActionTracksEnd:
.ENDS

; The E6:CA5D directory addresses EA. Append the same five-byte format.
.BANK 1 SLOT 0
.ORG $30F7
.SECTION "QueueCombinationTracks" FORCE
QueueCombinationTracks:
    jsr.w ClearBattleTracks
    jsr.w ReserveReactionTracks
    lda.w wC1PictureSelector
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l romCombinedTracks,x
    tax
    sep #$20
    lda.l TrackBankEA,x
    sta.w $0D7B
    ldy.w wC1TrackBytes
    inx
BindCombinationParticipant:
    phx
    lda.l TrackBankEA+$4,x
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wBattlePacketEquipment,x
    sta.w $0D64
    lda.w wBattlePacketActor,x
    plx
    cmp.b #$FF
    beq AdvanceCombinationDescriptor
    sta.w wC1TrackActor,y
    lda.w wC1ResultTarget
    sta.w wC1TrackTarget,y
    lda.w $0D64
    jsr.w SelectWeaponAnimation
    sta.w wC1TrackWeapon,y
    rep #$20
    lda.l TrackBankEA,x
    sta.w wC1TrackPc,y
    lda.l TrackBankEA+$2,x
    sta.w wC1TrackControl,y
    lda.w #$0000
    sta.w wC1TrackX,y
    lda.w #$00E0
    sta.w wC1TrackY,y
    lda.w #$DC30
    sta.w wC1TrackTile,y
    sep #$20
    lda.w wC1Results
    cmp.b #$00
    beq CommitCombinationTrack
    phx
    lda.w wC1ResultTarget
    sta.w $0D65
    ldx.w #$0000
    jsr.w PackTrackResult
    lda.w $0D66
    sta.w wC1TrackFlip,y
    plx
CommitCombinationTrack:
    rep #$20
    tya
    clc
    adc.w #TrackStride
    tay
    sep #$20
AdvanceCombinationDescriptor:
    inx
    inx
    inx
    inx
    inx
    dec.w $0D7B
    bne BindCombinationParticipant
    sty.w wC1TrackBytes
    rts
QueueCombinationTracksEnd:
.ENDS

; Fill ten 31-byte slots from the EA template. Overlay selected results
; and restore the append offset to 0136 even after an indexed replacement.
.BANK 1 SLOT 0
.ORG $319D
.SECTION "ReserveReactionTracks" FORCE
ReserveReactionTracks:
    rep #$20
    lda.l $E6CAD9
    tax
    ldy.w #$0000
SeedReactionSlot:
    lda.l TrackBankEA+$1,x
    sta.w wC1TrackPc,y
    lda.l TrackBankEA+$3,x
    sta.w wC1TrackControl,y
    tya
    clc
    adc.w #TrackStride
    tay
    cpy.w #ReactionBytes
    bne SeedReactionSlot
    lda.w #ReactionBytes
    sta.w wC1TrackBytes
    sep #$20
    lda.w wC1Results
    cmp.b #$00
    bne OverlayReactionResults
    rts
OverlayReactionResults:
    sta.w $0D6F
    ldy.w #$0000
ApplyNextReaction:
    jsr.w SelectReactionTrack
    rep #$20
    tya
    clc
    adc.w #$000E
    tay
    sep #$20
    dec.w $0D6F
    bne ApplyNextReaction
    rep #$20
    lda.w #ReactionBytes
    sta.w wC1TrackBytes
    sep #$20
    rts
ReserveReactionTracksEnd:
.ENDS

; Use target side, status, special result and actor state to choose a reaction.
.BANK 1 SLOT 0
.ORG $31F3
.SECTION "SelectReactionTrack" FORCE
SelectReactionTrack:
    lda.w wC1ResultTarget,y
    bit.b #$80
    bne ChooseEnemyReaction
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1ResultSpecial,y
    bit.b #$80
    beq CheckReactionLowMask
    rts
CheckReactionLowMask:
    lda.w wC1ResultStatus,y
    bit.b #$21
    beq CheckReactionHighMask
    rts
CheckReactionHighMask:
    lda.w wC1ResultStatusHi,y
    bit.b #$03
    beq ChoosePartyReaction
    rts
ChoosePartyReaction:
    lda.w $1140,x
    ldx.w #$0000
    bit.b #$40
    bne PlaceReactionTrack
    lda.w wC1ResultStatusHi,y
    bit.b #$80
    bne PlaceReactionTrack
    ldx.w #$0002
    bit.b #$40
    bne PlaceReactionTrack
    ldx.w #$0004
    bit.b #$20
    bne PlaceReactionTrack
    ldx.w #$0006
    bit.b #$10
    bne PlaceReactionTrack
    ldx.w #$0008
    bit.b #$08
    bne PlaceReactionTrack
    ldx.w #$000A
    bit.b #$04
    bne PlaceReactionTrack
    lda.w wC1ResultStatus,y
    ldx.w #$000C
    bit.b #$80
    bne PlaceReactionTrack
    ldx.w #$0010
    bit.b #$40
    bne PlaceReactionTrack
    ldx.w #$000E
    bra PlaceReactionTrack
ChooseEnemyReaction:
    lda.w wC1ResultStatusHi,y
    ldx.w #$0006
    bit.b #$10
    bne PlaceReactionTrack
    ldx.w #$0008
    bit.b #$08
    bne PlaceReactionTrack
    lda.w wC1ResultStatus,y
    ldx.w #$0010
    bit.b #$40
    bne PlaceReactionTrack
    rts
SelectReactionTrackEnd:
.ENDS

; Reserve indices 0..4 for party and 5..9 for enemies. Multiply by 31 and
; exchange the work coordinates before appending at the chosen slot.
.BANK 1 SLOT 0
.ORG $327E
.SECTION "PlaceReactionTrack" FORCE
PlaceReactionTrack:
    rep #$20
    lda.l $E6CAC7,x
    sta.w wC1Param1
    sep #$20
    lda.w wC1ResultTarget,y
    pha
    jsr.w MeasureActorCenter
    pla
    sta.w $0D64
    bit.b #$80
    beq PlaceReactionTrackAt1F
    and.b #$7F
    clc
    adc.b #$05
PlaceReactionTrackAt1F:
    sta.l WRMPYA
    lda.b #$1F
    sta.l WRMPYB
    rep #$20
    lda.l RDMPYL
    sta.w wC1TrackBytes
    lda.w $0D68
    pha
    lda.w $0D6A
    sta.w $0D68
    pla
    sta.w $0D6A
    stz.w $0D66
    sep #$20
    stz.w $0D65
    jmp.w AppendEaTracks
PlaceReactionTrackEnd:
.ENDS

; Preserve bit 7 overrides. Otherwise map five FE item bits through C1:32EA.
.BANK 1 SLOT 0
.ORG $32C9
.SECTION "SelectWeaponAnimation" FORCE
SelectWeaponAnimation:
    bit.b #$80
    beq SelectWeaponAnimationAt05
    rts
SelectWeaponAnimationAt05:
    phx
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l $FE0000,x
    lsr a
    lsr a
    lsr a
    and.w #$001F
    tax
    sep #$20
    lda.l WeaponAnimations,x
    plx
    rts
SelectWeaponAnimationEnd:
.ENDS

; Clear tracks and select an EA group from message 19 or the scene flags.
.BANK 1 SLOT 0
.ORG $330A
.SECTION "QueueEntryBackdrop" FORCE
QueueEntryBackdrop:
    jsr.w ClearBattleTracks
    ldx.w #$0006
    lda.w wBattleMessage
    cmp.b #$19
    beq QueueEntryBackdropAt24
    lda.w wC1SceneFlags
    ldx.w #$0002
    bit.b #$10
    bne QueueEntryBackdropAt24
    lda.w wC1EntryFlags
    ldx.w #$0004
    bit.b #$08
    bne QueueEntryBackdropAt24
    ldx.w #$0000
QueueEntryBackdropAt24:
    rep #$20
    lda.l $E6CAED,x
    sta.w wC1Param1
    sep #$20
    jmp.w AppendEaTracks
QueueEntryBackdropEnd:
.ENDS

; Schedule one track group per member with equal actor and target.
.BANK 1 SLOT 0
.ORG $333C
.SECTION "QueuePartyEntry" FORCE
QueuePartyEntry:
    lda.w wBattlePartySprites
    cmp.b #$00
    bne QueuePartyEntryAt08
    rts
QueuePartyEntryAt08:
    sta.w $0D6F
    lda.w wC1SceneFlags
    ldx.w #$0010
    bit.b #$10
    bne QueuePartyEntryAt29
    ldx.w #$0012
    bit.b #$20
    bne QueuePartyEntryAt29
    lda.w wC1EntryFlags
    ldx.w #$0020
    bit.b #$08
    bne QueuePartyEntryAt29
    ldx.w #$0002
QueuePartyEntryAt29:
    rep #$20
    lda.l romSceneTracks,x
    sta.w wC1Param1
    stz.w $0D64
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    sep #$20
    ldx.w #$0000
QueuePartyEntryLoop43:
    jsr.w AppendEaTracks
    inc.w $0D64
    inc.w $0D65
    inx
    inx
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne QueuePartyEntryLoop43
    rts
QueuePartyEntryEnd:
.ENDS

; Offset all but the last member left by 52. Place the last at X+12.
.BANK 1 SLOT 0
.ORG $3394
.SECTION "QueueShortPartyEntry" FORCE
QueueShortPartyEntry:
    lda.w wBattlePartySprites
    cmp.b #$00
    bne QueueShortPartyEntryAt08
    rts
QueueShortPartyEntryAt08:
    dec a
    sta.w $0D6F
    lda.w wC1EntryFlags
    ldx.w #$0026
    bit.b #$08
    bne QueueShortPartyEntryAt19
    ldx.w #$0008
QueueShortPartyEntryAt19:
    rep #$20
    lda.l romSceneTracks,x
    sta.w wC1Param1
    stz.w $0D64
    stz.w $0D66
    sep #$20
    ldx.w #$0000
QueueShortPartyEntryLoop2D:
    lda.w wC1PartyPacketX,x
    asl a
    asl a
    asl a
    sec
    sbc.b #$34
    sta.w $0D68
    stz.w $0D69
    lda.w wC1PartyPacketY,x
    asl a
    asl a
    asl a
    clc
    adc.b #$10
    sta.w $0D6A
    stz.w $0D6B
    jsr.w AppendEaTracks
    inc.w $0D64
    inc.w $0D65
    inx
    inx
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne QueueShortPartyEntryLoop2D
    phx
    lda.w wC1EntryFlags
    ldx.w #$0028
    bit.b #$08
    bne QueueShortPartyEntryAt6D
    ldx.w #$000A
QueueShortPartyEntryAt6D:
    rep #$20
    lda.l romSceneTracks,x
    sta.w wC1Param1
    sep #$20
    plx
    lda.w wC1PartyPacketX,x
    asl a
    asl a
    asl a
    clc
    adc.b #$0C
    sta.w $0D68
    lda.w wC1PartyPacketY,x
    asl a
    asl a
    asl a
    clc
    adc.b #$10
    sta.w $0D6A
    jmp.w AppendEaTracks
QueueShortPartyEntryEnd:
.ENDS

; Use the enemy header low six bits to index E6:CAF5, or one shared cue.
.BANK 1 SLOT 0
.ORG $3428
.SECTION "QueueEnemyEntry" FORCE
QueueEnemyEntry:
    lda.w wBattleEnemySprites
    cmp.b #$00
    bne QueueEnemyEntryAt08
    rts
QueueEnemyEntryAt08:
    sta.w $0D6F
    lda.b #$80
    sta.w $0D64
    sta.w $0D65
    stz.w $0D66
    stz.w $0D67
    lda.w wC1EntryFlags
    bit.b #$08
    bne QueueEnemyEntryAt58
    ldx.w #$0000
QueueEnemyEntryLoop23:
    phx
    rep #$20
    lda.w wBattleEnemyList,x
    asl a
    tax
    lda.l romEnemyCompositionIndex,x
    tax
    lda.l romEnemyComposition+$3,x
    and.w #$003F
    asl a
    tax
    lda.l $E6CAF5,x
    sta.w wC1Param1
    sep #$20
    plx
    jsr.w AppendEaTracks
    inx
    inx
    inx
    inx
    inx
    inx
    inc.w $0D64
    inc.w $0D65
    dec.w $0D6F
    bne QueueEnemyEntryLoop23
    rts
QueueEnemyEntryAt58:
    rep #$20
    lda.l $E6CABB
    sta.w wC1Param1
    sep #$20
    jmp.w AppendEaTracks
QueueEnemyEntryEnd:
.ENDS

; Clear tracks, then derive explicit enemy slots from incoming packet byte 4.
.BANK 1 SLOT 0
.ORG $348E
.SECTION "QueueEnemyArrival" FORCE
QueueEnemyArrival:
    jsr.w ClearBattleTracks
    lda.w wBattleEnemySprites
    cmp.b #$00
    bne QueueEnemyArrivalAt0B
    rts
QueueEnemyArrivalAt0B:
    sta.w $0D6F
    stz.w $0D66
    stz.w $0D67
    ldx.w #$0000
QueueEnemyArrivalLoop17:
    lda.w $0F06,x
    ora.b #$80
    sta.w $0D64
    sta.w $0D65
    phx
    rep #$20
    lda.w wBattleEnemyList,x
    asl a
    tax
    lda.l romEnemyCompositionIndex,x
    tax
    lda.l romEnemyComposition+$3,x
    and.w #$003F
    asl a
    tax
    lda.l $E6CAF5,x
    sta.w wC1Param1
    sep #$20
    plx
    jsr.w AppendEaTracks
    inx
    inx
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne QueueEnemyArrivalLoop17
    rts
QueueEnemyArrivalEnd:
.ENDS

; Start actor five at (64,112).
.BANK 1 SLOT 0
.ORG $34DF
.SECTION "QueueGuestEntry" FORCE
QueueGuestEntry:
    lda.b #$05
    sta.w $0D64
    sta.w $0D65
    rep #$20
    lda.l $E6CAB5
    sta.w wC1Param1
    lda.w #$0040
    sta.w $0D68
    stz.w $0D69
    lda.w #$0070
    sta.w $0D6A
    stz.w $0D6B
    stz.w $0D66
    sep #$20
    jmp.w AppendEaTracks
QueueGuestEntryEnd:
.ENDS

; Use the current action actor for both endpoints of the first repeat cue.
.BANK 1 SLOT 0
.ORG $350A
.SECTION "QueueBeforeRepeat" FORCE
QueueBeforeRepeat:
    jsr.w ClearBattleTracks
    lda.w wBattlePacketActor
    sta.w $0D64
    sta.w $0D65
    rep #$20
    lda.l $E6CAB7
    sta.w wC1Param1
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    sep #$20
    jmp.w AppendEaTracks
QueueBeforeRepeatEnd:
.ENDS

; Use the following E6 directory word for the closing cue.
.BANK 1 SLOT 0
.ORG $352D
.SECTION "QueueAfterRepeat" FORCE
QueueAfterRepeat:
    jsr.w ClearBattleTracks
    lda.w wBattlePacketActor
    sta.w $0D64
    sta.w $0D65
    rep #$20
    lda.l $E6CAB9
    sta.w wC1Param1
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    sep #$20
    jmp.w AppendEaTracks
QueueAfterRepeatEnd:
.ENDS

; Select a start group from environment bits 3..5 or the bit 2 override.
.BANK 1 SLOT 0
.ORG $3550
.SECTION "QueueEnvironmentStart" FORCE
QueueEnvironmentStart:
    jsr.w ClearBattleTracks
    rep #$20
    stz.w $0D64
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    sep #$20
    lda.w wC1Environment
    bit.b #$04
    bne QueueEnvironmentStartAt2E
    rep #$20
    and.w #$0038
    lsr a
    lsr a
    tax
    lda.l $E6CB31,x
    sta.w wC1Param1
    sep #$20
    jmp.w AppendEaTracks
QueueEnvironmentStartAt2E:
    rep #$20
    lda.l $E6CB43
    sta.w wC1Param1
    sep #$20
    jmp.w AppendEaTracks
QueueEnvironmentStartEnd:
.ENDS

; Select the corresponding stop group.
.BANK 1 SLOT 0
.ORG $358C
.SECTION "QueueEnvironmentStop" FORCE
QueueEnvironmentStop:
    jsr.w ClearBattleTracks
    rep #$20
    stz.w $0D64
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    sep #$20
    lda.w wC1Environment
    bit.b #$04
    bne QueueEnvironmentStopAt2E
    rep #$20
    and.w #$0038
    lsr a
    lsr a
    tax
    lda.l $E6CB39,x
    sta.w wC1Param1
    sep #$20
    jmp.w AppendEaTracks
QueueEnvironmentStopAt2E:
    rep #$20
    lda.l $E6CB45
    sta.w wC1Param1
    sep #$20
    jmp.w AppendEaTracks
QueueEnvironmentStopEnd:
.ENDS

; Scan incoming six-byte packets for updated member cells.
.BANK 1 SLOT 0
.ORG $35C8
.SECTION "QueuePlacementChanges" FORCE
QueuePlacementChanges:
    jsr.w ClearBattleTracks
    ldx.w #$0000
    lda.w wBattlePartySprites
    cmp.b #$00
    bne QueuePlacementChangesAt0E
    rts
QueuePlacementChangesAt0E:
    sta.w wC1PacketLeft
QueuePlacementChangesLoop11:
    jsr.w MatchPartyPlacement
    inx
    inx
    inx
    inx
    inx
    inx
    dec.w wC1PacketLeft
    bne QueuePlacementChangesLoop11
    rts
QueuePlacementChangesEnd:
.ENDS

; Search six slots by image ID. Leave identical placements alone.
.BANK 1 SLOT 0
.ORG $35E8
.SECTION "MatchPartyPlacement" FORCE
MatchPartyPlacement:
    stz.w $0D64
    ldy.w #$0000
MatchPartyPlacementLoop06:
    rep #$20
    lda.w wC1PartyImage,y
    cmp.w wC1PartyPacketImage,x
    sep #$20
    beq MatchPartyPlacementAt25
    inc.w $0D64
    rep #$20
    tya
    clc
    adc.w #$0013
    tay
    sep #$20
    cpy.w #$0072
    bne MatchPartyPlacementLoop06
    rts
MatchPartyPlacementAt25:
    lda.w wC1PartyCol,y
    cmp.w wC1PartyPacketX,x
    bne SchedulePartyMove
    lda.w wC1PartyRow,y
    cmp.w wC1PartyPacketY,x
    bne SchedulePartyMove
    rts
MatchPartyPlacementEnd:
.ENDS

; Replace status and cells, then target the new center at (+12,+16).
.BANK 1 SLOT 0
.ORG $361E
.SECTION "SchedulePartyMove" FORCE
SchedulePartyMove:
    rep #$20
    lda.w wC1PartyPacketStatus,x
    sta.w wC1PartyStatus,y
    lda.l romSceneTracks
    sta.w wC1Param1
    sep #$20
    lda.w $0D64
    sta.w $0D65
    stz.w $0D66
    stz.w $0D67
    lda.w wC1PartyPacketX,x
    sta.w wC1PartyCol,y
    asl a
    asl a
    asl a
    clc
    adc.b #$0C
    sta.w $0D68
    stz.w $0D69
    lda.w wC1PartyPacketY,x
    sta.w wC1PartyRow,y
    asl a
    asl a
    asl a
    clc
    adc.b #$10
    sta.w $0D6A
    stz.w $0D6B
    jmp.w AppendEaTracks
SchedulePartyMoveEnd:
.ENDS

; Pair participant bytes with parallel selectors, skipping FF selectors.
.BANK 1 SLOT 0
.ORG $3662
.SECTION "QueueActorEffects" FORCE
QueueActorEffects:
    jsr.w ClearBattleTracks
    lda.w wBattlePacketCount
    cmp.b #$00
    bne QueueActorEffectsAt0B
    rts
QueueActorEffectsAt0B:
    sta.w $0D6F
    ldy.w #$0000
QueueActorEffectsLoop11:
    lda.w wBattlePacketEffect,y
    cmp.b #$FF
    beq QueueActorEffectsAt3D
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $E6CB1F,x
    sta.w wC1Param1
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    sep #$20
    lda.w wBattlePacketActor,y
    sta.w $0D64
    stz.w $0D65
    jsr.w AppendEaTracks
QueueActorEffectsAt3D:
    iny
    dec.w $0D6F
    bne QueueActorEffectsLoop11
    rts
QueueActorEffectsEnd:
.ENDS

; Use explicit slot indices from packet byte 4.
.BANK 1 SLOT 0
.ORG $36A6
.SECTION "QueueAddedMembers" FORCE
QueueAddedMembers:
    jsr.w ClearBattleTracks
    lda.w wBattlePartySprites
    cmp.b #$00
    bne QueueAddedMembersAt0B
    rts
QueueAddedMembersAt0B:
    sta.w $0D6F
    rep #$20
    lda.l $E6CAA3
    sta.w wC1Param1
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    sep #$20
    ldx.w #$0000
QueueAddedMembersLoop25:
    lda.w wC1PartyPacketStatus,x
    sta.w $0D64
    sta.w $0D65
    jsr.w AppendEaTracks
    inx
    inx
    inx
    inx
    inx
    inx
    dec.w $0D6F
    bne QueueAddedMembersLoop25
    rts
QueueAddedMembersEnd:
.ENDS

; Initialize one fixed EA group without actor or coordinate overrides.
.BANK 1 SLOT 0
.ORG $36E3
.SECTION "QueueActorCue" FORCE
QueueActorCue:
    jsr.w ClearBattleTracks
    rep #$20
    lda.l $E6CAA1
    sta.w wC1Param1
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    stz.w $0D64
    sep #$20
    jmp.w AppendEaTracks
QueueActorCueEnd:
.ENDS

; Queue the E6:CAA9 group at the cleared origin.
.BANK 1 SLOT 0
.ORG $3700
.SECTION "QueueStatusCueA" FORCE
QueueStatusCueA:
    jsr.w ClearBattleTracks
    rep #$20
    lda.l $E6CAA9
    sta.w wC1Param1
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    stz.w $0D64
    sep #$20
    jmp.w AppendEaTracks
QueueStatusCueAEnd:
.ENDS

; Queue the adjacent group at the same origin.
.BANK 1 SLOT 0
.ORG $371D
.SECTION "QueueStatusCueB" FORCE
QueueStatusCueB:
    jsr.w ClearBattleTracks
    rep #$20
    lda.l $E6CAAB
    sta.w wC1Param1
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    stz.w $0D64
    sep #$20
    jmp.w AppendEaTracks
QueueStatusCueBEnd:
.ENDS

; Selector 0..6 assigns a fixed set of enemy and party tracks. Other values return.
.BANK 1 SLOT 0
.ORG $373A
.SECTION "QueueChoreography" FORCE
QueueChoreography:
    jsr.w ClearBattleTracks
    lda.w wC1PictureSelector
    cmp.b #$00
    beq QueueChoreographyAt1D
    dec a
    beq QueueChoreographyAt25
    dec a
    beq QueueChoreographyAt3D
    dec a
    beq QueueChoreographyAt54
    dec a
    beq QueueChoreographyAt63
    dec a
    beq QueueChoreographyAt8A
    dec a
    beq QueueChoreographyAt91
    rts
QueueChoreographyAt1D:
    lda.b #$80
    ldx.w #$0000
    jmp.w AppendChoreography
QueueChoreographyAt25:
    lda.b #$00
    ldx.w #$0002
    jsr.w AppendChoreography
    lda.b #$81
    ldx.w #$0004
    jsr.w AppendChoreography
    lda.b #$80
    ldx.w #$0006
    jmp.w AppendChoreography
QueueChoreographyAt3D:
    lda.b #$00
    ldx.w #$0008
    jsr.w AppendChoreography
    lda.b #$81
    ldx.w #$0008
    jsr.w AppendChoreography
    lda.b #$00
    ldx.w #$000A
    bra AppendChoreography
QueueChoreographyAt54:
    lda.b #$80
    ldx.w #$000C
    jsr.w AppendChoreography
    lda.b #$83
    ldx.w #$000E
    bra AppendChoreography
QueueChoreographyAt63:
    lda.b #$80
    ldx.w #$0010
    jsr.w AppendChoreography
    lda.b #$83
    ldx.w #$0012
    jsr.w AppendChoreography
    lda.b #$00
    ldx.w #$0012
    jsr.w AppendChoreography
    lda.b #$01
    ldx.w #$0012
    jsr.w AppendChoreography
    lda.b #$02
    ldx.w #$0012
    bra AppendChoreography
QueueChoreographyAt8A:
    lda.b #$80
    ldx.w #$0014
    bra AppendChoreography
QueueChoreographyAt91:
    lda.b #$80
    ldx.w #$0016
    bra AppendChoreography
QueueChoreographyEnd:
.ENDS

; A supplies both endpoints and X indexes E6:CB47.
.BANK 1 SLOT 0
.ORG $37D7
.SECTION "AppendChoreography" FORCE
AppendChoreography:
    sta.w $0D64
    sta.w $0D65
    rep #$20
    lda.l $E6CB47,x
    sta.w wC1Param1
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    sep #$20
    jmp.w AppendEaTracks
AppendChoreographyEnd:
.ENDS

; Use one EA group for each listed participant.
.BANK 1 SLOT 0
.ORG $37F4
.SECTION "QueueParticipants" FORCE
QueueParticipants:
    jsr.w ClearBattleTracks
    lda.w wBattlePacketCount
    cmp.b #$00
    bne QueueParticipantsAt0B
    rts
QueueParticipantsAt0B:
    sta.w $0D6F
    ldy.w #$0000
QueueParticipantsLoop11:
    phy
    lda.w wBattlePacketActor,y
    sta.w $0D64
    sta.w $0D65
    rep #$20
    lda.l $E6CAB1
    sta.w wC1Param1
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    sep #$20
    jsr.w AppendEaTracks
    ply
    iny
    dec.w $0D6F
    bne QueueParticipantsLoop11
    rts
QueueParticipantsEnd:
.ENDS

; Copy three sets of party coordinates and the fourth enemy position.
.BANK 1 SLOT 0
.ORG $382E
.SECTION "QueueThreePartyScene" FORCE
QueueThreePartyScene:
    jsr.w ClearBattleTracks
    stz.w $0D64
    stz.w $0D65
    rep #$20
    lda.l $E6CAB3
    sta.w wC1Param1
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    sep #$20
    ldy.w #$0000
    ldx.w #$0000
    lda.b #$03
    sta.w wC1PacketLeft
QueueThreePartySceneLoop28:
    lda.w wC1PartyPacketY,x
    sta.w wC1PartyRow,y
    lda.w wC1PartyPacketX,x
    sta.w wC1PartyCol,y
    jsr.w AppendEaTracks
    inc.w $0D64
    inc.w $0D65
    inx
    inx
    inx
    inx
    inx
    inx
    rep #$20
    tya
    clc
    adc.w #$0013
    tay
    sep #$20
    dec.w wC1PacketLeft
    bne QueueThreePartySceneLoop28
    lda.w $0F04
    lsr a
    sta.w $10E1
    lda.w $0F05
    lsr a
    sta.w $10E0
    lda.b #$83
    sta.w $0D64
    sta.w $0D65
    jmp.w AppendEaTracks
QueueThreePartySceneEnd:
.ENDS

; Schedule the first enemy and then the specified number of party slots.
.BANK 1 SLOT 0
.ORG $3899
.SECTION "QueueCenteredEntry" FORCE
QueueCenteredEntry:
    lda.b #$80
    sta.w $0D64
    stz.w $0D65
    rep #$20
    lda.l $E6CABF
    sta.w wC1Param1
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    sep #$20
    jsr.w AppendEaTracks
    stz.w $0D64
    rep #$20
    lda.l $E6CAC1
    sta.w wC1Param1
    sep #$20
    lda.w wBattlePartySprites
QueueCenteredEntryLoop30:
    pha
    jsr.w AppendEaTracks
    inc.w $0D64
    inc.w $0D65
    pla
    dec a
    bne QueueCenteredEntryLoop30
    rts
QueueCenteredEntryEnd:
.ENDS

; Set result bits and start at (0,480).
.BANK 1 SLOT 0
.ORG $38D8
.SECTION "QueueE9Result" FORCE
QueueE9Result:
    jsr.w PackTrackResult
    rep #$20
    stz.w $0D68
    lda.w #$01E0
    sta.w $0D6A
    sep #$20
QueueE9ResultEnd:
.ENDS

; E9 count followed by four-byte records. Copy PC, control and attributes,
; then install caller coordinates, tile, actor, target, result and weapon.
.BANK 1 SLOT 0
.ORG $38E8
.SECTION "AppendE9Tracks" FORCE
AppendE9Tracks:
    phx
    phy
    ldx.w wC1Param1
    ldy.w wC1TrackBytes
    lda.l TrackBankE9,x
    sta.w $0D7B
    inx
CopyE9TrackHeader:
    rep #$20
    lda.l TrackBankE9,x
    sta.w wC1TrackPc,y
    lda.l TrackBankE9+$2,x
    sta.w wC1TrackControl,y
    lda.w $0D68
    sta.w wC1TrackX,y
    lda.w $0D6A
    sta.w wC1TrackY,y
    lda.w #$DC30
    sta.w wC1TrackTile,y
    lda.w $0D64
    sta.w wC1TrackActor,y
    sep #$20
    lda.w $0D66
    sta.w wC1TrackFlip,y
    lda.w $0D67
    sta.w wC1TrackWeapon,y
    inx
    inx
    inx
    inx
    rep #$20
    tya
    clc
    adc.w #TrackStride
    tay
    sep #$20
    dec.w $0D7B
    bne CopyE9TrackHeader
    sty.w wC1TrackBytes
    ply
    plx
    rts
AppendE9TracksEnd:
.ENDS

; Same result defaults for EA.
.BANK 1 SLOT 0
.ORG $3947
.SECTION "QueueEaResult" FORCE
QueueEaResult:
    jsr.w PackTrackResult
    rep #$20
    stz.w $0D68
    lda.w #$01E0
    sta.w $0D6A
    sep #$20
QueueEaResultEnd:
.ENDS

; Read the EA group at 11B4. Preserve caller indices and increase the byte count by 31 per record.
.BANK 1 SLOT 0
.ORG $3957
.SECTION "AppendEaTracks" FORCE
AppendEaTracks:
    phx
    phy
    ldx.w wC1Param1
    ldy.w wC1TrackBytes
    lda.l TrackBankEA,x
    sta.w $0D7B
    inx
CopyEaTrackHeader:
    rep #$20
    lda.l TrackBankEA,x
    sta.w wC1TrackPc,y
    lda.l TrackBankEA+$2,x
    sta.w wC1TrackControl,y
    lda.w $0D68
    sta.w wC1TrackX,y
    lda.w $0D6A
    sta.w wC1TrackY,y
    lda.w #$DC30
    sta.w wC1TrackTile,y
    lda.w $0D64
    sta.w wC1TrackActor,y
    sep #$20
    lda.w $0D66
    sta.w wC1TrackFlip,y
    lda.w $0D67
    sta.w wC1TrackWeapon,y
    inx
    inx
    inx
    inx
    rep #$20
    tya
    clc
    adc.w #TrackStride
    tay
    sep #$20
    dec.w $0D7B
    bne CopyEaTrackHeader
    sty.w wC1TrackBytes
    ply
    plx
    rts
AppendEaTracksEnd:
.ENDS

; Pack result bits into the track's final byte, including the 2BC1 status test.
.BANK 1 SLOT 0
.ORG $39B6
.SECTION "PackTrackResult" FORCE
PackTrackResult:
    stz.w $0D66
    lda.w wC1ResultFlags,x
    rol a
    rol a
    rol a
    and.b #$02
    tsb.w $0D66
    lda.w wC1ResultSpecial,x
    rol a
    rol a
    and.b #$01
    tsb.w $0D66
    lda.w wC1ResultStatusHi,x
    asl a
    asl a
    asl a
    asl a
    and.b #$40
    tsb.w $0D66
    rep #$20
    lda.w wC1ResultStatus,x
    bit.w #$2BC1
    beq PackTrackResultAt35
    sep #$20
    lda.b #$04
    tsb.w $0D66
PackTrackResultAt35:
    sep #$20
    rts
PackTrackResultEnd:
.ENDS

; Clear 0744 bytes for sixty tracks and zero the used byte count.
.BANK 1 SLOT 0
.ORG $39EE
.SECTION "ClearBattleTracks" FORCE
ClearBattleTracks:
    lda.b #$00
    ldx.w #$0000
ClearTrackStorage:
    sta.w wC1TrackPc,x
    inx
    cpx.w #TrackCapacityBytes
    bne ClearTrackStorage
    rep #$20
    stz.w wC1TrackBytes
    sep #$20
    rts
ClearBattleTracksEnd:
.ENDS

; Wait once before the first pass. Repeat stepping, display update and
; active count until all slots stop, then reset the append pointer.
.BANK 1 SLOT 0
.ORG $3A04
.SECTION "RunBattleTracks" FORCE
RunBattleTracks:
    jsr.w WaitPresentationFrame
    ldy.w wC1TrackBytes
    cpy.w #$0000
    bne RunTrackFrame
    rts
RunTrackFrame:
    jsr.w StepBattleTracks
    jsr.w ShowEffectFrame
    jsr.w CountActiveTracks
    lda.w $0D64
    cmp.b #$00
    bne RunTrackFrame
    rep #$20
    stz.w wC1TrackBytes
    sep #$20
    rts
RunBattleTracksEnd:
.ENDS

; Only call with at least one slot. A handler can override length, for
; example to retry at the same PC. A side-filtered opcode still consumes
; its descriptor length. Bit 7 has different meanings in the two records.
; Advance by the post-handler length. Descriptor bit 7 ends this slot's
; turn for the frame. Otherwise immediately recheck its active bit.
.BANK 1 SLOT 0
.ORG $3A28
.SECTION "StepBattleTracks" FORCE
StepBattleTracks:
    ldy.w #$0000
CheckTrackActive:
    lda.w wC1TrackControl,y
    bit.b #TrackActive
    beq AccumulateTrackState
    jsr.w DispatchBattleCommand
    lda.w wC1CommandLength
    rep #$20
    and.w #$00FF
    clc
    adc.w wC1TrackPc,y
    sta.w wC1TrackPc,y
    sep #$20
    lda.w wC1CommandFlags
    bit.b #CommandYield
    beq CheckTrackActive
AccumulateTrackState:
    lda.w wC1TrackControl,y
    ora.w wC1EndedTracks
    sta.w wC1EndedTracks
    rep #$20
    tya
    clc
    adc.w #TrackStride
    tay
    sep #$20
    cpy.w wC1TrackBytes
    bne CheckTrackActive
    rts
StepBattleTracksEnd:
.ENDS

; Select EA or E9 by control bit 4. Prefetch four operand bytes and index
; four-byte descriptors by opcode. Bits 0 and 1 gate actor side. Bit 6
; waits on a busy transfer. Tail dispatch through bank-zero 11B0.
.BANK 1 SLOT 0
.ORG $3A66
.SECTION "DispatchBattleCommand" FORCE
DispatchBattleCommand:
    ldx.w wC1TrackPc,y
    lda.w wC1TrackControl,y
    bit.b #TrackUsesEA
    beq FetchE9Command
    rep #$20
    lda.l TrackBankEA+$1,x
    sta.w wC1Param1
    lda.l TrackBankEA+$3,x
    sta.w wC1Param3
    lda.l TrackBankEA,x
    bra LookupPresentationCommand
FetchE9Command:
    rep #$20
    lda.l TrackBankE9+$1,x
    sta.w wC1Param1
    lda.l TrackBankE9+$3,x
    sta.w wC1Param3
    lda.l TrackBankE9,x
LookupPresentationCommand:
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l PresentationCommands,x
    sta.w wC1Handler
    lda.l PresentationCommands+$2,x
    sta.w wC1CommandFlags
    sep #$20
    bit.b #CommandPartyOnly
    beq CheckEnemyOnlyCommand
    lda.w wC1TrackActor,y
    bit.b #$80
    beq CheckEnemyOnlyCommand
    rts
CheckEnemyOnlyCommand:
    lda.w wC1CommandFlags
    bit.b #CommandEnemyOnly
    beq CheckCommandTransfer
    lda.w wC1TrackActor,y
    bit.b #$80
    bne CheckCommandTransfer
    rts
CheckCommandTransfer:
    lda.w wC1CommandFlags
    bit.b #CommandWaitForTransfer
    beq EnterPresentationHandler
    lda.w wC1Transfer
    and.b #$80
    beq EnterPresentationHandler
    phy
    jsr.w WaitPresentationFrame
    ply
EnterPresentationHandler:
    jmp (wC1Handler)
DispatchBattleCommandEnd:
.ENDS

; Shift bit 7 into carry and add it to the count once per used slot.
.BANK 1 SLOT 0
.ORG $3AE1
.SECTION "CountActiveTracks" FORCE
CountActiveTracks:
    stz.w $0D64
    ldy.w #$0000
AccumulateActiveBit:
    lda.w wC1TrackControl,y
    and.b #TrackActive
    asl a
    adc.w $0D64
    sta.w $0D64
    rep #$20
    tya
    clc
    adc.w #TrackStride
    tay
    sep #$20
    cpy.w wC1TrackBytes
    bne AccumulateActiveBit
    rts
CountActiveTracksEnd:
.ENDS
