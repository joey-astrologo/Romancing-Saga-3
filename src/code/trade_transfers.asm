; Increment after low writes. Select VMDATAL.
.BANK 4 SLOT 0
.ORG $3480
.SECTION "TradeWriteVramLow" FORCE
TradeWriteVramLow:
    ldx.b #$00
    stx.w VMAIN
    ldx.b #$00
    stx.w DMAP7
    ldx.b #$18
    stx.w BBAD7
    rts
TradeWriteVramLowEnd:
.ENDS

; Select VMDATAH only.
.BANK 4 SLOT 0
.ORG $3490
.SECTION "TradeWriteVramHigh" FORCE
TradeWriteVramHigh:
    ldx.b #$00
    stx.w DMAP7
    ldx.b #$19
    stx.w BBAD7
    rts
TradeWriteVramHighEnd:
.ENDS

; Alternate between VMDATAL and VMDATAH.
.BANK 4 SLOT 0
.ORG $349B
.SECTION "TradeWriteVramPair" FORCE
TradeWriteVramPair:
    ldx.b #$01
    stx.w DMAP7
    ldx.b #$18
    stx.w BBAD7
    rts
TradeWriteVramPairEnd:
.ENDS

; Increment on low reads. Prime the read buffer.
.BANK 4 SLOT 0
.ORG $34A6
.SECTION "TradeReadVramLow" FORCE
TradeReadVramLow:
    ldx.b #$00
    stx.w VMAIN
    ldx.w RDVRAML
    ldx.b #$80
    stx.w DMAP7
    ldx.b #$39
    stx.w BBAD7
    rts
TradeReadVramLowEnd:
.ENDS

; Prime and read high bytes only.
.BANK 4 SLOT 0
.ORG $34B9
.SECTION "TradeReadVramHigh" FORCE
TradeReadVramHigh:
    ldx.w RDVRAMH
    ldx.b #$80
    stx.w DMAP7
    ldx.b #$3A
    stx.w BBAD7
    rts
TradeReadVramHighEnd:
.ENDS

; Prime and alternate both ports.
.BANK 4 SLOT 0
.ORG $34C7
.SECTION "TradeReadVramPair" FORCE
TradeReadVramPair:
    ldx.w RDVRAMH
    ldx.b #$81
    stx.w DMAP7
    ldx.b #$39
    stx.w BBAD7
    rts
TradeReadVramPairEnd:
.ENDS

; Fill 224 line words with the origin and patch a possible wrap boundary.
.BANK 4 SLOT 0
.ORG $34D5
.SECTION "InitTradeScroll" FORCE
InitTradeScroll:
    rep #$31
    lda.b tradeScrollOrigin
    sta.w $A000
    lda.w #$01BD
    ldx.w #$A000
    ldy.w #$A002
    mvn $7E,$7E
    lda.b tradeScrollRange
    and.w #$00FF
    beq InitTradeScrollAt2A
    adc.w #$FFF0
    asl a
    adc.b tradeScrollTable
    tax
    lda.b tradeScrollOrigin
    clc
    adc.w #$0010
    sta.w $0000,x
InitTradeScrollAt2A:
    sep #$30
    stz.b tradeScrollY
    stz.b tradeScrollStep
    rts
InitTradeScrollEnd:
.ENDS

; Move within the circular range until a 16-pixel boundary. Rebuild the
; line table in up to two runs and position thirty OAM entries.
.BANK 4 SLOT 0
.ORG $3506
.SECTION "StepTradeScroll" FORCE
StepTradeScroll:
    phb
    lda.b #$7E
    pha
    plb
    lda.b tradeScrollStep
    bmi StepTradeScrollAt19
    bne StepTradeScrollAt0E
    brl StepTradeScrollAt9C
StepTradeScrollAt0E:
    clc
    adc.b tradeScrollY
    cmp.b tradeScrollRange
    bcc StepTradeScrollAt17
    sbc.b tradeScrollRange
StepTradeScrollAt17:
    bra StepTradeScrollAt20
