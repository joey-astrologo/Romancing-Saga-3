; Advance modulo six. Only the first four slots have
; portraits to animate. The other two phases do no work.
.BANK 5 SLOT 0
.ORG $CF69
.SECTION "CycleSaveActors" FORCE
CycleSaveActors:
    lda.w wSaveTurn
    inc a
    cmp.b #$06
    bcc CycleSaveActorsAt0A
    lda.b #$00
CycleSaveActorsAt0A:
    sta.w wSaveTurn
    cmp.b #$04
    bcs CycleSaveActorsAt16
    sta.b menuPortraitSlot
    jsr.w AnimateSaveActor
CycleSaveActorsAt16:
    rts
CycleSaveActorsEnd:
.ENDS

; Skip FF. Animate at half rate, alternating frames four
; and eighteen for the selected row. Space actors 48 pixels
; apart and prepare a 384-byte tile update.
.BANK 5 SLOT 0
.ORG $CF80
.SECTION "AnimateSaveActor" FORCE
AnimateSaveActor:
    php
    rep #$20
    lda.b menuPortraitSlot
    and.w #$00FF
    tax
    sep #$20
    lda.w wSaveActors,x
    cmp.b #$FF
    bne AnimateSaveActorAt15
    brl AnimateSaveActorAt9B
AnimateSaveActorAt15:
    inc.w wSaveAnimation,x
    lda.b menuPortraitSlot
    cmp.b saveCursor
    beq AnimateSaveActorAt29
    lda.w wSaveAnimation,x
    and.b #$07
    lsr a
    clc
    sta.b menuPortraitFrame
    bra AnimateSaveActorAt3B
AnimateSaveActorAt29:
    lda.b #$04
    sta.b menuPortraitFrame
    lda.w wSaveAnimation,x
    and.b #$07
    lsr a
    lsr a
    clc
    bne AnimateSaveActorAt3B
    lda.b #$12
    sta.b menuPortraitFrame
AnimateSaveActorAt3B:
    lda.b menuPortraitFrame
    pha
    phx
    lda.b menuPortraitSlot
    sta.b $68
    sta.b menuPortraitSlot
    stz.b $0A
    lda.b #$16
    sta.b menuPortraitX
    lda.b $68
    asl a
    asl a
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    adc.b #$24
    sta.b menuPortraitY
    lda.b $68
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    sta.b menuPortraitTile
    stz.b $13
    jsr.w DrawFixedPortrait
    plx
    pla
    sta.b $0A
    lda.b $68
    inc a
    sta.b menuPortraitSlot
    rep #$20
    lda.b $68
    and.w #$00FF
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$6000
    sta.b menuPortraitX
    sep #$20
    ldy.w #$0000
    sty.b $10
    lda.w wSaveActors,x
    jsr.w LoadPortraitByType
AnimateSaveActorAt9B:
    plp
    rts
AnimateSaveActorEnd:
.ENDS

; Read HP maximum and both LP fields by party slot.
; Submit the row and preserve the tile counter around CC4E.
.BANK 5 SLOT 0
.ORG $D01D
.SECTION "RefreshMemberVitals" FORCE
RefreshMemberVitals:
    php
    rep #$20
    lda.b menuPortraitSlot
    and.w #$00FF
    sta.b menuPortraitSlot
    xba
    lsr a
    tax
    lda.b menuPortraitSlot
    xba
    lsr a
    clc
    adc.w #$00A7
    adc.b menuVitalsCursor
    sta.b menuPortraitSlot
    stz.b menuVitalsCursor
    lda.w wMemberMaxHP,x
    sta.b menuVitalsHP
    lda.w wMemberLP,x
    sta.b menuVitalsLP
    jsr.w QueueSmallVitals
    ldx.b $3C
    phx
    jsr.w DrainMenuTileRows
    plx
    stx.b $3C
    plp
    rts
RefreshMemberVitalsEnd:
.ENDS

; Same destination formula, leaving the transfer pending.
.BANK 5 SLOT 0
.ORG $D050
.SECTION "QueueMemberVitals" FORCE
QueueMemberVitals:
    php
    rep #$20
    lda.b menuPortraitSlot
    and.w #$00FF
    sta.b menuPortraitSlot
    xba
    lsr a
    tax
    lda.b menuPortraitSlot
    xba
    lsr a
    clc
    adc.w #$00A7
    adc.b menuVitalsCursor
    sta.b menuPortraitSlot
    stz.b menuVitalsCursor
    lda.w wMemberMaxHP,x
    sta.b menuVitalsHP
    lda.w wMemberLP,x
    sta.b menuVitalsLP
    jsr.w QueueSmallVitals
    plp
    rts
QueueMemberVitalsEnd:
.ENDS

; Mask both LP values to seven bits and select narrow digits.
.BANK 5 SLOT 0
.ORG $D07A
.SECTION "QueueSmallVitals" FORCE
QueueSmallVitals:
    php
    rep #$20
    lda.b menuVitalsLP
    and.w #$7F7F
    sta.b menuVitalsLP
    lda.w #$0001
    sta.b menuVitalsNarrow
    bra FormatMenuVitals
QueueSmallVitalsEnd:
.ENDS

; Alternate entry retaining all bits in both LP fields.
.BANK 5 SLOT 0
.ORG $D08B
.SECTION "QueueWideVitals" FORCE
QueueWideVitals:
    php
    rep #$20
    stz.b menuVitalsNarrow
QueueWideVitalsEnd:
.ENDS

