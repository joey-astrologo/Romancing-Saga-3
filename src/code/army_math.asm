; Shift away four low bits. Twelve triples store pulse,
; age and repeat. Saturate age at 21 then pulse every two calls.
.BANK 3 SLOT 0
.ORG $202F
.SECTION "UpdateArmyKeys" FORCE
UpdateArmyKeys:
    rep #$20
    ldx.w #$0000
    lda.b armyKeys
    lsr a
    lsr a
    lsr a
    lsr a
CheckArmyButton:
    lsr a
    bcs HoldArmyButton
    stz.b armyKeyPulse,x
    stz.b armyKeyAge,x
UpdateArmyKeysLoop12:
    inx
    inx
    inx
    cpx.w #$0024
    bcc CheckArmyButton
    bra UpdateArmyKeysAt4A
HoldArmyButton:
    pha
    phx
    sep #$20
    lda.b #$01
    sta.b armyKeyPulse,x
    lda.b armyKeyAge,x
    bne UpdateArmyKeysAt2C
UpdateArmyKeysLoop28:
    inc.b armyKeyAge,x
    bra UpdateArmyKeysAt44
UpdateArmyKeysAt2C:
    cmp.b #$14
    beq UpdateArmyKeysLoop28
    bcs RepeatArmyButton
    stz.b armyKeyPulse,x
    bra UpdateArmyKeysLoop28
RepeatArmyButton:
    inc.b armyKeyRepeat,x
    lda.b armyKeyRepeat,x
    cmp.b #$02
    bcs UpdateArmyKeysAt42
    stz.b armyKeyPulse,x
    bra UpdateArmyKeysAt44
UpdateArmyKeysAt42:
    stz.b armyKeyRepeat,x
UpdateArmyKeysAt44:
    rep #$20
    plx
    pla
    bra UpdateArmyKeysLoop12
UpdateArmyKeysAt4A:
    sep #$20
    rts
UpdateArmyKeysEnd:
.ENDS

; Divide index by four. Merge the two-bit field at
; twice the remainder into the OAM high table.
.BANK 3 SLOT 0
.ORG $2088
.SECTION "SetArmyObjectBits" FORCE
SetArmyObjectBits:
    phx
    lda.b armyOamBits
    pha
    lda.b armyOamIndex
    sta.b armyDividend
    stz.b $71
    lda.b #$04
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    ldx.b armyRemainder
    lda.b armyOamBits
    ora.b #$FC
SetArmyObjectBitsLoop17:
    cpx.w #$0000
    beq SetArmyObjectBitsAt27
    asl.b armyOamBits
    asl.b armyOamBits
    asl a
    asl a
    ora.b #$03
    dex
    bra SetArmyObjectBitsLoop17
SetArmyObjectBitsAt27:
    ldx.b armyQuotient
    and.w wArmyOamHigh,x
    ora.b armyOamBits
    sta.w wArmyOamHigh,x
    pla
    sta.b armyOamBits
    plx
    rts
SetArmyObjectBitsEnd:
.ENDS

; Extract the pair for the selected object.
.BANK 3 SLOT 0
.ORG $20BE
.SECTION "ReadArmyObjectBits" FORCE
ReadArmyObjectBits:
    phx
    lda.b armyOamIndex
    sta.b armyDividend
    stz.b $71
    lda.b #$04
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    ldx.b armyQuotient
    lda.w wArmyOamHigh,x
    ldx.b armyRemainder
ReadArmyObjectBitsLoop15:
    cpx.w #$0000
    beq ReadArmyObjectBitsAt1F
    lsr a
    lsr a
    dex
    bra ReadArmyObjectBitsLoop15
ReadArmyObjectBitsAt1F:
    and.b #$03
    sta.b armyOamBits
    plx
    rts
ReadArmyObjectBitsEnd:
.ENDS

; Write both bits for A consecutive sprites.
.BANK 3 SLOT 0
.ORG $20E3
.SECTION "SetArmyLargeObjects" FORCE
SetArmyLargeObjects:
    sta.b $2C
    lda.b #$03
    sta.b armyOamBits
SetArmyLargeObjectsLoop06:
    jsr.w SetArmyObjectBits
    inc.b armyOamIndex
    dec.b $2C
    bne SetArmyLargeObjectsLoop06
    rts
SetArmyLargeObjectsEnd:
.ENDS

