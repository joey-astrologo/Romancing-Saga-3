; The JSR and immediate RTS provide the multiply delay.
.BANK 1 SLOT 0
.ORG $C410
.SECTION "WaitBattleMultiply" FORCE
WaitBattleMultiply:
    rts
WaitBattleMultiplyEnd:
.ENDS

; Set bit 7 of the DMA request then wait for a frame.
.BANK 1 SLOT 0
.ORG $C411
.SECTION "TransferBattleFrame" FORCE
TransferBattleFrame:
    lda.b #$80
    tsb.w wC1Transfer
TransferBattleFrameEnd:
.ENDS

; Request NMI service. Optionally update status icons, animate the backdrop
; and spin until the frame flag clears. Call the C5 service with 0C and cycle colors.
.BANK 1 SLOT 0
.ORG $C416
.SECTION "WaitPresentationFrame" FORCE
WaitPresentationFrame:
    lda.b #$01
    tsb.w wC1FramePending
    lda.w wC1EffectMode
    bit.b #$80
    beq WaitPresentationFrameAt0F
    jsr.w DrawBattleStatus
WaitPresentationFrameAt0F:
    jsr.w AnimateBattleScene
WaitPresentationFrameLoop12:
    lda.w wC1FramePending
    cmp.b #$00
    bne WaitPresentationFrameLoop12
    lda.b #$0C
    sta.w $0600
    jsl.l CallMenuService
    jsr.w CheckBattleInterruption
    jmp.w RotateSelectedColors
WaitPresentationFrameEnd:
.ENDS

; Request bit 1 and nonzero input in FFF0 set 1318 and tail-enter FE:A000.
.BANK 1 SLOT 0
.ORG $C43E
.SECTION "CheckBattleInterruption" FORCE
CheckBattleInterruption:
    lda.w wBattleRequest
    bit.b #$02
    bne CheckBattleInterruptionAt08
    rts
CheckBattleInterruptionAt08:
    rep #$20
    lda.w wC1Pad
    bit.w #$FFF0
    bne CheckBattleInterruptionAt15
    sep #$20
    rts
CheckBattleInterruptionAt15:
    sep #$20
    lda.b #$01
    sta.w $1318
    jml.l InstallFeHandlers
CheckBattleInterruptionEnd:
.ENDS

; Hide 128 sprites with Y=E8 and zero the packed high table.
.BANK 1 SLOT 0
.ORG $C4AD
.SECTION "ClearBattleOam" FORCE
ClearBattleOam:
    rep #$20
    lda.w #$E800
    ldy.w #$0000
    ldx.w #$0000
ClearBattleOamLoop0B:
    sta.w wC1Sprites,y
    sta.w $CC40,y
    sta.w $CC80,y
    sta.w $CCC0,y
    sta.w $CD00,y
    sta.w $CD40,y
    sta.w $CD80,y
    sta.w $CDC0,y
    stz.w wC1HighOam,x
    iny
    iny
    iny
    iny
    inx
    inx
    cpx.w #$0020
    bne ClearBattleOamLoop0B
    sep #$20
    rts
ClearBattleOamEnd:
.ENDS

; Write 8000 zero words directly to VRAM.
.BANK 1 SLOT 0
.ORG $C4E1
.SECTION "ClearBattleVram" FORCE
ClearBattleVram:
    rep #$20
    lda.w #$0000
    sta.l VMADDL
    ldx.w #$8000
ClearBattleVramLoop0C:
    sta.l VMDATAL
    dex
    bne ClearBattleVramLoop0C
    sep #$20
    rts
ClearBattleVramEnd:
.ENDS

; X is the VRAM destination. Transfer 0800 zero bytes in fixed-source mode.
.BANK 1 SLOT 0
.ORG $C4F7
.SECTION "ClearBattleMap" FORCE
ClearBattleMap:
    stx.w wC1DmaVram
    rep #$20
    stz.w $0D64
    lda.w #$0D64
    sta.w wC1DmaSource
    lda.w #$0800
    sta.w wC1DmaBytes
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    lda.b #$09
    sta.w wC1TransferMode
    jsr.w TransferBattleFrame
    lda.b #$01
    sta.w wC1TransferMode
    rts
ClearBattleMapEnd:
.ENDS

