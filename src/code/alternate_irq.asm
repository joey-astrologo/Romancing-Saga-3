; Static. Write A1 (NMI, V IRQ, auto pad), select vertical line 112,
; clear I and THEN install the new IRQ slot. Timing of first IRQ unknown.
.BANK 0 SLOT 0
.ORG $CF72
.SECTION "EnableLine112Irq" FORCE
EnableLine112Irq:
    lda.b #$A1
    sta.l NMITIMEN
    lda.b #$70
    sta.l VTIMEL
    lda.b #$00
    sta.l VTIMEH
    rep #$04                    ; REP clears the IRQ mask before the pointer word store.
    rep #$20
    lda.w #BlankLineInterrupt
    sta.l wIrqTarget
    sep #$20
    lda.b #:BlankLineInterrupt
    sta.l wIrqTarget+$2
    rts
EnableLine112IrqEnd:
.ENDS

; Static IRQ. Save full registers, read TIMEUP, force blank and delay
; 500 DEX iterations. Restore the display shadow and interrupted state.
.BANK 0 SLOT 0
.ORG $CF98
.SECTION "BlankLineInterrupt" FORCE
BlankLineInterrupt:
    php
    rep #$20
    pha
    sep #$20
    rep #$10
    phb
    phd
    phx
    phy
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.l TIMEUP
    lda.b #$80
    sta.l INIDISP
    ldx.w #$01F4
DelayBlankLines:
    dex
    bne DelayBlankLines
    lda.b dpDisplayControl
    sta.l INIDISP
    sep #$20
    ply
    plx
    pld
    plb
    rep #$20
    pla
    plp
    rti
BlankLineInterruptEnd:
.ENDS

; Static A8, X16. Save the previous NMI in 104A..104C.
.BANK 1 SLOT 0
.ORG $06ED
.SECTION "InstallC1VideoHandler" FORCE
InstallC1VideoHandler:
    ldx.w wNmiTarget
    stx.w wC1SavedNmi
    lda.w wNmiTarget+$2
    sta.w wC1SavedNmi+$2
    ldx.w #C1VideoVBlank
    stx.w wNmiTarget
    lda.b #:C1VideoVBlank
    sta.w wNmiTarget+$2
    rts
InstallC1VideoHandlerEnd:
.ENDS

; Static A8, X16. Restore just the NMI pointer.
.BANK 1 SLOT 0
.ORG $0705
.SECTION "RestoreC1VideoHandler" FORCE
RestoreC1VideoHandler:
    ldx.w wC1SavedNmi
    stx.w wNmiTarget
    lda.w wC1SavedNmi+$2
    sta.w wNmiTarget+$2
    rts
RestoreC1VideoHandlerEnd:
.ENDS

; Static. Save registers with A last, then select DBR and D zero.
; Apply the video shadow at 1000 including the two-byte latch pairs.
.BANK 1 SLOT 0
.ORG $CEE0
.SECTION "C1VideoVBlank" FORCE
C1VideoVBlank:
    php
    rep #$20
    rep #$10
    phx
    phy
    phb
    phd
    pha
    sep #$20
    rep #$10
    lda.b #$00
    pha
    plb
    ldx.w #$0000
    phx
    pld
    cmp.w RDNMI
    stz.w HDMAEN
    inc.w wC1VBlankCount
    lda.w wC1VideoShadow
    sta.w INIDISP
    rep #$20
    lda.w wC1VideoShadow+$33
    sta.l $7ECA00
    lda.w wC1VideoShadow+$3
    sta.w BG2SC
    lda.w wC1VideoShadow+$1
    sta.w BGMODE
    lda.w wC1VideoShadow+$5
    sta.w W12SEL
    lda.w wC1VideoShadow+$8
    sta.w WBGLOG
    lda.w wC1VideoShadow+$A
    sta.w TM
    lda.w wC1VideoShadow+$C
    sta.w TMW
    lda.w wC1VideoShadow+$E
    sta.w CGWSEL
    lda.w wC1VideoShadow+$21
    sta.w WH0
    lda.w wC1VideoShadow+$23
    sta.w WH2
    sep #$20
    lda.w wC1VideoShadow+$1F
    sta.w BG1SC
    lda.w wC1VideoShadow+$20
    sta.w BG12NBA
    lda.w wC1VideoShadow+$7
    sta.w WOBJSEL
    lda.w wC1VideoShadow+$10
    sta.w COLDATA
    lda.w wC1VideoShadow+$25
    sta.w M7SEL
    lda.w wC1VideoShadow+$27
    sta.w M7A
    lda.w wC1VideoShadow+$28
    sta.w M7A
    lda.w wC1VideoShadow+$29
    sta.w M7B
    lda.w wC1VideoShadow+$2A
    sta.w M7B
    lda.w wC1VideoShadow+$2B
    sta.w M7C
    lda.w wC1VideoShadow+$2C
    sta.w M7C
    lda.w wC1VideoShadow+$2D
    sta.w M7D
    lda.w wC1VideoShadow+$2E
    sta.w M7D
    lda.w wC1VideoShadow+$2F
    sta.w M7X
    lda.w wC1VideoShadow+$30
    sta.w M7X
    lda.w wC1VideoShadow+$31
    sta.w M7Y
    lda.w wC1VideoShadow+$32
    sta.w M7Y
    lda.w wC1VideoShadow+$11
    sta.w BG1HOFS
    lda.w wC1VideoShadow+$12
    sta.w BG1HOFS
    lda.w wC1VideoShadow+$13
    sta.w BG1VOFS
    lda.w wC1VideoShadow+$14
    sta.w BG1VOFS
    lda.w wC1VideoShadow+$15
    sta.w BG2HOFS
    lda.w wC1VideoShadow+$16
    sta.w BG2HOFS
    lda.w wC1VideoShadow+$17
    sta.w BG2VOFS
    lda.w wC1VideoShadow+$18
    sta.w BG2VOFS
    lda.w wC1VideoShadow+$19
    sta.w BG3HOFS
    lda.w wC1VideoShadow+$1A
    sta.w BG3HOFS
    lda.w wC1VideoShadow+$1B
    sta.w BG3VOFS
    lda.w wC1VideoShadow+$1C
    sta.w BG3VOFS
