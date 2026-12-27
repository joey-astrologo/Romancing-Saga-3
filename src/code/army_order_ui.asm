; Drive the party and its troop updates until the low bit
; of 6CE2 is set. Clear readiness and mode before returning.
.BANK 3 SLOT 0
.ORG $47DE
.SECTION "WaitPartyArmyReady" FORCE
WaitPartyArmyReady:
    lda.b #$02
    sta.w wArmyPartyStep
WaitPartyArmyReadyLoop05:
    jsr.w TickArmyEffects
    jsr.w PulseArmyColors
    jsr.w WaitStrategyFrame
    jsr.w RegroupParty
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    lda.w wArmyPartyCount
    sta.b $2C
    ldx.w #$6F31
    jsr.w UpdateArmyObjects
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    lda.w wArmyPartyReady
    bit.b #$01
    beq WaitPartyArmyReadyLoop05
    lda.b #$01
    trb.w wArmyPartyReady
    stz.w wArmyPartyStep
    rts
WaitPartyArmyReadyEnd:
.ENDS

; Equivalent loop for the opposing side.
.BANK 3 SLOT 0
.ORG $4816
.SECTION "WaitEnemyArmyReady" FORCE
WaitEnemyArmyReady:
    lda.b #$02
    sta.w wArmyEnemyStep
WaitEnemyArmyReadyLoop05:
    jsr.w TickArmyEffects
    jsr.w PulseArmyColors
    jsr.w WaitStrategyFrame
    jsr.w RegroupEnemy
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    lda.w wArmyEnemyCount
    sta.b $2C
    ldx.w #$75C1
    jsr.w UpdateArmyObjects
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    lda.w wArmyEnemyReady
    bit.b #$01
    beq WaitEnemyArmyReadyLoop05
    lda.b #$01
    trb.w wArmyEnemyReady
    stz.w wArmyEnemyStep
    rts
WaitEnemyArmyReadyEnd:
.ENDS

; Use the even mode as an offset into three vector rows.
; Delay one frame after handling an input.
.BANK 3 SLOT 0
.ORG $484E
.SECTION "DispatchArmySelection" FORCE
DispatchArmySelection:
    ldx.b armyOrderListMode
    rep #$20
    lda.l ArmySelectionRows,x
    tay
    sep #$20
    jsr.w ScanArmyButtons
    beq DispatchArmySelectionAt13
    jsr.w WaitStrategyFrame
DispatchArmySelectionAt13:
    rts
DispatchArmySelectionEnd:
.ENDS

; No action for this row and key.
.BANK 3 SLOT 0
.ORG $48B0
.SECTION "IgnoreArmyButton" FORCE
IgnoreArmyButton:
    rts
IgnoreArmyButtonEnd:
.ENDS

; Check locks before changing the selection mode. Count up to
; eight orders, stopping at FF, then show the fixed-grid list.
.BANK 3 SLOT 0
.ORG $48B1
.SECTION "OpenArmyOrderMenu" FORCE
OpenArmyOrderMenu:
    lda.b #$90
    jsr.w ArmyControl81GroupOne
    lda.b #$02
    trb.b armyState
    stz.w $0093
    lda.b #$9F
    sta.w $0028
    lda.b #$03
    sta.w $0092
    lda.b #$01
    trb.b armyOrderLock
    lda.b armyOrderLock
    bit.b #$04
    beq OpenArmyOrderMenuAt28
    ldx.w #$000E
    stx.w $0080
    bra OpenArmyOrderMenuAt32
OpenArmyOrderMenuAt28:
    bit.b #$10
    beq OpenArmyOrderMenuAt42
    ldx.w #$0014
    stx.w $0080
OpenArmyOrderMenuAt32:
    jsr.w PlayArmyEffectOne
    ldx.w #$B273
    jsr.w RunArmyPanel
    lda.b #$FF
    jsr.w ArmyControl81GroupOne
    bra OpenArmyOrderMenuAtAB
OpenArmyOrderMenuAt42:
    jsr.w PlayArmyEffectTen
    lda.b #$10
    tsb.b armyState
    lda.w wArmyPartyOrder
    sta.w wArmyOrder
    ldx.w #$6F03
    stx.w wArmyOrderOffset
    stz.w $008E
    stz.w $008F
    lda.b #$08
    sta.b $2C
OpenArmyOrderMenuLoop5F:
    lda.w $0014,x
    cmp.b #$FF
    beq OpenArmyOrderMenuAt6E
    inc.w $008F
    inx
    dec.b $2C
    bne OpenArmyOrderMenuLoop5F
