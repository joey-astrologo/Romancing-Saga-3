; Copy seven actor stats starting at 1E. Apply temporary modifiers
; 0E..11 to slots 0,4,3,2 with a byte clamp.
.BANK 2 SLOT 0
.ORG $B679
.SECTION "BuildCombatStats" FORCE
BuildCombatStats:
    ldx.w #$0000
    ldy.w #$001E
NextCombatStat:
    lda (battleActor),y
    sta.w wBattleStrength,x
    inx
    iny
    cpy.w #$0025
    bne NextCombatStat
    ldy.w #$000E
    lda (battleActor),y
    clc
    adc.w wBattleStrength
    jsr.w CapCombatStat
    sta.w wBattleStrength
    ldy.w #$000F
    lda (battleActor),y
    clc
    adc.w wBattleIntelligence
    jsr.w CapCombatStat
    sta.w wBattleIntelligence
    ldy.w #$0010
    lda (battleActor),y
    clc
    adc.w wBattleEndurance
    jsr.w CapCombatStat
    sta.w wBattleEndurance
    ldy.w #$0011
    lda (battleActor),y
    clc
    adc.w wBattleSpeed
    jsr.w CapCombatStat
    sta.w wBattleSpeed
    rts
BuildCombatStatsEnd:
.ENDS

; Flags 1F and 20 suppress payment. Only the player side pays
; for a shared command.
.BANK 2 SLOT 0
.ORG $B6C8
.SECTION "ChargeCommand" FORCE
ChargeCommand:
    lda.b $1F
    bit.b #$02
    bne EndCommandCharge
    lda.b $20
    bit.b #$01
    bne EndCommandCharge
    jsr.w IsSideCommand
    bne PayPersonalCost
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne EndCommandCharge
    jsr.w ChargeSharedCommand
    bra EndCommandCharge
PayPersonalCost:
    jsr.w PayActionCost
EndCommandCharge:
    rts
ChargeCommandEnd:
.ENDS

; Special type 80 uses the ID-specific handler. Otherwise
; deduct the base price from shared points unless waived.
.BANK 2 SLOT 0
.ORG $B6EB
.SECTION "ChargeSharedCommand" FORCE
ChargeSharedCommand:
    ldy.w #$0006
    lda (battleCommand),y
    cmp.b #$80
    bne CheckSharedWaiver
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleActionID
    jsr.w LearnCombination
    bra FinishSharedCharge
CheckSharedWaiver:
    lda.b $20
    bit.b #$02
    beq ReadSharedCost
    and.b #$FD
    sta.b $20
    bra FinishSharedCharge
ReadSharedCost:
    jsr.w ReadBasePointCost
    lda.b $53
    cmp.b battlePointCost
    bcs SubtractSharedPoints
    lda.b #$00
    bra StoreSharedPoints
SubtractSharedPoints:
    sec
    sbc.b battlePointCost
StoreSharedPoints:
    sta.b $53
    lda.b battlePointCost
    sta.w $1427
FinishSharedCharge:
    rts
ChargeSharedCommandEnd:
.ENDS

; Type 80 bypasses personal cost. Byte 0D bit 5 selects JP
; instead of WP. Subtraction saturates at zero.
.BANK 2 SLOT 0
.ORG $B724
.SECTION "PayActionCost" FORCE
PayActionCost:
    ldy.w #$0006
    lda (battleCommand),y
    cmp.b #$80
    beq EndPayment
    jsr.w ComputeActionCost
    ldy.w #$000D
    lda [battleData],y
    bit.b #$20
    bne ChooseJP
    ldy.w #$001A
    bra ReadPointBalance
ChooseJP:
    ldy.w #$001C
ReadPointBalance:
    lda (battleActor),y
    cmp.b battlePointCost
    bcs SubtractActionCost
    lda.b #$00
    bra StoreActionPoints
SubtractActionCost:
    sec
    sbc.b battlePointCost
StoreActionPoints:
    sta (battleActor),y
EndPayment:
    rts
PayActionCostEnd:
.ENDS

; Handle mode 0A enemy targets before copying to F1.
.BANK 2 SLOT 0
.ORG $B751
.SECTION "ReadActionTarget" FORCE
ReadActionTarget:
    lda.w wBattleMode
    cmp.b #$0A
    bne CopyActionTarget
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    beq CopyActionTarget
    ldy.w #$0005
    lda [battleData],y
    bit.b #$18
    bne ForceEnemyZero
    jsr.w CheckAreaLevel
    bne CopyActionTarget
ForceEnemyZero:
    lda.b #$80
    bra StoreActionTarget
CopyActionTarget:
    ldy.w #$0005
    lda (battleCommand),y
StoreActionTarget:
    sta.b $F1
    rts
ReadActionTargetEnd:
.ENDS

; Bytes 0/1 are accuracy and power for ordinary damage,
; with hit count and scale packed into byte 2.
.BANK 2 SLOT 0
.ORG $B77B
.SECTION "ReadActionParameters" FORCE
ReadActionParameters:
    ldy.w #$0000
    lda [battleData],y
    sta.b battleAccuracy
    ldy.w #$0001
    lda [battleData],y
    sta.b battlePower
    ldy.w #$0002
    lda [battleData],y
    jsr.w ShiftBattleRightFour
    sta.b battleAttempts
    ldy.w #$0002
    lda [battleData],y
    and.b #$0F
    sta.b battleScale
    ldy.w #$0003
    lda [battleData],y
    sta.b $DF
    lda.b #$FF
    sta.b $E3
    rts
