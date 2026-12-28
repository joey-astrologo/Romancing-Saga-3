; Compare the command pointer with slot five for its side.
.BANK 2 SLOT 0
.ORG $041F
.SECTION "IsSideCommand" FORCE
IsSideCommand:
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne TestEnemyCommand
    ldx.w #$1588
    bra CompareSideCommand
TestEnemyCommand:
    ldx.w #$15E2
CompareSideCommand:
    cpx.b battleCommand
    rts
IsSideCommandEnd:
.ENDS

; Require encounter bits 30 and the actor ID at 143D.
.BANK 2 SLOT 0
.ORG $0433
.SECTION "CheckSpecialActionSet" FORCE
CheckSpecialActionSet:
    rep #$20
    lda.w $0903
    bit.w #$0030
    sep #$20
    beq NoActionOverride
    ldy.w #$0000
    lda (battleCommand),y
    cmp.w $143D
    bne NoActionOverride
    lda.b #$00
    bra EndActionOverride
NoActionOverride:
    lda.b #$FF
EndActionOverride:
    rts
CheckSpecialActionSetEnd:
.ENDS

; Return B0..B2. Group commands and bank 2 use the alternate
; table. Preserve AD..AF and A2 while redirecting.
.BANK 2 SLOT 0
.ORG $0450
.SECTION "LocateBattleAction" FORCE
LocateBattleAction:
    ldy.w #$0008
    lda (battleCommand),y
    sta.b battleActionID
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$02
    beq UseAlternateData
    jsr.w IsSideCommand
    bne UseAlternateData
    jsr.w LocateOrdinaryAction
    bra EndDataLookup
UseAlternateData:
    ldx.b $AD
    phx
    lda.b $AF
    pha
    ldx.b battleSlot
    phx
    ldx.b battleCommand
    stx.b battleSlot
    jsr.w LocateAlternateAction
    ldx.b $AD
    stx.b battleData
    lda.b $AF
    sta.b battleDataBank
    plx
    stx.b battleSlot
    pla
    sta.b $AF
    plx
    stx.b $AD
EndDataLookup:
    rts
LocateBattleActionEnd:
.ENDS

; Fourteen bytes per action at FE6EAB.
.BANK 2 SLOT 0
.ORG $048C
.SECTION "LocateOrdinaryAction" FORCE
LocateOrdinaryAction:
    lda.b battleActionID
    sta.b battleRandomLow
    lda.b #$0E
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$6EAB
    sta.b battleData
    sep #$20
    lda.b #$FE
    sta.b battleDataBank
    rts
LocateOrdinaryActionEnd:
.ENDS

; Player records are fourteen bytes at FE0F00. Enemies and
; special overrides use sixteen-byte records at FE1D00.
.BANK 2 SLOT 0
.ORG $04A8
.SECTION "LocateAlternateAction" FORCE
LocateAlternateAction:
    jsr.w CheckSpecialActionSet
    beq UseWideAction
    ldy.w #$0000
    lda (battleSlot),y
    bit.b #$80
    bne UseWideAction
    lda.b battleActionID
    sta.b battleRandomLow
    lda.b #$0E
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$0F00
    sta.b $AD
    sep #$20
    lda.b #$FE
    sta.b $AF
    bra ReturnAlternateAction
UseWideAction:
    lda.b battleActionID
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex16
    clc
    adc.w #$1D00
    sta.b $AD
    sep #$20
    lda.b #$FE
    sta.b $AF
ReturnAlternateAction:
    rts
LocateAlternateActionEnd:
.ENDS

; Retry opposing side checks up to twenty times. Target 0C
; signals no candidate. BBBE compares absolute WRAM 000C.
.BANK 2 SLOT 0
.ORG $BB9F
.SECTION "RetargetCommand" FORCE
RetargetCommand:
    stz.w $0A39
RetryCommandTarget:
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne ChooseEnemyTarget
    jsl.l CompareHiddenParty
    beq ClearInvalidTarget
    jsr.w SelectPartyTarget
    bra CheckChosenTarget
ChooseEnemyTarget:
    jsr.w PickLiveEnemySlot
