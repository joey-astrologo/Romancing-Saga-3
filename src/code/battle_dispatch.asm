; Read the final four bytes of the twelve-byte combination.
.BANK 2 SLOT 0
.ORG $6C97
.SECTION "LoadCombinationParameters" FORCE
LoadCombinationParameters:
    jsr.w LocateSideData
    ldy.w #$0008
    lda [battleAlternate],y
    sta.w wBattleComboParamA
    ldy.w #$0009
    lda [battleAlternate],y
    sta.w wBattleComboParamB
    ldy.w #$000A
    lda [battleAlternate],y
    sta.w wBattleComboParamC
    ldy.w #$000B
    lda [battleAlternate],y
    sta.w wBattleComboParamD
    rts
LoadCombinationParametersEnd:
.ENDS

; Resolve a school default, bare hand, class B0 special or weapon action.
; Tail-dispatch only a live setup slot.
.BANK 2 SLOT 0
.ORG $6CBB
.SECTION "PreparePartnerAction" FORCE
PreparePartnerAction:
    lda.b #$00
    xba
    lda.b battlePartnerIndex
    tax
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$04
    bne PreparePartnerActionAt1B
    lda.w wBattlePacketEquipment,x
    and.b #$7F
    tax
    lda.l romSpellOrders,x
    bra PreparePartnerActionAt51
PreparePartnerActionAt1B:
    lda.b battleWeapon,x
    cmp.b #$FF
    bne PreparePartnerActionAt25
    lda.b #$00
    bra PreparePartnerActionAt51
PreparePartnerActionAt25:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    cmp.b #$B0
    bne PreparePartnerActionAt3D
    lda.b #$A9
    bra PreparePartnerActionAt51
PreparePartnerActionAt3D:
    jsr.w ShiftBattleRightThree
    sta.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.l romWeaponActions,x
PreparePartnerActionAt51:
    sta.b battleActionID
    ldx.b battleCommand
    stx.b battleSlot
    jsr.w LocateAlternateAction
    ldx.b battleAlternate
    stx.b battleData
    lda.b battleAlternateBank
    sta.b battleDataBank
    jsr.w ReadActionParameters
    lda.b #$00
    xba
    ldy.w #$000A
    lda [battleData],y
    cmp.b #$FF
    beq ReturnUnsupportedPartner
    cmp.b #$34
    bcs ReturnUnsupportedPartner
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l EffectStatHandlers,x
    cmp.w #$FFFF
    sep #$20
    beq ReturnUnsupportedPartner
    jmp (EffectStatHandlers,x)
PreparePartnerActionEnd:
.ENDS

; No stat handler for this action.
.BANK 2 SLOT 0
.ORG $6D45
.SECTION "ReturnUnsupportedPartner" FORCE
ReturnUnsupportedPartner:
    rts
ReturnUnsupportedPartnerEnd:
.ENDS

; Types above two are combinations. Special effect IDs override
; the general side, group and area flags at action offset five.
.BANK 2 SLOT 0
.ORG $6D46
.SECTION "RouteActionTargets" FORCE
RouteActionTargets:
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    beq RouteActionTargetsAt16
    bcc RouteActionTargetsAt16
    jsr.w DispatchCombination
    lda.b battleOrderFlags
    and.b #$FE
    sta.b battleOrderFlags
    bra RouteActionTargetsAt89
RouteActionTargetsAt16:
    ldy.w #$000A
    lda [battleData],y
    cmp.b #$1C
    bne RouteActionTargetsAt24
    jsr.w DrainTargetSide
    bra RouteActionTargetsAt89
RouteActionTargetsAt24:
    cmp.b #$1A
    bne RouteActionTargetsAt2D
    jsr.w ResolveRepeatedAction
    bra RouteActionTargetsAt89
RouteActionTargetsAt2D:
    cmp.b #$1E
    bne RouteActionTargetsAt36
    jsr.w ResolveDelayedArea
    bra RouteActionTargetsAt89
RouteActionTargetsAt36:
    cmp.b #$2D
    bne RouteActionTargetsAt3F
    jsr.w ResolveFinalBlow
    bra RouteActionTargetsAt89
RouteActionTargetsAt3F:
    cmp.b #$2E
    bne RouteActionTargetsAt48
    jsr.w ResolveClassSide
    bra RouteActionTargetsAt89
RouteActionTargetsAt48:
    ldy.w #$0005
    lda [battleData],y
    and.b #$06
    cmp.b #$06
    bne RouteActionTargetsAt58
    jsr.w ResolveBothSides
    bra RouteActionTargetsAt89
