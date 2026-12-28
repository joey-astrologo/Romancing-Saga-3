; Index EF:DF00 by program number. The D9:B300 header
; contains group count and sound. Each twelve-byte record
; starts with the number of actors to initialize.
.BANK 3 SLOT 0
.ORG $B8DD
.SECTION "LoadPrimaryCaption" FORCE
LoadPrimaryCaption:
    pha
    lda.b #$04
    trb.b armyMessageMode
    lda.b armyMessageMode
    bit.b #$02
    bne LoadPrimaryCaptionAt11
    jsr.w KeepPartyMarkFour
    jsr.w KeepEnemyMarkFour
LoadPrimaryCaptionAt11:
    lda.b #$00
    xba
    pla
    rep #$20
    asl a
    tax
    lda.l $EFDF00,x
    tax
    sep #$20
    lda.l romCaptionGroups+$1,x
    sta.w wCaptionSound
    stz.w $8220
    lda.l romCaptionGroups,x
    sta.b armyTemp
    beq LoadPrimaryCaptionAt67
    inx
    inx
    ldy.w #$0000
    sty.b captionActors
    sty.b $BC
    sty.b $BE
LoadPrimaryGroup:
    lda.l romCaptionGroups,x
    sta.b armyCounter
    clc
    adc.b captionActors
    sta.b captionActors
AddPrimaryActor:
    jsr.w InitializeCaptionActor
    rep #$20
    tya
    clc
    adc.w #$0036
    tay
    sep #$20
    dec.b armyCounter
    bne AddPrimaryActor
    rep #$20
    txa
    clc
    adc.w #$000C
    tax
    sep #$20
    dec.b armyTemp
    bne LoadPrimaryGroup
LoadPrimaryCaptionAt67:
    rts
LoadPrimaryCaptionEnd:
.ENDS

; Use EF:DF88 and allocate at offset 12FC instead.
.BANK 3 SLOT 0
.ORG $B945
.SECTION "LoadSecondaryCaption" FORCE
LoadSecondaryCaption:
    xba
    lda.b #$00
    xba
    rep #$20
    asl a
    tax
    lda.l $EFDF88,x
    tax
    sep #$20
    stz.b captionSecondary
    stz.b $C3
    lda.l romCaptionGroups,x
    sta.b armyTemp
    beq LoadSecondaryCaptionAt4A
    inx
    inx
    ldy.w #$12FC
LoadSecondaryGroup:
    lda.l romCaptionGroups,x
    sta.b armyCounter
    clc
    adc.b captionSecondary
    sta.b captionSecondary
AddSecondaryActor:
    jsr.w InitializeCaptionActor
    rep #$20
    tya
    clc
    adc.w #$0036
    tay
    sep #$20
    dec.b armyCounter
    bne AddSecondaryActor
    rep #$20
    txa
    clc
    adc.w #$000C
    tax
    sep #$20
    dec.b armyTemp
    bne LoadSecondaryGroup
LoadSecondaryCaptionAt4A:
    rts
LoadSecondaryCaptionEnd:
.ENDS

; Copy script and parameters, save owner and zero
; working fields. Bit 7 selects the alternate dispatch.
.BANK 3 SLOT 0
.ORG $B990
.SECTION "InitializeCaptionActor" FORCE
InitializeCaptionActor:
    rep #$20
    lda.l romCaptionGroups+$1,x
    sta.w wCaptionScript,y
    lda.l $D9B303,x
    sta.w wCaptionParameters,y
    lda.l $D9B308,x
    sta.w wCaptionX,y
    lda.l $D9B30A,x
    sta.w wCaptionY,y
    lda.l $D9B306,x
    sta.w wCaptionPose,y
    lda.b captionProgram
    sta.w wCaptionOwner,y
    lda.w #$0000
    sta.w $8250,y
    sta.w $8252,y
    sta.w $8254,y
    sep #$20
    sta.w $8233,y
    sta.w $8236,y
    lda.l $D9B305,x
    rep #$20
    asl a
    asl a
    sta.w wCaptionGraphic,y
    sep #$20
    lda.b #$01
    sta.w wCaptionFlags,y
    lda.b armyMessageMode
    bit.b #$01
    beq InitializeCaptionActorAt5E
    lda.w wCaptionFlags,y
    ora.b #$80
    sta.w wCaptionFlags,y