C1VideoVBlankEnd:
.ENDS

; Static. When low bits are pending, toggle bit 7, consume all low flags
; and select the alternate pair or quartet of word pointers.
.BANK 1 SLOT 0
.ORG $CFF5
.SECTION "SwapC1LineBuffers" FORCE
SwapC1LineBuffers:
    lda.w wC1SwapA
    bit.b #$7F
    beq CheckC1Quartet
    eor.b #$80
    and.b #$80
    sta.w wC1SwapA
    bit.b #$80
    beq SelectC1SecondPair
    ldx.w #$8600
    stx.w wC1SwapA+$2
    ldx.w #$87C0
    stx.w wC1SwapA+$5
    bra CheckC1Quartet
SelectC1SecondPair:
    ldx.w #$8E00
    stx.w wC1SwapA+$2
    ldx.w #$8FC0
    stx.w wC1SwapA+$5
CheckC1Quartet:
    lda.w wC1SwapB
    bit.b #$7F
    beq TransferC1Frame
    eor.b #$80
    and.b #$80
    sta.w wC1SwapB
    bit.b #$80
    beq SelectC1SecondQuartet
    ldx.w #$8200
    stx.w wC1SwapB+$2
    ldx.w #$83C8
    stx.w wC1SwapB+$5
    ldx.w #$8600
    stx.w wC1SwapB+$9
    ldx.w #$87C8
    stx.w wC1SwapB+$C
    bra TransferC1Frame
SelectC1SecondQuartet:
    ldx.w #$8A00
    stx.w wC1SwapB+$2
    ldx.w #$8BC8
    stx.w wC1SwapB+$5
    ldx.w #$8E00
    stx.w wC1SwapB+$9
    ldx.w #$8FC8
    stx.w wC1SwapB+$C
SwapC1LineBuffersEnd:
.ENDS

; Static. Channel 7 sends OAM and palette data before accepting the
; variable packet at 103C. Read pad one before returning via RTI.
.BANK 1 SLOT 0
.ORG $D065
.SECTION "TransferC1Frame" FORCE
TransferC1Frame:
    ldx.w #$0000
    stx.w OAMADDL
    stz.w DMAP7
    lda.b #$04
    sta.w BBAD7
    ldx.w #wC1Sprites
    stx.w A1TL7
    lda.b #$7E
    sta.w A1B7
    ldx.w #$0220
    stx.w DASL7
    lda.b #$80
    sta.w MDMAEN
    stz.w CGADD
    stz.w DMAP7
    lda.b #$22
    sta.w BBAD7
    ldx.w #wC1Palette
    stx.w A1TL7
    lda.b #$7E
    sta.w A1B7
    ldx.w #$0200
    stx.w DASL7
    lda.b #$80
    sta.w MDMAEN
    lda.w wC1Transfer+$A
    sta.w VMAIN
    ldx.w wC1Transfer+$4
    stx.w VMADDL
    lda.w wC1Transfer+$8
    sta.w DMAP7
    lda.w wC1Transfer+$9
    sta.w BBAD7
    ldx.w wC1Transfer+$2
    stx.w A1TL7
    lda.w wC1Transfer+$1
    sta.w A1B7
    ldx.w wC1Transfer+$6
    stx.w DASL7
    lda.w wC1Transfer
    sta.w MDMAEN
    stz.w $103B
    stz.w wC1Transfer
    lda.w $103A
    and.b #$20                  ; Bit 5 suppresses channel 2.
    beq LoadAllC1Channels
    lda.w wC1HdmaMask
    and.b #$FB
    bra CommitC1Hdma
LoadAllC1Channels:
    lda.w wC1HdmaMask
CommitC1Hdma:
    sta.w HDMAEN
    rep #$20
    inc.w wC1Frames
    lda.w JOY1L
    sta.w wC1Pad
    rep #$10
    pla
    pld
    plb
    ply
    plx
    plp
    rti
TransferC1FrameEnd:
.ENDS

; Static. Restore the NMI bank then the word from bank-zero 0401..0403.
; Unwind the bank C3 service frame with RTL.
.BANK 3 SLOT 0
.ORG $0072
.SECTION "RestoreC3VideoHandler" FORCE
RestoreC3VideoHandler:
    lda.l wC3SavedNmi+$2
    sta.l wNmiTarget+$2
    rep #$20
    lda.l wC3SavedNmi
    sta.l wNmiTarget
    rep #$10
    pld
    ply
    plx
    pla
    plp
    plb
    rtl
