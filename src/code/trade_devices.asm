; D=2100. Force blank, clear BG and window state, write both scroll latches
; and set Mode 7 center and matrix. Enter with byte indices.
.BANK 4 SLOT 0
.ORG $3236
.SECTION "ResetTradeDisplay" FORCE
ResetTradeDisplay:
    rep #$EB
    lda.w #$2100
    tcd
    ldx.b #$80
    stx.b $00
    ldx.b #$00
    stx.b $01
    stz.b $02
    stz.b $05
    stz.b $07
    stz.b $09
    stz.b $0B
    stx.b $0D
    stx.b $0D
    stx.b $0E
    stx.b $0E
    stx.b $0F
    stx.b $0F
    stx.b $10
    stx.b $10
    stx.b $11
    stx.b $11
    stx.b $12
    stx.b $12
    stx.b $13
    stx.b $13
    stx.b $14
    stx.b $14
    ldx.b #$80
    stx.b $15
    stz.b $16
    ldx.b #$00
    stx.b $1A
    ldx.b #$01
    stx.b $1B
    stx.b $1B
    stx.b $1E
    stx.b $1E
    ldx.b #$00
    stx.b $1C
    stx.b $1C
    stx.b $1D
    stx.b $1D
    ldx.b #$80
    stx.b $1F
    stx.b $1F
    stx.b $20
    stx.b $20
    ldx.b #$00
    stx.b $21
    stx.b $23
    stx.b $24
    stx.b $25
    stz.b $26
    stz.b $28
    stz.b $2A
    stz.b $2C
    stz.b $2E
    ldx.b #$30
    stx.b $30
    ldx.b #$00
    stx.b $31
    ldx.b #$E0
    stx.b $32
    ldx.b #$00
    stx.b $33
ResetTradeDisplayEnd:
.ENDS

; D=4200. Disable DMA and HDMA and request fast ROM.
.BANK 4 SLOT 0
.ORG $32BA
.SECTION "ResetTradeDma" FORCE
ResetTradeDma:
    lda.w #$4200
    tcd
    ldx.b #$FF
    stx.b $01
    stz.b $07
    stz.b $09
    ldx.b #$00
    stx.b $0B
    stx.b $0C
    ldx.b #$01
    stx.b $0D
ResetTradeDmaEnd:
.ENDS

; Install D=0A00. Seed from F30A, clear transfers, scrolls and text work.
.BANK 4 SLOT 0
.ORG $32D0
.SECTION "ResetTradeWork" FORCE
ResetTradeWork:
    lda.w #$0A00
    tcd
    ldx.b #$00
    stx.b $94
    stx.b tradeDone
    stx.b tradeHdma
    stx.b tradeRepeatTimer
    stx.b tradeUpdate
    stx.b tradeTransfer
    stx.b $A3
    lda.w $F30A
    sta.b tradeSeedLo
    lda.w $F30C
    sta.b tradeSeedHi
    stz.b tradeTextReserved
    stz.b tradePixelLayout
    stz.b tradeGlyphLayout
    stz.b tradeTextStyle
    stz.b tradeLayer1X
    stz.b tradeLayer1Y
    stz.b tradeLayer2X
    stz.b tradeLayer2Y
    stz.b tradeLayer3X
    stz.b tradeLayer3Y
    stx.w $AB09
    stx.w $AB0A
    stx.w $AB0B
    sep #$30
    rts
ResetTradeWorkEnd:
.ENDS

; Initialize 128 OAM pairs with Y=E0 and high table with 55.
.BANK 4 SLOT 0
.ORG $330E
.SECTION "HideTradeSprites" FORCE
HideTradeSprites:
    rep #$30
    lda.w #$E080
    ldx.w #$0200
HideTradeSpritesLoop08:
    dex
    dex
    dex
    dex
    sta.w wTradeOam,x
    bne HideTradeSpritesLoop08
    lda.w #$5555
    ldx.w #$0020
HideTradeSpritesLoop17:
    dex
    dex
    sta.w wTradeOamHigh,x
    bne HideTradeSpritesLoop17
    sep #$30
    rts
HideTradeSpritesEnd:
.ENDS

; Save D. DMA7 mode 2 sends 512 bytes from 7E:1400 to CGDATA.
; Clear pending bit 7 after restoring D.
.BANK 4 SLOT 0
.ORG $332F
.SECTION "SendTradePalette" FORCE
SendTradePalette:
    phd
    stz.w CGADD
    rep #$20
    lda.w #$4300
    tcd
    ldx.b #$02
    stx.b $70
    ldx.b #$22
    stx.b $71
    lda.w #$1400
    sta.b $72
    ldx.b #$7E
    stx.b $74
    lda.w #$0200
    sta.b $75
    ldx.b #$80
    stx.w MDMAEN
    sep #$20
    pld
    lda.b #$80
    trb.b c4PendingTasks
    rts
SendTradePaletteEnd:
.ENDS