InitializeCaptionActorAt5E:
    lda.b #$00
    sta.w wCaptionLoop,y
    sta.w wCaptionCounter,y
    sta.w $824C,y
    sta.w $824F,y
    rts
InitializeCaptionActorEnd:
.ENDS

; Pick the layer and order from bit zero. Ignore FFFF.
.BANK 3 SLOT 0
.ORG $B9FD
.SECTION "SetCaptionSide" FORCE
SetCaptionSide:
    ldx.w $0080
    stx.w $0082
    cpx.w #$FFFF
    beq SetCaptionSideAt3A
    lda.b armyMessageMode
    bit.b #$01
    bne SetCaptionSideAt21
    lda.b #$01
    sta.w $0093
    lda.b #$9F
    sta.w $0028
    lda.b #$01
    trb.b armyOrderLock
    bra SetCaptionSideAt2F
SetCaptionSideAt21:
    lda.b #$02
    sta.w $0093
    lda.b #$30
    sta.w $0028
    lda.b #$01
    tsb.b armyOrderLock
SetCaptionSideAt2F:
    lda.b #$03
    sta.w $0092
    ldx.w #$B273
    jsr.w RunArmyPanel
SetCaptionSideAt3A:
    rts
SetCaptionSideEnd:
.ENDS

; Apply the opening pair unless this is a followup.
; Wait for 7F6A to clear.
.BANK 3 SLOT 0
.ORG $BA38
.SECTION "WaitBeforeCaption" FORCE
WaitBeforeCaption:
    lda.b armyMessageMode
    bit.b #$80
    beq WaitBeforeCaptionAt07
    rts
WaitBeforeCaptionAt07:
    ldx.b captionProgram
    lda.b armyMessageMode
    bit.b #$02
    bne WaitBeforeCaptionAt1D
    rep #$20
    lda.l $EFC906,x
    sta.w $0080
    sep #$20
    jsr.w SetCaptionSide
WaitBeforeCaptionAt1D:
    lda.w $7F6A
    beq WaitBeforeCaptionAt2A
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    bra WaitBeforeCaptionAt1D
WaitBeforeCaptionAt2A:
    rts
WaitBeforeCaptionEnd:
.ENDS

; Apply the appropriate exit option. A followup uses
; offset 0D. Restore the side and mark completion.
.BANK 3 SLOT 0
.ORG $BA63
.SECTION "FinishCaption" FORCE
FinishCaption:
    lda.b armyMessageMode
    bit.b #$80
    beq FinishCaptionAt07
    rts
FinishCaptionAt07:
    jsr.w WaitStrategyFrame
    ldx.b captionProgram
    lda.b armyMessageMode
    bit.b #$02
    bne FinishCaptionAt27
    lda.l $EFC902,x
    jsr.w DispatchArmyEffect
    lda.l $EFC90A,x
    bne FinishCaptionAt3C
    lda.l $EFC90B,x
    bne FinishCaptionAt3C
    bra FinishCaptionAt2E
FinishCaptionAt27:
    lda.l $EFC90D,x
    jsr.w DispatchArmyEffect
FinishCaptionAt2E:
    rep #$20
    lda.l $EFC908,x
    sta.w $0080
    sep #$20
    jsr.w SetCaptionSide
FinishCaptionAt3C:
    lda.b armyMessageMode
    bit.b #$01
    bne FinishCaptionAt46
    lda.b #$80
    tsb.b $67
FinishCaptionAt46:
    rts
FinishCaptionEnd:
.ENDS

; Wait for any previous effect. Save a 0400-byte copy
; of the map, clear a second region and consume queued sound.
.BANK 3 SLOT 0
.ORG $BAAA
.SECTION "BeginCaptionAnimation" FORCE
BeginCaptionAnimation:
    lda.b armyMessageMode
    bit.b #$80
    beq BeginCaptionAnimationAt07
    rts
