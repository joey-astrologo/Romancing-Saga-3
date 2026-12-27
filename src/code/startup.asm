; ResetEntry enters at C0:0000, E=0. Set S, DBR=7E and D=0000.
; The balanced pushes precede the clear of all 64 KiB in WRAM bank 7E.
; Exit to the first subroutine with 8-bit A, 16-bit X/Y, X=0 and IRQ masked.
.BANK 0 SLOT 0
.ORG $0000
.SECTION "InitializeWorkRam" FORCE
InitializeWorkRam:
    sei
    clc
    xce
    sep #$20
    rep #$10
    ldx.w #$1F7F
    txs
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    rep #$20
    ldx.w #$0000
ClearWorkRamWord:
    stz.w $0000,x
    inx
    inx
    bne ClearWorkRamWord
    sep #$20
    jsr.w InitializeDisplayAndQueues
InitializeWorkRamEnd:
.ENDS

; A8, X16, DBR=7E, D=0000. A nonzero STAT78 bit 4 bypasses the
; observed path at C0:0048. The PAL destination has no live sample yet.
.DEFINE SetSoundModeCommand $F3
.ORG $0025
.SECTION "CheckRegionAndStartSound" FORCE
CheckRegionAndStartSound:
    lda.b #$FF
    sta.w $D51A
    lda.b #$00
    sta.l JOYSER0
    sta.w $F546
    lda.b #SetSoundModeCommand
    sta.w wSoundMode
    lda.b #$FF
    sta.w $D8D3
    lda.l STAT78
    bit.b #$10
    beq StartSoundService
    jmp.w ShowPalScreen
StartSoundService:
    jsl.l BootstrapApu
    ; Restore both indirect slots after the C6 bootstrap.
    rep #$20
    lda.w #FieldVBlank
    sta.l wNmiTarget
    sta.l wIrqTarget
    sep #$20
    lda.b #:FieldVBlank
    sta.l wNmiTarget+2
    sta.l wIrqTarget+2
WaitForSoundMailbox:
    lda.w wSoundCommand
    bne WaitForSoundMailbox
    lda.b #SetSoundModeCommand
    sta.w wSoundCommand
    lda.w wSoundMode
    stz.w wSoundArgument
    jsl.l SubmitSoundCommand
CheckRegionAndStartSoundEnd:
.ENDS

; First reset JSR. Force blank, disable interrupts and DMA, reset
; queue cursors, enable FastROM and initialize both bank-zero slots.
; Reads no incoming registers except D for the display control mirror.
; Returns A8=FF, X16, native. DBR, D, X and Y unchanged.
.ORG $0B98
.SECTION "InitializeDisplayAndQueues" FORCE
InitializeDisplayAndQueues:
    sep #$20
    rep #$10
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l NMITIMEN
    sta.l HDMAEN
    sta.l MDMAEN
    sta.l wQueue0100
    sta.l wQueue1400
    rep #$20
    lda.w #wQueue0100
    sta.l dpQueue0100Cursor
    lda.w #wQueue1900
    sta.l dpQueue1900Cursor
    lda.w #wQueue1400
    sta.l dpQueue1400Cursor
    lda.w #$0000
    sta.l wQueue1900
    sep #$20
    sta.l dpPendingDma
    sta.l dpPendingHdma
    lda.b #$00
    sta.l $7ED8D7
    lda.b #$01
    sta.l MEMSEL
    rep #$10
    rep #$20
    lda.w #FieldVBlank
    sta.l wNmiTarget
    sta.l wIrqTarget
    sep #$20
    lda.b #:FieldVBlank
    sta.l wNmiTarget+2
    sta.l wIrqTarget+2
    rts
InitializeDisplayAndQueuesEnd:
.ENDS