; Emit HP in three positions and LP in two. Compare
; maximum divided by current with four for warning color.
; Use the hardware divider again for the two LP digits.
.BANK 5 SLOT 0
.ORG $D090
.SECTION "FormatMenuVitals" FORCE
FormatMenuVitals:
    ldy.b menuVitalsCursor
    lda.b menuVitalsAddress
    sta.w wMenuTiles,y
    iny
    iny
    sep #$20
    lda.b #$08
    sta.w wMenuTiles,y
    iny
    lda.b #$20
    sta.b menuVitalsHigh
    stz.b menuVitalsColor
    lda.b #$00
    sta.l WRDIVH
    lda.b #$20
    sta.b $47
    lda.b menuVitalsMaxLP
    sta.l WRDIVL
    cmp.b menuVitalsLP
    beq FormatMenuVitalsAt46
    lda.b menuVitalsLP
    sta.l WRDIVB
    lda.b #$24
    sta.b menuVitalsHigh
    nop
    nop
    nop
    nop
    nop
    lda.l $004214
    cmp.b #$04
    bcc FormatMenuVitalsAt46
    lda.b #$28
    sta.b menuVitalsHigh
FormatMenuVitalsAt46:
    lda.b menuVitalsLP
    sta.b menuVitalsUnits
    rep #$20
    lda.b menuVitalsHP
    sta.b menuVitalsRemainder
    lda.b menuVitalsNarrow
    bne FormatMenuVitalsAt63
    lda.w #$203E
    sta.w wMenuTiles,y
    iny
    iny
    inc a
    inc a
    sta.w wMenuTiles,y
    bra FormatMenuVitalsAt71
FormatMenuVitalsAt63:
    lda.w #$21A6
    sta.w wMenuTiles,y
    iny
    iny
    lda.w #$0000
    sta.w wMenuTiles,y
FormatMenuVitalsAt71:
    iny
    iny
    lda.w #$2000
    sta.b $3E
    lda.w #$0002
    sta.b menuVitalsPlaces
    sta.b menuVitalsBlank
    ldx.w #$0004
FormatMenuVitalsLoop82:
    lda.l $C5CB9E,x
    dex
    dex
    sta.b menuVitalsCursor
    lda.b menuVitalsRemainder
    sta.b menuVitalsAddress
    jsr.w DivideMenuWord
    lda.b menuVitalsCursor
    sta.b menuVitalsRemainder
    lda.b menuVitalsAddress
    beq FormatMenuVitalsAt9E
FormatMenuVitalsLoop99:
    jsr.w EmitVitalDigit
    bra FormatMenuVitalsAtAF
FormatMenuVitalsAt9E:
    lda.b menuVitalsBlank
    beq FormatMenuVitalsLoop99
    lda.w #$2000
    sta.w wMenuTiles,y
    iny
    iny
    sta.w wMenuTiles,y
    iny
    iny
FormatMenuVitalsAtAF:
    dec.b menuVitalsPlaces
    bne FormatMenuVitalsLoop82
    lda.b menuVitalsRemainder
    jsr.w EmitVitalDigit
    lda.w #$2000
    sta.w wMenuTiles,y
    iny
    iny
    sta.w wMenuTiles,y
    iny
    iny
    lda.b menuVitalsNarrow
    bne FormatMenuVitalsAtDA
    lda.w #$0042
    ora.b menuVitalsColor
    sta.w wMenuTiles,y
    iny
    iny
    inc a
    inc a
    sta.w wMenuTiles,y
    bra FormatMenuVitalsAtEA
FormatMenuVitalsAtDA:
    lda.w #$01A8
    ora.b menuVitalsColor
    sta.w wMenuTiles,y
    iny
    iny
    lda.w #$0000
    sta.w wMenuTiles,y
FormatMenuVitalsAtEA:
    iny
    iny
    lda.b menuVitalsColor
    sta.b $3E
    sep #$20
    lda.b #$02
    sta.b menuVitalsPlaces
    lda.b menuVitalsUnits
    sta.l WRDIVL
    lda.b #$00
    sta.l WRDIVH
    lda.b #$0A
    sta.l WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda.l RDMPYL
    sta.b menuVitalsUnits
    lda.l $004214
    beq FormatMenuVitalsAt126
    rep #$20
    and.w #$00FF
    jsr.w EmitVitalDigit
    bra FormatMenuVitalsAt135
FormatMenuVitalsAt126:
    rep #$20
    lda.w #$2000
    sta.w wMenuTiles,y
    iny
    iny
    sta.w wMenuTiles,y
    iny
    iny
FormatMenuVitalsAt135:
    lda.b menuVitalsUnits
    and.w #$00FF
    jsr.w EmitVitalDigit
    lda.w #$00FF
    sta.w wMenuTiles,y
    plp
    rts
FormatMenuVitalsEnd:
.ENDS

; A16 digit. Suppress further leading blanks and store
; either two tile halves or a narrow glyph followed by zero.
.BANK 5 SLOT 0
.ORG $D1D5
.SECTION "EmitVitalDigit" FORCE
EmitVitalDigit:
    rep #$20
    pha
    stz.b menuVitalsBlank
    lda.b menuVitalsNarrow
    bne EmitVitalDigitAt1E
    pla
    asl a
    asl a
    clc
    adc.w #$0002
    ora.b $3E
    sta.w wMenuTiles,y
    iny
    iny
    inc a
    inc a
    sta.w wMenuTiles,y
    bra EmitVitalDigitAt31
EmitVitalDigitAt1E:
    pla
    asl a
    clc
    adc.w #$01AA
    ora.b $3E
    sta.w wMenuTiles,y
    iny
    iny
    lda.w #$0000
    sta.w wMenuTiles,y
EmitVitalDigitAt31:
    iny
    iny
    rts
EmitVitalDigitEnd:
.ENDS