ReadActionParametersEnd:
.ENDS

; Use the low nibble of byte 0C to index actor levels. High
; nibble selects a column in the sixteen-byte multiplier rows.
.BANK 2 SLOT 0
.ORG $B7A8
.SECTION "ReadActionProficiency" FORCE
ReadActionProficiency:
    ldx.b battleWorkWord
    phx
    ldy.w #$000C
    lda [battleData],y
    pha
    rep #$20
    and.w #$000F
    clc
    adc.w #$0025
    tay
    sep #$20
    lda (battleActor),y
    sta.b battleProficiency
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex16
    sta.b battleWorkWord
    sep #$20
    pla
    and.b #$F0
    jsr.w ShiftBattleRightFour
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    tax
    sep #$20
    lda.l $FE2E40,x
    sta.b battleMultiplier
    plx
    stx.b battleWorkWord
    rts
ReadActionProficiencyEnd:
.ENDS

; Temporarily redirect the actor lookup.
.BANK 2 SLOT 0
.ORG $B7E8
.SECTION "ReadTargetProficiency" FORCE
ReadTargetProficiency:
    ldx.b battleActor
    phx
    ldx.b battleTarget
    stx.b battleActor
    jsr.w ReadActionProficiency
    plx
    stx.b battleActor
    rts
ReadTargetProficiencyEnd:
.ENDS

; Cap unsigned A at 99.
.BANK 2 SLOT 0
.ORG $B9FB
.SECTION "CapCombatStat" FORCE
CapCombatStat:
    cmp.b #$63
    beq DoneStatCap
    bcc DoneStatCap
    lda.b #$63
DoneStatCap:
    rts
CapCombatStatEnd:
.ENDS

; Return half the excess over 19, rounded down.
.BANK 2 SLOT 0
.ORG $BA04
.SECTION "CombatStatBonus" FORCE
CombatStatBonus:
    cmp.b #$13
    bcs HalveStatExcess
    lda.b #$00
    bra DoneStatBonus
HalveStatExcess:
    sec
    sbc.b #$13
    lsr a
DoneStatBonus:
    rts
CombatStatBonusEnd:
.ENDS

; Side commands return zero.
.BANK 2 SLOT 0
.ORG $BFC0
.SECTION "CheckOrdinaryCommand" FORCE
CheckOrdinaryCommand:
    jsr.w IsSideCommand
    bne TestActorCommand
    lda.b #$00
    bra EndOrdinaryCheck
TestActorCommand:
    jsr.w TestMemberPoints
EndOrdinaryCheck:
    rts
CheckOrdinaryCommandEnd:
.ENDS

; Side commands bypass the actor modifiers.
.BANK 2 SLOT 0
.ORG $BFCD
.SECTION "ResolveCommandCost" FORCE
ResolveCommandCost:
    jsr.w IsSideCommand
    bne ResolvePersonalCost
    jsr.w ReadBasePointCost
    bra ReturnCommandCost
ResolvePersonalCost:
    jsr.w ComputeActionCost
ReturnCommandCost:
    rts
ResolveCommandCostEnd:
.ENDS

; Low five bits of byte 0D.
.BANK 2 SLOT 0
.ORG $BFDB
.SECTION "ReadBasePointCost" FORCE
ReadBasePointCost:
    jsr.w LocateBattleAction
    ldy.w #$000D
    lda [battleData],y
    and.b #$1F
    sta.b battlePointCost
    rts
ReadBasePointCostEnd:
.ENDS

; Bit 6 drains the current pool. For a nonzero fixed cost
; honor the waiver and check for reductions.
.BANK 2 SLOT 0
.ORG $BFE8
.SECTION "ComputeActionCost" FORCE
ComputeActionCost:
    jsr.w LocateBattleAction
    ldy.w #$000D
    lda [battleData],y
    bit.b #$40
    beq ReadFixedCost
    bit.b #$20
    bne SelectAllJP
    ldy.w #$001A
    bra ReadFullPool
SelectAllJP:
    ldy.w #$001C
ReadFullPool:
    lda (battleActor),y
    sta.b battlePointCost
    bra ReturnActionCost
ReadFixedCost:
    and.b #$1F
    sta.b battlePointCost
    beq ReturnActionCost
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$10
    beq CheckPointDiscount
    stz.b battlePointCost
    bra ReturnActionCost
CheckPointDiscount:
    jsl.l ApplyMemberDiscount
    beq AdjustFinalPointCost
    jsr.w ApplyPointDiscount
AdjustFinalPointCost:
    jsl.l DoubleBattlePointCost
ReturnActionCost:
    rts
ComputeActionCostEnd:
.ENDS

; Subtract one if the selected pool's eligibility test returns zero.
.BANK 2 SLOT 0
.ORG $C027
.SECTION "ApplyPointDiscount" FORCE
ApplyPointDiscount:
    ldy.w #$000D
    lda [battleData],y
    bit.b #$20
    bne CheckJPDiscount
    jsr.w IsWeaponSpecialist
    bra CheckDiscountResult
CheckJPDiscount:
    jsr.w IsSpellSpecialist
CheckDiscountResult:
    bne EndPointDiscount
    dec.b battlePointCost
EndPointDiscount:
    rts
ApplyPointDiscountEnd:
.ENDS
