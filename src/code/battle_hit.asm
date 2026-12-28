; Repeat the A accuracy test unless bypassed or blocked.
; Only a nonzero hit count reaches damage calculation.
.BANK 2 SLOT 0
.ORG $6EEE
.SECTION "ResolveStrikeA" FORCE
ResolveStrikeA:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne EndStrikeA
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
NextStrikeA:
    jsr.w CheckGuaranteedHit
    bne CountHitA
    jsr.w CheckStrikeGuard
    bne CountAttemptA
    jsr.w TestStrikeA
    bne CountAttemptA
CountHitA:
    inc.b battleHits
CountAttemptA:
    inc.b battleStrike
    lda.b battleStrike
    cmp.b battleAttempts
    bne NextStrikeA
    jsr.w SummarizeStrikes
    beq FinishStrikeA
    jsr.w ComputeStrikePower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne TestEndAfterA
    jsr.w ApplyBattleDamage
TestEndAfterA:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
FinishStrikeA:
    jsr.w TryFormCounter
EndStrikeA:
    rts
ResolveStrikeAEnd:
.ENDS

; Same result pipeline with B accuracy.
.BANK 2 SLOT 0
.ORG $6F36
.SECTION "ResolveStrikeB" FORCE
ResolveStrikeB:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne EndStrikeB
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
NextStrikeB:
    jsr.w CheckGuaranteedHit
    bne CountHitB
    jsr.w CheckStrikeGuard
    bne CountAttemptB
    jsr.w TestStrikeB
    bne CountAttemptB
CountHitB:
    inc.b battleHits
CountAttemptB:
    inc.b battleStrike
    lda.b battleStrike
    cmp.b battleAttempts
    bne NextStrikeB
    jsr.w SummarizeStrikes
    beq FinishStrikeB
    jsr.w ComputeStrikePower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne TestEndAfterB
    jsr.w ApplyBattleDamage
TestEndAfterB:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
FinishStrikeB:
    jsr.w TryFormCounter
EndStrikeB:
    rts
ResolveStrikeBEnd:
.ENDS

; Same result pipeline with C accuracy.
.BANK 2 SLOT 0
.ORG $6F7E
.SECTION "ResolveStrikeC" FORCE
ResolveStrikeC:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne EndStrikeC
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
NextStrikeC:
    jsr.w CheckGuaranteedHit
    bne CountHitC
    jsr.w CheckStrikeGuard
    bne CountAttemptC
    jsr.w TestStrikeC
    bne CountAttemptC
CountHitC:
    inc.b battleHits
CountAttemptC:
    inc.b battleStrike
    lda.b battleStrike
    cmp.b battleAttempts
    bne NextStrikeC
    jsr.w SummarizeStrikes
    beq FinishStrikeC
    jsr.w ComputeStrikePower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne TestEndAfterC
    jsr.w ApplyBattleDamage
TestEndAfterC:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
FinishStrikeC:
    jsr.w TryFormCounter
EndStrikeC:
    rts
ResolveStrikeCEnd:
.ENDS

; One attempt. Includes the guard check but no weapon
; accuracy roll. Both targets of action BF use this path.
.BANK 2 SLOT 0
.ORG $7395
.SECTION "ResolveSpellHit" FORCE
ResolveSpellHit:
    jsr.w ResolveBattleDefense
    jsr.w CheckBattleInterception
    bne EndSpellHit
    jsr.w SelectActionPresentation
    stz.b battleStrike
    stz.b battleHits
    jsr.w CheckGuaranteedHit
    bne CountSpellHit
    jsr.w CheckStrikeGuard
    bne CountSpellAttempt
CountSpellHit:
    inc.b battleHits
CountSpellAttempt:
    inc.b battleStrike
    jsr.w SummarizeStrikes
    beq FinishSpellHit
    jsr.w ComputeSpellPower
    jsr.w ReduceBattleDamage
    jsr.w ModifyBattleDamage
    jsr.w ApplyDamageGuards
    bne TestEndAfterSpell
    jsr.w ApplyBattleDamage
TestEndAfterSpell:
    jsr.w CheckBattleEnd
    jsr.w ApplyActionExtras
FinishSpellHit:
    jsr.w TryFormCounter
EndSpellHit:
    rts
ResolveSpellHitEnd:
.ENDS