RestoreC3VideoHandlerEnd:
.ENDS

; Static. Install the bank C3 NMI entry and continue into local setup.
.BANK 3 SLOT 0
.ORG $336C
.SECTION "InstallFirstC3VBlank" FORCE
InstallFirstC3VBlank:
    rep #$20
    lda.w #FirstC3VBlank
    sta.l wNmiTarget
    sep #$20
    lda.b #:FirstC3VBlank
    sta.l wNmiTarget+$2
InstallFirstC3VBlankEnd:
.ENDS

; Static. Install the bank C3 NMI entry and continue into local setup.
.BANK 3 SLOT 0
.ORG $431B
.SECTION "InstallSecondC3VBlank" FORCE
InstallSecondC3VBlank:
    rep #$20
    lda.w #SecondC3VBlank
    sta.l wNmiTarget
    sep #$20
    lda.b #:SecondC3VBlank
    sta.l wNmiTarget+$2
InstallSecondC3VBlankEnd:
.ENDS

; Ending captions. Install the bank C3 NMI entry and continue into local setup.
.BANK 3 SLOT 0
.ORG $FC03
.SECTION "InstallThirdC3VBlank" FORCE
InstallThirdC3VBlank:
    rep #$20
    lda.w #ThirdC3VBlank
    sta.l wNmiTarget
    sep #$20
    lda.b #:ThirdC3VBlank
    sta.l wNmiTarget+$2
InstallThirdC3VBlankEnd:
.ENDS

; Static. Save full registers and use D=0300, DBR=7F. Perform transfer
; services, sample both pads and test the 3030 chord before the frame tick.
.BANK 3 SLOT 0
.ORG $3586
.SECTION "FirstC3VBlank" FORCE
FirstC3VBlank:
    php
    rep #$20
    pha
    rep #$10
    phx
    phy
    phb
    phd
    lda.w #$0300
    tcd
    sep #$20
    lda.b #$7F
    pha
    plb
    cmp.l RDNMI
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    jsr.w DrainArmyGlyphs
    jsr.w TransferArmyLayers
    lda.b #$80
    sta.l VMAIN
    jsr.w SendArmyObjects
    sep #$20
    jsr.w UploadArmyColors
    rep #$20
    lda.l JOY2L
    sta.b c3PadTwo
    lda.l JOY1L
    sta.b c3PadOne
    cmp.w #$3030
    bne TickFirstC3Frame
    jsr.w RequestArmyReset
TickFirstC3Frame:
    sep #$20
    jsr.w CommitArmyRegisters
    inc.b c3FrameCount
    pld
    plb
    ply
    plx
    rep #$20
    pla
    plp
    rti
FirstC3VBlankEnd:
.ENDS

; Static. Same D=0300 and DBR=7F. Run two additional services while
; the word at direct-page offset 48 is below 0800. Test the pad chord.
.BANK 3 SLOT 0
.ORG $476F
.SECTION "SecondC3VBlank" FORCE
SecondC3VBlank:
    php
    rep #$20
    pha
    rep #$10
    phx
    phy
    phb
    phd
    lda.w #$0300
    tcd
    sep #$20
    lda.b #$7F
    pha
    plb
    cmp.l RDNMI
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    jsr.w DrainArmyGlyphs
    jsr.w TransferArmyLayers
    lda.b #$80
    sta.l VMAIN
    ldx.b $48
    cpx.w #$0800
    bcs SendSecondC3Frame
    jsr.w DrainArmyTransfers
    jsr.w TransferCaptionBlocks
SendSecondC3Frame:
    jsr.w SendArmyObjects
    jsr.w UploadArmyColors
    rep #$20
    lda.l JOY2L
    sta.b c3PadTwo
    lda.l JOY1L
    sta.b c3PadOne
    cmp.w #$3030
    bne TickSecondC3Frame
    jsr.w RequestArmyReset
TickSecondC3Frame:
    sep #$20
    jsr.w CommitArmyRegisters
    inc.b c3FrameCount
    pld
    plb
    ply
    plx
    rep #$20
    pla
    plp
    rti
SecondC3VBlankEnd:
.ENDS

; Ending captions. Same register protocol. Always call B67E and omit the chord test.
.BANK 3 SLOT 0
.ORG $FC62
.SECTION "ThirdC3VBlank" FORCE
ThirdC3VBlank:
    php
    rep #$20
    pha
    rep #$10
    phx
    phy
    phb
    phd
    lda.w #$0300
    tcd
    sep #$20
    lda.b #$7F
    pha
    plb
    cmp.l RDNMI
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    jsr.w DrainArmyGlyphs
    jsr.w TransferArmyLayers
    lda.b #$80
    sta.l VMAIN
    jsr.w TransferCaptionBlocks
    jsr.w SendArmyObjects
    jsr.w UploadArmyColors
    rep #$20
    lda.l JOY2L
    sta.b c3PadTwo
    lda.l JOY1L
    sta.b c3PadOne
    sep #$20
    jsr.w CommitArmyRegisters
    inc.b c3FrameCount
    pld
    plb
    ply
    plx
    rep #$20
    pla
    plp
    rti
ThirdC3VBlankEnd:
.ENDS

