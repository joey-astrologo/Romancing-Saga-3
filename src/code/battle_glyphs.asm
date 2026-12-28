; Keep the caller's source pointer. Single bytes from 50 encode
; page zero. Other bytes consume a second byte after masking bit 5.
; Live mode waits for each glyph.
.BANK 62 SLOT 0
.ORG $AADA
.SECTION "DrawBattleString" FORCE
DrawBattleString:
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    lda.b feTextFlags
    and.b #$FB
    sta.b feTextFlags
    lda.b feTextX
    sta.b feColumn
    lda.b feTextY
    sta.b feRow
    jsr.w LocateBattlePixels
    ldx.b feBufferAddress
    stx.b feBufferNext
    lda.b feTextFlags
    ora.b #$01
    sta.b feTextFlags
    jsl.l CountBattleGlyphs
DrawBattleStringLoop25:
    pha
    lda [battleNamePtr]
    cmp.b #$50
    bcc DrawBattleStringAt35
    sec
    sbc.b #$50
    sta.b feGlyphId
    stz.b feGlyphPage
    bra DrawBattleStringAt42
DrawBattleStringAt35:
    and.b #$DF
    sta.b feGlyphPage
    ldx.b battleNamePtr
    inx
    stx.b battleNamePtr
    lda [battleNamePtr]
    sta.b feGlyphId
DrawBattleStringAt42:
    jsr.w DrawBattleGlyph
    jsr.w AdvanceBattlePixels
    inc.b feColumn
    inc.b feColumn
    ldx.b battleNamePtr
    inx
    stx.b battleNamePtr
    lda.b feRowFlags
    bit.b #$10
    beq DrawBattleStringAt5B
    jsl.l WaitBattleFrame
DrawBattleStringAt5B:
    pla
    dec a
    bne DrawBattleStringLoop25
    lda.b feTextFlags
    and.b #$FE
    sta.b feTextFlags
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    rtl
DrawBattleStringEnd:
.ENDS

; Suppress leading zeroes up to the final digit. Glyph base 80.
; Advance by one tile per displayed position.
.BANK 62 SLOT 0
.ORG $AB46
.SECTION "DrawBattleDigits" FORCE
DrawBattleDigits:
    lda.b feDigitCount
    pha
    lda.b feTextFlags
    and.b #$FB
    sta.b feTextFlags
    lda.b feTextX
    sta.b feColumn
    lda.b feTextY
    sta.b feRow
    jsr.w LocateBattlePixels
    ldx.b feBufferAddress
    stx.b feBufferNext
    lda.b feTextFlags
    ora.b #$01
    sta.b feTextFlags
    stz.b battleWorkA
    ldy.w #$0000
DrawBattleDigitsLoop23:
    lda.b battleWorkA
    bne DrawBattleDigitsAt3B
    lda [battleNamePtr],y
    bne DrawBattleDigitsAt3D
    lda.b feDigitCount
    cmp.b #$01
    bne DrawBattleDigitsAt35
    lda.b #$00
    bra DrawBattleDigitsAt3D
DrawBattleDigitsAt35:
    lda.b #$00
    sta.b feGlyphId
    bra DrawBattleDigitsAt44
DrawBattleDigitsAt3B:
    lda [battleNamePtr],y
DrawBattleDigitsAt3D:
    clc
    adc.b #$80
    sta.b feGlyphId
    inc.b battleWorkA
DrawBattleDigitsAt44:
    lda.b battleWorkA
    pha
    phy
    jsl.l DrawBattleDigit
    ply
    pla
    sta.b battleWorkA
    iny
    inc.b feColumn
    rep #$20
    lda.b feBufferNext
    clc
    adc.w #$0010
    sta.b feBufferNext
    sep #$20
    dec.b feDigitCount
    bne DrawBattleDigitsLoop23
    lda.b feTextFlags
    and.b #$FE
    sta.b feTextFlags
    pla
    sta.b feDigitCount
    rtl
DrawBattleDigitsEnd:
.ENDS

; Use the FE:F000 two-plane mask for an eight-pixel cell.
.BANK 62 SLOT 0
.ORG $ABB3
.SECTION "DrawBattleDigit" FORCE
DrawBattleDigit:
    lda.b battleWorkA
    pha
    lda.b battleWorkB
    pha
    jsr.w LocateBattleFrameTile
    jsr.w LocateBattlePixels
    ldx.b feBufferAddress
    stx.b feBufferPtr
    ldx.b feGlyphOffset
    ldy.w #$0000
    lda.b #$08