; Require matching attribute masks and a nonzero guard rate.
; Mode 1 halves the rate. A successful test can still allow
; damage through a defense bonus.
.BANK 2 SLOT 0
.ORG $86C6
.SECTION "CheckStrikeGuard" FORCE
CheckStrikeGuard:
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$FE
    bne NoStrikeGuard
    jsl.l TestTargetEvasion
    bne NoStrikeGuard
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$20
    bne NoStrikeGuard
    ldy.w #$0065
    lda (battleTarget),y
    sta.b battleWorkWord
    stz.b battleWorkWord+$1
    ldy.w #$0004
    lda [battleData],y
    beq NoStrikeGuard
    bit.b battleWorkWord
    beq NoStrikeGuard
    ldy.w #$0064
    lda (battleTarget),y
    and.b #$7F
    beq NoStrikeGuard
    sta.b battleWorkWord
    ldy.w #$0006
    lda [battleData],y
    and.b #$03
    beq NoStrikeGuard
    cmp.b #$01
    bne AdjustGuardRate
    lsr.b battleWorkWord
AdjustGuardRate:
    jsr.w DoubleDefendingTerm
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq StrikeGuarded
    bcc StrikeGuarded
NoStrikeGuard:
    lda.b #$00
    bra EndGuardCheck
StrikeGuarded:
    jsr.w RecordStrikeGuard
EndGuardCheck:
    rts
CheckStrikeGuardEnd:
.ENDS

; Accuracy + stat B + proficiency + excess stat A over weapon
; requirement, less twice effective target stat 20.
.BANK 2 SLOT 0
.ORG $8A6F
.SECTION "TestStrikeA" FORCE
TestStrikeA:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$20
    beq BaseAccuracyA
    jmp.w MissStrikeA
BaseAccuracyA:
    lda.b battleAccuracy
    sta.b battleWorkWord
    stz.b battleWorkWord+$1
    lda.b battleStatB
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b battleProficiency
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b battleWeapon
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$07
    asl a
    asl a
    sta.b battleTerm
    stz.b battleTerm+$1
    lda.b battleStatA
    cmp.b battleTerm
    bcc ReadEvasionA
    rep #$20
    and.w #$00FF
    sec
    sbc.b battleTerm
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
ReadEvasionA:
    ldy.w #$0020
    lda (battleTarget),y
    sta.b battleTerm
    ldy.w #$0011
    lda (battleTarget),y
    clc
    adc.b battleTerm
    jsr.w CapCombatStat
    sta.b battleTerm
    rep #$20
    asl.b battleTerm
    lda.b battleWorkWord
    cmp.b battleTerm
    bcs SubtractEvasionA
    stz.b battleWorkWord
    bra RollStrikeA
SubtractEvasionA:
    sec
    sbc.b battleTerm
    sta.b battleWorkWord
RollStrikeA:
    sep #$20
    jsr.w ApplyAccuracyPenalty
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq HitStrikeA
    bcc HitStrikeA
MissStrikeA:
    jsr.w RecordStrikeMiss
    bra DoneStrikeA
HitStrikeA:
    jsr.w RecordStrikeHit
DoneStrikeA:
    rts
TestStrikeAEnd:
.ENDS

; Use half proficiency and four times excess stat A, less
; twice effective target stat 20.
.BANK 2 SLOT 0
.ORG $8B0F
.SECTION "TestStrikeB" FORCE
TestStrikeB:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$20
    beq BaseAccuracyB
    jmp.w MissStrikeB
BaseAccuracyB:
    lda.b battleAccuracy
    sta.b battleWorkWord
    stz.b battleWorkWord+$1
    lda.b battleProficiency
    rep #$20
    and.w #$00FF
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b battleWeapon
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$07
    asl a
    asl a
    sta.b battleTerm
    stz.b battleTerm+$1
    lda.b battleStatA
    cmp.b battleTerm
    bcc ReadEvasionB
    rep #$20
    and.w #$00FF
    sec
    sbc.b battleTerm
    asl a
    asl a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
ReadEvasionB:
    ldy.w #$0020
    lda (battleTarget),y
    sta.b battleTerm
    ldy.w #$0011
    lda (battleTarget),y
    clc
    adc.b battleTerm
    jsr.w CapCombatStat
    sta.b battleTerm
    rep #$20
    asl.b battleTerm
    lda.b battleWorkWord
    cmp.b battleTerm
    bcs SubtractEvasionB
    stz.b battleWorkWord
    bra RollStrikeB