; Static. Shift through the lowest pending bit. Return its one-based index
; times two in X, or zero if empty. SEP preserves the Z result from TAX.
.BANK 4 SLOT 0
.ORG $000C
.SECTION "NextC4Task" FORCE
NextC4Task:
    rep #$30
    ldx.b c4TaskBit
    lda.b c4Tasks
    beq SetC4TaskIndex
ShiftC4Task:
    lsr a
    inx
    bcc ShiftC4Task
    sta.b c4Tasks
    stx.b c4TaskBit
    txa
    asl a
SetC4TaskIndex:
    tax
    sep #$30
EmptyC4Task:
    rts
NextC4TaskEnd:
.ENDS

; Static. D=0A00. Save the previous mask and index on the interrupt stack.
; Use the byte mask at BD and a zero bit index. X=2 addresses the first word.
.BANK 4 SLOT 0
.ORG $407A
.SECTION "C4TaskVBlank" FORCE
C4TaskVBlank:
    php
    phb
    phd
    rep #$38
    pha
    phx
    phy
    sep #$30
    lda.b #$00
    pha
    plb
    stz.w MDMAEN
    stz.w HDMAEN
    rep #$30
    lda.w #$0A00
    tcd
    lda.b c4Tasks
    pha
    lda.b c4TaskBit
    pha
    inc.b c4FrameCount
    lda.b c4PendingTasks
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
DispatchC4Task:
    jsr.w NextC4Task
    beq FinishC4Tasks
    jsr (C4TaskWords-2,x)
    bra DispatchC4Task          ; JSR returns here. The table starts two bytes later.
C4TaskVBlankEnd:
.ENDS

; Static. Final services and blinking mask, then update play time unless
; bit 3 of BE inhibits it. A matching reset chord tests the sound mailbox.
.BANK 4 SLOT 0
.ORG $40C6
.SECTION "FinishC4Tasks" FORCE
FinishC4Tasks:
    jsr.w UpdateTradePlane
    jsr.w RunTradeDma
    lda.b $CB
    ora.b $DB
    bne CheckC4Blink
    jsr.w ReadTradeButtons
CheckC4Blink:
    lda.b c4FrameCount
    bit.b #$0F
    bne CheckC4Clock
    bit.b #$10
    bne EnableC4BlinkBits
    lda.b $A3
    trb.w $1A02
    bra CheckC4Clock
EnableC4BlinkBits:
    lda.b $A3
    tsb.w $1A02
CheckC4Clock:
    lda.b #$7E
    pha
    plb
    lda.b $BE
    bit.b #$08
    bne TestC4PadReset
    lda.w wPlayFrames
    inc a
    cmp.b #$3C
    bcc StoreC4Frames
    lda.w wPlaySeconds
    inc a
    cmp.b #$3C
    bcc StoreC4Seconds
    lda.w wPlayMinutes
    inc a
    cmp.b #$3C
    bcc StoreC4Minutes
    lda.w wPlayHours
    inc a
    cmp.b #$63                  ; The comparison uses 99, not 100.
    bcc StoreC4Hours
    lda.b #$00
StoreC4Hours:
    sta.w wPlayHours
    lda.b #$00
StoreC4Minutes:
    sta.w wPlayMinutes
    lda.b #$00
StoreC4Seconds:
    sta.w wPlaySeconds
    lda.b #$00
StoreC4Frames:
    sta.w wPlayFrames
    lda.w wPlayHours
    ora.w wPlayMinutes
    ora.w wPlaySeconds
    ora.w wPlayFrames
    bne TestC4PadReset
    lda.b #$63                  ; An all-zero result becomes 99:59:59 with 59 ticks.
    sta.w wPlayHours
    lda.b #$3B
    sta.w wPlayMinutes
    sta.w wPlaySeconds
    sta.w wPlayFrames
TestC4PadReset:
    rep #$30
    lda.b c4Controller
    cmp.w #$3030
    bne UnwindC4Tasks
    lda.w wSoundCommand
    bne UnwindC4Tasks
    brl RestartC4FromPad
UnwindC4Tasks:
    pla
    sta.b c4TaskBit
    pla
    sta.b c4Tasks
    ply
    plx
    pla
    pld
    plb
    plp
    rti
FinishC4TasksEnd:
.ENDS

; Static. The installed IRQ target consists only of RTI.
.BANK 4 SLOT 0
.ORG $4165
.SECTION "ReturnC4Irq" FORCE
ReturnC4Irq:
    rti
ReturnC4IrqEnd:
.ENDS

; Static. Send F0, blank and disable transfers, then JML into ResetEntry
; through its C0 mirror. Leave the interrupt frame behind.
.BANK 4 SLOT 0
.ORG $4166
.SECTION "RestartC4FromPad" FORCE
RestartC4FromPad:
    sep #$30
    lda.b #$00
    pha
    plb
    lda.b #$F0
    sta.w wSoundCommand
    jsl.l ProcessSoundCommand
    lda.b #$80
    sta.w INIDISP
    stz.w NMITIMEN
    stz.w MDMAEN
    stz.w HDMAEN
    jml.l ResetEntry
RestartC4FromPadEnd:
.ENDS

; Static. Set S=1FFF and DBR=00 before replacing both interrupt slots.
.BANK 4 SLOT 0
.ORG $4290
.SECTION "InstallC4TaskHandlers" FORCE
InstallC4TaskHandlers:
    sep #$20
    rep #$DB
    ldx.w #$1FFF
    txs
    lda.b #$00
    pha
    plb
    ldx.w #C4TaskVBlank
    stx.w wNmiTarget
    lda.b #:C4TaskVBlank
    sta.w wNmiTarget+$2
    ldx.w #ReturnC4Irq
    stx.w wIrqTarget
    lda.b #:ReturnC4Irq
    sta.w wIrqTarget+$2
