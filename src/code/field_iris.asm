; FF calls the signed X projection with degrees at 8D.
.BANK 0 SLOT 0
.ORG $F1A0
.SECTION "FieldCosineLong" FORCE
FieldCosineLong:
    jsr.w FieldCosine
    rtl
FieldCosineLongEnd:
.ENDS

; Companion entry for Y.
.BANK 0 SLOT 0
.ORG $F1A4
.SECTION "FieldSineLong" FORCE
FieldSineLong:
    jsr.w FieldSine
    rtl
FieldSineLongEnd:
.ENDS

; Two hardware divisions give the quotient of 256/radius
; and the fractional byte from its remainder. Preserve both
; eight-NOP delays, including on the zero-radius path.
.BANK 0 SLOT 0
.ORG $F1A8
.SECTION "DivideIrisRadius" FORCE
DivideIrisRadius:
    lda.b #$00
    sta.l WRDIVL
    lda.b #$01
    sta.l WRDIVH
    lda.b dpIrisRadius
    sta.l WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda.l $004214
    sta.b dpIrisStepHi
    lda.l RDMPYL
    sta.l WRDIVH
    lda.b dpIrisRadius
    sta.l WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda.l $004214
    sta.b dpIrisStep
    rts
DivideIrisRadiusEnd:
.ENDS

; From B8 through zero in decrements of eight, render one
; window before enabling the masks. Disable TM on exit.
.BANK 0 SLOT 0
.ORG $F1E5
.SECTION "ShrinkFieldIris" FORCE
ShrinkFieldIris:
    jsl.l WaitForVBlank
    jsr.w InitializeWordScanlines
    lda.b #$B8
ShrinkFieldIrisLoop09:
    sta.b dpIrisRadius
    stz.b dpIrisRadiusHi
    jsr.w DrawFieldIris
    lda.b dpIrisRadius
    pha
    jsr.w EnableFieldWindow
    jsl.l WaitForVBlank
    lda.b #$33
    sta.l W12SEL
    sta.l W34SEL
    sta.l WOBJSEL
    lda.b #$17
    sta.l TMW
    pla
    sec
    sbc.b #$08
    bcs ShrinkFieldIrisLoop09
    jsl.l WaitForVBlank
    lda.b #$00
    sta.l TM
    sta.l W12SEL
    sta.l W34SEL
    sta.l WOBJSEL
    sta.l TMW
    rts
ShrinkFieldIrisEnd:
.ENDS

; Start at radius two with inverted mask settings. Increase
; one unit per transfer frame and leave only OBJ enabled.
.BANK 0 SLOT 0
.ORG $F234
.SECTION "RevealFieldObjects" FORCE
RevealFieldObjects:
    jsr.w InitializeWordScanlines
    jsl.l MakeBackdropBands
    jsl.l RunTransferFrame
    lda.b #$00
    sta.l WOBJSEL
    lda.b #$22
    sta.l W12SEL
    lda.b #$20
    sta.l W34SEL
    lda.b #$07
    sta.l TMW
    lda.w wColorWindow
    ora.b #$80
    sta.l CGWSEL
    lda.b #$02
RevealFieldObjectsLoop2E:
    sta.b dpIrisRadius
    stz.b dpIrisRadiusHi
    jsr.w DrawFieldIris
    lda.b dpIrisRadius
    pha
    jsr.w EnableFieldWindow
    jsl.l RunTransferFrame
    pla
    inc a
    cmp.b #$B8
    bne RevealFieldObjectsLoop2E
    jsl.l RunTransferFrame
    lda.b #$10
    sta.l TM
    lda.b #$00
    sta.l W12SEL
    sta.l W34SEL
    lda.b #$01
    sta.l WH0
    lda.b #$00
    sta.l WH1
    lda.b #$01
    sta.l WH2
    lda.b #$00
    sta.l WH3
    lda.w wColorWindow
    sta.l CGWSEL
    rts
RevealFieldObjectsEnd:
.ENDS

; Restore full brightness while increasing by eight per
; frame. Clear window selection and mask at the end.
.BANK 0 SLOT 0
.ORG $F2AD
.SECTION "GrowFieldIris" FORCE
GrowFieldIris:
    jsr.w InitializeWordScanlines
    jsl.l WaitForVBlank
    lda.b #$33
    sta.l W12SEL
    sta.l W34SEL
    sta.l WOBJSEL
    lda.b #$17
    sta.l TMW
    jsr.w RestoreLayersAndBackdrop
    lda.b #$02
GrowFieldIrisLoop20:
    sta.b dpIrisRadius
    stz.b dpIrisRadiusHi
    jsr.w DrawFieldIris
    lda.b dpIrisRadius
    pha
    jsr.w EnableFieldWindow
    jsl.l WaitForVBlank
    lda.b #$0F
    sta.b dpDisplayControl
    sta.l INIDISP
    pla
    clc
    adc.b #$08
    cmp.b #$B8
    bcc GrowFieldIrisLoop20
    lda.b #$00
    sta.l W12SEL
    sta.l W34SEL
    sta.l WOBJSEL
    sta.l TMW
    rts
GrowFieldIrisEnd:
.ENDS

; Center the effect on (128,112). If the radius exceeds
; the upper margin, begin partway through the profile.
; Otherwise pad the invisible top rows with 00FF.
.BANK 0 SLOT 0
.ORG $F301
.SECTION "DrawFieldIris" FORCE
DrawFieldIris:
    jsr.w DivideIrisRadius
    stz.b dpIrisIndexHi
    stz.b dpIrisStepBank
    rep #$20
    stz.b dpIrisFraction
    lda.w #$0070
    sec
    sbc.b dpIrisRadius
    beq DrawFieldIrisAt15
    bcs DrawFieldIrisAt51