; Fixed-source fill of 0200 bytes at VRAM 2000.
.BANK 1 SLOT 0
.ORG $C520
.SECTION "ClearBattleFontPage" FORCE
ClearBattleFontPage:
    rep #$20
    stz.w $0D64
    lda.w #$0D64
    sta.w wC1DmaSource
    lda.w #$2000
    sta.w wC1DmaVram
    lda.w #$0200
    sta.w wC1DmaBytes
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    lda.b #$09
    sta.w wC1TransferMode
    jsr.w TransferBattleFrame
    lda.b #$01
    sta.w wC1TransferMode
    rts
ClearBattleFontPageEnd:
.ENDS

; Fixed-source fill of 0400 bytes at VRAM zero.
.BANK 1 SLOT 0
.ORG $C54C
.SECTION "ClearBattleTilePage" FORCE
ClearBattleTilePage:
    rep #$20
    stz.w $0D64
    lda.w #$0D64
    sta.w wC1DmaSource
    stz.w wC1DmaVram
    lda.w #$0400
    sta.w wC1DmaBytes
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    lda.b #$09
    sta.w wC1TransferMode
    jsr.w TransferBattleFrame
    lda.b #$01
    sta.w wC1TransferMode
    rts
ClearBattleTilePageEnd:
.ENDS

; Send two 0C00-byte portions to 0400 and 0A00.
.BANK 1 SLOT 0
.ORG $C575
.SECTION "UploadMappedEnemies" FORCE
UploadMappedEnemies:
    ldx.w #$3E00
    stx.w wC1DmaSource
    ldx.w #$0400
    stx.w wC1DmaVram
    ldx.w #$0C00
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    jsr.w TransferBattleFrame
    ldx.w #$4A00
    stx.w wC1DmaSource
    ldx.w #$0A00
    stx.w wC1DmaVram
    jmp.w TransferBattleFrame
UploadMappedEnemiesEnd:
.ENDS

; Split the full 2800 bytes between 0400, 0B00 and 1200.
.BANK 1 SLOT 0
.ORG $C59E
.SECTION "UploadFullEnemyPage" FORCE
UploadFullEnemyPage:
    lda.b #$7E
    sta.w wC1DmaBank
    ldx.w #$0E00
    stx.w wC1DmaBytes
    ldx.w #$3E00
    stx.w wC1DmaSource
    ldx.w #$0400
    stx.w wC1DmaVram
    jsr.w TransferBattleFrame
    ldx.w #$4C00
    stx.w wC1DmaSource
    ldx.w #$0B00
    stx.w wC1DmaVram
    jsr.w TransferBattleFrame
    ldx.w #$0C00
    stx.w wC1DmaBytes
    ldx.w #$5A00
    stx.w wC1DmaSource
    ldx.w #$1200
    stx.w wC1DmaVram
    jmp.w TransferBattleFrame
UploadFullEnemyPageEnd:
.ENDS

; Derive destination from BG2SC and send 0400 bytes from 3A00.
.BANK 1 SLOT 0
.ORG $C5DC
.SECTION "TransferCurrentEnemyMap" FORCE
TransferCurrentEnemyMap:
    ldx.w #$3A00
    stx.w wC1DmaSource
    rep #$20
    lda.w wC1Mosaic
    and.w #$FC00
    sta.w wC1DmaVram
    sep #$20
    ldx.w #$0400
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    jmp.w TransferBattleFrame
TransferCurrentEnemyMapEnd:
.ENDS

; Use two 0C00-byte transfers at 4400 and 4A00.
.BANK 1 SLOT 0
.ORG $C5FD
.SECTION "UploadEnemySpritePage" FORCE
UploadEnemySpritePage:
    ldx.w #$3E00
    stx.w wC1DmaSource
    ldx.w #$4400
    stx.w wC1DmaVram
    ldx.w #$0C00
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    jsr.w TransferBattleFrame
    ldx.w #$4A00
    stx.w wC1DmaSource
    ldx.w #$4A00
    stx.w wC1DmaVram
    jmp.w TransferBattleFrame
UploadEnemySpritePageEnd:
.ENDS

; Copy palette slots 5..7 from base to working storage.
.BANK 1 SLOT 0
.ORG $C626
.SECTION "RestoreEnemyColors" FORCE
RestoreEnemyColors:
    ldx.w #$0000
RestoreEnemyColorsLoop03:
    lda.w $CBA0,x
    sta.w $CAA0,x
    inx
    cpx.w #$0060
    bne RestoreEnemyColorsLoop03
    rts
RestoreEnemyColorsEnd:
.ENDS

