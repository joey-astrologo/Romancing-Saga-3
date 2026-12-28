; Shift the requested mask through party order. Bit 40 skips the
; equipment test and bit 80 permits a partial group.
.BANK 2 SLOT 0
.ORG $2DE6
.SECTION "CollectCommandActors" FORCE
CollectCommandActors:
    ldx.w #$2280
    stx.b battleActor
    ldy.w #$0005
    lda [battleAlternate],y
    sta.b battleWorkA
    sta.b $87
    ldy.w #$0006
    lda [battleAlternate],y
    sta.b battleWorkB
    ldx.w #$0000
    stz.b battleWorkC
    stz.b battleWorkD
    stz.b $86
CollectCommandActorsLoop1E:
    lsr.b battleWorkA
    bcc CollectCommandActorsAt3B
    inc.b battleWorkC
    lda.b $87
    bit.b #$40
    bne CollectCommandActorsAt33
    ldy.w #$0057
    lda (battleActor),y
    bit.b battleWorkB
    beq CollectCommandActorsAt3B
CollectCommandActorsAt33:
    inc.b battleWorkD
    lda.b $86
    sta.w wCommanderParticipants,x
    inx
CollectCommandActorsAt3B:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b $86
    lda.b $86
    cmp.b battlePartySize
    bne CollectCommandActorsLoop1E
    ldy.w #$0005
    lda [battleAlternate],y
    bit.b #$80
    beq CollectCommandActorsAt5E
    lda.b battleWorkD
    bne CollectCommandActorsAt64
    bra CollectCommandActorsAt68
CollectCommandActorsAt5E:
    lda.b battleWorkD
    cmp.b battleWorkC
    bne CollectCommandActorsAt68
CollectCommandActorsAt64:
    lda.b #$00
    bra CollectCommandActorsAt6A
CollectCommandActorsAt68:
    lda.b #$FF
CollectCommandActorsAt6A:
    rts
CollectCommandActorsEnd:
.ENDS

; Start at the first role then the second and subsequent actors.
; Require school bits at actor offset 58.
.BANK 2 SLOT 0
.ORG $2E51
.SECTION "CollectRoleCasters" FORCE
CollectRoleCasters:
    lda.w wBattleRoleOne
    sta.b battleWorkA
    ldx.w wBattleGroupFirst
    stx.b battleActor
    ldx.w #$0000
CollectRoleCastersLoop0D:
    ldy.w #$0058
    lda (battleActor),y
    bne CollectRoleCastersAt18
    lda.b #$FF
    bra CollectRoleCastersAt47
CollectRoleCastersAt18:
    lda.b battleWorkA
    sta.w wCommanderParticipants,x
    inx
    lda.b battleWorkA
    cmp.w wBattleRoleOne
    beq CollectRoleCastersAt35
    inc.b battleWorkA
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    bra CollectRoleCastersAt3F
CollectRoleCastersAt35:
    lda.w wBattleRoleTwo
    sta.b battleWorkA
    ldy.w wBattleGroupSecond
    sty.b battleActor
CollectRoleCastersAt3F:
    lda.b battleWorkA
    cmp.b battlePartySize
    bne CollectRoleCastersLoop0D
    lda.b #$00
CollectRoleCastersAt47:
    rts
CollectRoleCastersEnd:
.ENDS

; Resolve the combination key in D7:E5AA and require a party school bit.
.BANK 2 SLOT 0
.ORG $2E99
.SECTION "MatchCombinationSchool" FORCE
MatchCombinationSchool:
    ldy.w #$0007
    lda [battleAlternate],y
    sta.b battleWorkA
    ldx.w #$0000
MatchCombinationSchoolLoop0A:
    lda.l romCombinedMasks,x
    cmp.b battleWorkA
    beq MatchCombinationSchoolAt16
    inx
    inx
    bra MatchCombinationSchoolLoop0A
MatchCombinationSchoolAt16:
    inx
    lda.l romCombinedMasks,x
    sta.b battleWorkA
    lda.w wBattleSchoolMask
    bit.b battleWorkA
    beq MatchCombinationSchoolAt29
    jsr.w FillCombinationRoles
    bra MatchCombinationSchoolAt2B