DrawFieldIrisAt15:
    eor.w #$FFFF
    inc a
    sta.b dpIrisIndex
    tax
    ldy.w #$0000
    sep #$20
    lda.l $E15681,x
    sta.l WRMPYA
    lda.b dpIrisRadius
    sta.l WRMPYB
    lda.b #$80
    sec
    sbc.l $004217
    bcs DrawFieldIrisAt3A
    lda.b #$00
DrawFieldIrisAt3A:
    inc a
    sta.b dpIrisPair
    lda.l $004217
    clc
    adc.b #$80
    bcc DrawFieldIrisAt4A
    sta.b dpIrisRight
    bra DrawFieldIrisAt4D
DrawFieldIrisAt4A:
    dec a
    sta.b dpIrisRight
DrawFieldIrisAt4D:
    rep #$20
    bra DrawFieldIrisAt68
DrawFieldIrisAt51:
    asl a
    sta.b $90
    lda.w #$00FF
    sta.b dpIrisPair
    ldy.w #$0000
DrawFieldIrisLoop5C:
    sta.w wWordScanlines,y
    iny
    iny
    cpy.b $90
    bne DrawFieldIrisLoop5C
    ldx.w #$0000
DrawFieldIrisAt68:
    sep #$20
    stz.b dpIrisCount
DrawFieldIrisLoop6C:
    cpy.w #$01C0
    bcc SampleIrisProfile
    jmp.w MirrorIrisProfileAt35
DrawFieldIrisEnd:
.ENDS

; Store the previous pair, multiply E1:5681 samples by
; the radius and clamp both edges. Advance with a fractional
; carry until the index reaches 256.
.BANK 0 SLOT 0
.ORG $F375
.SECTION "SampleIrisProfile" FORCE
SampleIrisProfile:
    rep #$20
    lda.b dpIrisPair
    sta.w wWordScanlines,y
    sep #$20
    lda.l $E15681,x
    sta.l WRMPYA
    lda.b dpIrisRadius
    sta.l WRMPYB
    lda.b #$80
    sec
    sbc.l $004217
    bcs SampleIrisProfileAt22
    lda.b #$00
SampleIrisProfileAt22:
    sta.b dpIrisPair
    lda.l $004217
    clc
    adc.b #$80
    bcc SampleIrisProfileAt2F
    lda.b #$FF
SampleIrisProfileAt2F:
    sta.b dpIrisRight
    iny
    iny
    inc.b dpIrisCount
    lda.b dpIrisFraction
    clc
    adc.b dpIrisStep
    sta.b dpIrisFraction
    rep #$20
    lda.b dpIrisIndex
    adc.b dpIrisStepHi
    sta.b dpIrisIndex
    tax
    sep #$20
    cpx.w #$0100
    bcc DrawFieldIrisLoop6C
SampleIrisProfileEnd:
.ENDS

; Copy backward to reflect scanlines, checking the 224-row
; boundary. Finish any unused space with 00FF.
.BANK 0 SLOT 0
.ORG $F3C1
.SECTION "MirrorIrisProfile" FORCE
MirrorIrisProfile:
    rep #$20
    lda.b dpIrisCount
    inc a
    and.w #$00FF
    sta.b dpIrisStep
    tyx
MirrorIrisProfileLoop0B:
    cpx.w #$FFFE
    beq MirrorIrisProfileAt35
    cpy.w #$01C0
    bcs MirrorIrisProfileAt35
    dex
    dex
    lda.w wWordScanlines,x
    sta.w wWordScanlines,y
    iny
    iny
    dec.b dpIrisStep
    bne MirrorIrisProfileLoop0B
    lda.w #$00FF
MirrorIrisProfileLoop26:
    cpy.w #$0380
    bcs MirrorIrisProfileAt35
    sta.w wWordScanlines,y
    iny
    iny
    cpy.w #$01C0
    bcc MirrorIrisProfileLoop26
MirrorIrisProfileAt35:
    sep #$20
    rts
MirrorIrisProfileEnd:
.ENDS

; Cross-bank path to the channel 0 setup.
.BANK 0 SLOT 0
.ORG $F3F9
.SECTION "EnableFieldWindowLong" FORCE
EnableFieldWindowLong:
    jsr.w EnableFieldWindow
    rtl
EnableFieldWindowLongEnd:
.ENDS

; Use indirect channel 0 for the WH0 and WH1 pair, reading
; the split descriptors in 7E:C825.
.BANK 0 SLOT 0
.ORG $F3FD
.SECTION "EnableFieldWindow" FORCE
EnableFieldWindow:
    lda.b #$01
    trb.b dpPendingHdma
    lda.b #$41
    sta.l DMAP0
    lda.b #$26
    sta.l BBAD0
    rep #$20
    lda.w #$C825
    sta.l A1TL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    sta.l DASB0
    lda.b #$01
    tsb.b dpPendingHdma
    rts
EnableFieldWindowEnd:
.ENDS

; Cross-bank path to the common two-run initializer.
.BANK 0 SLOT 0
.ORG $F427
.SECTION "InitializeWordLinesLong" FORCE
InitializeWordLinesLong:
    jsr.w InitializeWordScanlines
    rtl
InitializeWordLinesLongEnd:
.ENDS