BeginCaptionAnimationAt07:
    lda.w $7F6A
    beq BeginCaptionAnimationAt14
    jsr.w TickArmyEffects
    jsr.w WaitStrategyFrame
    bra BeginCaptionAnimationAt07
BeginCaptionAnimationAt14:
    jsr.w SnapshotArmyScreen
    lda.b #$7F
    sta.b captionSourceBank
    rep #$20
    lda.w #$6265
    sta.b captionSource
    ldy.w #$0000
BeginCaptionAnimationLoop25:
    lda.w $4265,y
    sta [captionSource],y
    iny
    lda.w $4265,y
    sta [captionSource],y
    iny
    cpy.w #$0400
    bcc BeginCaptionAnimationLoop25
    sep #$20
    rep #$20
    lda.w #$5A65
    sta.b captionSource
    stz.b armyCounter
    lda.w #$0400
    sta.b $30
    sep #$20
    jsr.w FillArmyWords
    jsr.w WaitStrategyFrame
    lda.w wCaptionSound
    beq BeginCaptionAnimationAt59
    jsr.w PlayArmyEffect19
    stz.w wCaptionSound
BeginCaptionAnimationAt59:
    lda.b #$59
    sta.w $0003
BeginCaptionAnimationEnd:
.ENDS

; Walk active records in order, using a snapshot count.
; FA script bytes index eight-byte records. Flag bit one
; persists the advanced cursor, bit zero yields the actor.
; If requested, interleave auxiliary actors and C5 menu 0C.
.BANK 3 SLOT 0
.ORG $BB08
.SECTION "TickCaptionAnimation" FORCE
TickCaptionAnimation:
    ldy.w #$0000
    lda.b captionActors
    sta.b captionRemaining
    bne CheckCaptionActor
    jmp.w LeaveCaptionAnimation
CheckCaptionActor:
    lda.w wCaptionFlags,y
    bit.b #$01
    beq NextCaptionActor
    ldx.w wCaptionScript,y
    stx.b captionCursor
FetchCaptionCommand:
    lda.b #$00
    xba
    lda.l CaptionBank,x
    rep #$20
    asl a
    asl a
    asl a
    tax
    phx
    phy
    sep #$20
    lda.w wCaptionFlags,y
    bit.b #$80
    bne CallAlternateCaption
    jsr (CaptionCommands,x)
    bra AdvanceCaptionProgram
CallAlternateCaption:
    jsr (CaptionCommands+2,x)
AdvanceCaptionProgram:
    ply
    plx
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    lda.l CaptionCommands+5,x
    sta.b armyCounter
    rep #$20
    lda.b captionCursor
    clc
    adc.b armyTemp
    sta.b captionCursor
    tax
    sep #$20
    lda.b armyCounter
    bit.b #$02
    beq TickCaptionAnimationAt64
    pha
    rep #$20
    txa
    sta.w wCaptionScript,y
    sep #$20
    pla
TickCaptionAnimationAt64:
    bit.b #$01
    beq FetchCaptionCommand
    lda.b captionRemaining
    beq NextCaptionActor
    dec.b captionRemaining
NextCaptionActor:
    rep #$20
    tya
    clc
    adc.w #$0036
    tay
    sep #$20
    lda.b captionRemaining
    bne CheckCaptionActor
    lda.b #$20
    bit.b armyOptions
    beq TickCaptionAnimationAt92
    jsr.w AnimateArmyTiles
    jsr.w TickSecondaryCaption
    lda.b #$0C
    sta.l $7E0600
    jsl.l CallMenuService
TickCaptionAnimationAt92:
    jsr.w WaitStrategyFrame
    jsr.w PublishArmyBands
    jmp.w TickCaptionAnimation
LeaveCaptionAnimation:
    jsr.w StopArmyEffect
    jsr.w RestoreArmyScreen
    rts
TickCaptionAnimationEnd:
.ENDS