OpenArmyOrderMenuAt6E:
    lda.w $008F
    sta.w $0092
    beq OpenArmyOrderMenuAt79
    dec.w $008F
OpenArmyOrderMenuAt79:
    lda.b armyTextGrid
    pha
    lda.b #$01
    sta.b armyTextGrid
    ldx.w #$B26F
    jsr.w RunArmyPanel
    pla
    sta.b armyTextGrid
    lda.w $0089
    asl a
    clc
    adc.b armyTextRow
    sta.b armyTextRow
    lda.b #$06
    sta.b armyTextLength
    ldx.w #$0400
    stx.b $2E
    jsr.w HighlightArmyText
    lda.b #$01
    tsb.b armyTextStyle
    lda.b #$02
    trb.b armyTextStyle
    ldx.w #$0002
    stx.b armyOrderListMode
OpenArmyOrderMenuAtAB:
    rts
OpenArmyOrderMenuEnd:
.ENDS

; Wrap to the last visible row.
.BANK 3 SLOT 0
.ORG $495D
.SECTION "SelectPreviousOrder" FORCE
SelectPreviousOrder:
    lda.w $0089
    bne SelectPreviousOrderAt0D
    lda.w $008F
    sta.w $0089
    bra SelectPreviousOrderAt10
SelectPreviousOrderAt0D:
    dec.w $0089
SelectPreviousOrderAt10:
    bra MarkSelectedOrder
SelectPreviousOrderEnd:
.ENDS

; Wrap to row zero after the last row.
.BANK 3 SLOT 0
.ORG $496F
.SECTION "SelectNextOrder" FORCE
SelectNextOrder:
    inc.w $0089
    lda.w $0089
    cmp.w $008F
    beq MarkSelectedOrder
    bcc MarkSelectedOrder
    stz.w $0089
SelectNextOrderEnd:
.ENDS

; Remove old attributes before applying the new palette.
.BANK 3 SLOT 0
.ORG $497F
.SECTION "MarkSelectedOrder" FORCE
MarkSelectedOrder:
    jsr.w PlayArmyEffectTen
    lda.w $0089
    sta.w $0094
    lda.b #$06
UpdateArmySelectedRow:
    sta.b armyTextLength
    ldx.w #$0400
    stx.b $2E
    jsr.w UnhighlightArmyText
    asl.w $0094
    lda.b armyTextStartRow
    clc
    adc.w $0094
    sta.b armyTextRow
    jsr.w HighlightArmyText
    lda.b #$01
    tsb.b armyTextStyle
    lda.b #$02
    trb.b armyTextStyle
    rts
MarkSelectedOrderEnd:
.ENDS

; Play the cancel effect before closing the list.
.BANK 3 SLOT 0
.ORG $49AB
.SECTION "CancelArmyOrder" FORCE
CancelArmyOrder:
    lda.b #$02
    jsr.w PlayArmyEffect19
CancelArmyOrderEnd:
.ENDS

; Restore neutral input mode and remove the overlay.
.BANK 3 SLOT 0
.ORG $49B0
.SECTION "CloseArmyOrder" FORCE
CloseArmyOrder:
    lda.b #$06
    jsr.w DismissArmySelection
    ldx.w #$0000
    stx.b armyOrderListMode
    lda.b #$10
    trb.b armyState
    jsr.w HideArmyPanel
    lda.b #$FF
    jsr.w ArmyControl81GroupOne
    rts
CloseArmyOrderEnd:
.ENDS

; Check the age of L before accepting.
.BANK 3 SLOT 0
.ORG $49C7
.SECTION "ConfirmArmyOrderL" FORCE
ConfirmArmyOrderL:
    lda.b $0A
    dec a
    beq ConfirmArmyOrderAAt05
    rts
ConfirmArmyOrderLEnd:
.ENDS

; Require the first pulse. Reject disabled or exhausted orders,
; decrement finite uses and apply the selected handler.
.BANK 3 SLOT 0
.ORG $49CD
.SECTION "ConfirmArmyOrderA" FORCE
ConfirmArmyOrderA:
    lda.b $10
    dec a
    bne ConfirmArmyOrderAAt67
ConfirmArmyOrderAAt05:
    lda.b #$00
    xba
    lda.w $0089
    tax
    lda.w wArmyPartyOrders,x
    jsr.w CheckPartyOrderLock
    bne ConfirmArmyOrderAAt64
    lda.w wArmyPartyUses,x
    beq ConfirmArmyOrderAAt64
    cmp.b #$FF
    beq ConfirmArmyOrderAAt20
    dec.w wArmyPartyUses,x
