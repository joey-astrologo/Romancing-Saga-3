; Command 72. Verify ID, remaining space and a strict
; length bound for the block selected by the effect descriptor.
.BANK 6 SLOT 0
.ORG $0A9D
.SECTION "CheckApuEffect" FORCE
CheckApuEffect:
    sep #$20
    lda.b apuRequest
    beq CheckApuEffectAt0C
    cmp.l $C62A02
    bcc CheckApuEffectAt0F
CheckApuEffectAt0C:
    jmp.w FinishSoundCommand
CheckApuEffectAt0F:
    rep #$20
    lda.b apuCeiling
    sec
    sbc.b apuFree
    inc a
    sta.b apuTemp
    lda.b apuRequest
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l $C62A04,x
    sta.b apuOverrides
    lda.l $C62A02,x
    sta.b apuEffectRecord
    dec a
    sta.b apuSlotIndex
    and.w #$00FF
    sta.b apuToken
    asl a
    clc
    adc.b apuToken
    tax
    sep #$20
    lda.l $C60CE4,x
    sta.b apuSource
    lda.l $C60CE5,x
    sta.b apuSourceHigh
    lda.l $C60CE6,x
    sta.b apuSourceBank
    ldy.b apuSource
    stz.b apuSource
    stz.b apuSourceHigh
    lda [apuSource],y
    sta.b apuRemaining
    xba
    iny
    bne CheckApuEffectAt5E
    inc.b apuSourceBank
CheckApuEffectAt5E:
    lda [apuSource],y
    sta.b apuRemainingHigh
    xba
    iny
    bne CheckApuEffectAt68
    inc.b apuSourceBank
CheckApuEffectAt68:
    rep #$20
    cmp.b apuTemp
    sep #$20
    bcc UploadApuEffect
    jmp.w FinishSoundCommand
CheckApuEffectEnd:
.ENDS

; Send command 05 to the cached free address. Preserve
; the sixteen regular slot records.
.BANK 6 SLOT 0
.ORG $0B10
.SECTION "UploadApuEffect" FORCE
UploadApuEffect:
    lda.b #$FE
    jsr.w BeginApuSession
    sta.b apuToken
UploadApuEffectLoop07:
    lda.b apuFree
    sta.w APUIO2
    lda.b apuFreeHigh
    sta.w APUIO3
    lda.b #$05
    sta.w APUIO1
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b #$05
    cmp.w APUIO1
    beq UploadApuEffectAt29
    jsr.w RetryApuTransfer
    bra UploadApuEffectLoop07
UploadApuEffectAt29:
    ldx.b apuRemaining
    rep #$20
    tya
    clc
    adc.b apuRemaining
    sep #$20
    bcc SendEffectInBank
SendEffectAcrossBank:
    lda [apuSource],y
    sta.w APUIO1
    iny
    bne UploadApuEffectAt3F
    inc.b apuSourceBank
UploadApuEffectAt3F:
    lda [apuSource],y
    sta.w APUIO2
    iny
    bne UploadApuEffectAt49
    inc.b apuSourceBank
UploadApuEffectAt49:
    lda [apuSource],y
    sta.w APUIO3
    iny
    bne UploadApuEffectAt53
    inc.b apuSourceBank
UploadApuEffectAt53:
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    dex
    dex
    dex
    bne SendEffectAcrossBank
    bra SendApuEffectBounds
SendEffectInBank:
    lda [apuSource],y
    sta.w APUIO1
    iny
    lda [apuSource],y
    sta.w APUIO2
    iny
    lda [apuSource],y
    sta.w APUIO3
    iny
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    dex
    dex
    dex
    bne SendEffectInBank
UploadApuEffectEnd:
.ENDS

; Write the free address and its adjusted value to 20C0.
.BANK 6 SLOT 0
.ORG $0B8F
.SECTION "SendApuEffectBounds" FORCE
SendApuEffectBounds:
    lda.b #$C0
    sta.w APUIO2
    lda.b #$20
    sta.w APUIO3
    lda.b #$06
    sta.w APUIO1
    lda.b #$E0
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b #$06
    cmp.w APUIO1
    beq SendApuEffectBoundsAt22
    jsr.w RetryApuTransfer
    bra SendApuEffectBounds
