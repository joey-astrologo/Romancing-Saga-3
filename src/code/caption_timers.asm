; Skip zero and negative counts. Send one channel-zero
; transfer per nine-byte record during VBlank.
.BANK 3 SLOT 0
.ORG $B67E
.SECTION "TransferCaptionBlocks" FORCE
TransferCaptionBlocks:
    lda.w wCaptionTransferCount
    beq TransferCaptionBlocksAt56
    bit.b #$80
    bne TransferCaptionBlocksAt56
    lda.w $0018
    sta.l VMAIN
    ldx.w #$0000
SendCaptionTransfer:
    rep #$20
    lda.w wCaptionTransferWord,x
    sta.l VMADDL
    lda.w wCaptionTransferSource,x
    sta.l A1TL0
    lda.w wCaptionTransferBytes,x
    sta.l DASL0
    sep #$20
    lda.w wCaptionTransferMode,x
    sta.l DMAP0
    lda.w wCaptionTransferPort,x
    sta.l BBAD0
    lda.w wCaptionTransferBank,x
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rep #$20
    txa
    clc
    adc.w #$0009
    tax
    sep #$20
    dec.w wCaptionTransferCount
    bne SendCaptionTransfer
TransferCaptionBlocksAt56:
    rts
TransferCaptionBlocksEnd:
.ENDS

; Resolve the request. Present, play, restore and
; process pending programs only when actors were created.
.BANK 3 SLOT 0
.ORG $B6D5
.SECTION "PlayArmyProgramEntry" FORCE
PlayArmyProgramEntry:
    jsr.w ResolveCaptionProgram
    lda.b captionActors
    beq PlayArmyProgramEntryAt13
    jsr.w WaitBeforeCaption
    jsr.w BeginCaptionAnimation
    jsr.w FinishCaption
    jsr.w PlayPendingCaptions
PlayArmyProgramEntryAt13:
    rts
PlayArmyProgramEntryEnd:
.ENDS

; Set up the pool at offset 12FC, then run to completion.
.BANK 3 SLOT 0
.ORG $B6E9
.SECTION "PlaySecondaryCaption" FORCE
PlaySecondaryCaption:
    jsr.w LoadSecondaryCaption
    jsr.w TickSecondaryCaption
    rts
PlaySecondaryCaptionEnd:
.ENDS

; Set up the main pool and enter the frame loop.
.BANK 3 SLOT 0
.ORG $B6F0
.SECTION "PlayPrimaryCaption" FORCE
PlayPrimaryCaption:
    jsr.w LoadPrimaryCaption
    jsr.w BeginCaptionAnimation
    rts
PlayPrimaryCaptionEnd:
.ENDS

; Reset timers, counts, sound and flags on all 110
; actor slots of stride 36.
.BANK 3 SLOT 0
.ORG $B6F7
.SECTION "ClearCaptionActors" FORCE
ClearCaptionActors:
    stz.b armyMessageMode
    ldx.w #$0000
    stx.b captionActors
    stx.b captionSecondary
    stx.w wCaptionSound
    stx.b captionDelayA
    stx.b captionDelayB
ClearCaptionActorsLoop10:
    stz.w wCaptionFlags,x
    rep #$20
    txa
    clc
    adc.w #$0036
    tax
    sep #$20
    cpx.w #$1734
    bcc ClearCaptionActorsLoop10
    rts
ClearCaptionActorsEnd:
.ENDS

; Decrement the first counter. Update displayed digits
; as the quotient changes. At zero play the deferred action.
.BANK 3 SLOT 0
.ORG $B71A
.SECTION "TickCaptionTimerA" FORCE
TickCaptionTimerA:
    ldx.b $2A
    cpx.w #$0001
    bcc TickCaptionTimerAAt0A
    jmp.w EndCaptionTick
TickCaptionTimerAAt0A:
    ldx.b captionDelayA
    bne TickCaptionTimerAAt11
    jmp.w TickCaptionTimerB
TickCaptionTimerAAt11:
    dex
    stx.b captionDelayA
    stx.b $70
    lda.b #$1E
    sta.b $79
    jsr.w DivideArmyByte
    lda.b $74
    cmp.w wCaptionCountdownA
    beq CheckCaptionExpiryA
    sta.w wCaptionCountdownA
    cmp.b #$03
    bcs TickCaptionTimerB
    lda.b #$80
    bit.b armyState
    bne TickCaptionTimerB
    rep #$20
    ldx.w wCaptionDigitsA
    lda.l CaptionBank,x
    sta.w $3E5B
    lda.w #$C780
    sta.w $3E59
    inc.w wCaptionDigitsA
    inc.w wCaptionDigitsA
    sep #$20
    lda.w wCaptionCountdownA
    cmp.b #$02
    bne TickCaptionTimerB
    lda.b #$5A
    jsr.w PlayArmyEffect19
    bra TickCaptionTimerB
CheckCaptionExpiryA:
    ldx.b captionDelayA
    bne TickCaptionTimerB
    rep #$20
    lda.w #$0000
    sta.w $3E5B
    lda.w #$E001
    sta.w $3E59
    sep #$20
    lda.b #$00
    jsr.w PlayArmyEffect19
    lda.b #$01
    trb.b armyMessageMode
    lda.b #$02
    tsb.b armyMessageMode
    ldx.b captionDeferredA
    stx.b captionProgram
    lda.l $EFC90C,x
    jsr.w LoadPrimaryCaption
    jsr.w BeginCaptionAnimation
    jsr.w FinishCaption
    lda.b #$02
    trb.b armyMessageMode
    jsr.w WaitStrategyFrame
