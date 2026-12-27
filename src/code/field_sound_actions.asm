; Action 1F. Skip unchanged IDs. Submit F0, wait on the
; port, cache the new ID and use FF:0063 for command 10.
; Follow with 80/00/FF, preserving queue Y around calls.
.BANK 0 SLOT 0
.ORG $C570
.SECTION "ChangeFieldSoundWithWait" FORCE
ChangeFieldSoundWithWait:
    lda.w wActionSecond,y
    cmp.w wSavedSoundID
    beq ChangeFieldSoundWithWaitAt51
ChangeFieldSoundWithWaitLoop08:
    lda.w wSoundCommand
    bne ChangeFieldSoundWithWaitLoop08
    lda.b #$F0
    sta.w wSoundCommand
    phy
    jsl.l SubmitEventMailbox
    ply
    jsr.w WaitFieldSoundPort
ChangeFieldSoundWithWaitLoop1B:
    lda.w wSoundCommand
    bne ChangeFieldSoundWithWaitLoop1B
    lda.b #$10
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundParam10
    lda.w wActionSecond,y
    sta.w wSoundArgument
    sta.w wSavedSoundID
    sta.w wActiveSoundID
    phy
    jsl.l SubmitBlankedCommand
    ply
    lda.b #$80
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundArgument
    lda.b #$FF
    sta.w $1C02
    phy
    jsl.l SubmitEventMailbox
    ply
ChangeFieldSoundWithWaitAt51:
    jmp.w RemoveFieldAction
ChangeFieldSoundWithWaitEnd:
.ENDS

; Action 1D differs at command 10. Submit through FF:0024.
.BANK 0 SLOT 0
.ORG $C5C4
.SECTION "ChangeFieldSound" FORCE
ChangeFieldSound:
    lda.w wActionSecond,y
    cmp.w wSavedSoundID
    beq ChangeFieldSoundAt51
ChangeFieldSoundLoop08:
    lda.w wSoundCommand
    bne ChangeFieldSoundLoop08
    lda.b #$F0
    sta.w wSoundCommand
    phy
    jsl.l SubmitEventMailbox
    ply
    jsr.w WaitFieldSoundPort
ChangeFieldSoundLoop1B:
    lda.w wSoundCommand
    bne ChangeFieldSoundLoop1B
    lda.b #$10
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundParam10
    lda.w wActionSecond,y
    sta.w wSoundArgument
    sta.w wSavedSoundID
    sta.w wActiveSoundID
    phy
    jsl.l SubmitEventMailbox
    ply
    lda.b #$80
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundArgument
    lda.b #$FF
    sta.w $1C02
    phy
    jsl.l SubmitEventMailbox
    ply
ChangeFieldSoundAt51:
    jmp.w RemoveFieldAction
ChangeFieldSoundEnd:
.ENDS

; Action 1E. Send FF through command 82, then the action
; argument through command 18.
.BANK 0 SLOT 0
.ORG $C618
.SECTION "PlayFieldCue" FORCE
PlayFieldCue:
    lda.b #$FF
    jsr.w SendFieldLevel
    lda.w wActionSecond,y
    jsr.w SendFieldCue
    jmp.w RemoveFieldAction
PlayFieldCueEnd:
.ENDS

; Action 1A. If idle, use FC:ED80 + 2*index to set the FC
; cursor. Set both delay and active bytes to one.
.BANK 0 SLOT 0
.ORG $C626
.SECTION "StartTimedSequence" FORCE
StartTimedSequence:
    lda.b dpTimedMode
    bne StartTimedSequenceAt22
    lda.w wActionSecond,y
    phx
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FCED80,x
    sta.b dpTimedCursor
    sep #$20
    lda.b #$FC
    sta.b dpTimedCursorBank
    lda.b #$01
    sta.b dpTimedDelay
    sta.b dpTimedMode
    plx
StartTimedSequenceAt22:
    jmp.w RemoveFieldAction
StartTimedSequenceEnd:
.ENDS

; 17/30 sets scroll mode 01.
.BANK 0 SLOT 0
.ORG $C64B
.SECTION "StartFieldScroll" FORCE
StartFieldScroll:
    lda.b #$01
    sta.w wMapScrollMode
    jmp.w RemoveFieldAction
StartFieldScrollEnd:
.ENDS

; 17/31 sets scroll mode 81.
.BANK 0 SLOT 0
.ORG $C653
.SECTION "StartHighFieldScroll" FORCE
StartHighFieldScroll:
    lda.b #$81
    sta.w wMapScrollMode
    jmp.w RemoveFieldAction
StartHighFieldScrollEnd:
.ENDS

; 17/59 selects mode zero without changing the scroll byte.
.BANK 0 SLOT 0
.ORG $C65B
.SECTION "ClearFieldMode" FORCE
ClearFieldMode:
    stz.w wMapMode
    jmp.w RemoveFieldAction
ClearFieldModeEnd:
.ENDS

; 17/32 clears the mode and all eight offset words.
.BANK 0 SLOT 0
.ORG $C661
.SECTION "ClearFieldScroll" FORCE
ClearFieldScroll:
    stz.w wMapScrollMode
    rep #$20
    stz.w $D6EB
    stz.w $D6ED
    stz.w $D6F3
    stz.w $D6F5
    stz.w $D6F7
    stz.w $D6F9
    stz.w $D6EF
    stz.w $D6F1
    sep #$20
    jmp.w RemoveFieldAction
ClearFieldScrollEnd:
.ENDS

; 17/66 suppresses the lead run check.
.BANK 0 SLOT 0
.ORG $C683
.SECTION "LockFieldRun" FORCE
LockFieldRun:
    lda.b #$01
    sta.b dpRunLock
    jmp.w RemoveFieldAction
LockFieldRunEnd:
.ENDS

; 17/67 allows it again.
.BANK 0 SLOT 0
.ORG $C68A
.SECTION "UnlockFieldRun" FORCE
UnlockFieldRun:
    stz.b dpRunLock
    jmp.w RemoveFieldAction
UnlockFieldRunEnd:
.ENDS