DrawBattleDigitLoop17:
    pha
    lda.l $FEF000,x
    sta.b battleWorkA
    inx
    lda.l $FEF000,x
    sta.b battleWorkB
    inx
    lda.b battleWorkA
    ora.b battleWorkB
    sta (feBufferPtr),y
    iny
    lda.b battleWorkA
    eor.b #$FF
    sta.b battleWorkA
    lda (feBufferPtr),y
    and.b battleWorkA
    ora.b battleWorkB
    sta (feBufferPtr),y
    iny
    pla
    dec a
    bne DrawBattleDigitLoop17
    pla
    sta.b battleWorkB
    pla
    sta.b battleWorkA
    rtl
DrawBattleDigitEnd:
.ENDS

; Use page 23 for digits. Leading zeroes take space but skip drawing.
.BANK 62 SLOT 0
.ORG $ABFA
.SECTION "DrawBattleWideDigits" FORCE
DrawBattleWideDigits:
    lda.b feDigitCount
    pha
    lda.b feTextX
    sta.b feColumn
    lda.b feTextY
    sta.b feRow
    stz.b battleWorkA
    ldy.w #$0000
DrawBattleWideDigitsLoop10:
    lda.b battleWorkA
    bne DrawBattleWideDigitsAt22
    lda [battleNamePtr],y
    bne DrawBattleWideDigitsAt24
    lda.b feDigitCount
    cmp.b #$01
    bne DrawBattleWideDigitsAt3F
    lda.b #$00
    bra DrawBattleWideDigitsAt24
DrawBattleWideDigitsAt22:
    lda [battleNamePtr],y
DrawBattleWideDigitsAt24:
    clc
    adc.b #$00
    sta.b feGlyphId
    lda.b #$23
    sta.b feGlyphPage
    lda.b battleWorkA
    pha
    phy
    jsr.w DrawBattleGlyph
    ply
    pla
    sta.b battleWorkA
    inc.b battleWorkA
    iny
    inc.b feColumn
    inc.b feColumn
DrawBattleWideDigitsAt3F:
    dec.b feDigitCount
    bne DrawBattleWideDigitsLoop10
    pla
    sta.b feDigitCount
    rtl
DrawBattleWideDigitsEnd:
.ENDS

; Four separate quadrants. Font rows advance by 0080, destination
; rows by 0200. Each column advances the D7 shift pair by two.
.BANK 62 SLOT 0
.ORG $AC41
.SECTION "DrawBattleGlyph" FORCE
DrawBattleGlyph:
    jsr.w LocateBattlePixels
    jsr.w LocateBattleFontTile
    jsr.w SelectBattleShift
    ldx.b feBufferAddress
    phx
    ldx.b feGlyphOffset
    phx
    ldx.b feShiftOffset
    phx
    lda.b feTextFlags
    and.b #$CF
    sta.b feTextFlags
    jsr.w ChooseBattleOutline
    rep #$20
    lda.b feGlyphOffset
    clc
    adc.w #$0008
    sta.b feGlyphOffset
    lda.b feBufferAddress
    clc
    adc.w #$0010
    sta.b feBufferAddress
    inc.b feShiftOffset
    inc.b feShiftOffset
    sep #$20
    lda.b feTextFlags
    ora.b #$10
    sta.b feTextFlags
    jsr.w ChooseBattleOutline
    rep #$20
    pla
    sta.b feShiftOffset
    pla
    clc
    adc.w #$0080
    sta.b feGlyphOffset
    pla
    clc
    adc.w #$0200
    sta.b feBufferAddress
    sep #$20
    lda.b feTextFlags
    and.b #$EF
    ora.b #$20
    sta.b feTextFlags
    jsr.w ChooseBattleOutline
    rep #$20
    lda.b feGlyphOffset
    clc
    adc.w #$0008
    sta.b feGlyphOffset
    lda.b feBufferAddress
    clc
    adc.w #$0010
    sta.b feBufferAddress
    inc.b feShiftOffset
    inc.b feShiftOffset
    sep #$20
    lda.b feTextFlags
    ora.b #$10
    sta.b feTextFlags
    jsr.w ChooseBattleOutline
    lda.b feTextFlags
    and.b #$CF
    sta.b feTextFlags
    rts
DrawBattleGlyphEnd:
.ENDS

