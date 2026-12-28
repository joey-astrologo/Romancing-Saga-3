; 14. Set angle, radius and origin relative to the actor.
.BANK 3 SLOT 0
.ORG $CE04
.SECTION "BeginCaptionOrbit" FORCE
BeginCaptionOrbit:
    ldx.w wCaptionX,y
    stx.b $2C
    ldx.w wCaptionY,y
    stx.b $2E
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    tay
    lda.l CaptionBank+6,x
    clc
    adc.b $2C
    sta.w wCaptionOriginX,y
    lda.l CaptionBank+3,x
    sta.w wCaptionAngle,y
    lda.l CaptionBank+8,x
    clc
    adc.b $2E
    sta.w wCaptionOriginY,y
    sep #$20
    lda.l CaptionBank+5,x
    sta.w wCaptionRadius,y
    lda.b #$00
    sta.w $BF5C,y
    lda.l CaptionBank+10,x
    sta.w $BF65,y
    rts
BeginCaptionOrbitEnd:
.ENDS

; 15. Advance the angle modulo 512, add the radius and X/Y deltas.
.BANK 3 SLOT 0
.ORG $CE48
.SECTION "MoveCaptionOrbit" FORCE
MoveCaptionOrbit:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    tay
    lda.l CaptionBank+3,x
    clc
    adc.w wCaptionAngle,y
    cmp.w #$0200
    bcc MoveCaptionOrbitAt25
    bit.w #$8000
    beq MoveCaptionOrbitAt21
    clc
    adc.w #$0200
    bra MoveCaptionOrbitAt25
MoveCaptionOrbitAt21:
    sec
    sbc.w #$0200
MoveCaptionOrbitAt25:
    sta.w wCaptionAngle,y
    lda.l CaptionBank+5,x
    clc
    adc.w wCaptionRadius,y
    sta.w wCaptionRadius,y
    lda.l CaptionBank+7,x
    clc
    adc.w wCaptionOriginX,y
    sta.w wCaptionOriginX,y
    lda.l CaptionBank+9,x
    clc
    adc.w wCaptionOriginY,y
    sta.w wCaptionOriginY,y
    sep #$20
    rts
MoveCaptionOrbitEnd:
.ENDS

; 15. Subtract angle and X/Y deltas. Radius still uses addition.
.BANK 3 SLOT 0
.ORG $CE94
.SECTION "ReverseCaptionOrbit" FORCE
ReverseCaptionOrbit:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+1,x
    tay
    lda.w #$0000
    sec
    sbc.l CaptionBank+3,x
    clc
    adc.w wCaptionAngle,y
    cmp.w #$0200
    bcc ReverseCaptionOrbitAt29
    bit.w #$8000
    beq ReverseCaptionOrbitAt25
    clc
    adc.w #$0200
    bra ReverseCaptionOrbitAt29
ReverseCaptionOrbitAt25:
    sec
    sbc.w #$0200
ReverseCaptionOrbitAt29:
    sta.w wCaptionAngle,y
    lda.l CaptionBank+5,x
    clc
    adc.w wCaptionRadius,y
    sta.w wCaptionRadius,y
    lda.w #$0000
    sec
    sbc.l CaptionBank+7,x
    clc
    adc.w wCaptionOriginX,y
    sta.w wCaptionOriginX,y
    lda.w #$0000
    sec
    sbc.l CaptionBank+9,x
    clc
    adc.w wCaptionOriginY,y
    sta.w wCaptionOriginY,y
    sep #$20
    rts
ReverseCaptionOrbitEnd:
.ENDS

; 16. Write three absolute shadow bytes at 0019.
.BANK 3 SLOT 0
.ORG $CEEC
.SECTION "SetCaptionColors" FORCE
SetCaptionColors:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.w $0019
    lda.l CaptionBank+2,x
    sta.w $001A
    lda.l CaptionBank+3,x
    sta.w $001B
    rts
SetCaptionColorsEnd:
.ENDS

; 17. Copy the next two bytes to 0020.
.BANK 3 SLOT 0
.ORG $CF04
.SECTION "SetCaptionPair20" FORCE
SetCaptionPair20:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.w $0020
    lda.l CaptionBank+2,x
    sta.w $0021
    rts
SetCaptionPair20End:
.ENDS

; 18. Copy the next two bytes to 0022.
.BANK 3 SLOT 0
.ORG $CF15
.SECTION "SetCaptionPair22" FORCE
SetCaptionPair22:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.w $0022
    lda.l CaptionBank+2,x
    sta.w $0023
    rts
SetCaptionPair22End:
.ENDS

; 19. Copy the next two bytes to 0024.
.BANK 3 SLOT 0
.ORG $CF26
.SECTION "SetCaptionPair24" FORCE
SetCaptionPair24:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.w $0024
    lda.l CaptionBank+2,x
    sta.w $0025
    rts
SetCaptionPair24End:
.ENDS

; 1A. Copy the next two bytes to 0026.
.BANK 3 SLOT 0
.ORG $CF37
.SECTION "SetCaptionPair26" FORCE
SetCaptionPair26:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.w $0026
    lda.l CaptionBank+2,x
    sta.w $0027
    rts
SetCaptionPair26End:
.ENDS