; DMA channel zero sends the full 544 bytes to 2104.
; Restore the OAM address from the shadow pair.
.BANK 3 SLOT 0
.ORG $20F3
.SECTION "SendArmyObjects" FORCE
SendArmyObjects:
    lda.b #$00
    sta.l OAMADDL
    sta.l OAMADDH
    sta.l DMAP0
    lda.b #$04
    sta.l BBAD0
    rep #$20
    lda.w #$3E25
    sta.l A1TL0
    lda.w #$0220
    sta.l DASL0
    sep #$20
    lda.b #$7F
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.w $0001
    sta.l OAMADDL
    lda.w $0002
    sta.l OAMADDH
    rts
SendArmyObjectsEnd:
.ENDS

; Multiply word 72 by byte 78 in two hardware steps.
; The three-byte product starts at 74.
.BANK 3 SLOT 0
.ORG $2134
.SECTION "MultiplyArmyWordByte" FORCE
MultiplyArmyWordByte:
    stz.b $76
    stz.b $77
    lda.b armyFactor
    sta.l WRMPYA
    lda.b $72
    sta.l WRMPYB
    rep #$20
    nop
    lda.l RDMPYL
    sta.b $74
    sep #$20
    lda.b armyFactor
    sta.l WRMPYA
    lda.b $73
    sta.l WRMPYB
    rep #$20
    nop
    lda.l RDMPYL
    clc
    adc.b $75
    sta.b $75
    sep #$20
    rts
MultiplyArmyWordByteEnd:
.ENDS

; Full 16 by 16 shift and add. Callers entering at
; 216C already selected wide A. Keep both result words.
.BANK 3 SLOT 0
.ORG $216A
.SECTION "MultiplyArmyWords" FORCE
MultiplyArmyWords:
    rep #$20
MultiplyArmyWordsWide:
    phx
    ldx.w #$0010
    stz.b $74
    stz.b $76
MultiplyArmyWordsLoop0A:
    ror.b $72
    bcc MultiplyArmyWordsAt15
    lda.b $70
    clc
    adc.b $76
    sta.b $76
MultiplyArmyWordsAt15:
    ror.b $76
    ror.b $74
    dex
    bne MultiplyArmyWordsLoop0A
    plx
    rts
MultiplyArmyWordsEnd:
.ENDS

; Set A8 before the common hardware multiply.
.BANK 3 SLOT 0
.ORG $2188
.SECTION "MultiplyArmyBytes" FORCE
MultiplyArmyBytes:
    sep #$20
MultiplyArmyFactors:
    lda.b armyFactor
    sta.l WRMPYA
    lda.b armyMultiplier
    sta.l WRMPYB
    rep #$20
    nop
    lda.l RDMPYL
    sta.b armyProduct
    sep #$20
    rts
MultiplyArmyBytesEnd:
.ENDS

; Sixteen restoring steps. Zero divisor returns the
; dividend as quotient. The remainder is at 76.
.BANK 3 SLOT 0
.ORG $21A2
.SECTION "DivideArmyWords" FORCE
DivideArmyWords:
    rep #$20
    stz.b armyQuotient
    stz.b $75
    lda.b armyDivisor
    bne DivideArmyWordsAt11
    lda.b armyDividend
    sta.b armyQuotient
    jmp.w DivideArmyWordsAtE6
DivideArmyWordsAt11:
    lda.w #$0000
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAt21
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAt21:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAt2E
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAt2E:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAt3B
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAt3B:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAt48
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAt48:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAt55
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAt55:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAt62
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAt62:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAt6F
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAt6F:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAt7C
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAt7C:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAt89
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAt89:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAt96
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAt96:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAtA3
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAtA3:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAtB0
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAtB0:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAtBD
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAtBD:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAtCA
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAtCA:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAtD7
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAtD7:
    asl.b armyQuotient
    asl.b armyDividend
    rol a
    cmp.b armyDivisor
    bcc DivideArmyWordsAtE4
    sbc.b armyDivisor
    inc.b armyQuotient
DivideArmyWordsAtE4:
    sta.b armyRemainder
DivideArmyWordsAtE6:
    sep #$20
    rts
DivideArmyWordsEnd:
.ENDS

; Hardware 16 by 8. A zero divisor keeps the dividend
; and clears the remainder. A zero dividend skips the ports.
.BANK 3 SLOT 0
.ORG $228B
.SECTION "DivideArmyByte" FORCE
DivideArmyByte:
    rep #$20
    stz.b armyQuotient
    stz.b armyRemainder
    lda.b armyDividend
    beq DivideArmyByteAt2E
    sta.l WRDIVL
    sta.b armyQuotient
    sep #$20
    lda.b armyMultiplier
    beq DivideArmyByteAt2E
    sta.l WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    lda.l $004214
    sta.b armyQuotient
    lda.l RDMPYL
    sta.b armyRemainder
