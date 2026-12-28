; Transfer from 7E at source plus cursor to VRAM destination plus cursor.
; Single planes use up to 1000 hex per call. X keeps the mode if more remain.
.BANK 4 SLOT 0
.ORG $371D
.SECTION "UpdateTradePlane" FORCE
UpdateTradePlane:
    ldx.b tradeUpdate
    beq SendTradeLowPlaneAt10
    rep #$21
    lda.b tradePlaneOffset
    adc.b tradePlaneSource
    sta.w A1TL7
    sta.b $70
    lda.b tradePlaneOffset
    clc
    adc.b tradePlaneDest
    sta.w VMADDL
    sta.b $72
    ldx.b #$00
    sec
    lda.b tradePlaneLimit
    sbc.b tradePlaneOffset
    beq SendTradeLowPlaneAt10
    ldx.b tradeUpdate
    cpx.b #$03
    beq SendTradeBothPlanes
    ldx.b #$00
    cmp.w #$1000
    bcc UpdateTradePlaneAt34
    lda.w #$1000
    ldx.b tradeUpdate
UpdateTradePlaneAt34:
    sta.w DASL7
    clc
    adc.b tradePlaneOffset
    sta.b tradePlaneOffset
    sep #$30
    lda.b tradeUpdate
    dec a
    bne SendTradeHighPlane
UpdateTradePlaneEnd:
.ENDS

; Increment on low writes and restore increment on high afterward.
.BANK 4 SLOT 0
.ORG $3760
.SECTION "SendTradeLowPlane" FORCE
SendTradeLowPlane:
    stz.w VMAIN
    lda.b #$18
    sta.w BBAD7
    jsr.w StartTradePlaneDma
    lda.b #$80
    sta.w VMAIN
SendTradeLowPlaneAt10:
    sep #$30
    stx.b tradeUpdate
    rts
SendTradeLowPlaneEnd:
.ENDS

; Use the high port and finish through the common cursor check.
.BANK 4 SLOT 0
.ORG $3775
.SECTION "SendTradeHighPlane" FORCE
SendTradeHighPlane:
    lda.b #$19
    sta.w BBAD7
    jsr.w StartTradePlaneDma
    bra SendTradeLowPlaneAt10
SendTradeHighPlaneEnd:
.ENDS

; Limit to 0800 hex per plane. Restore channel source, destination and
; length between passes to replicate each byte into both halves.
.BANK 4 SLOT 0
.ORG $377F
.SECTION "SendTradeBothPlanes" FORCE
SendTradeBothPlanes:
    ldx.b #$00
    cmp.w #$0800
    bcc SendTradeBothPlanesAt0C
    lda.w #$0800
    ldx.b tradeUpdate
SendTradeBothPlanesAt0C:
    sta.w DASL7
    sta.b $74
    clc
    adc.b tradePlaneOffset
    sta.b tradePlaneOffset
    sep #$20
    jsr.w SendTradeLowPlane
    rep #$20
    lda.b $70
    sta.w A1TL7
    lda.b $72
    sta.w VMADDL
    lda.b $74
    sta.w DASL7
    sep #$20
    bra SendTradeHighPlane
SendTradeBothPlanesEnd:
.ENDS

; Start channel 7 in mode zero, source bank 7E.
.BANK 4 SLOT 0
.ORG $37AF
.SECTION "StartTradePlaneDma" FORCE
StartTradePlaneDma:
    lda.b #$7E
    sta.w A1B7
    lda.b #$00
    sta.w DMAP7
    lda.b #$80
    sta.w MDMAEN
    rts
StartTradePlaneDmaEnd:
.ENDS

; Run with DB zero until no transfer remains. Restore bank and flags.
.BANK 4 SLOT 0
.ORG $37BF
.SECTION "DrainTradePlanes" FORCE
DrainTradePlanes:
    php
    phb
    sep #$30
    lda.b #$00
    pha
    plb
DrainTradePlanesLoop08:
    jsr.w UpdateTradePlane
    lda.b tradeUpdate
    bne DrainTradePlanesLoop08
    plb
    plp
    rts
DrainTradePlanesEnd:
.ENDS
