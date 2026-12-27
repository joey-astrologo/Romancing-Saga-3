; Write the word at 2E through the 24-bit pointer at 5B.
; Decrement the word count at 30 for each store.
.BANK 3 SLOT 0
.ORG $30EE
.SECTION "FillArmyWords" FORCE
FillArmyWords:
    ldy.w #$0000
    rep #$20
    lda.b $2E
FillArmyWordsLoop07:
    sta [captionSource],y
    iny
    iny
    dec.b $30
    bne FillArmyWordsLoop07
    sep #$20
    rts
FillArmyWordsEnd:
.ENDS

; Convert the byte coordinates at 2C and 2D to a word
; offset in a 32-column map. X includes the base 5265.
.BANK 3 SLOT 0
.ORG $3100
.SECTION "IndexArmyCell" FORCE
IndexArmyCell:
    lda.b $2C
    pha
    lda.b #$00
    xba
    lda.b $2D
    rep #$20
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $2C
    sep #$20
    lda.b #$00
    xba
    pla
    rep #$20
    asl a
    clc
    adc.b $2C
    sta.b $2C
    clc
    adc.w #$5265
    tax
    rts
IndexArmyCellEnd:
.ENDS

; Place the four decimal digits of 3A in the nibbles of 3C.
; Return a zero or nonzero indicator.
.BANK 3 SLOT 0
.ORG $3126
.SECTION "PackArmyDecimal" FORCE
PackArmyDecimal:
    sep #$20
PackArmyDigits:
    phx
    rep #$20
    stz.b $3C
    lda.b $3A
    beq PackArmyDecimalAt49
    sta.b armyDividend
    lda.w #$03E8
    sta.b armyDivisor
    jsr.w DivideArmyWords
    sep #$20
    lda.b armyQuotient
    asl a
    asl a
    asl a
    asl a
    sta.b $3D
    ldx.b armyRemainder
    stx.b armyDividend
    lda.b #$64
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    ora.b $3D
    sta.b $3D
    lda.b armyRemainder
    sta.b armyDividend
    stz.b $71
    lda.b #$0A
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    asl a
    asl a
    asl a
    asl a
    ora.b armyRemainder
    sta.b $3C
    lda.b #$01
PackArmyDecimalAt49:
    sep #$20
    plx
    rts
PackArmyDecimalEnd:
.ENDS

; Order the endpoints before dividing their distance by
; the byte at 30. Negate the result for descending steps.
.BANK 3 SLOT 0
.ORG $3173
.SECTION "ArmySignedStep" FORCE
ArmySignedStep:
    rep #$20
    stz.b $3E
    lda.b $3C
    cmp.b $3A
    bcs ArmySignedStepAt14
    pha
    lda.b $3A
    sta.b $3C
    pla
    sta.b $3A
    inc.b $3E
ArmySignedStepAt14:
    lda.b $3C
    sec
    sbc.b $3A
    sta.b $3A
    sta.b armyDividend
    sep #$20
    lda.b $30
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b $3E
    beq ArmySignedStepAt36
    rep #$20
    lda.w #$0000
    sec
    sbc.b armyQuotient
    sta.b armyQuotient
    sep #$20
ArmySignedStepAt36:
    rts
ArmySignedStepEnd:
.ENDS

; Preserve A and wait for a free CPU command byte.
.BANK 3 SLOT 0
.ORG $31AA
.SECTION "WaitArmyMailbox" FORCE
WaitArmyMailbox:
    pha
WaitArmyMailboxLoop01:
    lda.l cpuMailbox
    beq WaitArmyMailboxAt0C
    jsr.w WaitStrategyFrame
    bra WaitArmyMailboxLoop01
WaitArmyMailboxAt0C:
    pla
    rts
WaitArmyMailboxEnd:
.ENDS

; Command 10. Use A as the first argument.
.BANK 3 SLOT 0
.ORG $31B8
.SECTION "RequestArmySet" FORCE
RequestArmySet:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxArg
    lda.b #$10
    sta.l cpuMailbox
    jsl.l ProcessSoundCommand
    rts
