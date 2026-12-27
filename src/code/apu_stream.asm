; Use the saved slot index to read a one-based ID.
; Send the two-byte destination and command 03. Update
; size and next address before sending length bytes.
.BANK 6 SLOT 0
.ORG $0659
.SECTION "UploadApuSlot" FORCE
UploadApuSlot:
    php
UploadApuSlotLoop01:
    rep #$20
    ldx.b apuSlotIndex
    lda.b apuSlotID,x
    dec a
    sta.b apuTemp
    asl a
    clc
    adc.b apuTemp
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
    ldx.b apuSlotIndex
    lda.b apuSlotAddress,x
    sta.w APUIO2
    lda.b apuSlotAddressHigh,x
    sta.w APUIO3
    lda.b #$03
    sta.w APUIO1
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b #$03
    cmp.w APUIO1
    beq UploadApuSlotAt4D
    jsr.w RetryApuTransfer
    bra UploadApuSlotLoop01
UploadApuSlotAt4D:
    lda [apuSource],y
    sta.b apuRemaining
    sta.b apuSlotBytes,x
    clc
    adc.b apuSlotAddress,x
    sta.b apuSlotLimit,x
    iny
    bne UploadApuSlotAt5D
    inc.b apuSourceBank
UploadApuSlotAt5D:
    lda [apuSource],y
    sta.b apuRemainingHigh
    sta.b apuSlotBytesHigh,x
    adc.b apuSlotAddressHigh,x
    sta.b apuSlotLimitHigh,x
    iny
    bne UploadApuSlotAt6C
    inc.b apuSourceBank
UploadApuSlotAt6C:
    ldx.b apuRemaining
    rep #$20
    tya
    clc
    adc.b apuRemaining
    sep #$20
    bcc UploadApuSlotInBank
UploadApuSlotAcrossBank:
    lda [apuSource],y
    sta.w APUIO1
    iny
    bne UploadApuSlotAt82
    inc.b apuSourceBank
UploadApuSlotAt82:
    lda [apuSource],y
    sta.w APUIO2
    iny
    bne UploadApuSlotAt8C
    inc.b apuSourceBank
UploadApuSlotAt8C:
    lda [apuSource],y
    sta.w APUIO3
    iny
    bne UploadApuSlotAt96
    inc.b apuSourceBank
UploadApuSlotAt96:
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    dex
    dex
    dex
    bne UploadApuSlotAcrossBank
    bra UploadApuSlotAtC2
UploadApuSlotInBank:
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
    bne UploadApuSlotInBank
UploadApuSlotAtC2:
    lda.b #$E0
    sta.b apuToken
    plp
    rts
UploadApuSlotEnd:
.ENDS

; Command 71. Reject an empty cache, ID zero, or any
; replacement with its final byte at or beyond the next slot.
.BANK 6 SLOT 0
.ORG $0721
.SECTION "CheckApuReplacement" FORCE
CheckApuReplacement:
    ldx.b apuSlotID
    beq CheckApuReplacementAt0A
    sep #$20
    lda.b apuRequest
    bne CheckApuReplacementAt0D
CheckApuReplacementAt0A:
    jmp.w FinishSoundCommand
CheckApuReplacementAt0D:
    rep #$20
    dec a
    and.w #$00FF
    sta.b apuTemp
    asl a
    sta.b $02
    clc
    adc.b apuTemp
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
    iny
    bne CheckApuReplacementAt3F
    inc.b apuSourceBank
CheckApuReplacementAt3F:
    lda [apuSource],y
    sta.b apuRemainingHigh
    iny
    bne CheckApuReplacementAt48
    inc.b apuSourceBank
CheckApuReplacementAt48:
    rep #$20
    ldx.b apuReplaceIndex
    lda.b apuRemaining
    clc
    adc.b apuSlotAddress,x
    dec a
    cmp.b apuSlotLimit,x
    bcc ReplaceApuBlock
    jmp.w FinishSoundCommand
CheckApuReplacementEnd:
.ENDS