SendApuEffectBoundsAt22:
    rep #$20
    lda.b apuSlotIndex
    and.w #$00FF
    asl a
    sta.b apuSlotIndex
    tax
    sep #$20
    lda.b apuFree
    sta.w APUIO2
    lda.b apuFreeHigh
    sta.w APUIO3
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.l $C60DDA,x
    clc
    adc.b apuFree
    sta.w APUIO2
    lda.l $C60DDB,x
    adc.b apuFreeHigh
    sta.w APUIO3
    lda.b apuToken
    jsr.w ExchangeApuToken
SendApuEffectBoundsEnd:
.ENDS

; Write one attribute word at 21E0. A nonzero override
; replaces the low five bits of its high byte.
.BANK 6 SLOT 0
.ORG $0BE7
.SECTION "SetApuEffectFlags" FORCE
SetApuEffectFlags:
    lda.b #$E0
    sta.w APUIO2
    lda.b #$21
    sta.w APUIO3
    lda.b #$06
    sta.w APUIO1
    lda.b #$E0
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b #$06
    cmp.w APUIO1
    beq SetApuEffectFlagsAt22
    jsr.w RetryApuTransfer
    bra SetApuEffectFlags
SetApuEffectFlagsAt22:
    lda.l $C60F22,x
    sta.w APUIO2
    lda.b apuOverrides
    beq SetApuEffectFlagsAt3B
    and.b #$1F
    sta.b apuTemp
    lda.l $C60F23,x
    and.b #$E0
    ora.b apuTemp
    bra SetApuEffectFlagsAt3F
SetApuEffectFlagsAt3B:
    lda.l $C60F23,x
SetApuEffectFlagsAt3F:
    sta.w APUIO3
    lda.b apuToken
    jsr.w ExchangeApuToken
SetApuEffectFlagsEnd:
.ENDS

; Transfer a second word at 2160.
.BANK 6 SLOT 0
.ORG $0C2E
.SECTION "SendApuEffectAttribute" FORCE
SendApuEffectAttribute:
    lda.b #$60
    sta.w APUIO2
    lda.b #$21
    sta.w APUIO3
    lda.b #$06
    sta.w APUIO1
    lda.b #$E0
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b #$06
    cmp.w APUIO1
    beq SendApuEffectAttributeAt22
    jsr.w RetryApuTransfer
    bra SendApuEffectAttribute
SendApuEffectAttributeAt22:
    lda.l $C60E7E,x
    sta.w APUIO2
    lda.l $C60E7F,x
    sta.w APUIO3
    lda.b apuToken
    jsr.w ExchangeApuToken
SendApuEffectAttributeEnd:
.ENDS

; Finish with the four-byte descriptor at F1F0.
.BANK 6 SLOT 0
.ORG $0C63
.SECTION "SendApuEffectDescriptor" FORCE
SendApuEffectDescriptor:
    lda.b #$F0
    sta.w APUIO2
    lda.b #$F1
    sta.w APUIO3
    lda.b #$06
    sta.w APUIO1
    lda.b #$E0
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b #$06
    cmp.w APUIO1
    beq SendApuEffectDescriptorAt22
    jsr.w RetryApuTransfer
    bra SendApuEffectDescriptor
SendApuEffectDescriptorAt22:
    lda.b apuEffectRecord
    sta.w APUIO2
    lda.b $09
    sta.w APUIO3
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b apuOverrides
    sta.w APUIO2
    lda.b $0B
    sta.w APUIO3
    lda.b apuToken
    jsr.w ExchangeApuToken
    jsr.w EndApuSession
    jmp.w FinishSoundCommand
SendApuEffectDescriptorEnd:
.ENDS

; Clear the sixteen cached IDs, sizes and following
; addresses. Retain slot zero's start as free space.
.BANK 6 SLOT 0
.ORG $0CAB
.SECTION "InvalidateApuCache" FORCE
InvalidateApuCache:
    rep #$20
    lda.w #$0000
    ldx.w #$0020
InvalidateApuCacheLoop08:
    sta.b apuSlotID-2,x
    sta.b apuSlotBytes-2,x
    sta.b apuSlotAddress,x
    dex
    dex
    bne InvalidateApuCacheLoop08
    lda.b apuSlotAddress
    sta.b apuFree
    rts
InvalidateApuCacheEnd:
.ENDS

; Return with the current slot list unchanged.
.BANK 6 SLOT 0
.ORG $0CC2
.SECTION "RetainApuCache" FORCE
RetainApuCache:
    rts
RetainApuCacheEnd:
.ENDS