; Preserve the primary interpreter's cursor and count.
; Use the first dispatch vector on actors from slot 90.
.BANK 3 SLOT 0
.ORG $BBAA
.SECTION "TickSecondaryCaption" FORCE
TickSecondaryCaption:
    lda.b armyMessageMode
    bit.b #$40
    beq TickSecondaryCaptionAt07
    rts
TickSecondaryCaptionAt07:
    lda.b armyMessageMode
    pha
    stz.b armyMessageMode
    lda.b captionActors
    pha
    lda.b captionRemaining
    pha
    lda.b captionSecondary
    sta.b captionActors
    ldx.b captionCursor
    phx
    ldy.w #$12FC
    lda.b captionActors
    sta.b captionRemaining
    beq RestorePrimaryInterpreter
CheckSecondaryActor:
    lda.w wCaptionFlags,y
    bit.b #$01
    beq NextSecondaryActor
    ldx.w wCaptionScript,y
    stx.b captionCursor
FetchSecondaryCommand:
    lda.b #$00
    xba
    lda.l CaptionBank,x
    rep #$20
    asl a
    asl a
    asl a
    tax
    phx
    phy
    sep #$20
    jsr (CaptionCommands,x)
    ply
    plx
    lda.l CaptionCommands+4,x
    sta.b armyTemp
    stz.b armyParam
    lda.l CaptionCommands+5,x
    sta.b armyCounter
    rep #$20
    lda.b captionCursor
    clc
    adc.b armyTemp
    sta.b captionCursor
    tax
    sep #$20
    lda.b armyCounter
    bit.b #$02
    beq TickSecondaryCaptionAt6E
    pha
    rep #$20
    txa
    sta.w wCaptionScript,y
    sep #$20
    pla
TickSecondaryCaptionAt6E:
    bit.b #$01
    beq FetchSecondaryCommand
    lda.b captionRemaining
    beq NextSecondaryActor
    dec.b captionRemaining
NextSecondaryActor:
    rep #$20
    tya
    clc
    adc.w #$0036
    tay
    sep #$20
    lda.b captionRemaining
    bne CheckSecondaryActor
RestorePrimaryInterpreter:
    plx
    stx.b captionCursor
    lda.b captionActors
    sta.b captionSecondary
    pla
    sta.b captionRemaining
    pla
    sta.b captionActors
    pla
    sta.b armyMessageMode
    rts
TickSecondaryCaptionEnd:
.ENDS

; A one-byte script handler with no side effects.
.BANK 3 SLOT 0
.ORG $C309
.SECTION "EmptyCaptionCommand" FORCE
EmptyCaptionCommand:
    rts
EmptyCaptionCommandEnd:
.ENDS

; Set active on a relative target and increment the
; actor count only on transition.
.BANK 3 SLOT 0
.ORG $C30A
.SECTION "ActivateCaptionActor" FORCE
ActivateCaptionActor:
    sty.b armyTemp
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    clc
    adc.b armyTemp
    tay
    sep #$20
    lda.w wCaptionFlags,y
    bit.b #$01
    bne ActivateCaptionActorAt1E
    ora.b #$01
    sta.w wCaptionFlags,y
    inc.b captionActors
ActivateCaptionActorAt1E:
    rts
ActivateCaptionActorEnd:
.ENDS

; Clear active and reduce the snapshot count as needed.
.BANK 3 SLOT 0
.ORG $C329
.SECTION "DeactivateCaptionActor" FORCE
DeactivateCaptionActor:
    sty.b armyTemp
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    clc
    adc.b armyTemp
    tay
    sep #$20
    lda.w wCaptionFlags,y
    bit.b #$01
    beq DeactivateCaptionActorAt26
    and.b #$FE
    sta.w wCaptionFlags,y
    dec.b captionActors
    lda.b captionActors
    cmp.b captionRemaining
    bcs DeactivateCaptionActorAt26
    dec.b captionRemaining
DeactivateCaptionActorAt26:
    rts
DeactivateCaptionActorEnd:
.ENDS
