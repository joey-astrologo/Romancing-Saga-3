; Process the caller count at 93 in steps of ten bytes.
.BANK 63 SLOT 0
.ORG $B1CF
.SECTION "DarkenTimedGroups" FORCE
DarkenTimedGroups:
    ldx.w #$0000
DarkenTimedGroupsLoop03:
    jsr.w BlackenTimedPalette
    rep #$20
    txa
    clc
    adc.w #$000A
    tax
    sep #$20
    dec.b $93
    bne DarkenTimedGroupsLoop03
    rtl
DarkenTimedGroupsEnd:
.ENDS

; Hold, raise slot zero, fade the last map palette and
; change the horizontal origin by 256. Restore slots 1..5
; in rotation, change the arrival task, then raise zero again.
.BANK 63 SLOT 0
.ORG $B1E4
.SECTION "PlayTimedFade" FORCE
PlayTimedFade:
    jsr.w HoldTimedFade
    lda.b #$20
PlayTimedFadeLoop05:
    pha
    ldx.w #$0000
    jsr.w RaiseTimedPalette
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    pla
    dec a
    bne PlayTimedFadeLoop05
    jsr.w HoldTimedFade
    jsr.w ReadLastMapPalette
    lda.b #$02
    sta.l TM
    lda.b #$11
    sta.l TS
    lda.b #$20
PlayTimedFadeLoop34:
    pha
    jsr.w DimLastMapPalette
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    pla
    dec a
    bne PlayTimedFadeLoop34
    jsl.l SetTwoAxisLinesLong
    rep #$20
    lda.w wScrollPositions
    clc
    adc.w #$0100
    sta.w wScrollPositions
    sep #$20
    lda.b #$20
PlayTimedFadeLoop60:
    pha
    ldx.w #$000A
    jsr.w RaiseTimedPalette
    jsl.l RunFieldFrameLong
    ldx.w #$0014
    jsr.w RaiseTimedPalette
    jsl.l RunFieldFrameLong
    ldx.w #$001E
    jsr.w RaiseTimedPalette
    jsl.l RunFieldFrameLong
    ldx.w #$0028
    jsr.w RaiseTimedPalette
    jsl.l RunFieldFrameLong
    ldx.w #$0032
    jsr.w RaiseTimedPalette
    jsl.l RunFieldFrameLong
    pla
    dec a
    bne PlayTimedFadeLoop60
    jsr.w HoldTimedFade
    jsr.w HoldTimedFade
    jsr.w HoldTimedFade
    lda.b #$31
    sta.w wArrivalTask
    lda.b #$0E
    sta.w $D8EA
    jsl.l StartExternalLeadTask
    lda.b #$20
PlayTimedFadeLoopB0:
    pha
    ldx.w #$0000
    jsr.w RaiseTimedPalette
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    pla
    dec a
    bne PlayTimedFadeLoopB0
    rep #$20
    lda.w #$0010
    ldy.w #$FFFF
    jsl.l EnqueueFieldActionLong
    sep #$20
    rtl
PlayTimedFadeEnd:
.ENDS

; Sixty groups of four field frames.
.BANK 63 SLOT 0
.ORG $B2BE
.SECTION "HoldTimedFade" FORCE
HoldTimedFade:
    lda.b #$3C
HoldTimedFadeLoop02:
    pha
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    jsl.l RunFieldFrameLong
    pla
    dec a
    bne HoldTimedFadeLoop02
    rts
HoldTimedFadeEnd:
.ENDS

; Read entry six of the map color set and expand sixteen
; colors into six-byte records starting with index 70.
.BANK 63 SLOT 0
.ORG $B2D6
.SECTION "ReadLastMapPalette" FORCE
ReadLastMapPalette:
    lda.w wFieldColorSet
    rep #$20
    and.w #$00FF
    sta.b $8D
    asl a
    asl a
    asl a
    sec
    sbc.b $8D
    tax
    lda.w wMapLayout
    and.w #$0003
    xba
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$A400
    sta.b $90
    sep #$20
    lda.b #$EC
    sta.b $92
    lda.l $FCF406,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tay
    sep #$20
    ldx.w #$0000
    lda.b #$70
    sta.b $8D
