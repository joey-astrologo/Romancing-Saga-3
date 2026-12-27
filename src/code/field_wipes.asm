; Clear 224 edges, set 32 X and 32 Y offset words, submit
; them to VRAM 2800 and enable offset-per-tile mode.
.BANK 0 SLOT 0
.ORG $F467
.SECTION "SplitFieldWindow" FORCE
SplitFieldWindow:
    jsl.l WaitForVBlank
    rep #$20
    lda.w #$00FF
    ldx.w #$0000
SplitFieldWindowLoop0C:
    sta.w wWordScanlines,x
    inx
    inx
    cpx.w #$01C0
    bne SplitFieldWindowLoop0C
    lda.w wScrollPositions
    clc
    adc.w #$000C
    sta.b $8D
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    sta.b $90
    ldx.w #$0000
SplitFieldWindowLoop2B:
    lda.b $8D
    and.w #$03FF
    ora.w #$6000
    sta.w wLineX,x
    lda.b $90
    and.w #$03FF
    ora.w #$6000
    sta.w wLineY,x
    inx
    inx
    cpx.w #$0040
    bne SplitFieldWindowLoop2B
    ldx.b dpQueue0100Cursor
    lda.w #$2800
    sta.b $01,x
    lda.w #$D6FB
    sta.b $03,x
    lda.w #$0080
    sta.b $06,x
    sep #$20
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    lda.b #$00
    sta.l BG3HOFS
    sta.l BG3HOFS
    sta.l BG3VOFS
    sta.l BG3VOFS
    lda.b #$A0
    sta.l CGWSEL
    lda.b #$03
    sta.l W34SEL
    lda.b #$EE
    sta.l WOBJSEL
    lda.b #$0A
    sta.l BGMODE
    rep #$20
    lda.w #$0000
SplitFieldWindowEnd:
.ENDS

; Increase separation in steps of eight. Use opposite signed
; offsets on the first 15 and remaining 17 columns. Update
; the uniform window and both scroll registers each frame.
.BANK 0 SLOT 0
.ORG $F50A
.SECTION "MoveFieldHalves" FORCE
MoveFieldHalves:
    pha
    sta.b $8D
    sep #$20
    lda.b #$78
    sec
    sbc.b $8D
    lsr a
    lsr a
    lsr a
    sta.b dpDisplayControl
    bne MoveFieldHalvesAt16
    jsr.w ShowBlackBackdrop
    lda.b #$01
MoveFieldHalvesAt16:
    sta.l INIDISP
    lda.b $8D
    clc
    adc.b #$7B
    xba
    lda.b #$7B
    sec
    sbc.b $8D
    rep #$20
    ldx.w #$0000
MoveFieldHalvesLoop2A:
    sta.w wWordScanlines,x
    inx
    inx
    cpx.w #$01C0
    bne MoveFieldHalvesLoop2A
    ldx.w #$0000
MoveFieldHalvesLoop37:
    lda.w wScrollPositions
    clc
    adc.w #$000C
    clc
    adc.b $8D
    and.w #$03FF
    ora.w #$6000
    sta.w wLineX,x
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    and.w #$03FF
    ora.w #$6000
    sta.w wLineY,x
    inx
    inx
    cpx.w #$001E
    bne MoveFieldHalvesLoop37
MoveFieldHalvesLoop61:
    lda.w wScrollPositions
    clc
    adc.w #$000C
    sec
    sbc.b $8D
    and.w #$03FF
    ora.w #$6000
    sta.w wLineX,x
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    and.w #$03FF
    ora.w #$6000
    sta.w wLineY,x
    inx
    inx
    cpx.w #$0040
    bne MoveFieldHalvesLoop61
    ldx.b dpQueue0100Cursor
    lda.w #$2800
    sta.b $01,x
    lda.w #$D6FB
    sta.b $03,x
    lda.w #$0080
    sta.b $06,x
    sep #$20
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7E
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsr.w EnableFieldWindow
    jsl.l WaitForVBlank
    rep #$20
    pla
    pha
    clc
    adc.w wScrollPositions
    clc
    adc.w #$000C
    sep #$20
    sta.l BG1HOFS
    xba
    sta.l BG1HOFS
    rep #$20
    pla
    pha
    clc
    adc.w wScrollPositions
    clc
    adc.w #$000C
    sep #$20
    sta.l BG2HOFS
    xba
    sta.l BG2HOFS
    rep #$20
    pla
    clc
    adc.w #$0008
    cmp.w #$0080
    beq EndSplitFieldWindow
    jmp.w MoveFieldHalves
MoveFieldHalvesEnd:
.ENDS

; Restore mode 1 and reload both horizontal positions.
.BANK 0 SLOT 0
.ORG $F601
.SECTION "EndSplitFieldWindow" FORCE
EndSplitFieldWindow:
    sep #$20
    lda.b #$09
    sta.l BGMODE
    lda.w wColorWindow
    sta.l CGWSEL
    rep #$20
    lda.w wScrollPositions
    clc
    adc.w #$000C
    sep #$20
    sta.l BG1HOFS
    xba
    sta.l BG1HOFS
    rep #$20
    lda.w wScrollPositions
    clc
    adc.w #$000C
    sep #$20
    sta.l BG2HOFS
    xba
    sta.l BG2HOFS
    rts
EndSplitFieldWindowEnd:
.ENDS

; Shift opposing window limits on alternating scanlines in
; steps of five. Blank at the end and reset the word runs.
.BANK 0 SLOT 0
.ORG $F639
.SECTION "WipeAlternatingLines" FORCE
WipeAlternatingLines:
    jsl.l WaitForVBlank
    jsl.l WaitForVBlank
    lda.b #$A0
    sta.l CGWSEL
    lda.b #$03
    sta.l W34SEL
    lda.b #$EE
    sta.l WOBJSEL
    rep #$20
    lda.w #$00FF
    ldx.w #$0000
WipeAlternatingLinesLoop22:
    sta.w wWordScanlines,x
    inx
    inx
    cpx.w #$01C0
    bne WipeAlternatingLinesLoop22
    lda.w #$0001
WipeAlternatingLinesLoop2F:
    pha
    xba
    sta.b $8D
    lda.w #$FF00
    sec
    sbc.b $8D
    xba
    ora.w #$FF00
    sta.b $90
    lda.w #$00FF
    ldx.w #$0000
WipeAlternatingLinesLoop45:
    lda.b $8D
    sta.w wWordScanlines,x
    inx
    inx
    lda.b $90
    sta.w wWordScanlines,x
    inx
    inx
    cpx.w #$01C0
    bne WipeAlternatingLinesLoop45
    sep #$20
    jsr.w EnableFieldWindow
    jsl.l WaitForVBlank
    rep #$20
    pla
    clc
    adc.w #$0005
    cmp.w #$0100
    bcc WipeAlternatingLinesLoop2F
    sep #$20
    stz.b dpDisplayControl
    jsr.w ShowBlackBackdrop
    lda.w wColorWindow
    sta.l CGWSEL
    jsr.w InitializeWordScanlines
    rts
WipeAlternatingLinesEnd:
.ENDS