ConfirmArmyOrderAAt20:
    lda.w wArmyPartyOrders,x
    sta.w wArmyOrder
    stx.w wArmyOrderOffset
    rep #$20
    asl a
    asl a
    tax
    sep #$20
    jsr.w PlayArmyEffectTen
    phx
    lda.b #$01
    jsr.w WaitStrategyPress
    jsr.w CloseArmyOrder
    plx
    lda.b armyState
    bit.b #$02
    beq ConfirmArmyOrderAAt4E
    jsr.w CompactEnemyArmyGroups
    lda.w wArmyEnemyGroups
    beq ConfirmArmyOrderAAt67
    jmp ($8A30,x)
ConfirmArmyOrderAAt4E:
    jsr.w CompactPartyArmyGroups
    lda.w wArmyPartyGroups
    beq ConfirmArmyOrderAAt67
    jsr.w IssuePartyOrder
    jsr.w WaitStrategyFrame
    jsr.w StartArmyScript
    jsr.w WaitStrategyFrame
    bra ConfirmArmyOrderAAt67
ConfirmArmyOrderAAt64:
    jsr.w PlayArmyEffectOne
ConfirmArmyOrderAAt67:
    rts
ConfirmArmyOrderAEnd:
.ENDS

; Check the high troop flags for orders 28, 29 and 2C.
.BANK 3 SLOT 0
.ORG $4A35
.SECTION "CheckPartyOrderLock" FORCE
CheckPartyOrderLock:
    cmp.b #$2C
    beq CheckPartyOrderLockAt0C
    cmp.b #$29
    beq CheckPartyOrderLockAt0C
    cmp.b #$28
    bne CheckPartyOrderLockAt17
CheckPartyOrderLockAt0C:
    lda.w wArmyPartyTroop
    bit.b #$E0
    beq CheckPartyOrderLockAt17
    lda.b #$01
    bra CheckPartyOrderLockAt19
CheckPartyOrderLockAt17:
    lda.b #$00
CheckPartyOrderLockAt19:
    rts
CheckPartyOrderLockEnd:
.ENDS

; Same restriction applied to the enemy lead troop.
.BANK 3 SLOT 0
.ORG $4A4F
.SECTION "CheckEnemyOrderLock" FORCE
CheckEnemyOrderLock:
    cmp.b #$2C
    beq CheckEnemyOrderLockAt0C
    cmp.b #$29
    beq CheckEnemyOrderLockAt0C
    cmp.b #$28
    bne CheckEnemyOrderLockAt17
CheckEnemyOrderLockAt0C:
    lda.w wArmyEnemyTroop
    bit.b #$E0
    beq CheckEnemyOrderLockAt17
    lda.b #$01
    bra CheckEnemyOrderLockAt19
CheckEnemyOrderLockAt17:
    lda.b #$00
CheckEnemyOrderLockAt19:
    rts
CheckEnemyOrderLockEnd:
.ENDS

; Close the formation prompt.
.BANK 3 SLOT 0
.ORG $4A69
.SECTION "AcceptArmyChoice" FORCE
AcceptArmyChoice:
    jsr.w PlayArmyEffectTen
    jmp.w CloseArmyOrder
AcceptArmyChoiceEnd:
.ENDS

; Wrap back to the last formation.
.BANK 3 SLOT 0
.ORG $4A6F
.SECTION "PreviousArmyChoice" FORCE
PreviousArmyChoice:
    lda.w $0089
    bne PreviousArmyChoiceAt0D
    lda.w $008F
    sta.w $0089
    bra PreviousArmyChoiceAt10
PreviousArmyChoiceAt0D:
    dec.w $0089
PreviousArmyChoiceAt10:
    bra NextArmyChoiceAt10
PreviousArmyChoiceEnd:
.ENDS

; Advance and wrap. Both directions signal a changed choice.
.BANK 3 SLOT 0
.ORG $4A81
.SECTION "NextArmyChoice" FORCE
NextArmyChoice:
    inc.w $0089
    lda.w $0089
    cmp.w $008F
    beq NextArmyChoiceAt10
    bcc NextArmyChoiceAt10
    stz.w $0089
NextArmyChoiceAt10:
    inc.w $0090
    jsr.w PlayArmyEffectTen
    jsr.w WaitStrategyFrame
    lda.w $0089
    sta.w $0094
    lda.b #$06
    jmp.w UpdateArmySelectedRow
NextArmyChoiceEnd:
.ENDS

; Skip empty or locked queues. Dispatch channel-zero records
; of nine bytes using the saved increment setting.
.BANK 3 SLOT 0
.ORG $4AA5
.SECTION "DrainArmyTransfers" FORCE
DrainArmyTransfers:
    lda.w wArmyExtraCount
    beq DrainArmyTransfersAt56
    bit.b #$80
    bne DrainArmyTransfersAt56
    lda.w $0018
    sta.l VMAIN
    ldx.w #$0000