ReadLastMapPaletteLoop41:
    lda.b $8D
    sta.w wScenePaletteIndex,x
    rep #$20
    lda [$90],y
    sta.w wScenePaletteWord,x
    sep #$20
    and.b #$1F
    sta.w wScenePaletteR,x
    rep #$20
    lda [$90],y
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    and.b #$1F
    sta.w wScenePaletteG,x
    iny
    lda [$90],y
    lsr a
    lsr a
    and.b #$1F
    sta.w wScenePaletteB,x
    iny
    inc.b $8D
    inx
    inx
    inx
    inx
    inx
    inx
    cpx.w #$0060
    bne ReadLastMapPaletteLoop41
    rts
ReadLastMapPaletteEnd:
.ENDS

; Lower the expanded channels and append 16 CGRAM writes.
.BANK 63 SLOT 0
.ORG $B353
.SECTION "DimLastMapPalette" FORCE
DimLastMapPalette:
    rep #$20
    lda.w #$E3FA
    sta.b dpTimedData
    sep #$20
    ldx.b dpQueue1900Cursor
    lda.b #$10
    sta.b $92
DimLastMapPaletteLoop0F:
    lda (dpTimedData)
    sta.b $00,x
    lda.b #$80
    sta.b $01,x
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    dec a
    sta (dpTimedData)
    sta.b dpTimedRed
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    dec a
    sta (dpTimedData)
    sta.b dpTimedGreen
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    dec a
    sta (dpTimedData)
    sta.b dpTimedBlue
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.b dpTimedGreen
    bpl DimLastMapPaletteAt4A
    lda.b #$00
DimLastMapPaletteAt4A:
    cmp.b #$20
    bcc DimLastMapPaletteAt50
    lda.b #$1F
DimLastMapPaletteAt50:
    rep #$20
    and.w #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b dpTimedOutput
    sep #$20
    lda.b dpTimedRed
    bpl DimLastMapPaletteAt64
    lda.b #$00
DimLastMapPaletteAt64:
    cmp.b #$20
    bcc DimLastMapPaletteAt6A
    lda.b #$1F
DimLastMapPaletteAt6A:
    ora.b dpTimedOutput
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.b dpTimedBlue
    bpl DimLastMapPaletteAt7A
    lda.b #$00
DimLastMapPaletteAt7A:
    cmp.b #$20
    bcc DimLastMapPaletteAt80
    lda.b #$1F
DimLastMapPaletteAt80:
    asl a
    asl a
    ora.b $A0
    sta (dpTimedData)
    rep #$20
    dec.b dpTimedData
    lda (dpTimedData)
    sta.b $02,x
    inc.b dpTimedData
    inc.b dpTimedData
    txa
    clc
    adc.w #$0004
    tax
    sep #$20
    dec.b $92
    beq DimLastMapPaletteAtA1
    jmp.w DimLastMapPaletteLoop0F
DimLastMapPaletteAtA1:
    rep #$20
    stz.b $00,x
    sep #$20
    stx.b dpQueue1900Cursor
    rts
DimLastMapPaletteEnd:
.ENDS

; Increase each channel in the selected slot and clamp
; the queued result. Leave signed values in the buffer.
.BANK 63 SLOT 0
.ORG $B3FD
.SECTION "RaiseTimedPalette" FORCE
RaiseTimedPalette:
    phx
    rep #$20
    lda.w wTimedSlotBuffer,x
    sta.b dpTimedData
    sep #$20
    lda (dpTimedData)
    sta.b $92
    rep #$20
    inc.b dpTimedData
    sep #$20
    ldx.b dpQueue1900Cursor
RaiseTimedPaletteLoop16:
    lda (dpTimedData)
    sta.b $00,x
    lda.b #$80
    sta.b $01,x
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    inc a
    sta (dpTimedData)
    sta.b dpTimedRed
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    inc a
    sta (dpTimedData)
    sta.b dpTimedGreen
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    inc a
    sta (dpTimedData)
    sta.b dpTimedBlue
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.b dpTimedGreen
    bpl RaiseTimedPaletteAt51
    lda.b #$00