RequestArmySetEnd:
.ENDS

; Command 80 with fixed first argument 10.
.BANK 3 SLOT 0
.ORG $31CA
.SECTION "ArmyControl80" FORCE
ArmyControl80:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxParam
    lda.b #$80
    sta.l cpuMailbox
    lda.b #$10
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    rts
ArmyControl80End:
.ENDS

; Command 81 on group 30.
.BANK 3 SLOT 0
.ORG $31E2
.SECTION "ArmyControl81GroupThree" FORCE
ArmyControl81GroupThree:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxParam
    lda.b #$81
    sta.l cpuMailbox
    lda.b #$30
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    rts
ArmyControl81GroupThreeEnd:
.ENDS

; Command 81 on group 10.
.BANK 3 SLOT 0
.ORG $31FA
.SECTION "ArmyControl81GroupOne" FORCE
ArmyControl81GroupOne:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxParam
    lda.b #$81
    sta.l cpuMailbox
    lda.b #$10
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    rts
ArmyControl81GroupOneEnd:
.ENDS

; Command 81 on group zero.
.BANK 3 SLOT 0
.ORG $3212
.SECTION "ArmyControl81GroupZero" FORCE
ArmyControl81GroupZero:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxParam
    lda.b #$81
    sta.l cpuMailbox
    lda.b #$00
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    rts
ArmyControl81GroupZeroEnd:
.ENDS

; Command 82 on group 10.
.BANK 3 SLOT 0
.ORG $322A
.SECTION "ArmyControl82" FORCE
ArmyControl82:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxParam
    lda.b #$82
    sta.l cpuMailbox
    lda.b #$10
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    rts
ArmyControl82End:
.ENDS

; Clear both parameters for command 81.
.BANK 3 SLOT 0
.ORG $3242
.SECTION "ResetArmyControl" FORCE
ResetArmyControl:
    jsr.w WaitArmyMailbox
    lda.b #$81
    sta.l cpuMailbox
    lda.b #$00
    sta.l cpuMailboxArg
    lda.b #$00
    sta.l cpuMailboxParam
    jsl.l ProcessSoundCommand
    rts
ResetArmyControlEnd:
.ENDS

; If enabled, send 72 with the effect ID. Wait before
; following with 1C and argument 80.
.BANK 3 SLOT 0
.ORG $325C
.SECTION "UploadArmyEffect" FORCE
UploadArmyEffect:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxArg
    lda.b #$80
    bit.b armySoundOptions
    bne UploadArmyEffectAt2A
    lda.b #$72
    sta.l cpuMailbox
    jsl.l ProcessSoundCommand
    jsr.w WaitArmyMailbox
    lda.b #$1C
    sta.l cpuMailbox
    lda.b #$80
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
UploadArmyEffectAt2A:
    rts
UploadArmyEffectEnd:
.ENDS

; Send F2 with argument 10.
.BANK 3 SLOT 0
.ORG $3287
.SECTION "StopArmyEffect" FORCE
StopArmyEffect:
    jsr.w WaitArmyMailbox
    lda.b #$F2
    sta.l cpuMailbox
    lda.b #$10
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    rts
StopArmyEffectEnd:
.ENDS

; Send 87 with argument one, A as the second parameter.
.BANK 3 SLOT 0
.ORG $329B
.SECTION "ArmyControl87" FORCE
ArmyControl87:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxParam
    lda.b #$87
    sta.l cpuMailbox
    lda.b #$01
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    rts
ArmyControl87End:
.ENDS

; Supply parameter 80 and honor the disable bit in AD.
; The shared path clears the pending command if disabled.
.BANK 3 SLOT 0
.ORG $32B3
.SECTION "PlayArmyEffect18" FORCE
PlayArmyEffect18:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxArg
    lda.b #$18
    sta.l cpuMailbox
SetArmyDefaultParam:
    lda.b #$80
    sta.l cpuMailboxParam