MatchCombinationSchoolAt29:
    lda.b #$FF
MatchCombinationSchoolAt2B:
    rts
MatchCombinationSchoolEnd:
.ENDS

; Seed the scarce school first, then choose partners.
.BANK 2 SLOT 0
.ORG $2EC5
.SECTION "FillCombinationRoles" FORCE
FillCombinationRoles:
    jsr.w ChooseFirstCaster
    jsr.w ChooseSecondCaster
    bne FillCombinationRolesAt0A
    lda.b #$00
FillCombinationRolesAt0A:
    rts
FillCombinationRolesEnd:
.ENDS

; Count proficiency bytes 2E and 2F separately. Prefer the sole
; 2E caster, otherwise start with the last 2F caster.
.BANK 2 SLOT 0
.ORG $2ED0
.SECTION "ChooseFirstCaster" FORCE
ChooseFirstCaster:
    lda.w wBattleRoleOne
    sta.b $86
    ldx.w wBattleGroupFirst
    stx.b battleActor
    stz.b battleWorkA
    ldy.w #$002E
ChooseFirstCasterLoop0F:
    lda (battleActor),y
    beq ChooseFirstCasterAt19
    inc.b battleWorkA
    lda.b $86
    sta.b battleWorkB
ChooseFirstCasterAt19:
    lda.b $86
    cmp.w wBattleRoleOne
    beq ChooseFirstCasterAt30
    inc.b $86
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    bra ChooseFirstCasterAt3A
ChooseFirstCasterAt30:
    lda.w wBattleRoleTwo
    sta.b $86
    ldx.w wBattleGroupSecond
    stx.b battleActor
ChooseFirstCasterAt3A:
    lda.b $86
    cmp.b battlePartySize
    bne ChooseFirstCasterLoop0F
    lda.w wBattleRoleOne
    sta.b $86
    ldx.w wBattleGroupFirst
    stx.b battleActor
    stz.b battleWorkC
    ldy.w #$002F
ChooseFirstCasterLoop4F:
    lda (battleActor),y
    beq ChooseFirstCasterAt59
    inc.b battleWorkC
    lda.b $86
    sta.b battleWorkD
ChooseFirstCasterAt59:
    lda.b $86
    cmp.w wBattleRoleOne
    beq ChooseFirstCasterAt70
    inc.b $86
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    bra ChooseFirstCasterAt7A
ChooseFirstCasterAt70:
    lda.w wBattleRoleTwo
    sta.b $86
    ldx.w wBattleGroupSecond
    stx.b battleActor
ChooseFirstCasterAt7A:
    lda.b $86
    cmp.b battlePartySize
    bne ChooseFirstCasterLoop4F
    lda.b battleWorkA
    cmp.b #$01
    bne ChooseFirstCasterAt90
    lda.b battleWorkB
    ldx.w #$0000
    ldy.w #$002F
    bra ChooseFirstCasterAt98
ChooseFirstCasterAt90:
    lda.b battleWorkD
    ldx.w #$0001
    ldy.w #$002E
ChooseFirstCasterAt98:
    sta.w wCommanderParticipants,x
    rts
ChooseFirstCasterEnd:
.ENDS

; Y names the other school. A unique user leaves one slot to test.
.BANK 2 SLOT 0
.ORG $2F6C
.SECTION "ChooseSecondCaster" FORCE
ChooseSecondCaster:
    sta.b battleWorkA
    lda.w wBattleRoleOne
    sta.b battleWorkD
    ldx.w wBattleGroupFirst
    stx.b battleActor
    stz.b battleWorkB
ChooseSecondCasterLoop0E:
    lda (battleActor),y
    beq ChooseSecondCasterAt18
    inc.b battleWorkB
    lda.b battleWorkD
    sta.b battleWorkC