CheckChosenTarget:
    ldy.w #$0005
    lda (battleCommand),y
    cmp.w $000C
    beq DoneRetarget
    ldy.w #$0005
    lda [battleData],y
    bit.b #$40
    bne DoneRetarget
    ldy.w #$0000
    lda (battleCommand),y
    and.b #$80
    sta.b battleWorkA
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$80
    cmp.b battleWorkA
    beq DoneRetarget
    jsr.w CheckTargetWork
    beq DoneRetarget
    inc.w $0A39
    lda.w $0A39
    cmp.b #$14
    bcc RetryCommandTarget
ClearInvalidTarget:
    ldy.w #$0005
    lda.b #$0C
    sta (battleCommand),y
DoneRetarget:
    rts
RetargetCommandEnd:
.ENDS

; Prefer formation weights except for special formations or
; a nonzero slot count at 32. Recheck range, flags and KO.
.BANK 2 SLOT 0
.ORG $BBF7
.SECTION "SelectPartyTarget" FORCE
SelectPartyTarget:
    lda.b battleFormation
    bit.b #$80
    bne RetryPartyTarget
    and.b #$7F
    cmp.b #$0C
    beq RetryPartyTarget
    cmp.b #$0D
    beq RetryPartyTarget
    lda.b $32
    bne RetryPartyTarget
    jsr.w RollFormationTarget
    bra ValidatePartyTarget
RetryPartyTarget:
    jsr.w PickLivePartySlot
ValidatePartyTarget:
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$0C
    beq DonePartyTarget
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b battlePartySize
    bcs RetryPartyTarget
    jsr.w LocateCommandTarget
    jsr.w TestTargetFlags
    bne RetryPartyTarget
    ldy.w #$0005
    lda (battleTarget),y
    bit.b #$80
    bne RetryPartyTarget
DonePartyTarget:
    rts
SelectPartyTargetEnd:
.ENDS

; Eleven bytes per formation. Test five cumulative cutoffs
; against a uniform byte. Index five falls back to validation.
.BANK 2 SLOT 0
.ORG $BC37
.SECTION "RollFormationTarget" FORCE
RollFormationTarget:
    lda.b battleFormation
    and.b #$7F
    sta.b battleRandomLow
    lda.b #$0B
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$68CB
    sta.b battleNamePtr
    sep #$20
    lda.b #$FE
    sta.b battleNamePtr+$2
    stz.b battleRandomLow
    lda.b #$FF
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    sta.b battleWorkA
    ldy.w #$0000
CompareTargetThreshold:
    lda [battleNamePtr],y
    cmp.b battleRandomLow
    bcs SaveFormationTarget
    inc.b battleWorkA
    iny
    cpy.w #$0005
    bne CompareTargetThreshold
SaveFormationTarget:
    ldy.w #$0005
    lda.b battleWorkA
    sta (battleCommand),y
    rts
RollFormationTargetEnd:
.ENDS

; Empty side returns 0C. Avoid a draw for one choice.
.BANK 2 SLOT 0
.ORG $BC7A
.SECTION "PickLivePartySlot" FORCE
PickLivePartySlot:
    lda.b $30
    cmp.b $32
    bne CountLivePartySlots
    lda.b #$0C
    bra SavePartySlot
CountLivePartySlots:
    lda.b $2E
    cmp.b #$01
    bne RollLivePartySlot
    lda.w $152A
    bra SavePartySlot
RollLivePartySlot:
    dec a
    sta.b battleRandomHigh
    stz.b battleRandomLow
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    tax
    lda.w $152A,x
SavePartySlot:
    ldy.w #$0005
    sta (battleCommand),y
    rts
PickLivePartySlotEnd:
.ENDS

; Select from 152F and tag as enemy before resolving B6.
.BANK 2 SLOT 0
.ORG $BCA6
.SECTION "PickLiveEnemySlot" FORCE
PickLiveEnemySlot:
    lda.b $35
    cmp.b #$01
    bne RollEnemySlot
    lda.w $152F
    bra SaveEnemySlot
RollEnemySlot:
    dec a
    sta.b battleRandomHigh
    stz.b battleRandomLow
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    tax
    lda.w $152F,x
SaveEnemySlot:
    ldy.w #$0005
    ora.b #$80
    sta (battleCommand),y
    jsr.w LocateCommandTarget
    rts
