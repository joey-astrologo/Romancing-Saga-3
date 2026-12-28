; Unobserved copy of C5:F391. Preserve P, clear two arguments.
.BANK 42 SLOT 0
.ORG $B20E
.SECTION "RequestSceneCommand80" FORCE
RequestSceneCommand80:
    php
    sep #$20
WaitSceneCommand80:
    lda.l wSoundCommand
    bne WaitSceneCommand80
    lda.b #$80
    sta.l wSoundCommand
    lda.b #$00
    sta.l wSoundArgument
    sta.l wSoundArgument+1
    jsl.l ProcessSoundCommand
    plp
    rts
RequestSceneCommand80End:
.ENDS

; Unobserved copy of C5:F3B0. Wait for the mailbox. Preserve P.
.BANK 42 SLOT 0
.ORG $B22D
.SECTION "RequestSceneCommandF0" FORCE
RequestSceneCommandF0:
    php
    sep #$20
WaitSceneCommandF0:
    lda.l wSoundCommand
    bne WaitSceneCommandF0
    lda.b #$F0
    sta.l wSoundCommand
    jsl.l ProcessSoundCommand
    plp
    rts
RequestSceneCommandF0End:
.ENDS

; Static only. X16 points into DBR, D+75 is the source long pointer.
; For each of four planes consume runs through a zero marker. Each
; eight bytes advance a 32-byte tile. Exit A8, X16, Y consumed.
.BANK 42 SLOT 0
.ORG $B24A
.SECTION "UnpackScenePlanes" FORCE
UnpackScenePlanes:
    sep #$20
    stx.b eaPlaneBase
    stz.b eaPlaneNumber
    stz.b eaPlaneNumber+1
    ldy.w #$0000
SelectScenePlane:
    rep #$20
    lda.b eaPlaneNumber
    asl a
    tax
    lda.l ScenePlaneOffsets,x
    clc
    adc.b eaPlaneBase
    tax
    sep #$20
    stz.b eaPlaneColumn
ReadPlaneRun:
    lda [eaStream],y
    beq EndScenePlane
    iny
    sta.b eaPlaneRemaining
    lda.b #$80
    trb.b eaPlaneRemaining      ; Clear literal flag. Z describes the original bit.
    bne StartLiteralRun
    inc.b eaPlaneRemaining
    lda [eaStream],y
    sta.b eaPlaneFill
    iny
RepeatPlaneByte:
    lda.b eaPlaneFill
    sta.w $0000,x
    inx
    inx
    inc.b eaPlaneColumn
    dec.b eaPlaneRemaining
    beq FinishPlaneRun
    lda.b eaPlaneColumn
    cmp.b #$08
    bne RepeatPlaneByte
    stz.b eaPlaneColumn
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    bra RepeatPlaneByte
FinishPlaneRun:
    lda.b eaPlaneColumn
    cmp.b #$08
    bne ReadPlaneRun
    stz.b eaPlaneColumn
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    bra ReadPlaneRun
StartLiteralRun:
    inc.b eaPlaneRemaining      ; Count is low seven bits plus one.
CopyPlaneLiteral:
    lda [eaStream],y
    sta.w $0000,x
    iny
    inx
    inx
    inc.b eaPlaneColumn
    dec.b eaPlaneRemaining
    beq FinishPlaneRun
    lda.b eaPlaneColumn
    cmp.b #$08
    bne CopyPlaneLiteral
    stz.b eaPlaneColumn
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    bra CopyPlaneLiteral
EndScenePlane:
    iny
    inc.b eaPlaneNumber
    lda.b eaPlaneNumber
    cmp.b #$04
    beq ReturnFromPlanes
    jmp.w SelectScenePlane
ReturnFromPlanes:
    sep #$20
    rts
UnpackScenePlanesEnd:
.ENDS