ChooseSecondCasterAt18:
    lda.b battleWorkD
    cmp.w wBattleRoleOne
    beq ChooseSecondCasterAt2F
    inc.b battleWorkD
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    bra ChooseSecondCasterAt39
ChooseSecondCasterAt2F:
    lda.w wBattleRoleTwo
    sta.b battleWorkD
    ldx.w wBattleGroupSecond
    stx.b battleActor
ChooseSecondCasterAt39:
    lda.b battleWorkD
    cmp.b battlePartySize
    bne ChooseSecondCasterLoop0E
    lda.b battleWorkB
    cmp.b #$01
    bne ChooseSecondCasterAt60
    cpy.w #$002E
    bne ChooseSecondCasterAt4F
    ldx.w #$0000
    bra ChooseSecondCasterAt52
ChooseSecondCasterAt4F:
    ldx.w #$0001
ChooseSecondCasterAt52:
    lda.b battleWorkC
    sta.w wCommanderParticipants,x
    lda.b battleWorkC
    sta.b battleWorkB
    jsr.w CheckRemainingCaster
    bra ChooseSecondCasterAt63
ChooseSecondCasterAt60:
    jsr.w SelectThirdCaster
ChooseSecondCasterAt63:
    rts
ChooseSecondCasterEnd:
.ENDS

; Find the unused role and test its school flags against the high nibble.
.BANK 2 SLOT 0
.ORG $2FD0
.SECTION "CheckRemainingCaster" FORCE
CheckRemainingCaster:
    lda.w wBattleRoleOne
    sta.b battleWorkC
    ldx.w wBattleGroupFirst
    stx.b battleActor
CheckRemainingCasterLoop0A:
    lda.b battleWorkC
    cmp.b battleWorkA
    beq CheckRemainingCasterAt14
    cmp.b battleWorkB
    bne CheckRemainingCasterAt37
CheckRemainingCasterAt14:
    lda.b battleWorkC
    cmp.w wBattleRoleOne
    beq CheckRemainingCasterAt2B
    inc.b battleWorkC
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    bra CheckRemainingCasterLoop0A
CheckRemainingCasterAt2B:
    lda.w wBattleRoleTwo
    sta.b battleWorkC
    ldx.w wBattleGroupSecond
    stx.b battleActor
    bra CheckRemainingCasterLoop0A
CheckRemainingCasterAt37:
    lda.b battleWorkC
    sta.w wBattleThirdParticipant
    ldy.w #$0007
    lda [battleAlternate],y
    and.b #$F0
    sta.b battleWorkC
    ldy.w #$0058
    lda (battleActor),y
    bit.b battleWorkC
    beq CheckRemainingCasterAt52
    lda.b #$00
    bra CheckRemainingCasterAt54
CheckRemainingCasterAt52:
    lda.b #$FF
CheckRemainingCasterAt54:
    rts
CheckRemainingCasterEnd:
.ENDS

; Scan for matching users apart from the first choice.
; Break a two-way tie using proficiency.
.BANK 2 SLOT 0
.ORG $3025
.SECTION "SelectThirdCaster" FORCE
SelectThirdCaster:
    lda.w wBattleRoleOne
    sta.b $87
    ldx.w wBattleGroupFirst
    stx.b battleActor
    ldy.w #$0007
    lda [battleAlternate],y
    and.b #$F0
    sta.b battleWorkB
    lda.b #$FF
    sta.b battleWorkD
    sta.b $86
    ldx.w #$0000
    ldy.w #$0058
    stz.b battleWorkC
SelectThirdCasterLoop21:
    lda.b $87
    cmp.b battleWorkA
    beq SelectThirdCasterAt34
    lda (battleActor),y
    bit.b battleWorkB
    beq SelectThirdCasterAt34
    inc.b battleWorkC
    lda.b $87
    sta.b battleWorkD,x
    inx
SelectThirdCasterAt34:
    lda.b $87
    cmp.w wBattleRoleOne
    beq SelectThirdCasterAt4B
    inc.b $87
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    bra SelectThirdCasterAt57
SelectThirdCasterAt4B:
    lda.w wBattleRoleTwo
    sta.b $87
    phx
    ldx.w wBattleGroupSecond
    stx.b battleActor
    plx