PickLiveEnemySlotEnd:
.ENDS

; Require bit 7 and a non-FF value in both nine-byte work
; records. Side commands skip the attacker test.
.BANK 2 SLOT 0
.ORG $BCCD
.SECTION "CheckTargetWork" FORCE
CheckTargetWork:
    ldy.w #$0005
    lda (battleCommand),y
    cmp.b #$0C
    beq DoneTargetWork
    jsr.w IsSideCommand
    beq CheckDefenderWork
    ldy.w #$0000
    lda (battleCommand),y
    sta.b $5F
    jsr.w LocateActorWork
    ldx.b $60
    stx.b $A4
    ldy.w #$0000
    lda ($A4),y
    cmp.b #$FF
    beq InvalidTargetWork
    bit.b #$80
    beq InvalidTargetWork
CheckDefenderWork:
    ldy.w #$0005
    lda (battleCommand),y
    sta.b $5F
    jsr.w LocateActorWork
    ldx.b $60
    stx.b $A4
    ldy.w #$0000
    lda ($A4),y
    cmp.b #$FF
    beq InvalidTargetWork
    bit.b #$80
    beq InvalidTargetWork
    lda.b #$00
    bra DoneTargetWork
InvalidTargetWork:
    lda.b #$FF
DoneTargetWork:
    rts
CheckTargetWorkEnd:
.ENDS

; Check actor bytes 07 and 09 in order.
.BANK 2 SLOT 0
.ORG $BD18
.SECTION "TestTargetFlags" FORCE
TestTargetFlags:
    jsr.w TestRemovedTarget
    bne EndTargetFlags
    jsr.w TestTargetProtection
EndTargetFlags:
    rts
TestTargetFlagsEnd:
.ENDS

; Return Z when both mask bits are clear.
.BANK 2 SLOT 0
.ORG $BD21
.SECTION "TestRemovedTarget" FORCE
TestRemovedTarget:
    ldy.w #$0007
    lda (battleTarget),y
    bit.b #$84
    rts
TestRemovedTargetEnd:
.ENDS

; Z clear for bit 5 of actor byte 09.
.BANK 2 SLOT 0
.ORG $BD29
.SECTION "TestTargetProtection" FORCE
TestTargetProtection:
    ldy.w #$0009
    lda (battleTarget),y
    bit.b #$20
    rts
TestTargetProtectionEnd:
.ENDS

; Reject invalid targets and status masks including the bank
; 1 restriction. Actor byte 6 low pair 1 adds a coin toss.
.BANK 2 SLOT 0
.ORG $BD31
.SECTION "CheckTurnDisabled" FORCE
CheckTurnDisabled:
    ldy.w #$0006
    lda (battleCommand),y
    cmp.b #$00
    beq SkipActorAction
    ldy.w #$0005
    lda (battleCommand),y
    and.b #$7F
    cmp.b #$0B
    bcs SkipActorAction
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$40
    bne SkipActorAction
    jsl.l TestBattleOriginLock
    bne SkipActorAction
    ldy.w #$0005
    lda (battleActor),y
    bne SkipActorAction
    ldy.w #$0007
    lda (battleCommand),y
    cmp.b #$01
    bne CheckActorRemoval
    ldy.w #$0006
    lda (battleActor),y
    bit.b #$20
    bne SkipActorAction
CheckActorRemoval:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne SkipActorAction
    ldy.w #$0006
    lda (battleActor),y
    and.b #$03
    cmp.b #$01
    bne AllowActorAction
    jsr.w RollBattleBit
    bra EndActorCheck
SkipActorAction:
    lda.b #$FF
    bra EndActorCheck
AllowActorAction:
    lda.b #$00
EndActorCheck:
    rts
CheckTurnDisabledEnd:
.ENDS

; Target sign selects party or enemy count.
.BANK 2 SLOT 0
.ORG $BD8D
.SECTION "ReadTargetSideCount" FORCE
ReadTargetSideCount:
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne CountEnemyTargets
    lda.b battlePartySize
    bra SaveTargetCount
CountEnemyTargets:
    lda.b battleEnemyCount
SaveTargetCount:
    sta.b $F4
    rts
ReadTargetSideCountEnd:
.ENDS