InstallC4TaskHandlersEnd:
.ENDS

; Static. Save both pointers as three words at 1210 before switching.
; The middle word spans the NMI bank byte and IRQ low byte.
.BANK 4 SLOT 0
.ORG $BF50
.SECTION "SaveAndInstallC4Handlers" FORCE
SaveAndInstallC4Handlers:
    php
    phb
    phd
    rep #$38
    pha
    phx
    phy
    lda.w #$0A00
    tcd
    sep #$20
    lda.b #$7E
    pha
    plb
    ldx.w wNmiTarget
    stx.w wC4SavedVectors
    ldx.w wNmiTarget+$2
    stx.w wC4SavedVectors+$2
    ldx.w wIrqTarget+$1
    stx.w wC4SavedVectors+$4
    ldx.w #C4TaskVBlank
    stx.w wNmiTarget
    lda.b #:C4TaskVBlank
    sta.w wNmiTarget+$2
    ldx.w #ReturnC4Irq
    stx.w wIrqTarget
    lda.b #:ReturnC4Irq
    sta.w wIrqTarget+$2
SaveAndInstallC4HandlersEnd:
.ENDS

; Static. Mask interrupts and both DMA enables. Restore the three saved
; words and caller registers before the near return.
.BANK 4 SLOT 0
.ORG $C43E
.SECTION "RestoreC4TaskHandlers" FORCE
RestoreC4TaskHandlers:
    lda.b #$00
    sta.l NMITIMEN
    sta.l MDMAEN
    sta.l HDMAEN
    rep #$30
    lda.w wC4SavedVectors
    sta.w wNmiTarget
    lda.w wC4SavedVectors+$2
    sta.w wNmiTarget+$2
    lda.w wC4SavedVectors+$4
    sta.w wIrqTarget+$1
    ply
    plx
    pla
    pld
    plb
    plp
    rts
RestoreC4TaskHandlersEnd:
.ENDS

; Static. Save NMI at 7E:2B18 and install a second C5 handler. D=0600.
.BANK 5 SLOT 0
.ORG $0007
.SECTION "InstallC5PacketHandler" FORCE
InstallC5PacketHandler:
    clc
    xce
    phb
    php
    rep #$20
    rep #$10
    pha
    phx
    phy
    phd
    lda.w #$0600
    tcd
    lda.l wNmiTargetLong
    sta.l $7E2B18
    lda.w #C5PacketVBlank
    sta.l wNmiTargetLong
    sep #$20
    lda.l wNmiTargetLong+$2
    sta.l $7E2B1A
    lda.b #:C5PacketVBlank
    sta.l wNmiTargetLong+$2
InstallC5PacketHandlerEnd:
.ENDS

; Static. Clear DMA and HDMA before restoring the NMI bank and word.
.BANK 5 SLOT 0
.ORG $0C88
.SECTION "RestoreC5PacketHandler" FORCE
RestoreC5PacketHandler:
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    lda.w wC5SavedNmi+$2
    sta.l wNmiTargetLong+$2
    rep #$20
    lda.w wC5SavedNmi
    sta.l wNmiTargetLong
RestoreC5PacketHandlerEnd:
.ENDS

; Static. D=0600, DBR=7E. Channel 0 sends the 544-byte OAM shadow
; and two 16-color ranges at CGRAM indices 00 and E0.
.BANK 5 SLOT 0
.ORG $1D85
.SECTION "C5PacketVBlank" FORCE
C5PacketVBlank:
    php
    rep #$20
    pha
    rep #$10
    phx
    phy
    phb
    phd
    lda.w #$0600
    tcd
    sep #$20
    lda.b #$7E
    pha
    plb
    cmp.l RDNMI
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    lda.b #$00
    sta.l OAMADDL
    sta.l OAMADDH
    lda.b #$00
    sta.l DMAP0
    lda.b #$04
    sta.l BBAD0
    rep #$20
    lda.w #wMenuOam
    sta.l A1TL0
    lda.w #$0220
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$00
    sta.l CGADD
    lda.b #$00
    sta.l DMAP0
    lda.b #$22
    sta.l BBAD0
    rep #$20
    lda.w #$3CD0
    sta.l A1TL0
    lda.w #$0020
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$E0
    sta.l CGADD
    rep #$20
    lda.w #$3CF0
    sta.l A1TL0
    lda.w #$0020
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
C5PacketVBlankEnd:
.ENDS

; Static. The first optional transfer cycles five C0-byte low-lane rows.
; The second uses an eight-byte descriptor. Restore channel controls,
; sample pad one and apply the masks before the register pulls.
.BANK 5 SLOT 0
.ORG $1E35
.SECTION "UploadC5Packets" FORCE
UploadC5Packets:
    lda.w wC5RowIndex
    cmp.b #$FF
    beq TestC5VideoPacket
    lda.b #$00
    sta.l VMAIN
    lda.b #$00
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w wC5RowIndex
    and.w #$00FF
    asl a
    tax
    lda.l PacketRowDestinations,x             ; Five VRAM destination words at C5:1D71.
    sta.l VMADDL
    lda.l PacketRowSources,x             ; Five bank-7E source words at C5:1D7B.
    sta.l A1TL0
    lda.w #$00C0
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.w wC5RowIndex
    inc a
    cmp.b #$05
    bcc StoreC5Row
    lda.b #$00