SelectThirdCasterAt57:
    lda.b $87
    cmp.b battlePartySize
    bne SelectThirdCasterLoop21
    lda.b battleWorkC
    beq SelectThirdCasterAt82
    cmp.b #$01
    bne SelectThirdCasterAt73
    lda.b battleWorkD
    sta.w wBattleThirdParticipant
    sta.b battleWorkB
    jsr.w AssignRemainingCaster
    lda.b #$00
    bra SelectThirdCasterAt84
SelectThirdCasterAt73:
    lda.b battleWorkD
    sta.b battleWorkB
    lda.b $86
    sta.b battleWorkC
    jsr.w CompareCasterLevels
    lda.b #$00
    bra SelectThirdCasterAt84
SelectThirdCasterAt82:
    lda.b #$FF
SelectThirdCasterAt84:
    rts
SelectThirdCasterEnd:
.ENDS

; Fill the first unoccupied slot with the unselected role.
.BANK 2 SLOT 0
.ORG $30AA
.SECTION "AssignRemainingCaster" FORCE
AssignRemainingCaster:
    lda.w wBattleRoleOne
AssignRemainingCasterLoop03:
    cmp.b battleWorkA
    beq AssignRemainingCasterAt0B
    cmp.b battleWorkB
    bne AssignRemainingCasterAt18
AssignRemainingCasterAt0B:
    cmp.w wBattleRoleOne
    beq AssignRemainingCasterAt13
    inc a
    bra AssignRemainingCasterLoop03
AssignRemainingCasterAt13:
    lda.w wBattleRoleTwo
    bra AssignRemainingCasterLoop03
AssignRemainingCasterAt18:
    sta.b battleWorkC
    lda.w wCommanderParticipants
    cmp.b #$FF
    bne AssignRemainingCasterAt26
    ldx.w #$0000
    bra AssignRemainingCasterAt29
AssignRemainingCasterAt26:
    ldx.w #$0001
AssignRemainingCasterAt29:
    lda.b battleWorkC
    sta.w wCommanderParticipants,x
    rts
AssignRemainingCasterEnd:
.ENDS

; Map a single school bit to one of four level bytes and compare
; two candidates. Equal levels retain the earlier selection.
.BANK 2 SLOT 0
.ORG $30D9
.SECTION "CompareCasterLevels" FORCE
CompareCasterLevels:
    ldy.w #$0007
    lda [battleAlternate],y
    and.b #$F0
    sta.b battleWorkD
    ldx.w #$0000
CompareCasterLevelsLoop0C:
    lda.l CasterSchoolLevels,x
    cmp.b battleWorkD
    beq CompareCasterLevelsAt18
    inx
    inx
    bra CompareCasterLevelsLoop0C
CompareCasterLevelsAt18:
    inx
    lda.b #$00
    xba
    lda.l CasterSchoolLevels,x
    tay
    ldx.w #$0000
    stz.b $86
CompareCasterLevelsLoop26:
    phx
    lda.b battleWorkB,x
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    lda (battleActor),y
    cmp.b $86
    beq CompareCasterLevelsAt3C
    bcc CompareCasterLevelsAt3C
    sta.b $86
    lda.b battleCommandSide
    sta.b battleWorkD
CompareCasterLevelsAt3C:
    plx
    inx
    cpx.w #$0002
    bne CompareCasterLevelsLoop26
    lda.b battleWorkD
    sta.w wBattleThirdParticipant
    cmp.b battleWorkB
    beq CompareCasterLevelsAt50
    lda.b battleWorkC
    sta.b battleWorkB
CompareCasterLevelsAt50:
    jsr.w AssignRemainingCaster
    rts
CompareCasterLevelsEnd:
.ENDS

; Find the six-byte D7 record by action, then order roles two and three
; by the selected level starting at offset 25.
.BANK 2 SLOT 0
.ORG $3135
.SECTION "OrderCombinationPartners" FORCE
OrderCombinationPartners:
    ldx.w #$E4F4
    stx.b battleData
    lda.b #$D7
    sta.b battleDataBank
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleWorkA
    ldy.w #$0000