SubtractEvasionB:
    sec
    sbc.b battleTerm
    sta.b battleWorkWord
RollStrikeB:
    sep #$20
    jsr.w ApplyAccuracyPenalty
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq HitStrikeB
    bcc HitStrikeB
MissStrikeB:
    jsr.w RecordStrikeMiss
    bra DoneStrikeB
HitStrikeB:
    jsr.w RecordStrikeHit
DoneStrikeB:
    rts
TestStrikeBEnd:
.ENDS

; Use full proficiency and four times each excess (B versus
; weapon and A versus 18), less three times target stat 20.
.BANK 2 SLOT 0
.ORG $8BA4
.SECTION "TestStrikeC" FORCE
TestStrikeC:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$20
    beq BaseAccuracyC
    jmp.w MissStrikeC
BaseAccuracyC:
    lda.b battleAccuracy
    sta.b battleWorkWord
    stz.b battleWorkWord+$1
    lda.b battleProficiency
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b battleWeapon
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$07
    asl a
    asl a
    sta.b battleTerm
    stz.b battleTerm+$1
    lda.b battleStatB
    cmp.b battleTerm
    bcc CheckSecondStatC
    rep #$20
    and.w #$00FF
    sec
    sbc.b battleTerm
    asl a
    asl a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
CheckSecondStatC:
    lda.b battleStatA
    cmp.b #$12
    bcc ReadEvasionC
    rep #$20
    and.w #$00FF
    sec
    sbc.w #$0012
    asl a
    asl a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
ReadEvasionC:
    ldy.w #$0020
    lda (battleTarget),y
    sta.b battleTerm
    ldy.w #$0011
    lda (battleTarget),y
    clc
    adc.b battleTerm
    jsr.w CapCombatStat
    sta.b battleTerm
    rep #$20
    lda.b battleTerm
    pha
    asl.b battleTerm
    pla
    clc
    adc.b battleTerm
    sta.b battleTerm
    lda.b battleWorkWord
    cmp.b battleTerm
    bcs SubtractEvasionC
    stz.b battleWorkWord
    bra RollStrikeC
SubtractEvasionC:
    sec
    sbc.b battleTerm
    sta.b battleWorkWord
RollStrikeC:
    sep #$20
    jsr.w ApplyAccuracyPenalty
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq HitStrikeC
    bcc HitStrikeC
MissStrikeC:
    jsr.w RecordStrikeMiss
    bra DoneStrikeC
HitStrikeC:
    jsr.w RecordStrikeHit
DoneStrikeC:
    rts
TestStrikeCEnd:
.ENDS

; Accuracy + stat A + half proficiency. Target bit 20 at 09
; forces failure.
.BANK 2 SLOT 0
.ORG $8CC9
.SECTION "TestStatusAccuracy" FORCE
TestStatusAccuracy:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$20
    bne MissStatusRoll
    lda.b battleAccuracy
    sta.b battleWorkWord
    stz.b battleWorkWord+$1
    lda.b battleStatA
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    lda.b battleProficiency
    rep #$20
    and.w #$00FF
    lsr a
    clc
    adc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    jsr.w RollBattlePercent
    rep #$20
    and.w #$00FF
    cmp.b battleWorkWord
    sep #$20
    beq HitStatusRoll
    bcc HitStatusRoll
MissStatusRoll:
    jsr.w RecordStrikeMiss
    bra EndStatusRoll
HitStatusRoll:
    jsr.w RecordStrikeHit
EndStatusRoll:
    rts
TestStatusAccuracyEnd:
.ENDS

; Store landed count at +5 and scan attempt codes from +6.
; Code 1 sets flag 0800, 2 sets 1000. All 3 sets miss flags.
; Return the number of landed hits.
.BANK 2 SLOT 0
.ORG $A2FF
.SECTION "SummarizeStrikes" FORCE
SummarizeStrikes:
    lda.b battleWorkA
    pha
    ldy.w #$0005
    lda.b battleHits
    sta (battleResult),y
    stz.b battleWorkA
    ldy.w #$0006
    lda.b battleStrike
NextStrikeCode:
    pha
    phy
    lda (battleResult),y
    cmp.b #$01
    bne CheckBoostCode
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0800
    sta (battleResult),y
    sep #$20
    bra AdvanceStrikeCode