; Enter with FE. Send command 05 and replace data
; at the address selected through FC.
.BANK 6 SLOT 0
.ORG $077A
.SECTION "ReplaceApuBlock" FORCE
ReplaceApuBlock:
    sep #$20
    lda.b #$FE
    jsr.w BeginApuSession
    sta.b apuToken
    ldx.b apuReplaceIndex
    lda.b apuSlotAddress,x
    sta.w APUIO2
    lda.b apuSlotAddressHigh,x
    sta.w APUIO3
    lda.b #$05
    sta.w APUIO1
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    rep #$20
    lda.b apuRemaining
    sta.b apuSlotBytes,x
    ldx.b apuRemaining
    tya
    clc
    adc.b apuRemaining
    sep #$20
    bcc ReplaceApuDataInBank
ReplaceApuDataAcrossBank:
    lda [apuSource],y
    sta.w APUIO1
    iny
    bne ReplaceApuBlockAt3B
    inc.b apuSourceBank
ReplaceApuBlockAt3B:
    lda [apuSource],y
    sta.w APUIO2
    iny
    bne ReplaceApuBlockAt45
    inc.b apuSourceBank
ReplaceApuBlockAt45:
    lda [apuSource],y
    sta.w APUIO3
    iny
    bne ReplaceApuBlockAt4F
    inc.b apuSourceBank
ReplaceApuBlockAt4F:
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    dex
    dex
    dex
    bne ReplaceApuDataAcrossBank
    bra UpdateApuReplacement
ReplaceApuDataInBank:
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
    bne ReplaceApuDataInBank
ReplaceApuBlockEnd:
.ENDS

; Update the first directory entry and both attribute
; words. Retain the old slot boundary.
.BANK 6 SLOT 0
.ORG $07F5
.SECTION "UpdateApuReplacement" FORCE
UpdateApuReplacement:
    lda.b #$20
    sta.w APUIO3
    lda.b #$80
    sta.w APUIO2
    lda.b #$02
    sta.w APUIO1
    lda.b #$E0
    jsr.w ExchangeApuToken
    sta.b apuToken
    ldx.b apuReplaceIndex
    rep #$20
    lda.b apuSlotAddress,x
    sep #$20
    sta.w APUIO1
    xba
    sta.w APUIO2
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    rep #$20
    lda.b apuSlotAddress,x
    ldx.b $02
    clc
    adc.l $C60DDA,x
    sep #$20
    sta.w APUIO1
    xba
    sta.w APUIO2
    lda.b apuToken
    jsr.w ExchangeApuToken
    lda.b #$21
    sta.w APUIO3
    lda.b #$40
    sta.w APUIO2
    lda.b #$02
    sta.w APUIO1
    lda.b #$E0
    jsr.w ExchangeApuToken
    sta.b apuToken
    rep #$20
    lda.l $C60E7E,x
    sep #$20
    sta.w APUIO1
    xba
    sta.w APUIO2
    lda.b apuToken
    jsr.w ExchangeApuToken
    lda.b #$21
    sta.w APUIO3
    lda.b #$C0
    sta.w APUIO2
    lda.b #$02
    sta.w APUIO1
    lda.b #$E0
    jsr.w ExchangeApuToken
    sta.b apuToken
    rep #$20
    lda.l $C60F22,x
    sep #$20
    sta.w APUIO1
    xba
    sta.w APUIO2
    lda.b apuToken
    jsr.w ExchangeApuToken
    jsr.w EndApuSession
    ldx.b apuReplaceIndex
    lda.b apuRequest
    sta.b apuSlotID,x
    jmp.w FinishSoundCommand
UpdateApuReplacementEnd:
.ENDS

; Command 70 changes the resident block only on a new ID.
.BANK 6 SLOT 0
.ORG $089A
.SECTION "SelectApuExtra" FORCE
SelectApuExtra:
    sep #$20
    lda.b apuRequest
    cmp.b apuLastBlock
    beq SelectApuExtraAt19
    sta.b apuExtraBlock
    sta.b apuLastBlock
    lda.b #$FE
    jsr.w BeginApuSession
    sta.b apuToken
    jsr.w SendApuExtra
    jsr.w EndApuSession
SelectApuExtraAt19:
    jmp.w FinishSoundCommand
SelectApuExtraEnd:
.ENDS

; Send a length-prefixed block to 3100. The first
; three values have dedicated pointers. Others use A4F3.
.BANK 6 SLOT 0
.ORG $08B6
.SECTION "SendApuExtra" FORCE
SendApuExtra:
    sep #$20
    lda.b #$31
    sta.w APUIO3
    lda.b #$00
    sta.w APUIO2
    lda.b apuCommand
    cmp.b #$70
    bne SendApuExtraAt16
    lda.b #$05
    bra SendApuExtraAt18