DivideArmyByteAt2E:
    sep #$20
    rts
DivideArmyByteEnd:
.ENDS

; Divide A times 256 by 100, then use that result
; as divisor for the scale byte times 256.
.BANK 3 SLOT 0
.ORG $22BC
.SECTION "ScaleArmyQuotient" FORCE
ScaleArmyQuotient:
    phx
    sta.b $71
    stz.b armyDividend
    lda.b #$64
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    ldx.b armyQuotient
    stx.b armyDivisor
    stz.b armyDividend
    lda.b armyScale
    sta.b $71
    jsr.w DivideArmyWords
    lda.b armyQuotient
    plx
    rts
ScaleArmyQuotientEnd:
.ENDS

; Divide a word bit index by sixteen. Shift the top bit
; right by the remainder and return the word index at 2E.
.BANK 3 SLOT 0
.ORG $232B
.SECTION "FindArmyWordBit" FORCE
FindArmyWordBit:
    rep #$20
    sta.b armyDividend
    lda.w #$8000
    sta.b $2C
    sep #$20
    lda.b #$10
    bra BuildArmyBitMask
FindArmyWordBitEnd:
.ENDS

; Use an eight-bit mask and quotient instead.
.BANK 3 SLOT 0
.ORG $233A
.SECTION "FindArmyByteBit" FORCE
FindArmyByteBit:
    sta.b armyDividend
    stz.b $71
    lda.b #$80
    sta.b $2C
    stz.b $2D
    lda.b #$08
BuildArmyBitMask:
    phx
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    ldx.b armyQuotient
    stx.b $2E
    rep #$20
    ldx.b armyRemainder
FindArmyByteBitLoop1A:
    beq FindArmyByteBitAt21
    lsr.b $2C
    dex
    bra FindArmyByteBitLoop1A
FindArmyByteBitAt21:
    plx
    sep #$20
    rts
FindArmyByteBitEnd:
.ENDS

; Multiply by eight to get a squad byte offset in X.
.BANK 3 SLOT 0
.ORG $87B2
.SECTION "IndexArmySquad" FORCE
IndexArmySquad:
    sta.b armyFactor
    lda.b #$08
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    rts
IndexArmySquadEnd:
.ENDS

; Troop stride is 42 bytes.
.BANK 3 SLOT 0
.ORG $87BE
.SECTION "IndexArmyTroop" FORCE
IndexArmyTroop:
    sta.b armyFactor
    lda.b #$2A
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    rts
IndexArmyTroopEnd:
.ENDS

; Advance Y by one 19-byte group.
.BANK 3 SLOT 0
.ORG $87CA
.SECTION "NextArmyGroup" FORCE
NextArmyGroup:
    rep #$20
    tya
    clc
    adc.w #$0013
    tay
    sep #$20
    rts
NextArmyGroupEnd:
.ENDS

; Advance X by one troop. Return with A16.
.BANK 3 SLOT 0
.ORG $87D5
.SECTION "NextArmyTroop" FORCE
NextArmyTroop:
    rep #$20
    txa
    clc
    adc.w #$002A
    tax
    rts
NextArmyTroopEnd:
.ENDS

; Save the first group at 9959 and move subsequent
; groups down one record. Restore the saved group last.
.BANK 3 SLOT 0
.ORG $87DE
.SECTION "RotateArmyGroups" FORCE
RotateArmyGroups:
    sep #$20
RotateArmyGroupsByte:
    phx
    lda.b #$13
    sta.b $36
    ldy.w #$0000
RotateArmyGroupsLoop0A:
    lda.w $0000,x
    sta.w wArmyPixels,y
    inx
    iny
    dec.b $36
    bne RotateArmyGroupsLoop0A
    plx
    lda.b $34
    dec a
    sta.b armyFactor
    beq RotateArmyGroupsAt41
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
RotateArmyGroupsLoop27:
    lda.w $0013,x
    sta.w $0000,x
    inx
    dey
    bne RotateArmyGroupsLoop27
    lda.b #$13
    sta.b $36
RotateArmyGroupsLoop35:
    lda.w wArmyPixels,y
    sta.w $0000,x
    inx
    iny
    dec.b $36
    bne RotateArmyGroupsLoop35
RotateArmyGroupsAt41:
    rts
RotateArmyGroupsEnd:
.ENDS