CheckBoostCode:
    cmp.b #$02
    bne CheckMissCode
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$1000
    sta (battleResult),y
    sep #$20
    bra AdvanceStrikeCode
CheckMissCode:
    cmp.b #$03
    bne AdvanceStrikeCode
    inc.b battleWorkA
AdvanceStrikeCode:
    ply
    iny
    pla
    dec a
    bne NextStrikeCode
    lda.b battleWorkA
    cmp.b battleStrike
    bne TestLandedCount
    rep #$20
    ldy.w #$0001
    lda (battleResult),y
    ora.w #$0001
    sta (battleResult),y
    sep #$20
    ldy.w #$000B
    lda (battleResult),y
    ora.b #$80
    sta (battleResult),y
TestLandedCount:
    lda.b battleHits
    bne RestoreStrikeScratch
    lda.w $0F07
    and.b #$7F
    sta.w $0F07
RestoreStrikeScratch:
    pla
    sta.b battleWorkA
    lda.b battleHits
    rts
SummarizeStrikesEnd:
.ENDS

; Preserve code 2 if the defender raised defense.
.BANK 2 SLOT 0
.ORG $A377
.SECTION "RecordStrikeHit" FORCE
RecordStrikeHit:
    lda.b battleStrike
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0006
    tay
    sep #$20
    lda (battleResult),y
    cmp.b #$02
    beq ReturnStrikeHit
    lda.b #$00
    sta (battleResult),y
ReturnStrikeHit:
    lda.b #$00
    rts
RecordStrikeHitEnd:
.ENDS

; Write code 3 and return nonzero.
.BANK 2 SLOT 0
.ORG $A392
.SECTION "RecordStrikeMiss" FORCE
RecordStrikeMiss:
    lda.b battleStrike
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0006
    tay
    sep #$20
    lda.b #$03
    sta (battleResult),y
    lda.b #$FF
    rts
RecordStrikeMissEnd:
.ENDS

; A high bit in actor byte 64 changes a block into an
; additive defense boost capped at 255.
.BANK 2 SLOT 0
.ORG $A3A7
.SECTION "RecordStrikeGuard" FORCE
RecordStrikeGuard:
    lda.b battleStrike
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0006
    tax
    sep #$20
    ldy.w #$0064
    lda (battleTarget),y
    bit.b #$80
    bne RaiseGuardDefense
    txy
    lda.b #$01
    sta (battleResult),y
    lda.b #$FF
    bra EndGuardResult
RaiseGuardDefense:
    txy
    lda.b #$02
    sta (battleResult),y
    ldy.w #$0066
    lda (battleTarget),y
    sta.b battleWorkWord
    stz.b battleWorkWord+$1
    lda.b battleDefense
    rep #$20
    and.w #$00FF
    clc
    adc.b battleWorkWord
    cmp.w #$00FF
    sep #$20
    beq StoreGuardDefense
    bcc StoreGuardDefense
    lda.b #$FF
StoreGuardDefense:
    sta.b battleDefense
    lda.b #$00
EndGuardResult:
    rts
RecordStrikeGuardEnd:
.ENDS

; Nonzero skips both guard and accuracy. Includes target
; status mask FE and command type 80.
.BANK 2 SLOT 0
.ORG $A948
.SECTION "CheckGuaranteedHit" FORCE
CheckGuaranteedHit:
    lda.b $24
    bit.b #$40
    bne ForceStrikeHit
    lda.b battleEffectFlags
    bit.b #$60
    bne ForceStrikeHit
    ldy.w #$0006
    lda (battleCommand),y
    cmp.b #$80
    beq ForceStrikeHit
    jsl.l TestTargetSideLock
    bne ForceStrikeHit
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$FE
    bra EndGuaranteedCheck
ForceStrikeHit:
    lda.b #$FF
EndGuaranteedCheck:
    rts
CheckGuaranteedHitEnd:
.ENDS

; Halve the computed threshold for attacker status 80 at +06.
.BANK 2 SLOT 0
.ORG $B3DD
.SECTION "ApplyAccuracyPenalty" FORCE
ApplyAccuracyPenalty:
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$80
    beq EndAccuracyPenalty
    rep #$20
    lsr.b battleWorkWord
    sep #$20
EndAccuracyPenalty:
    rts
ApplyAccuracyPenaltyEnd:
.ENDS