OrderCombinationPartnersLoop13:
    lda [battleData],y
    cmp.b battleWorkA
    beq OrderCombinationPartnersAt27
    rep #$20
    lda.b battleData
    clc
    adc.w #$0006
    sta.b battleData
    sep #$20
    bra OrderCombinationPartnersLoop13
OrderCombinationPartnersAt27:
    ldy.w #$0001
    lda [battleData],y
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0025
    tay
    sty.b battleResult
    sep #$20
    ldx.w wBattleGroupSecond
    stx.b battleActor
    ldy.b battleResult
    lda (battleActor),y
    sta.b battleWorkA
    ldx.w wBattleGroupThird
    stx.b battleActor
    lda (battleActor),y
    cmp.b battleWorkA
    beq OrderCombinationPartnersAt52
    bcs OrderCombinationPartnersAt60
OrderCombinationPartnersAt52:
    lda.w wBattleRoleTwo
    sta.w wCommanderParticipants
    lda.w wBattleRoleThree
    sta.w wBattleSecondParticipant
    bra OrderCombinationPartnersAt6C
OrderCombinationPartnersAt60:
    lda.w wBattleRoleThree
    sta.w wCommanderParticipants
    lda.w wBattleRoleTwo
    sta.w wBattleSecondParticipant
OrderCombinationPartnersAt6C:
    lda.b #$00
    rts
OrderCombinationPartnersEnd:
.ENDS

; Require any or all selected members according to combination bit 80.
.BANK 2 SLOT 0
.ORG $31A4
.SECTION "ValidateParticipants" FORCE
ValidateParticipants:
    ldx.w #$2280
    stx.b battleActor
    jsr.w MakeParticipantMask
    stz.b battleWorkB
    stz.b battleWorkC
    lda.b battlePartySize
ValidateParticipantsLoop0E:
    pha
    lsr.b battleWorkA
    bcc ValidateParticipantsAt1C
    inc.b battleWorkB
    jsr.w TestParticipantAvailability
    bne ValidateParticipantsAt1C
    inc.b battleWorkC
ValidateParticipantsAt1C:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne ValidateParticipantsLoop0E
    ldy.w #$0005
    lda [battleAlternate],y
    bit.b #$80
    beq ValidateParticipantsAt3B
    lda.b battleWorkC
    bne ValidateParticipantsAt41
    bra ValidateParticipantsAt45
ValidateParticipantsAt3B:
    lda.b battleWorkC
    cmp.b battleWorkB
    bne ValidateParticipantsAt45
ValidateParticipantsAt41:
    lda.b #$00
    bra ValidateParticipantsAt47
ValidateParticipantsAt45:
    lda.b #$FF
ValidateParticipantsAt47:
    rts
ValidateParticipantsEnd:
.ENDS

; Bypass the cost test for scripted requests and during page filtering.
.BANK 2 SLOT 0
.ORG $31EC
.SECTION "ValidateSidePoints" FORCE
ValidateSidePoints:
    lda.w wBattleRequest
    bit.b #$0A
    bne ValidateSidePointsAt16
    lda.b battleWindowFlags
    bit.b #$02
    bne ValidateSidePointsAt16
    jsr.w ReadBasePointCost
    lda.b battleSidePoints
    cmp.b battlePointCost
    bcc ValidateSidePointsAt1A
ValidateSidePointsAt16:
    lda.b #$00
    bra ValidateSidePointsAt1C
ValidateSidePointsAt1A:
    lda.b #$FF
ValidateSidePointsAt1C:
    rts
ValidateSidePointsEnd:
.ENDS

; Demo bypasses the removal, status and low condition checks.
.BANK 2 SLOT 0
.ORG $3209
.SECTION "TestParticipantAvailability" FORCE
TestParticipantAvailability:
    lda.w wBattleRequest
    bit.b #$02
    bne TestParticipantAvailabilityAt20
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$80
    bne TestParticipantAvailabilityAt24
    ldy.w #$0005
    lda (battleActor),y
    bne TestParticipantAvailabilityAt24
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$0F
    bne TestParticipantAvailabilityAt24
