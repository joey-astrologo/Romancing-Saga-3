; Multiply BF by C0 through the SNES unit. Four NOPs precede
; the 16-bit result in C4. Leaves M clear.
.BANK 2 SLOT 0
.ORG $0227
.SECTION "MultiplyBattleBytes" FORCE
MultiplyBattleBytes:
    sep #$20
    lda.b battleRandomLow
    sta.l WRMPYA
    lda.b battleRandomHigh
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    rep #$20
    lda.l RDMPYL
    sta.b battleDividend
    rts
MultiplyBattleBytesEnd:
.ENDS

; Sixteen shift/add iterations. C4 and C6 are restored. Result
; is CA:C8 with the low word at C8. Leaves M clear.
.BANK 2 SLOT 0
.ORG $0242
.SECTION "MultiplyBattleWords" FORCE
MultiplyBattleWords:
    rep #$20
    lda.b battleDividend
    pha
    lda.b battleDivisor
    pha
    ldx.w #$0010
    stz.b battleQuotient
    stz.b battleRemainder
NextProductBit:
    ror.b battleDivisor
    bcc ShiftBattleProduct
    clc
    lda.b battleDividend
    adc.b battleRemainder
    sta.b battleRemainder
ShiftBattleProduct:
    ror.b battleRemainder
    ror.b battleQuotient
    dex
    bne NextProductBit
    pla
    sta.b battleDivisor
    pla
    sta.b battleDividend
    rts
MultiplyBattleWordsEnd:
.ENDS

; Divide C4 by BF with the CPU unit. Zero divisor explicitly
; clears both outputs here. C6 = quotient and C8 = remainder.
.BANK 2 SLOT 0
.ORG $026A
.SECTION "DivideBattleByByte" FORCE
DivideBattleByByte:
    sep #$20
    lda.b battleRandomLow
    bne DivideNonzeroByte
    stz.b battleDivisor
    stz.b battleDivisor+$1
    stz.b battleQuotient
    stz.b battleQuotient+$1
    bra EndBattleByteDivision
DivideNonzeroByte:
    rep #$20
    lda.b battleDividend
    sta.l WRDIVL
    sep #$20
    lda.b battleRandomLow
    sta.l WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    lda.l $004214
    sta.b battleDivisor
    lda.l RDMPYL
    sta.b battleQuotient
    sep #$20
EndBattleByteDivision:
    rts
DivideBattleByByteEnd:
.ENDS

; Unsigned restoring division. C4 and C6 remain intact.
; C8 = quotient, CA = remainder. A and X are clobbered.
.BANK 2 SLOT 0
.ORG $02A3
.SECTION "DivideBattleWords" FORCE
DivideBattleWords:
    rep #$20
    lda.b battleDividend
    pha
    lda.b battleDivisor
    pha
    lda.w #$0000
    sta.b battleQuotient
    sta.b battleRemainder
    ldx.w #$0010
NextDivisionBit:
    asl.b battleQuotient
    asl.b battleDividend
    rol a
    cmp.b battleDivisor
    bcc ContinueDivision
    sbc.b battleDivisor
    inc.b battleQuotient
ContinueDivision:
    dex
    bne NextDivisionBit
    sta.b battleRemainder
    pla
    sta.b battleDivisor
    pla
    sta.b battleDividend
    rts
DivideBattleWordsEnd:
.ENDS

; D=0900. For BF < C0 use D7:E63C[index] modulo the inclusive
; range plus BF. Advance and wrap the word index at 1024.
; Equal or inverted bounds give zero without advancing.
.BANK 2 SLOT 0
.ORG $032E
.SECTION "RollBattleRange" FORCE
RollBattleRange:
    sep #$20
    lda.b battleRandomLow
    cmp.b battleRandomHigh
    beq ZeroBattleRoll
    lda.b battleRandomHigh
    beq ZeroBattleRoll
    cmp.b battleRandomLow
    bcs ReadBattleRandom
ZeroBattleRoll:
    stz.b battleRandomLow
    bra EndBattleRoll
ReadBattleRandom:
    lda.b battleRandomLow
    pha
    ldx.b battleRandomIndex
    lda.l $D7E63C,x
    sta.b battleDividend
    stz.b battleDividend+$1
    lda.b battleRandomHigh
    sec
    sbc.b battleRandomLow
    rep #$20
    and.w #$00FF
    inc a
    sta.b battleDivisor
    jsr.w DivideBattleWords
    sep #$20
    pla
    sta.b battleRandomLow
    lda.b battleRemainder
    clc
    adc.b battleRandomLow
    sta.b battleRandomLow
    ldx.b battleRandomIndex
    inx
    cpx.w #$0400
    bcc StoreBattleIndex
    ldx.w #$0000
StoreBattleIndex:
    stx.b battleRandomIndex
EndBattleRoll:
    rts
RollBattleRangeEnd:
.ENDS