; 1B. Copy the next byte to 0028.
.BANK 3 SLOT 0
.ORG $CF48
.SECTION "SetCaptionByte28" FORCE
SetCaptionByte28:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    sta.w $0028
    rts
SetCaptionByte28End:
.ENDS

; 1C. Update both buffers at a byte offset and flag a transfer.
.BANK 3 SLOT 0
.ORG $CF52
.SECTION "SetCaptionPaletteWord" FORCE
SetCaptionPaletteWord:
    ldx.b captionCursor
    rep #$20
    lda.l CaptionBank+3,x
    pha
    lda.l CaptionBank+1,x
    tax
    pla
    sta.w $39FD,x
    sta.w $35FD,x
    sep #$20
    inc.b $66
    rts
SetCaptionPaletteWordEnd:
.ENDS

; 1D. Set indirect channels one and two, two 112-line spans
; per table. Read both register destinations from the script.
.BANK 3 SLOT 0
.ORG $CF6C
.SECTION "PrepareCaptionHdma" FORCE
PrepareCaptionHdma:
    ldx.b captionCursor
    lda.b #$41
    sta.l DMAP1
    sta.l DMAP2
    lda.l CaptionBank+1,x
    sta.l BBAD1
    lda.l CaptionBank+2,x
    sta.l BBAD2
    rep #$20
    lda.w #$0E78
    sta.l A1TL1
    lda.w #$0ECD
    sta.w $0E79
    lda.w #$0FAD
    sta.w $0E7C
    lda.w #$108D
    sta.l A1TL2
    lda.w #$10E2
    sta.w $108E
    lda.w #$11C2
    sta.w $1091
    lda.w #$7F80
    sta.w $001C
    sta.w $001E
    sep #$20
    lda.b #$7F
    sta.l A1B1
    sta.l DASB1
    sta.l A1B2
    sta.l DASB2
    lda.b #$F0
    sta.w $0E78
    sta.w $108D
    lda.b #$F0
    sta.w $0E7B
    sta.w $1090
    stz.w $0E7E
    stz.w $1093
    rts
PrepareCaptionHdmaEnd:
.ENDS

; 1E. Invoke the 2EFA service.
.BANK 3 SLOT 0
.ORG $CFE4
.SECTION "StartCaptionEffectA" FORCE
StartCaptionEffectA:
    jsr.w DrawArmyTriangle
    rts
StartCaptionEffectAEnd:
.ENDS

; 1F. First entry to the 2FF6 service.
.BANK 3 SLOT 0
.ORG $CFE8
.SECTION "StartCaptionEffectB" FORCE
StartCaptionEffectB:
    jsr.w DrawOtherArmyTriangle
    rts
StartCaptionEffectBEnd:
.ENDS

; 20. Second entry to the 2FF6 service.
.BANK 3 SLOT 0
.ORG $CFEC
.SECTION "StartCaptionEffectC" FORCE
StartCaptionEffectC:
    jsr.w DrawOtherArmyTriangle
    rts
StartCaptionEffectCEnd:
.ENDS

; 21. Third entry to the 2FF6 service.
.BANK 3 SLOT 0
.ORG $CFF0
.SECTION "StartCaptionEffectD" FORCE
StartCaptionEffectD:
    jsr.w DrawOtherArmyTriangle
    rts
StartCaptionEffectDEnd:
.ENDS

; 22. First entry to the 30EE service.
.BANK 3 SLOT 0
.ORG $CFF4
.SECTION "StartCaptionEffectE" FORCE
StartCaptionEffectE:
    jsr.w FillArmyWords
    rts
StartCaptionEffectEEnd:
.ENDS

; 23. Second entry to the 30EE service.
.BANK 3 SLOT 0
.ORG $CFF8
.SECTION "StartCaptionEffectF" FORCE
StartCaptionEffectF:
    jsr.w FillArmyWords
    rts
StartCaptionEffectFEnd:
.ENDS

; 24. Set bits in the layer and mode shadows.
.BANK 3 SLOT 0
.ORG $CFFC
.SECTION "EnableCaptionLayers" FORCE
EnableCaptionLayers:
    ldx.b captionCursor
    lda.l CaptionBank+1,x
    tsb.w $0042
    lda.l CaptionBank+2,x
    tsb.b $AA
    rts
EnableCaptionLayersEnd:
.ENDS

; 25. Party column leaves the buffers alone.
.BANK 3 SLOT 0
.ORG $D00C
.SECTION "IgnoreCaptionSwap" FORCE
IgnoreCaptionSwap:
    rts
IgnoreCaptionSwapEnd:
.ENDS

; 25. Exchange the two 16-byte halves in each of two regions.
.BANK 3 SLOT 0
.ORG $D00D
.SECTION "SwapCaptionSides" FORCE
SwapCaptionSides:
    ldx.w #$0000
SwapCaptionSidesLoop03:
    lda.w $BF69,x
    pha
    lda.w $BF79,x
    sta.w $BF69,x
    pla
    sta.w $BF79,x
    lda.w $BFA9,x
    pha
    lda.w $BFB9,x
    sta.w $BFA9,x
    pla
    sta.w $BFB9,x
    inx
    cpx.w #$0010
    bcc SwapCaptionSidesLoop03
    rts
SwapCaptionSidesEnd:
.ENDS