; Transfer both OAM tables, 544 bytes from 7E:1800.
.BANK 4 SLOT 0
.ORG $335C
.SECTION "SendTradeOam" FORCE
SendTradeOam:
    phd
    rep #$20
    stz.w OAMADDL
    lda.w #$4300
    tcd
    ldx.b #$02
    stx.b $70
    ldx.b #$04
    stx.b $71
    lda.w #$1800
    sta.b $72
    ldx.b #$7E
    stx.b $74
    lda.w #$0220
    sta.b $75
    ldx.b #$80
    stx.w MDMAEN
    sep #$20
    pld
    rts
SendTradeOamEnd:
.ENDS

; Alternate size 0203 includes the first three high bytes.
.BANK 4 SLOT 0
.ORG $3385
.SECTION "SendTradeShortOam" FORCE
SendTradeShortOam:
    phd
    rep #$20
    stz.w OAMADDL
    lda.w #$4300
    tcd
    ldx.b #$02
    stx.b $70
    ldx.b #$04
    stx.b $71
    lda.w #$1800
    sta.b $72
    ldx.b #$7E
    stx.b $74
    lda.w #$0203
    sta.b $75
    ldx.b #$80
    stx.w MDMAEN
    sep #$20
    pld
    rts
SendTradeShortOamEnd:
.ENDS

; Write paired offsets for BG1..3, then commit the HDMA mask.
.BANK 4 SLOT 0
.ORG $33AE
.SECTION "SendTradeScroll" FORCE
SendTradeScroll:
    lda.b tradeLayer1X
    sta.w BG1HOFS
    lda.b $97
    sta.w BG1HOFS
    lda.b tradeLayer1Y
    sta.w BG1VOFS
    lda.b $99
    sta.w BG1VOFS
    lda.b tradeLayer2X
    sta.w BG2HOFS
    lda.b $9B
    sta.w BG2HOFS
    lda.b tradeLayer2Y
    sta.w BG2VOFS
    lda.b $9D
    sta.w BG2VOFS
    lda.b tradeLayer3X
    sta.w BG3HOFS
    lda.b $9F
    sta.w BG3HOFS
    lda.b tradeLayer3Y
    sta.w BG3VOFS
    lda.b $A1
    sta.w BG3VOFS
    lda.b tradeHdma
    sta.w HDMAEN
    rts
SendTradeScrollEnd:
.ENDS

; Wait for automatic input. Edges reset speed and start the initial delay.
; Otherwise increase speed up to its cap. AC receives all held buttons on an edge or repeat.
.BANK 4 SLOT 0
.ORG $33F0
.SECTION "ReadTradeButtons" FORCE
ReadTradeButtons:
    lda.b #$01
ReadTradeButtonsLoop02:
    and.w HVBJOY
    bne ReadTradeButtonsLoop02
    rep #$30
    stz.b tradeRepeat
    lda.w JOY1L
    and.w #$FFF0
    tax
    eor.b c4Controller
    stx.b c4Controller
    and.b c4Controller
    sta.b tradePressed
    sep #$10
    beq ReadTradeButtonsAt27
    lda.w #$0100
    sta.b tradeSpeed
    ldx.b tradeInitialDelay
    bra ReadTradeButtonsAt3B
ReadTradeButtonsAt27:
    clc
    lda.b tradeAcceleration
    adc.b tradeSpeed
    cmp.b tradeMaxSpeed
    bcc ReadTradeButtonsAt32
    lda.b tradeMaxSpeed
ReadTradeButtonsAt32:
    sta.b tradeSpeed
    ldx.b tradeRepeatTimer
    dex
    bne ReadTradeButtonsAt3F
    ldx.b tradeNextDelay
ReadTradeButtonsAt3B:
    lda.b c4Controller
    sta.b tradeRepeat
ReadTradeButtonsAt3F:
    stx.b tradeRepeatTimer
    lda.b tradeRepeat
    sta.b tradeButtons
    sep #$30
    rts
ReadTradeButtonsEnd:
.ENDS

; Consume the transfer type. Use channel 7 and at most 4096 bytes.
; Reset VMAIN after either direction.
.BANK 4 SLOT 0
.ORG $3438
.SECTION "RunTradeDma" FORCE
RunTradeDma:
    lda.b tradeTransfer
    beq RunTradeDmaAt35
    asl a
    tax
    stz.b tradeTransfer
    rep #$20
    lda.b tradeSource
    sta.w A1TL7
    ldy.b #$7E
    sty.w A1B7
    lda.b tradeDestination
    sta.w VMADDL
    lda.b tradeLength
    beq RunTradeDmaAt35
    cmp.w #$1000
    bcc RunTradeDmaAt25
    lda.w #$1000
RunTradeDmaAt25:
    sta.w DASL7
    jsr (TradeDmaModes,x)
    ldx.b #$80
    stx.w MDMAEN
    ldx.b #$80
    stx.w VMAIN
RunTradeDmaAt35:
    sep #$20
    rts
RunTradeDmaEnd:
.ENDS