StoreC5Row:
    sta.w wC5RowIndex
    lda.b #$80
    sta.l VMAIN
TestC5VideoPacket:
    lda.w wC5VideoPacket
    cmp.b #$FF
    beq CommitC5PacketRegisters
    lda.b #$80
    sta.l VMAIN
    lda.w wC5VideoPacket+$6
    sta.l DMAP0
    lda.w wC5VideoPacket+$7
    sta.l BBAD0
    rep #$20
    lda.w wC5VideoPacket+$2
    sta.l VMADDL
    lda.w wC5VideoPacket
    sta.l A1TL0
    lda.w wC5VideoPacket+$4
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$FF
    sta.w wC5VideoPacket
CommitC5PacketRegisters:
    jsr.w WriteAtlasRegisters
    rep #$20
    lda.w wC5ChannelSetup
    sta.l DMAP0
    lda.w wC5ChannelSetup+$2
    sta.l A1TL0
    sep #$20
    lda.w wC5ChannelSetup+$4
    sta.l DASB0
    sta.l A1B0
    rep #$20
    lda.l JOY1L
    sta.b altPadOne
    sep #$20
    inc.b altFrameCount
    lda.b menuDmaMask
    sta.l MDMAEN
    lda.b menuHdmaMask
    sta.l HDMAEN
    pld
    plb
    ply
    plx
    rep #$20
    pla
    plp
    rti
UploadC5PacketsEnd:
.ENDS

; Static alternate menu exit. Restore NMI from 3D80, ending in A8.
.BANK 5 SLOT 0
.ORG $835A
.SECTION "RestoreMenuNmiOne" FORCE
RestoreMenuNmiOne:
    lda.w wSavedNmiTarget+$2
    sta.l wNmiTargetLong+$2
    rep #$20
    lda.w wSavedNmiTarget
    sta.l wNmiTargetLong
    sep #$20
RestoreMenuNmiOneEnd:
.ENDS

; Static alternate menu exit. Restore NMI from 3D80, ending in A8.
.BANK 5 SLOT 0
.ORG $8588
.SECTION "RestoreMenuNmiTwo" FORCE
RestoreMenuNmiTwo:
    lda.w wSavedNmiTarget+$2
    sta.l wNmiTargetLong+$2
    rep #$20
    lda.w wSavedNmiTarget
    sta.l wNmiTargetLong
    sep #$20
RestoreMenuNmiTwoEnd:
.ENDS

; Static alternate menu exit. Restore NMI from 3D80, ending in A8.
.BANK 5 SLOT 0
.ORG $C212
.SECTION "RestoreMenuNmiThree" FORCE
RestoreMenuNmiThree:
    lda.w wSavedNmiTarget+$2
    sta.l wNmiTargetLong+$2
    rep #$20
    lda.w wSavedNmiTarget
    sta.l wNmiTargetLong
    sep #$20
RestoreMenuNmiThreeEnd:
.ENDS

; AE4. Save the NMI pointer at 7E:2220 before installing the EA handler.
.BANK 42 SLOT 0
.ORG $8000
.SECTION "InstallEaVideoHandler" FORCE
InstallEaVideoHandler:
    clc
    xce
    phb
    php
    rep #$20
    rep #$10
    pha
    phx
    phy
    phd
    lda.w #$0600
    tcd
    lda.l wNmiTargetLong
    sta.l $7E2220
    lda.w #EaVideoVBlank
    sta.l wNmiTargetLong
    sep #$20
    lda.l wNmiTargetLong+$2
    sta.l $7E2222
    lda.b #:EaVideoVBlank
    sta.l wNmiTargetLong+$2
InstallEaVideoHandlerEnd:
.ENDS

; AE4. Disable interrupts and DMA and restore the saved NMI address.
.BANK 42 SLOT 0
.ORG $A99E
.SECTION "RestoreEaVideoHandler" FORCE
RestoreEaVideoHandler:
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    lda.w wEaSavedNmi+$2
    sta.l wNmiTargetLong+$2
    rep #$20
    lda.w wEaSavedNmi
    sta.l wNmiTargetLong
RestoreEaVideoHandlerEnd:
.ENDS

; AE4. D=0600, DBR=7E. Select two pairs of pointers by testing bit
; zero of 3355 and 3356 separately. Each pair has a stride of F0 bytes.
.BANK 42 SLOT 0
.ORG $B2E3
.SECTION "EaVideoVBlank" FORCE
EaVideoVBlank:
    php
    rep #$20
    pha
    rep #$10
    phx
    phy
    phb
    phd
    lda.w #$0600
    tcd
    sep #$20
    lda.b #$7E
    pha
    plb
    cmp.l RDNMI
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    lda.w $3355
    and.b #$01
    beq SetFirstEaPointers
    ldx.w #$2C53
    stx.w $29F6
    ldx.w #$2D43
    stx.w $29F9
    bra CheckSecondEaPair
SetFirstEaPointers:
    ldx.w #$29FB
    stx.w $29F6
    ldx.w #$2AEB
    stx.w $29F9