TestParticipantAvailabilityAt20:
    lda.b #$00
    bra TestParticipantAvailabilityAt26
TestParticipantAvailabilityAt24:
    lda.b #$FF
TestParticipantAvailabilityAt26:
    rts
TestParticipantAvailabilityEnd:
.ENDS

; Build a full actor list with a zero cue only for available participants.
.BANK 2 SLOT 0
.ORG $3297
.SECTION "SendCombinationHighlights" FORCE
SendCombinationHighlights:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    beq SendCombinationHighlightsAt5F
    cmp.b #$05
    beq SendCombinationHighlightsAt5F
    jsl.l ClearBattlePacket
    ldx.w #$2280
    stx.b battleActor
    jsr.w LocateBattleCombination
    jsr.w MakeParticipantMask
    stz.b battleWorkB
    ldx.w #$0000
SendCombinationHighlightsLoop21:
    jsr.w TestParticipantAvailability
    bne SendCombinationHighlightsAt2E
    lsr.b battleWorkA
    bcc SendCombinationHighlightsAt30
    lda.b #$00
    bra SendCombinationHighlightsAt32
SendCombinationHighlightsAt2E:
    lsr.b battleWorkA
SendCombinationHighlightsAt30:
    lda.b #$FF
SendCombinationHighlightsAt32:
    sta.w wBattlePacketEffect,x
    lda.b battleWorkB
    sta.w wBattlePacketActor,x
    inc.w wBattlePacketCount
    inx
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleWorkB
    lda.b battleWorkB
    cmp.b battlePartySize
    bne SendCombinationHighlightsLoop21
    lda.b #$08
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l ResetBattleMarkers
SendCombinationHighlightsAt5F:
    rts
SendCombinationHighlightsEnd:
.ENDS

; Convert up to five non-FF entries to one low-bit-first mask.
.BANK 2 SLOT 0
.ORG $32F7
.SECTION "MakeParticipantMask" FORCE
MakeParticipantMask:
    stz.b battleWorkA
    ldx.w #$0000
MakeParticipantMaskLoop05:
    phx
    lda.b #$00
    xba
    lda.w wCommanderParticipants,x
    cmp.b #$FF
    beq MakeParticipantMaskAt19
    tax
    lda.l ParticipantBits,x
    ora.b battleWorkA
    sta.b battleWorkA
MakeParticipantMaskAt19:
    plx
    inx
    cpx.w #$0005
    bne MakeParticipantMaskLoop05
    rts
MakeParticipantMaskEnd:
.ENDS

; Build message 18 from parallel fifteen-byte commands, fourteen-byte
; results and 128-byte actors. Restore caller pointers after presentation.
.BANK 2 SLOT 0
.ORG $331D
.SECTION "SendPartyResultPreview" FORCE
SendPartyResultPreview:
    ldx.b battleCommand
    phx
    ldx.b battleSlot
    phx
    ldx.b battleActor
    phx
    jsl.l ClearBattlePacket
    ldx.w #$153D
    stx.b battleCommand
    ldx.w #$0F1D
    stx.b battleResult
    ldx.w #$2280
    stx.b battleActor
    stz.b battleWorkA
SendPartyResultPreviewLoop1E:
    lda.b battleWorkA
    pha
    lda.b battleWorkA
    ldy.w #$0000
    sta (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    ldx.w #$0003
    stx.b battleSlot
    jsr.w ComputeActorFlags
    inc.w wBattlePacketResults
    rep #$20
    lda.b battleCommand
    clc
    adc.w #$000F
    sta.b battleCommand
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    pla
    inc a
    sta.b battleWorkA
    cmp.b battlePartySize
    bne SendPartyResultPreviewLoop1E
    lda.b #$18
    sta.w wBattleMessage
    jsl.l RunBattleAnimation
    jsl.l ResetBattleMarkers
    plx
    stx.b battleActor
    plx
    stx.b battleSlot
    plx
    stx.b battleCommand
    rts
SendPartyResultPreviewEnd:
.ENDS