RouteActionTargetsAt58:
    ldy.w #$0005
    lda [battleData],y
    and.b #$20
    cmp.b #$20
    bne RouteActionTargetsAt6B
    jsr.w ResolveTargetSide
    jsr.w TryExtraSelfTarget
    bra RouteActionTargetsAt89
RouteActionTargetsAt6B:
    ldy.w #$0005
    lda [battleData],y
    bit.b #$18
    beq RouteActionTargetsAt79
    jsr.w ResolveAreaAction
    bra RouteActionTargetsAt89
RouteActionTargetsAt79:
    ldy.w #$0005
    lda [battleData],y
    and.b #$20
    cmp.b #$00
    bne RouteActionTargetsAt89
    jsr.w DispatchTargetEffect
    bra RouteActionTargetsAt89
RouteActionTargetsAt89:
    rts
RouteActionTargetsEnd:
.ENDS

; Index D7:E52A by twice (ID minus 20).
; FFFF suppresses the jump through bank-zero WRAM at 0A00.
.BANK 2 SLOT 0
.ORG $6DD0
.SECTION "DispatchCombination" FORCE
DispatchCombination:
    jsr.w LoadCombinationParameters
    jsr.w RollCombinationBypass
    ldy.w #$0008
    lda (battleCommand),y
    rep #$20
    and.w #$00FF
    sec
    sbc.w #$0020
    asl a
    tax
    lda.l CombinationHandlers,x
    sta.w wBattleComboHandler
    cmp.w #$FFFF
    sep #$20
    beq DispatchCombinationAt27
    jmp (wBattleComboHandler)
DispatchCombinationAt27:
    rts
DispatchCombinationEnd:
.ENDS

; Use the special B8 and area paths, or resolve one target before spillover.
.BANK 2 SLOT 0
.ORG $6DF8
.SECTION "ResolveAreaAction" FORCE
ResolveAreaAction:
    jsr.w CheckAreaLevel
    bne ResolveAreaActionAt23
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$B8
    bne ResolveAreaActionAt13
    jsr.w ResolveTargetSide
    bra ResolveAreaActionAt2E
ResolveAreaActionAt13:
    ldy.w #$0005
    lda [battleData],y
    and.b #$18
    cmp.b #$10
    bne ResolveAreaActionAt23
    jsr.w ResolveNearbyTargets
    bra ResolveAreaActionAt2E
ResolveAreaActionAt23:
    jsr.w DispatchTargetEffect
    jsr.w CheckAreaLevel
    bne ResolveAreaActionAt2E
    jsr.w TrySecondaryArea
ResolveAreaActionAt2E:
    rts
ResolveAreaActionEnd:
.ENDS

; Require result bits 1F83 clear and advance by one result.
.BANK 2 SLOT 0
.ORG $6E27
.SECTION "TrySecondaryArea" FORCE
TrySecondaryArea:
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    bit.w #$1F83
    bne TrySecondaryAreaAt19
    lda.b battleResult
    clc
    adc.w #$000E
    sta.b battleResult
    sep #$20
    jsr.w ResolveSecondaryTargets
TrySecondaryAreaAt19:
    sep #$20
    rts
TrySecondaryAreaEnd:
.ENDS

; Commands 2D and 2F repeat on the subject if result bit one is clear.
.BANK 2 SLOT 0
.ORG $6E43
.SECTION "TryExtraSelfTarget" FORCE
TryExtraSelfTarget:
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$2D
    beq TryExtraSelfTargetAt0D
    cmp.b #$2F
    bne TryExtraSelfTargetAt1E
TryExtraSelfTargetAt0D:
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    bit.w #$0002
    sep #$20
    bne TryExtraSelfTargetAt1E
    jsr.w ResolveSubjectAgain
TryExtraSelfTargetAt1E:
    rts
TryExtraSelfTargetEnd:
.ENDS

; Copy the target to the result. Action byte 0A selects one of 52 handlers.
.BANK 2 SLOT 0
.ORG $6E62
.SECTION "DispatchTargetEffect" FORCE
DispatchTargetEffect:
    ldy.w #$0005
    lda (battleCommand),y
    ldy.w #$0000
    sta (battleResult),y
    ldy.w #$000A
    lda [battleData],y
    cmp.b #$FF
    beq SkipUnknownEffect
    cmp.b #$34
    bcs SkipUnknownEffect
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jmp (EffectHandlers,x)
DispatchTargetEffectEnd:
.ENDS

; Return for FF or any ID at or above 34.
.BANK 2 SLOT 0
.ORG $6EED
.SECTION "SkipUnknownEffect" FORCE
SkipUnknownEffect:
    rts
SkipUnknownEffectEnd:
.ENDS