CheckSecondEaPair:
    lda.w $3356
    and.b #$01
    beq SetSecondEaPointers
    ldx.w #$3103
    stx.w $2EA6
    ldx.w #$31F3
    stx.w $2EA9
    bra UploadEaFrame
SetSecondEaPointers:
    ldx.w #$2EAB
    stx.w $2EA6
    ldx.w #$2F9B
    stx.w $2EA9
EaVideoVBlankEnd:
.ENDS

; AE4. Send OAM, 256 palette entries, optionally 0800 bytes to VRAM
; and optionally 0100 bytes at VRAM 7800. A BRA skips UploadExtraSceneBlock.
.BANK 42 SLOT 0
.ORG $B34D
.SECTION "UploadEaFrame" FORCE
UploadEaFrame:
    lda.b #$00
    sta.l OAMADDL
    sta.l OAMADDH
    lda.b #$00
    sta.l DMAP0
    lda.b #$04
    sta.l BBAD0
    rep #$20
    lda.w #wMenuOam
    sta.l A1TL0
    lda.w #$0220
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$00
    sta.l CGADD
    lda.b #$00
    sta.l DMAP0
    lda.b #$22
    sta.l BBAD0
    rep #$20
    lda.w #$0200
    sta.l DASL0
    lda.w #$4019
    sta.l A1TL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$80
    sta.l VMAIN
    lda.w wEaVramWord
    cmp.b #$FF
    beq CheckEaBlock
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w wEaVramWord
    sta.l VMADDL
    lda.w #$421B
    sta.l A1TL0
    lda.w #$0800
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$FF
    sta.w wEaVramWord
CheckEaBlock:
    lda.w wEaBlockReady
    beq SkipEaPacket
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w #$7800
    sta.l VMADDL
    lda.w #$4A1C
    sta.l A1TL0
    lda.w #$0100
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    stz.w wEaBlockReady
SkipEaPacket:
    bra FinishEaFrame
UploadEaFrameEnd:
.ENDS

; Static. Apply channel 0 settings, sample pad one, increment the tick
; and trigger both channel masks. The mask offsets differ from C5.
.BANK 42 SLOT 0
.ORG $B46C
.SECTION "FinishEaFrame" FORCE
FinishEaFrame:
    jsr.w ApplySceneRegisters
    rep #$20
    lda.w wEaChannelSetup
    sta.l DMAP0
    lda.w wEaChannelSetup+$2
    sta.l A1TL0
    sep #$20
    lda.w wEaChannelSetup+$4
    sta.l DASB0
    sta.l A1B0
    rep #$20
    lda.l JOY1L
    sta.b altPadOne
    sep #$20
    inc.b altFrameCount
    lda.b eaDmaMask
    sta.l MDMAEN
    lda.b eaHdmaMask
    sta.l HDMAEN
    pld
    plb
    ply
    plx
    rep #$20
    pla
    plp
    rti
FinishEaFrameEnd:
.ENDS

; Static. D=0900, DBR=7E. Replace both interrupt slots.
.BANK 62 SLOT 0
.ORG $A000
.SECTION "InstallFeHandlers" FORCE
InstallFeHandlers:
    sep #$20
    rep #$10
    ldx.w #$0900
    phx
    pld
    lda.b #$7E
    pha
    plb
    ldx.w #FeRedirectVBlank
    stx.w wNmiTarget
    lda.b #:FeRedirectVBlank
    sta.w wNmiTarget+$2
    ldx.w #FeBlankIrq
    stx.w wIrqTarget
    lda.b #:FeBlankIrq
    sta.w wIrqTarget+$2
InstallFeHandlersEnd:
.ENDS

; Static. Push nine register bytes. Preserve the CPU-stacked return PC
; and bank in 09FA..09FC, substituting a trampoline for the RTI destination.
.BANK 62 SLOT 0
.ORG $A032
.SECTION "FeRedirectVBlank" FORCE
FeRedirectVBlank:
    rep #$20
    rep #$10
    pha
    phx
    phy
    phd
    phb
    tsx
    lda.l $00000B,x             ; S+10 holds P. S+11 is the interrupted PC.
    sta.w wFeResume
    lda.w #ResumeAfterFeVBlank
    sta.l $00000B,x
    sep #$20
    lda.l $00000D,x             ; S+13 holds the interrupted program bank.
    sta.w wFeResume+$2
    lda.b #:ResumeAfterFeVBlank
    sta.l $00000D,x
    ldx.w #$0900
    phx
    pld
    lda.b #$7E
    pha
    plb
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    lda.l RDNMI
    lda.b feDmaMask
    sta.l MDMAEN
    lda.b #$00
    sta.l MDMAEN
    jsr.w ServiceBattleVBlank
    lda.b $1B
    ora.b #$02
    sta.b $1B
    stz.b feDmaMask
    lda.b #$00
    sta.l MDMAEN
    lda.b feHdmaMask
    sta.l HDMAEN
    lda.w $100A
    sta.l TM
    lda.b feDisplay
    bne ApplyFeDisplay
    lda.b #$01
ApplyFeDisplay:
    sta.l INIDISP
    rep #$20
    plb
    pld
    ply
    plx
    pla
    rti
FeRedirectVBlankEnd:
.ENDS

