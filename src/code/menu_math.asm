; Unconfirmed caller. Reads pairs at C5:0000 and 0002
; despite code at this address. Swap and negate words
; according to the quadrant and return through 06 and 0A.
.BANK 5 SLOT 0
.ORG $F69C
.SECTION "RotateMenuVector" FORCE
RotateMenuVector:
    phx
    php
    rep #$20
    lda.b menuDividend
    and.w #$007F
    asl a
    asl a
    tax
    lda.b menuDividend
    asl.b menuDividend
    rol a
    xba
    and.w #$01FF
    sta.b menuDividend
    lda.l $C50000,x
    sta.b menuDivisor
    lda.l $C50002,x
    sta.b $0E
    lda.b menuDividend
    beq RotateMenuVectorAt65
    cmp.w #$0001
    bne RotateMenuVectorAt3E
    lda.b menuDivisor
    ldx.b $0E
    sta.b $0E
    stx.b menuDivisor
    lda.w #$FFFF
    eor.b menuDivisor
    inc a
    sta.b menuDivisor
    bra RotateMenuVectorAt65
RotateMenuVectorAt3E:
    cmp.w #$0002
    bne RotateMenuVectorAt55
    lda.w #$FFFF
    eor.b menuDivisor
    inc a
    sta.b menuDivisor
    lda.w #$FFFF
    eor.b $0E
    inc a
    sta.b $0E
    bra RotateMenuVectorAt65
RotateMenuVectorAt55:
    lda.b menuDivisor
    ldx.b $0E
    sta.b $0E
    stx.b menuDivisor
    lda.w #$FFFF
    eor.b $0E
    inc a
    sta.b $0E
RotateMenuVectorAt65:
    lda.b menuDivisor
    sta.b menuDividend
    lda.b $0E
    sta.b menuDivisor
    plp
    plx
    rts
RotateMenuVectorEnd:
.ENDS

; Shift two bits per pass for twelve passes. Clear the
; fourth byte of dividend and divisor before division.
.BANK 5 SLOT 0
.ORG $F776
.SECTION "DivideMenuTriple" FORCE
DivideMenuTriple:
    php
    sep #$20
    stz.b $09
    stz.b $0D
    rep #$20
    phx
    stz.b menuMathQuotient
    stz.b menuMathQuotientHi
    stz.b menuMathRemainder
    stz.b menuMathRemainderHi
    ldx.w #$000C
DivideMenuTripleLoop15:
    asl.b menuMathQuotient
    rol.b menuMathQuotientHi
    asl.b menuDividend
    sep #$20
    rol.b $08
    rep #$20
    rol.b menuMathRemainder
    rol.b menuMathRemainderHi
    sec
    lda.b menuMathRemainder
    sbc.b menuDivisor
    lda.b menuMathRemainderHi
    sbc.b $0C
    bcc DivideMenuTripleAt3E
    sta.b menuMathRemainderHi
    lda.b menuMathRemainder
    sbc.b menuDivisor
    sta.b menuMathRemainder
    inc.b menuMathQuotient
    bne DivideMenuTripleAt3E
    inc.b menuMathQuotientHi
DivideMenuTripleAt3E:
    asl.b menuMathQuotient
    rol.b menuMathQuotientHi
    asl.b menuDividend
    sep #$20
    rol.b $08
    rep #$20
    rol.b menuMathRemainder
    rol.b menuMathRemainderHi
    sec
    lda.b menuMathRemainder
    sbc.b menuDivisor
    lda.b menuMathRemainderHi
    sbc.b $0C
    bcc DivideMenuTripleAt67
    sta.b menuMathRemainderHi
    lda.b menuMathRemainder
    sbc.b menuDivisor
    sta.b menuMathRemainder
    inc.b menuMathQuotient
    bne DivideMenuTripleAt67
    inc.b menuMathQuotientHi
DivideMenuTripleAt67:
    dex
    bne DivideMenuTripleLoop15
    lda.b menuMathQuotient
    sta.b menuDividend
    lda.b menuMathQuotientHi
    sta.b $08
    plx
    plp
    rts
DivideMenuTripleEnd:
.ENDS

; Thirty-two passes. The first low subtraction uses
; absolute 060A and the second direct offset 0A, which
; agree with D=0600 and DBR=7E.
.BANK 5 SLOT 0
.ORG $F7EB
.SECTION "DivideMenuDouble" FORCE
DivideMenuDouble:
    php
    rep #$20
    phx
    stz.b menuMathQuotient
    stz.b menuMathQuotientHi
    stz.b menuMathRemainder
    stz.b menuMathRemainderHi
    ldx.w #$0020
DivideMenuDoubleLoop0F:
    asl.b menuMathQuotient
    rol.b menuMathQuotientHi
    asl.b menuDividend
    rol.b $08
    rol.b menuMathRemainder
    rol.b menuMathRemainderHi
    sec
    lda.b menuMathRemainder
    sbc.w $060A
    lda.b menuMathRemainderHi
    sbc.b $0C
    bcc DivideMenuDoubleAt35
    sta.b menuMathRemainderHi
    lda.b menuMathRemainder
    sbc.b menuDivisor
    sta.b menuMathRemainder
    inc.b menuMathQuotient
    bne DivideMenuDoubleAt35
    inc.b menuMathQuotientHi
DivideMenuDoubleAt35:
    dex
    bne DivideMenuDoubleLoop0F
    lda.b menuMathQuotient
    sta.b menuDividend
    lda.b menuMathQuotientHi
    sta.b $08
    plx
    plp
    rts
DivideMenuDoubleEnd:
.ENDS