RaiseTimedPaletteAt51:
    cmp.b #$20
    bcc RaiseTimedPaletteAt57
    lda.b #$1F
RaiseTimedPaletteAt57:
    rep #$20
    and.w #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b dpTimedOutput
    sep #$20
    lda.b dpTimedRed
    bpl RaiseTimedPaletteAt6B
    lda.b #$00
RaiseTimedPaletteAt6B:
    cmp.b #$20
    bcc RaiseTimedPaletteAt71
    lda.b #$1F
RaiseTimedPaletteAt71:
    ora.b dpTimedOutput
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.b dpTimedBlue
    bpl RaiseTimedPaletteAt81
    lda.b #$00
RaiseTimedPaletteAt81:
    cmp.b #$20
    bcc RaiseTimedPaletteAt87
    lda.b #$1F
RaiseTimedPaletteAt87:
    asl a
    asl a
    ora.b $A0
    sta (dpTimedData)
    rep #$20
    dec.b dpTimedData
    lda (dpTimedData)
    sta.b $02,x
    inc.b dpTimedData
    inc.b dpTimedData
    txa
    clc
    adc.w #$0004
    tax
    sep #$20
    dec.b $92
    beq RaiseTimedPaletteAtA8
    jmp.w RaiseTimedPaletteLoop16
RaiseTimedPaletteAtA8:
    rep #$20
    stz.b $00,x
    sep #$20
    stx.b dpQueue1900Cursor
    plx
    rts
RaiseTimedPaletteEnd:
.ENDS

; Subtract 32 to preload the fade with negative channels.
.BANK 63 SLOT 0
.ORG $B4AF
.SECTION "BlackenTimedPalette" FORCE
BlackenTimedPalette:
    phx
    rep #$20
    lda.w wTimedSlotBuffer,x
    sta.b dpTimedData
    sep #$20
    lda (dpTimedData)
    sta.b $92
    rep #$20
    inc.b dpTimedData
    sep #$20
    ldx.b dpQueue1900Cursor
BlackenTimedPaletteLoop16:
    lda (dpTimedData)
    sta.b $00,x
    lda.b #$80
    sta.b $01,x
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    sec
    sbc.b #$20
    sta (dpTimedData)
    sta.b dpTimedRed
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    sec
    sbc.b #$20
    sta (dpTimedData)
    sta.b dpTimedGreen
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda (dpTimedData)
    sec
    sbc.b #$20
    sta (dpTimedData)
    sta.b dpTimedBlue
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.b dpTimedGreen
    bpl BlackenTimedPaletteAt57
    lda.b #$00
BlackenTimedPaletteAt57:
    cmp.b #$20
    bcc BlackenTimedPaletteAt5D
    lda.b #$1F
BlackenTimedPaletteAt5D:
    rep #$20
    and.w #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b dpTimedOutput
    sep #$20
    lda.b dpTimedRed
    bpl BlackenTimedPaletteAt71
    lda.b #$00
BlackenTimedPaletteAt71:
    cmp.b #$20
    bcc BlackenTimedPaletteAt77
    lda.b #$1F
BlackenTimedPaletteAt77:
    ora.b dpTimedOutput
    sta (dpTimedData)
    rep #$20
    inc.b dpTimedData
    sep #$20
    lda.b dpTimedBlue
    bpl BlackenTimedPaletteAt87
    lda.b #$00
BlackenTimedPaletteAt87:
    cmp.b #$20
    bcc BlackenTimedPaletteAt8D
    lda.b #$1F
BlackenTimedPaletteAt8D:
    asl a
    asl a
    ora.b $A0
    sta (dpTimedData)
    rep #$20
    dec.b dpTimedData
    lda (dpTimedData)
    sta.b $02,x
    inc.b dpTimedData
    inc.b dpTimedData
    txa
    clc
    adc.w #$0004
    tax
    sep #$20
    dec.b $92
    beq BlackenTimedPaletteAtAE
    jmp.w BlackenTimedPaletteLoop16
BlackenTimedPaletteAtAE:
    rep #$20
    stz.b $00,x
    sep #$20
    stx.b dpQueue1900Cursor
    plx
    rts
BlackenTimedPaletteEnd:
.ENDS