SubmitArmyEffect:
    lda.b #$80
    bit.b armySoundOptions
    beq PlayArmyEffect18At21
    lda.b #$00
    sta.l cpuMailbox
    bra PlayArmyEffect18At25
PlayArmyEffect18At21:
    jsl.l ProcessSoundCommand
PlayArmyEffect18At25:
    rts
PlayArmyEffect18End:
.ENDS

; Reuse the default parameter path.
.BANK 3 SLOT 0
.ORG $32D9
.SECTION "PlayArmyEffect19" FORCE
PlayArmyEffect19:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxArg
    lda.b #$19
    sta.l cpuMailbox
    bra SetArmyDefaultParam
PlayArmyEffect19End:
.ENDS

; Preserve the caller's second parameter.
.BANK 3 SLOT 0
.ORG $32E8
.SECTION "PlayArmyEffect19WithParam" FORCE
PlayArmyEffect19WithParam:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxArg
    lda.b #$19
    sta.l cpuMailbox
    bra SubmitArmyEffect
PlayArmyEffect19WithParamEnd:
.ENDS

; Supply parameter 80.
.BANK 3 SLOT 0
.ORG $32F7
.SECTION "PlayArmyEffect1A" FORCE
PlayArmyEffect1A:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxArg
    lda.b #$1A
    sta.l cpuMailbox
    bra SetArmyDefaultParam
PlayArmyEffect1AEnd:
.ENDS

; Use the parameter already at 1C02.
.BANK 3 SLOT 0
.ORG $3306
.SECTION "PlayArmyEffect1AWithParam" FORCE
PlayArmyEffect1AWithParam:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxArg
    lda.b #$1A
    sta.l cpuMailbox
    bra SubmitArmyEffect
PlayArmyEffect1AWithParamEnd:
.ENDS

; Use the default parameter path.
.BANK 3 SLOT 0
.ORG $3315
.SECTION "PlayArmyEffect1B" FORCE
PlayArmyEffect1B:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxArg
    lda.b #$1B
    sta.l cpuMailbox
    bra SetArmyDefaultParam
PlayArmyEffect1BEnd:
.ENDS

; Command 18 with FD as the second argument.
.BANK 3 SLOT 0
.ORG $3324
.SECTION "PlayArmyEffectLeft" FORCE
PlayArmyEffectLeft:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxArg
    lda.b #$80
    bit.b armySoundOptions
    bne PlayArmyEffectLeftAt1D
    lda.b #$18
    sta.l cpuMailbox
    lda.b #$FD
    sta.l cpuMailboxParam
    jsl.l ProcessSoundCommand
PlayArmyEffectLeftAt1D:
    rts
PlayArmyEffectLeftEnd:
.ENDS

; Command 18 with 02 as the second argument.
.BANK 3 SLOT 0
.ORG $3342
.SECTION "PlayArmyEffectRight" FORCE
PlayArmyEffectRight:
    jsr.w WaitArmyMailbox
    sta.l cpuMailboxArg
    lda.b #$80
    bit.b armySoundOptions
    bne PlayArmyEffectRightAt1D
    lda.b #$18
    sta.l cpuMailbox
    lda.b #$02
    sta.l cpuMailboxParam
    jsl.l ProcessSoundCommand
PlayArmyEffectRightAt1D:
    rts
PlayArmyEffectRightEnd:
.ENDS

; Fixed request 19 with argument 10.
.BANK 3 SLOT 0
.ORG $3360
.SECTION "PlayArmyEffectTen" FORCE
PlayArmyEffectTen:
    lda.b #$10
    jsr.w PlayArmyEffect19
    rts
PlayArmyEffectTenEnd:
.ENDS

; Fixed request 19 with argument 01.
.BANK 3 SLOT 0
.ORG $3366
.SECTION "PlayArmyEffectOne" FORCE
PlayArmyEffectOne:
    lda.b #$01
    jsr.w PlayArmyEffect19
    rts
PlayArmyEffectOneEnd:
.ENDS