; Copy the same 96 bytes back into base storage.
.BANK 1 SLOT 0
.ORG $C636
.SECTION "SaveEnemyColors" FORCE
SaveEnemyColors:
    ldx.w #$0000
SaveEnemyColorsLoop03:
    lda.w $CAA0,x
    sta.w $CBA0,x
    inx
    cpx.w #$0060
    bne SaveEnemyColorsLoop03
    rts
SaveEnemyColorsEnd:
.ENDS

; Replace priority bits on five corresponding records on each side.
.BANK 1 SLOT 0
.ORG $C646
.SECTION "SetBattlePriorities" FORCE
SetBattlePriorities:
    phy
    sta.w $0D64
    ldx.w #$0000
    ldy.w #$0000
SetBattlePrioritiesLoop0A:
    lda.w wC1PartyAttrs,x
    and.b #$CF
    ora.w $0D64
    sta.w wC1PartyAttrs,x
    lda.w wC1EnemyAttrs,y
    and.b #$CF
    ora.w $0D64
    sta.w wC1EnemyAttrs,y
    rep #$20
    txa
    clc
    adc.w #$0013
    tax
    tya
    clc
    adc.w #$0024
    tay
    sep #$20
    cpx.w #$005F
    bne SetBattlePrioritiesLoop0A
    ply
    rts
SetBattlePrioritiesEnd:
.ENDS

; D=1000. Sixteen unrolled shift/subtract steps consume 1051.
; 1053 is divisor, 1055 quotient, 1057 remainder. Restore D.
.BANK 1 SLOT 0
.ORG $C67D
.SECTION "DividePresentationWords" FORCE
DividePresentationWords:
    rep #$20
    phd
    lda.w #$1000
    pha
    pld
    lda.w #$0000
    sta.b c1Quotient
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAt1A
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAt1A:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAt27
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAt27:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAt34
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAt34:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAt41
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAt41:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAt4E
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAt4E:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAt5B
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAt5B:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAt68
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAt68:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAt75
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAt75:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAt82
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAt82:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAt8F
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAt8F:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAt9C
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAt9C:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAtA9
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAtA9:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAtB6
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAtB6:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAtC3
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAtC3:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAtD0
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAtD0:
    asl.b c1Quotient
    asl.b c1Dividend
    rol a
    cmp.b c1Divisor
    bcc DividePresentationWordsAtDD
    sbc.b c1Divisor
    inc.b c1Quotient
DividePresentationWordsAtDD:
    sta.b c1Remainder
    pld
    sep #$20
    rts
DividePresentationWordsEnd:
.ENDS

; Combine two hardware products for 16-bit 1051 times the byte at 1053.
.BANK 1 SLOT 0
.ORG $C760
.SECTION "MultiplyBattleWord" FORCE
MultiplyBattleWord:
    lda.w wC1MathRight
    sta.l WRMPYA
    lda.w wC1MathLeft
    sta.l WRMPYB
    nop
    rep #$20
    stz.w wC1MathRemainder
    lda.l RDMPYL
    sta.w wC1MathResult
    sep #$20
    lda.w $1052
    sta.l WRMPYB
    nop
    nop
    nop
    rep #$20
    lda.l RDMPYL
    clc
    adc.w $1056
    sta.w $1056
    sep #$20
    rts
MultiplyBattleWordEnd:
.ENDS

; Suppress for request bits 22. Otherwise issue command 18 with argument A.
.BANK 1 SLOT 0
.ORG $C797
.SECTION "SendBattleCue18" FORCE
SendBattleCue18:
    pha
    lda.w wBattleRequest
    bit.b #$22
    beq SendBattleCue18At0A
    pla
    rts
SendBattleCue18At0A:
    lda.b #$18
    sta.w wSoundCommand
    pla
    sta.w wSoundArgument
    lda.b #$40
    sta.w wC1CommandPan
    jsl.l ProcessSoundCommand
    rts
SendBattleCue18End:
.ENDS

; Same gate and third byte 40, with command 19.
.BANK 1 SLOT 0
.ORG $C7B4
.SECTION "SendBattleCue19" FORCE
SendBattleCue19:
    pha
    lda.w wBattleRequest
    bit.b #$22
    beq SendBattleCue19At0A
    pla
    rts
SendBattleCue19At0A:
    lda.b #$19
    sta.w wSoundCommand
    pla
    sta.w wSoundArgument
    lda.b #$40
    sta.w wC1CommandPan
    jsl.l ProcessSoundCommand
    rts
SendBattleCue19End:
.ENDS