StepTradeScrollAt19:
    clc
    adc.b tradeScrollY
    bcs StepTradeScrollAt20
    adc.b tradeScrollRange
StepTradeScrollAt20:
    sta.b tradeScrollY
    bit.b #$0F
    bne StepTradeScrollAt28
    stz.b tradeScrollStep
StepTradeScrollAt28:
    cmp.b #$10
    bcc StepTradeScrollAt32
    lda.b tradeScrollRange
    sbc.b tradeScrollY
    bra StepTradeScrollAt37
StepTradeScrollAt32:
    sec
    lda.b tradeScrollRange
    sbc.b #$10
StepTradeScrollAt37:
    sta.b $70
    rep #$31
    lda.b tradeScrollY
    and.w #$00FF
    adc.b tradeScrollOrigin
    sta.b $71
    ldx.b tradeScrollTable
    txy
    iny
    iny
    sta.w $0000,x
    lda.b $70
    and.w #$00FF
    asl a
    sec
    sbc.w #$0003
    bcc StepTradeScrollAt5B
    mvn $7E,$7E
StepTradeScrollAt5B:
    lda.b tradeScrollY
    and.w #$00FF
    asl a
    sec
    sbc.w #$0023
    bcc StepTradeScrollAt80
    beq StepTradeScrollAt80
    pha
    lda.b tradeScrollRange
    and.w #$00FF
    eor.w #$FFFF
    inc a
    clc
    adc.b $71
    sta.w $0000,y
    pla
    tyx
    iny
    iny
    mvn $7E,$7E
StepTradeScrollAt80:
    sep #$30
    ldx.b #$00
StepTradeScrollLoop84:
    sec
    lda.l ReportSprites+17,x
    sbc.b tradeScrollY
    cmp.b #$70
    bcs StepTradeScrollAt91
    adc.b tradeScrollRange
StepTradeScrollAt91:
    sta.w wTradeListOamY,x
    inx
    inx
    inx
    inx
    cpx.b #$78
    bne StepTradeScrollLoop84
StepTradeScrollAt9C:
    plb
    rts
StepTradeScrollEnd:
.ENDS

; DMA7 mode 1 with a fixed source C4:X, Y VRAM word and A length.
.BANK 4 SLOT 0
.ORG $35A4
.SECTION "FillTradeVram" FORCE
FillTradeVram:
    phd
    pha
    tya
    sta.l VMADDL
    lda.w #$4300
    tcd
    pla
    sta.b $75
    stx.b $72
    sep #$20
    lda.b #$09
    sta.b $70
    lda.b #$18
    sta.b $71
    lda.b #$C4
    sta.b $74
    lda.b #$80
    sta.l MDMAEN
    rep #$30
    pld
    rts
FillTradeVramEnd:
.ENDS

; DMA7 mode 1 with incrementing DB:X, Y VRAM word and A length.
.BANK 4 SLOT 0
.ORG $35CC
.SECTION "CopyTradeVram" FORCE
CopyTradeVram:
    phd
    pha
    tya
    sta.l VMADDL
    lda.w #$4300
    tcd
    pla
    sta.b $75
    stx.b $72
    sep #$20
    phb
    pla
    sta.b $74
    lda.b #$01
    sta.b $70
    lda.b #$18
    sta.b $71
    lda.b #$80
    sta.l MDMAEN
    rep #$30
    pld
    rts
CopyTradeVramEnd:
.ENDS

; DMA7 mode 0 from a fixed C4:X through WMDATA to DB:Y.
.BANK 4 SLOT 0
.ORG $35F4
.SECTION "FillTradeRam" FORCE
FillTradeRam:
    phd
    pha
    tya
    sta.l $002181
    lda.w #$4300
    tcd
    pla
    sta.b $75
    stx.b $72
    sep #$20
    phb
    pla
    sta.l $002183
    lda.b #$08
    sta.b $70
    lda.b #$80
    sta.b $71
    lda.b #$C4
    sta.b $74
    lda.b #$80
    sta.l MDMAEN
    rep #$30
    pld
    rts
FillTradeRamEnd:
.ENDS