; Notice flag 01 selects plain ink.
.BANK 62 SLOT 0
.ORG $ACC5
.SECTION "ChooseBattleOutline" FORCE
ChooseBattleOutline:
    lda.b battleNoticeFlags
    bit.b #$01
    bne ChooseBattleOutlineAt0B
    jsr.w ExpandBattleOutline
    bra ChooseBattleOutlineAt0E
ChooseBattleOutlineAt0B:
    jsr.w PreparePlainGlyph
ChooseBattleOutlineAt0E:
    rts
ChooseBattleOutlineEnd:
.ENDS

; Duplicate eight EC font rows and include vertical and horizontal
; neighbors in the outline. Check the other half at vertical seams.
.BANK 62 SLOT 0
.ORG $ACD4
.SECTION "ExpandBattleOutline" FORCE
ExpandBattleOutline:
    ldx.b feGlyphOffset
    lda.l romJapaneseFont,x
    sta.w wFeInk
    sta.w wFeInkSpill
    pha
    lsr a
    sta.w wFeOutline
    pla
    asl a
    ora.w wFeOutline
    sta.w wFeOutline
    lda.l romJapaneseFont+$1,x
    ora.w wFeOutline
    sta.w wFeOutline
    sta.w wFeOutlineSpill
    lda.l romJapaneseFont+$1,x
    sta.w $0A79
    sta.w $0A7A
    pha
    lsr a
    sta.w $0A89
    pla
    asl a
    ora.w $0A89
    ora.w wFeInk
    sta.w $0A89
    lda.l romJapaneseFont+$2,x
    ora.w $0A89
    sta.w $0A89
    sta.w $0A8A
    lda.l romJapaneseFont+$2,x
    sta.w $0A7B
    sta.w $0A7C
    pha
    lsr a
    sta.w $0A8B
    pla
    asl a
    ora.w $0A8B
    ora.w $0A79
    sta.w $0A8B
    lda.l romJapaneseFont+$3,x
    ora.w $0A8B
    sta.w $0A8B
    sta.w $0A8C
    lda.l romJapaneseFont+$3,x
    sta.w $0A7D
    sta.w $0A7E
    pha
    lsr a
    sta.w $0A8D
    pla
    asl a
    ora.w $0A8D
    ora.w $0A7B
    sta.w $0A8D
    lda.l romJapaneseFont+$4,x
    ora.w $0A8D
    sta.w $0A8D
    sta.w $0A8E
    lda.l romJapaneseFont+$4,x
    sta.w $0A7F
    sta.w $0A80
    pha
    lsr a
    sta.w $0A8F
    pla
    asl a
    ora.w $0A8F
    ora.w $0A7D
    sta.w $0A8F
    lda.l romJapaneseFont+$5,x
    ora.w $0A8F
    sta.w $0A8F
    sta.w $0A90
    lda.l romJapaneseFont+$5,x
    sta.w $0A81
    sta.w $0A82
    pha
    lsr a
    sta.w $0A91
    pla
    asl a
    ora.w $0A91
    ora.w $0A7F
    sta.w $0A91
    lda.l romJapaneseFont+$6,x
    ora.w $0A91
    sta.w $0A91
    sta.w $0A92
    lda.l romJapaneseFont+$6,x
    sta.w $0A83
    sta.w $0A84
    pha
    lsr a
    sta.w $0A93
    pla
    asl a
    ora.w $0A93
    ora.w $0A81
    sta.w $0A93
    lda.l romJapaneseFont+$7,x
    ora.w $0A93
    sta.w $0A93
    sta.w $0A94
    lda.l romJapaneseFont+$7,x
    sta.w $0A85
    sta.w $0A86
    pha
    lsr a
    sta.w $0A95
    pla
    asl a
    ora.w $0A95
    ora.w $0A83
    sta.w $0A95
    sta.w $0A96
    lda.b feTextFlags
    bit.b #$20
    beq ExpandBattleOutlineAt15C
    phx
    rep #$20
    txa
    sec
    sbc.w #$0080
    clc
    adc.w #$0007
    tax
    sep #$20
    lda.l romJapaneseFont,x
    pha
    lsr a
    ora.w wFeOutline
    sta.w wFeOutline
    pla
    asl a
    ora.w wFeOutline
    sta.w wFeOutline
    sta.w wFeOutlineSpill
    plx
    bra ExpandBattleOutlineAt17F
ExpandBattleOutlineAt15C:
    phx
    rep #$20
    txa
    clc
    adc.w #$0080
    tax
    sep #$20
    lda.l romJapaneseFont,x
    pha
    lsr a
    ora.w $0A95
    sta.w $0A95
    pla
    asl a
    ora.w $0A95
    sta.w $0A95
    sta.w $0A96
    plx