; Resolve actor ID from command byte zero.
.BANK 2 SLOT 0
.ORG $BEE7
.SECTION "LocateCommandActor" FORCE
LocateCommandActor:
    ldy.w #$0000
    lda (battleCommand),y
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    rts
LocateCommandActorEnd:
.ENDS

; Resolve command byte five into B6 without changing B8.
.BANK 2 SLOT 0
.ORG $BEF2
.SECTION "LocateCommandTarget" FORCE
LocateCommandTarget:
    ldx.b battleActor
    phx
    ldy.w #$0005
    lda (battleCommand),y
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldx.b battleActor
    stx.b battleTarget
    plx
    stx.b battleActor
    rts
LocateCommandTargetEnd:
.ENDS

; Seven-bit index times 128. Sign selects enemy base 2000.
.BANK 2 SLOT 0
.ORG $BF07
.SECTION "LocateBattleActor" FORCE
LocateBattleActor:
    lda.b battleCommandSide
    rep #$20
    and.w #$007F
    jsr.w ScaleBattleIndex128
    tax
    sep #$20
    lda.b battleCommandSide
    bit.b #$80
    bne LocateEnemyRecord
    rep #$20
    txa
    clc
    adc.w #wBattleParty
    sta.b battleActor
    sep #$20
    bra ReturnActorPointer
LocateEnemyRecord:
    rep #$20
    txa
    clc
    adc.w #$2000
    sta.b battleActor
    sep #$20
ReturnActorPointer:
    rts
LocateBattleActorEnd:
.ENDS

; Exchange attacker and target pointers.
.BANK 2 SLOT 0
.ORG $BF33
.SECTION "SwapCombatants" FORCE
SwapCombatants:
    ldx.b battleTarget
    phx
    ldx.b battleActor
    phx
    plx
    stx.b battleTarget
    plx
    stx.b battleActor
    rts
SwapCombatantsEnd:
.ENDS

; Fifteen bytes per slot. Return pointer in A2.
.BANK 2 SLOT 0
.ORG $BF40
.SECTION "LocateTargetCommand" FORCE
LocateTargetCommand:
    ldy.w #$0005
    lda (battleCommand),y
    pha
    and.b #$7F
    sta.b battleRandomLow
    lda.b #$0F
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    stx.b battleSlot
    pla
    bit.b #$80
    bne TargetEnemyCommand
    ldx.w #$153D
    bra AddCommandOffset
TargetEnemyCommand:
    ldx.w #$1597
AddCommandOffset:
    rep #$20
    txa
    clc
    adc.b battleSlot
    sta.b battleSlot
    sep #$20
    rts
LocateTargetCommandEnd:
.ENDS

; Slot five on the requested side.
.BANK 2 SLOT 0
.ORG $BF6F
.SECTION "LocateSideCommand" FORCE
LocateSideCommand:
    lda.b battleCommandSide
    bit.b #$80
    bne EnemySideCommand
    ldx.w #$1588
    bra SaveSidePointer
EnemySideCommand:
    ldx.w #$15E2
SaveSidePointer:
    stx.b battleSlot
    rts
LocateSideCommandEnd:
.ENDS

; Return the FE data pointer for the acting side in AD.
.BANK 2 SLOT 0
.ORG $BF80
.SECTION "LocateSideData" FORCE
LocateSideData:
    lda.b #$FE
    sta.b $AF
    ldy.w #$0000
    lda (battleCommand),y
    bit.b #$80
    bne SelectEnemyData
    ldx.w $1472
    bra StoreSideData
SelectEnemyData:
    ldx.w $1474
StoreSideData:
    stx.b $AD
    rts
LocateSideDataEnd:
.ENDS

; Nine bytes per slot at 164B or 1681. Return pointer in 60.
.BANK 2 SLOT 0
.ORG $BF98
.SECTION "LocateActorWork" FORCE
LocateActorWork:
    lda.b $5F
    pha
    and.b #$7F
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    pla
    bit.b #$80
    bne UseEnemyWork
    ldx.w #$164B
    bra AddWorkOffset
UseEnemyWork:
    ldx.w #$1681
AddWorkOffset:
    rep #$20
    txa
    clc
    adc.b battleDividend
    sta.b $60
    sep #$20
    rts
LocateActorWorkEnd:
.ENDS