TickCaptionTimerAEnd:
.ENDS

; Symmetric timer for side one, setting mode bit zero.
.BANK 3 SLOT 0
.ORG $B7AC
.SECTION "TickCaptionTimerB" FORCE
TickCaptionTimerB:
    ldx.b captionDelayB
    beq EndCaptionTick
    dex
    stx.b captionDelayB
    stx.b $70
    lda.b #$1E
    sta.b $79
    jsr.w DivideArmyByte
    lda.b $74
    cmp.w wCaptionCountdownB
    beq CheckCaptionExpiryB
    sta.w wCaptionCountdownB
    cmp.b #$03
    bcs EndCaptionTick
    lda.b #$80
    bit.b armyState
    bne EndCaptionTick
    rep #$20
    ldx.w wCaptionDigitsB
    lda.l CaptionBank,x
    sta.w $3E5F
    lda.w #$C770
    sta.w $3E5D
    inc.w wCaptionDigitsB
    inc.w wCaptionDigitsB
    sep #$20
    lda.w wCaptionCountdownB
    cmp.b #$02
    bne EndCaptionTick
    lda.b #$5A
    jsr.w PlayArmyEffect19
    bra EndCaptionTick
CheckCaptionExpiryB:
    ldx.b captionDelayB
    bne EndCaptionTick
    rep #$20
    lda.w #$0000
    sta.w $3E5F
    lda.w #$E001
    sta.w $3E5D
    sep #$20
    lda.b #$00
    jsr.w PlayArmyEffect19
    lda.b #$03
    tsb.b armyMessageMode
    ldx.b captionDeferredB
    stx.b captionProgram
    lda.l $EFC90C,x
    jsr.w LoadPrimaryCaption
    jsr.w BeginCaptionAnimation
    jsr.w FinishCaption
    lda.b #$02
    trb.b armyMessageMode
    jsr.w WaitStrategyFrame
EndCaptionTick:
    rts
TickCaptionTimerBEnd:
.ENDS

; Consume immediate followups on both sides.
.BANK 3 SLOT 0
.ORG $B82E
.SECTION "PlayPendingCaptions" FORCE
PlayPendingCaptions:
    ldx.b captionPendingA
    beq CheckCaptionPendingB
    ldx.w #$0000
    stx.b captionPendingA
    lda.b #$01
    trb.b armyMessageMode
    lda.b #$02
    tsb.b armyMessageMode
    ldx.b captionNextA
    stx.b captionProgram
    lda.l $EFC90C,x
    jsr.w LoadPrimaryCaption
    jsr.w BeginCaptionAnimation
    jsr.w FinishCaption
    lda.b #$02
    trb.b armyMessageMode
    jsr.w WaitStrategyFrame
CheckCaptionPendingB:
    ldx.b captionPendingB
    beq PlayPendingCaptionsAt4E
    ldx.w #$0000
    stx.b captionPendingB
    lda.b #$03
    tsb.b armyMessageMode
    ldx.b captionNextB
    stx.b captionProgram
    lda.l $EFC90C,x
    jsr.w LoadPrimaryCaption
    jsr.w BeginCaptionAnimation
    jsr.w FinishCaption
    lda.b #$02
    trb.b armyMessageMode
    jsr.w WaitStrategyFrame
PlayPendingCaptionsAt4E:
    rts
PlayPendingCaptionsEnd:
.ENDS

; Multiply by sixteen to index EF:C900. Dispatch +1 now.
; A delay of one queues the followup. Longer delays set timers.
.BANK 3 SLOT 0
.ORG $B87D
.SECTION "ResolveCaptionProgram" FORCE
ResolveCaptionProgram:
    sta.b armyTemp
    stz.b captionActors
    lda.b armyMessageMode
    bit.b #$80
    beq ResolveCaptionProgramAt0B
    rts
ResolveCaptionProgramAt0B:
    jsr.w WaitStrategyFrame
    lda.b armyTemp
    sta.b $78
    lda.b #$10
    sta.b $79
    jsr.w MultiplyArmyFactors
    ldx.b $7A
    stx.b captionProgram
    rep #$20
    lda.l $EFC90A,x
    beq StartCaptionPrimary
    sta.b armyTemp
    sep #$20
    lda.b armyMessageMode
    bit.b #$01
    bne ResolveCaptionProgramAt42
    ldy.b armyTemp
    cpy.w #$0001
    bne ResolveCaptionProgramAt3C
    sty.b captionPendingA
    stx.b captionNextA
    bra StartCaptionPrimary
ResolveCaptionProgramAt3C:
    sty.b captionDelayA
    stx.b captionDeferredA
    bra StartCaptionPrimary
ResolveCaptionProgramAt42:
    ldy.b armyTemp
    cpy.w #$0001
    bne ResolveCaptionProgramAt4F
    sty.b captionPendingB
    stx.b captionNextB
    bra StartCaptionPrimary
ResolveCaptionProgramAt4F:
    sty.b captionDelayB
    stx.b captionDeferredB
StartCaptionPrimary:
    sep #$20
    lda.l $EFC901,x
    jsr.w LoadPrimaryCaption
    jsr.w WaitStrategyFrame
    rts
ResolveCaptionProgramEnd:
.ENDS