SendApuExtraAt16:
    lda.b #$03
SendApuExtraAt18:
    sta.w APUIO1
    sta.b apuTransferType
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b apuTransferType
    cmp.w APUIO1
    beq SendApuExtraAt30
    jsr.w RetryApuTransfer
    bra SendApuExtra
SendApuExtraAt30:
    lda.b apuExtraBlock
    beq SendApuExtraAt3F
    cmp.b #$01
    beq SendApuExtraAt4D
    cmp.b #$02
    beq SendApuExtraAt5B
    jmp.w SendApuExtraAt69
SendApuExtraAt3F:
    lda.b #$ED
    sta.b apuSource
    lda.b #$4A
    sta.b apuSourceHigh
    lda.b #$C6
    sta.b apuSourceBank
    bra ReadApuExtraSize
SendApuExtraAt4D:
    lda.b #$EF
    sta.b apuSource
    lda.b #$68
    sta.b apuSourceHigh
    lda.b #$C6
    sta.b apuSourceBank
    bra ReadApuExtraSize
SendApuExtraAt5B:
    lda.b #$F1
    sta.b apuSource
    lda.b #$86
    sta.b apuSourceHigh
    lda.b #$C6
    sta.b apuSourceBank
    bra ReadApuExtraSize
SendApuExtraAt69:
    lda.b #$F3
    sta.b apuSource
    lda.b #$A4
    sta.b apuSourceHigh
    lda.b #$C6
    sta.b apuSourceBank
ReadApuExtraSize:
    ldy.b apuSource
    stz.b apuSource
    stz.b apuSourceHigh
    lda [apuSource],y
    sta.b apuRemaining
    iny
    bne SendApuExtraAt84
    inc.b apuSourceBank
SendApuExtraAt84:
    lda [apuSource],y
    sta.b apuRemainingHigh
    iny
    bne SendApuExtraAt8D
    inc.b apuSourceBank
SendApuExtraAt8D:
    ldx.b apuRemaining
    rep #$20
    tya
    clc
    adc.b apuRemaining
    bcs SendApuExtraAtBE
    sep #$20
SendApuExtraInBank:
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
    bne SendApuExtraInBank
    stz.b apuReloadExtra
    lda.b #$E0
    sta.b apuToken
    rts
SendApuExtraAtBE:
    sep #$20
SendApuExtraAcrossBank:
    lda [apuSource],y
    sta.w APUIO1
    iny
    bne SendApuExtraAtCA
    inc.b apuSourceBank
SendApuExtraAtCA:
    lda [apuSource],y
    sta.w APUIO2
    iny
    bne SendApuExtraAtD4
    inc.b apuSourceBank
SendApuExtraAtD4:
    lda [apuSource],y
    sta.w APUIO3
    iny
    bne SendApuExtraAtDE
    inc.b apuSourceBank
SendApuExtraAtDE:
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    dex
    dex
    dex
    bne SendApuExtraAcrossBank
    stz.b apuReloadExtra
    lda.b #$E0
    sta.b apuToken
    rts
SendApuExtraEnd:
.ENDS

; Write the token to port zero. Wait for echo, increment
; and clear bit seven. Return with the incoming flags.
.BANK 6 SLOT 0
.ORG $09A7
.SECTION "ExchangeApuToken" FORCE
ExchangeApuToken:
    php
    sep #$20
    sta.w APUIO0
ExchangeApuTokenLoop06:
    cmp.w APUIO0
    bne ExchangeApuTokenLoop06
    inc a
    and.b #$7F
    plp
    rts
ExchangeApuTokenEnd:
.ENDS

; Repeat writes after 1024 unsuccessful polls.
.BANK 6 SLOT 0
.ORG $09B7
.SECTION "BeginApuSession" FORCE
BeginApuSession:
    php
    phx
    sep #$20
BeginApuSessionLoop04:
    ldx.w #$0400
    sta.w APUIO0
BeginApuSessionLoop0A:
    cmp.w APUIO0
    beq BeginApuSessionAt14
    dex
    bne BeginApuSessionLoop0A
    bra BeginApuSessionLoop04
BeginApuSessionAt14:
    inc a
    and.b #$7F
    plx
    plp
    rts