ExpandBattleOutlineAt17F:
    lda.b feTextFlags
    bit.b #$10
    beq AddRightGlyphSeam
    jmp.w AddLeftGlyphSeam
ExpandBattleOutlineEnd:
.ENDS

; Bring the leftmost bit of the right quadrant into this outline.
.BANK 62 SLOT 0
.ORG $AE5C
.SECTION "AddRightGlyphSeam" FORCE
AddRightGlyphSeam:
    phx
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    sep #$20
    lda.l romJapaneseFont,x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora.w wFeOutline
    sta.w wFeOutline
    sta.w wFeOutlineSpill
    lda.l romJapaneseFont+$1,x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora.w $0A89
    sta.w $0A89
    sta.w $0A8A
    lda.l romJapaneseFont+$2,x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora.w $0A8B
    sta.w $0A8B
    sta.w $0A8C
    lda.l romJapaneseFont+$3,x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora.w $0A8D
    sta.w $0A8D
    sta.w $0A8E
    lda.l romJapaneseFont+$4,x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora.w $0A8F
    sta.w $0A8F
    sta.w $0A90
    lda.l romJapaneseFont+$5,x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora.w $0A91
    sta.w $0A91
    sta.w $0A92
    lda.l romJapaneseFont+$6,x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora.w $0A93
    sta.w $0A93
    sta.w $0A94
    lda.l romJapaneseFont+$7,x
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora.w $0A95
    sta.w $0A95
    sta.w $0A96
    plx
    jmp.w ApplyBattleOutline
AddRightGlyphSeamEnd:
.ENDS

; Bring the rightmost bit of the left quadrant into this outline.
.BANK 62 SLOT 0
.ORG $AF0B
.SECTION "AddLeftGlyphSeam" FORCE
AddLeftGlyphSeam:
    phx
    rep #$20
    txa
    sec
    sbc.w #$0008
    tax
    sep #$20
    lda.l romJapaneseFont,x
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.w wFeOutline
    sta.w wFeOutline
    sta.w wFeOutlineSpill
    lda.l romJapaneseFont+$1,x
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.w $0A89
    sta.w $0A89
    sta.w $0A8A
    lda.l romJapaneseFont+$2,x
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.w $0A8B
    sta.w $0A8B
    sta.w $0A8C
    lda.l romJapaneseFont+$3,x
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.w $0A8D
    sta.w $0A8D
    sta.w $0A8E
    lda.l romJapaneseFont+$4,x
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.w $0A8F
    sta.w $0A8F
    sta.w $0A90
    lda.l romJapaneseFont+$5,x
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.w $0A91
    sta.w $0A91
    sta.w $0A92
    lda.l romJapaneseFont+$6,x
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.w $0A93
    sta.w $0A93
    sta.w $0A94
    lda.l romJapaneseFont+$7,x
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.w $0A95
    sta.w $0A95
    sta.w $0A96
    plx
AddLeftGlyphSeamEnd:
.ENDS

; Transfer both halves with the D7 phase pair.
.BANK 62 SLOT 0
.ORG $AFB7
.SECTION "ApplyBattleOutline" FORCE
ApplyBattleOutline:
    jsr.w ShiftBattleInk
    rts
ApplyBattleOutlineEnd:
.ENDS

; Duplicate only the EC ink bytes, then shift and apply without outline.
.BANK 62 SLOT 0
.ORG $AFBB
.SECTION "PreparePlainGlyph" FORCE
PreparePlainGlyph:
    ldx.b feGlyphOffset
    lda.l romJapaneseFont,x
    sta.w wFeInk
    sta.w wFeInkSpill
    lda.l romJapaneseFont+$1,x
    sta.w $0A79
    sta.w $0A7A
    lda.l romJapaneseFont+$2,x
    sta.w $0A7B
    sta.w $0A7C
    lda.l romJapaneseFont+$3,x
    sta.w $0A7D
    sta.w $0A7E
    lda.l romJapaneseFont+$4,x
    sta.w $0A7F
    sta.w $0A80
    lda.l romJapaneseFont+$5,x
    sta.w $0A81
    sta.w $0A82
    lda.l romJapaneseFont+$6,x
    sta.w $0A83
    sta.w $0A84
    lda.l romJapaneseFont+$7,x
    sta.w $0A85
    sta.w $0A86
    jsr.w MergePlainBattleInk
    rts
PreparePlainGlyphEnd:
.ENDS