; Static. Retain the interrupted index width. Blank display, acknowledge
; TIMEUP and restore Y, X and full A before RTI.
.BANK 62 SLOT 0
.ORG $A0B2
.SECTION "FeBlankIrq" FORCE
FeBlankIrq:
    rep #$20
    pha
    phx
    phy
    sep #$20
    lda.b #$80
    sta.l INIDISP
    lda.l TIMEUP
    rep #$20
    ply
    plx
    pla
    rti
FeBlankIrqEnd:
.ENDS

; Static. RTI has already consumed the interrupt frame. Save registers,
; optionally call C1:0003, then JML through the saved foreground address.
.BANK 62 SLOT 0
.ORG $B859
.SECTION "ResumeAfterFeVBlank" FORCE
ResumeAfterFeVBlank:
    php
    rep #$20
    rep #$10
    pha
    phx
    phy
    phd
    phb
    sep #$20
    rep #$10
    ldx.w #$0900
    phx
    pld
    lda.b #$7E
    pha
    plb
    lda.b $25
    bit.b #$20
    bne RestoreFeForeground
    jsl.l RefreshBattlePicture
RestoreFeForeground:
    rep #$20
    rep #$10
    plb
    pld
    ply
    plx
    pla
    plp
    jml [wFeResume]
ResumeAfterFeVBlankEnd:
.ENDS

; Static. Back up both 24-bit pointers at 190E before installing the FE pair.
.BANK 62 SLOT 0
.ORG $C397
.SECTION "SaveAndInstallFeHandlers" FORCE
SaveAndInstallFeHandlers:
    ldx.w wNmiTarget
    stx.w wFeSavedVectors
    lda.w wNmiTarget+$2
    sta.w wFeSavedVectors+$2
    ldx.w wIrqTarget
    stx.w wFeSavedVectors+$3
    lda.w wIrqTarget+$2
    sta.w wFeSavedVectors+$5
    ldx.w #FeRedirectVBlank
    stx.w wNmiTarget
    lda.b #:FeRedirectVBlank
    sta.w wNmiTarget+$2
    ldx.w #FeBlankIrq
    stx.w wIrqTarget
    lda.b #:FeBlankIrq
    sta.w wIrqTarget+$2
    rtl
SaveAndInstallFeHandlersEnd:
.ENDS

; Static. Recover both pointers from 190E..1913 with X16 and A8.
.BANK 62 SLOT 0
.ORG $EE67
.SECTION "RestoreFeHandlers" FORCE
RestoreFeHandlers:
    ldx.w wFeSavedVectors
    stx.w wNmiTarget
    lda.w wFeSavedVectors+$2
    sta.w wNmiTarget+$2
    ldx.w wFeSavedVectors+$3
    stx.w wIrqTarget
    lda.w wFeSavedVectors+$5
    sta.w wIrqTarget+$2
RestoreFeHandlersEnd:
.ENDS

; Static. Point both vectors at the short transfer service.
.BANK 63 SLOT 0
.ORG $9471
.SECTION "InstallTransferVBlank" FORCE
InstallTransferVBlank:
    rep #$20
    lda.w #TransferVBlank
    sta.l wNmiTarget
    sta.l wIrqTarget
    sep #$20
    lda.b #:TransferVBlank
    sta.l wIrqTarget+$2
    sta.l wNmiTarget+$2
InstallTransferVBlankEnd:
.ENDS

; Static. Reinstall FieldVBlank for both slots and return long.
.BANK 63 SLOT 0
.ORG $9523
.SECTION "RestoreFieldVectorsFirst" FORCE
RestoreFieldVectorsFirst:
    rep #$20
    lda.w #FieldVBlank
    sta.l wIrqTarget
    sta.l wNmiTarget
    sep #$20
    lda.b #:FieldVBlank
    sta.l wNmiTarget+$2
    sta.l wIrqTarget+$2
    rtl
RestoreFieldVectorsFirstEnd:
.ENDS

; Static. Reinstall FieldVBlank for both slots and return long.
.BANK 63 SLOT 0
.ORG $95FA
.SECTION "RestoreFieldVectorsSecond" FORCE
RestoreFieldVectorsSecond:
    rep #$20
    lda.w #FieldVBlank
    sta.l wIrqTarget
    sta.l wNmiTarget
    sep #$20
    lda.b #:FieldVBlank
    sta.l wNmiTarget+$2
    sta.l wIrqTarget+$2
    rtl
RestoreFieldVectorsSecondEnd:
.ENDS

; Static. DBR and D zero. Acknowledge RDNMI, apply queued masks, reset
; only the 0100 cursor and acknowledge the frame. No queue parsing here.
.BANK 63 SLOT 0
.ORG $9614
.SECTION "TransferVBlank" FORCE
TransferVBlank:
    php
    rep #$20
    pha
    sep #$20
    rep #$10
    phb
    phd
    phx
    phy
    lda.b #$00
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.w RDNMI
    lda.b #$00
    sta.w HDMAEN
    sta.w MDMAEN
    lda.b dpPendingDma
    sta.w MDMAEN
    lda.b dpPendingHdma
    sta.w HDMAEN
    stz.b dpPendingDma
    stz.b dpPendingHdma
    rep #$20
    lda.w #wQueue0100
    sta.b dpQueue0100Cursor
    sep #$20
    stz.b dpAwaitingVBlank
    ply
    plx
    pld
    plb
    rep #$20
    pla
    plp
    rti
TransferVBlankEnd:
.ENDS