BeginApuSessionEnd:
.ENDS

; Send E0 on two ports. Wait first for an echo and then
; for a different value.
.BANK 6 SLOT 0
.ORG $09D1
.SECTION "EndApuSession" FORCE
EndApuSession:
    php
    phx
    sep #$20
    lda.b #$E0
EndApuSessionLoop06:
    ldx.w #$0400
    sta.w APUIO1
    sta.w APUIO0
EndApuSessionLoop0F:
    cmp.w APUIO0
    beq EndApuSessionAt19
    dex
    bne EndApuSessionLoop0F
    bra EndApuSessionLoop06
EndApuSessionAt19:
    cmp.w APUIO0
    beq EndApuSessionAt19
    plx
    plp
    rts
EndApuSessionEnd:
.ENDS

; Repeat the token before resetting it to E0.
.BANK 6 SLOT 0
.ORG $09F2
.SECTION "RetryApuTransfer" FORCE
RetryApuTransfer:
    php
    sep #$20
    lda.b apuToken
    sta.w APUIO0
RetryApuTransferLoop08:
    cmp.w APUIO0
    bne RetryApuTransferLoop08
    lda.b #$E0
    sta.b apuToken
    plp
    rts
RetryApuTransferEnd:
.ENDS

; Compute the ceiling high byte as F1 minus eight times A.
.BANK 6 SLOT 0
.ORG $0A05
.SECTION "SetApuReservation" FORCE
SetApuReservation:
    php
    sep #$20
    sta.b apuReserve
    asl a
    asl a
    asl a
    eor.b #$FF
    inc a
    clc
    adc.b #$F1
    sta.b apuCeilingHigh
    jsr.w TrimApuSlots
    plp
    rts
SetApuReservationEnd:
.ENDS

; Clear IDs, lengths and following boundaries from the
; first slot reaching the reserved region.
.BANK 6 SLOT 0
.ORG $0A1A
.SECTION "TrimApuSlots" FORCE
TrimApuSlots:
    php
    sep #$20
    ldx.w #$0000
TrimApuSlotsLoop06:
    lda.b apuSlotLimitHigh,x
    beq TrimApuSlotsAt25
    cmp.b apuCeilingHigh
    bcs ClearApuTail
    inx
    inx
    cpx.w #$0020
    bne TrimApuSlotsLoop06
    bra TrimApuSlotsAt25
ClearApuTail:
    lda.b #$00
TrimApuSlotsLoop19:
    sta.b apuSlotID,x
    sta.b apuSlotBytes,x
    sta.b apuSlotLimit,x
    inx
    cpx.w #$0020
    bne TrimApuSlotsLoop19
TrimApuSlotsAt25:
    plp
    rts
TrimApuSlotsEnd:
.ENDS

; Send the remapped ID with two directory parameters.
; A negative reply on port one discards the JSR return
; and exits through the common stack restore.
.BANK 6 SLOT 0
.ORG $0A41
.SECTION "NegotiateApuSet" FORCE
NegotiateApuSet:
    rep #$20
    lda.b apuRequest
    and.w #$007F
    asl a
    tax
    sep #$20
    lda.l $C6294B,x
    sta.b apuPortTwo
    lda.l $C6294A,x
    and.b #$0F
    sta.b apuPortThree
    cmp.b apuReserve
    beq SendApuSetRequest
    jsr.w SetApuReservation
SendApuSetRequest:
    lda.b apuPortThree
    sta.w APUIO3
    lda.b apuPortTwo
    sta.w APUIO2
    lda.b apuRequest
    sta.w APUIO1
    lda.b apuCommand
    sta.w APUIO0
    ldx.w #$0400
NegotiateApuSetLoop37:
    cmp.w APUIO0
    beq NegotiateApuSetAt41
    dex
    bne NegotiateApuSetLoop37
    bra SendApuSetRequest
NegotiateApuSetAt41:
    inc a
    and.b #$7F
    sta.b apuToken
    lda.w APUIO1
    bmi RefuseApuSet
    rts
RefuseApuSet:
    lda.b apuToken
    sta.w APUIO0
    dec a
NegotiateApuSetLoop52:
    cmp.w APUIO0
    beq NegotiateApuSetLoop52
    pla
    pla
    jmp.w FinishSoundCommand
NegotiateApuSetEnd:
.ENDS