; Return 1..100 in A and BF.
.BANK 2 SLOT 0
.ORG $0379
.SECTION "RollBattlePercent" FORCE
RollBattlePercent:
    lda.b #$01
    sta.b battleRandomLow
    lda.b #$64
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rts
RollBattlePercentEnd:
.ENDS

; Return the low bit of the next table byte.
.BANK 2 SLOT 0
.ORG $0387
.SECTION "RollBattleBit" FORCE
RollBattleBit:
    stz.b battleRandomLow
    lda.b #$01
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rts
RollBattleBitEnd:
.ENDS

; Repeatedly subtract odd numbers from the input in BF.
; Return floor of square root in BF, next odd number in C0.
.BANK 2 SLOT 0
.ORG $0393
.SECTION "BattleSqrtByte" FORCE
BattleSqrtByte:
    sep #$20
    lda.b battleRandomLow
    sta.b $C1
    lda.b #$01
    sta.b battleRandomHigh
    stz.b battleRandomLow
    bra SubtractOddByte
IncreaseByteRoot:
    inc.b battleRandomLow
    inc.b battleRandomHigh
    inc.b battleRandomHigh
SubtractOddByte:
    lda.b $C1
    sec
    sbc.b battleRandomHigh
    sta.b $C1
    bcs IncreaseByteRoot
    rts
BattleSqrtByteEnd:
.ENDS

; Word version. C4 = input then root, C6 = odd term, C8 = residue.
.BANK 2 SLOT 0
.ORG $03B1
.SECTION "BattleSqrtWord" FORCE
BattleSqrtWord:
    rep #$20
    lda.b battleDividend
    sta.b battleQuotient
    lda.w #$0001
    sta.b battleDivisor
    stz.b battleDividend
    bra SubtractOddWord
IncreaseWordRoot:
    inc.b battleDividend
    inc.b battleDivisor
    inc.b battleDivisor
SubtractOddWord:
    lda.b battleQuotient
    sec
    sbc.b battleDivisor
    sta.b battleQuotient
    bcs IncreaseWordRoot
    rts
BattleSqrtWordEnd:
.ENDS

; Sign-extend BF into C4.
.BANK 2 SLOT 0
.ORG $03D0
.SECTION "SignExtendBattleByte" FORCE
SignExtendBattleByte:
    sep #$20
    lda.b battleRandomLow
    rep #$20
    bmi ExtendNegativeByte
    and.w #$00FF
    bra StoreExtendedWord
ExtendNegativeByte:
    ora.w #$FF00
StoreExtendedWord:
    sta.b battleDividend
    sep #$20
    rts
SignExtendBattleByteEnd:
.ENDS

; Replace a negative byte in BF by its two's complement.
.BANK 2 SLOT 0
.ORG $03E5
.SECTION "AbsBattleByte" FORCE
AbsBattleByte:
    sep #$20
    lda.b battleRandomLow
    bpl EndBattleAbs
    lda.b #$00
    sec
    sbc.b battleRandomLow
    sta.b battleRandomLow
EndBattleAbs:
    rts
AbsBattleByteEnd:
.ENDS

; Count set bits in BF into C0. Destroys BF.
.BANK 2 SLOT 0
.ORG $03F3
.SECTION "CountBattleBits" FORCE
CountBattleBits:
    stz.b battleRandomHigh
    lda.b #$08
ShiftBattleBit:
    lsr.b battleRandomLow
    bcc TestRemainingBits
    inc.b battleRandomHigh
TestRemainingBits:
    dec a
    bne ShiftBattleBit
    rts
CountBattleBitsEnd:
.ENDS

; Fall through to the four-shift entry. Other callers may enter later.
.BANK 2 SLOT 0
.ORG $0401
.SECTION "ShiftBattleLeftTen" FORCE
ShiftBattleLeftTen:
    asl a
    asl a
    asl a
ScaleBattleIndex128:
    asl a
    asl a
ScaleBattleIndex32:
    asl a
ShiftBattleLeftTenEnd:
.ENDS

; Shift A left four places. Growth indexes 16-byte records.
.BANK 2 SLOT 0
.ORG $0407
.SECTION "ScaleBattleIndex16" FORCE
ScaleBattleIndex16:
    asl a
ScaleBattleIndex8:
    asl a
    asl a
    asl a
    rts
ScaleBattleIndex16End:
.ENDS

; Ten one-bit shifts with shared tails for eight, four and three.
.BANK 2 SLOT 0
.ORG $040C
.SECTION "ShiftBattleRightTen" FORCE
ShiftBattleRightTen:
    lsr a
    lsr a
ShiftBattleRightEight:
    lsr a
ShiftBattleRightSeven:
    lsr a
ShiftBattleRightSix:
    lsr a
ShiftBattleRightFive:
    lsr a
ShiftBattleRightFour:
    lsr a
ShiftBattleRightThree:
    lsr a
    lsr a
    lsr a
    rts
ShiftBattleRightTenEnd:
.ENDS