DrainArmyTransfersLoop13:
    rep #$20
    lda.w wArmyExtraAddress,x
    sta.l VMADDL
    lda.w wArmyExtraSource,x
    sta.l A1TL0
    lda.w wArmyExtraBytes,x
    sta.l DASL0
    sep #$20
    lda.w wArmyExtraMode,x
    sta.l DMAP0
    lda.w wArmyExtraPort,x
    sta.l BBAD0
    lda.w wArmyExtraBank,x
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rep #$20
    txa
    clc
    adc.w #$0009
    tax
    sep #$20
    dec.w wArmyExtraCount
    bne DrainArmyTransfersLoop13
DrainArmyTransfersAt56:
    rts
DrainArmyTransfersEnd:
.ENDS

; Select the secondary caption with bits 3..5 of EF:C06D.
.BANK 3 SLOT 0
.ORG $4AFC
.SECTION "StartArmyPresentation" FORCE
StartArmyPresentation:
    lda.b #$FF
    jsr.w ArmyControl81GroupZero
    lda.b #$00
    sta.l TM
    sta.w $0022
    jsr.w EnableStrategyDisplay
    lda.b #$40
    tsb.b armyMessageMode
    lda.b #$0A
    jsr.w WaitStrategyPress
    lda.b #$40
    trb.b armyMessageMode
    lda.b armyOrderLock
    bit.b #$80
    bne StartArmyPresentationAt4D
    lda.b #$32
    jsr.w RequestArmySet
    lda.b #$0F
    sta.w $0000
    lda.b #$01
    trb.b armyMessageMode
    ldx.b armyScenario
    lda.b #$00
    xba
    lda.l $EFC06D,x
    and.b #$38
    lsr a
    lsr a
    lsr a
    tax
    lda.l ArmyStartCaptions,x
    jsr.w PlayPrimaryCaption
    lda.b #$13
    sta.w $0022
StartArmyPresentationAt4D:
    rts
StartArmyPresentationEnd:
.ENDS

; Wait a frame and request secondary caption five.
.BANK 3 SLOT 0
.ORG $4B52
.SECTION "FinishArmyPresentation" FORCE
FinishArmyPresentation:
    jsr.w WaitStrategyFrame
    lda.b #$01
    trb.b armyMessageMode
    lda.b #$05
    jsr.w PlayPrimaryCaption
    rts
FinishArmyPresentationEnd:
.ENDS

; Restore mode 19 and transfer three layers at VRAM 7400.
; Load the scenario's primary caption and increase brightness.
.BANK 3 SLOT 0
.ORG $4B5F
.SECTION "RestoreArmyPresentation" FORCE
RestoreArmyPresentation:
    lda.b #$70
    sta.l cpuMailbox
    lda.b #$02
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    jsr.w SetArmyVideoMode
    lda.b #$62
    sta.l OBSEL
    lda.b #$19
    sta.l BGMODE
    sta.w $0003
    lda.b #$00
    sta.l BG12NBA
    jsr.w LoadArmyObjectTiles
    jsr.w LoadArmyBackgroundTiles
    rep #$20
    lda.w #$4265
    sta.l A1TL0
    lda.w #$1800
    sta.l DASL0
    lda.w #$7400
    sta.l VMADDL
    sep #$20
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$7F
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    jsr.w SendArmyObjects
    inc.b captionPaletteDirty
    jsr.w UploadArmyColors
    ldx.b armyScenario
    lda.l $EFC061,x
    jsr.w PlaySecondaryCaption
    jsr.w EnableStrategyDisplay
    lda.b #$0A
    jsr.w WaitStrategyPress
RestoreArmyPresentationLoop78:
    inc.w $0000
    jsr.w AnimateArmyTiles
    jsr.w WaitStrategyFrame
    lda.w $0000
    cmp.b #$0F
    bcc RestoreArmyPresentationLoop78
    rts
RestoreArmyPresentationEnd:
.ENDS

; Decrease brightness while updating the active caption.
.BANK 3 SLOT 0
.ORG $4BE8
.SECTION "FadeArmyPresentation" FORCE
FadeArmyPresentation:
    dec.w $0000
    jsr.w AnimateArmyTiles
    jsr.w WaitStrategyFrame
    lda.w $0000
    cmp.b #$01
    bcs FadeArmyPresentation
    jsr.w BlankStrategyDisplay
    rts
FadeArmyPresentationEnd:
.ENDS
