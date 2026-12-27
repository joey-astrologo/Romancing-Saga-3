; Long-call bootstrap entry. The routine returns through FinishSoundCommand.
.BANK 6 SLOT 0
.ORG $0000
.SECTION "BootstrapApu" FORCE
BootstrapApu:
    jmp.w UploadInitialApuBlocks
BootstrapApuEnd:
.ENDS

; Long-call command entry. The intervening byte has a separate opaque owner.
.BANK 6 SLOT 0
.ORG $0004
.SECTION "ProcessSoundCommand" FORCE
ProcessSoundCommand:
    jmp.w DispatchSoundCommand
ProcessSoundCommandEnd:
.ENDS

; CPU upload protocol only. Preserve DBR, D, P, A, X and Y on the native stack.
; Select DBR=00 and D=1C00 before using the port registers and workspace.
.BANK 6 SLOT 0
.ORG $003A
.SECTION "UploadInitialApuBlocks" FORCE
UploadInitialApuBlocks:
    phb
    phd
    php
    rep #$30
    pha
    phx
    phy
    sep #$20
    lda.b #$00
    pha
    plb
    ldx.w #wSoundCommand
    phx
    pld
    ldx.w #$BBAA                ; Two-byte ready signature on ports 0 and 1.
AwaitApuReady:
    lda.b #$F0
    sta.w APUIO1
    lda.b #$FF
    sta.w APUIO0
    cpx.w APUIO0
    bne AwaitApuReady
    ldx.w #$0000
    lda.l $C6001C
    sta.w APUIO2
    lda.l $C6001D
    sta.w APUIO3
    lda.b #$CC
    sta.w APUIO1
    sta.w APUIO0
AwaitApuStartEcho:
    cmp.w APUIO0
    bne AwaitApuStartEcho
SelectApuBlock:
    lda.b #$00                  ; X indexes two parallel word tables. B holds the byte counter.
    xba
    lda.l $C60010,x
    sta.b apuSource
    lda.l $C60011,x
    sta.b apuSource+1
    lda.b #$C6
    sta.b apuSource+2
    ldy.w #$0000
    lda [apuSource],y
    clc                         ; Length excludes its own word. Keep carry for the high byte.
    adc.b #$02
    sta.b apuBlockEnd
    iny
    lda [apuSource],y
    adc.b #$00
    sta.b apuBlockEnd+1
    iny
SendApuBlockByte:
    lda [apuSource],y
    sta.w APUIO1
    xba
    sta.w APUIO0
AwaitApuByteEcho:
    cmp.w APUIO0
    bne AwaitApuByteEcho
    inc a
    xba
    iny
    cpy.b apuBlockEnd
    bne SendApuBlockByte
    xba                         ; Next handshake adds three and avoids zero.
    inc a
    inc a
    inc a
    bne AdvanceApuBlock
    inc a
AdvanceApuBlock:
    inx
    inx
    cpx.w #$000C                ; Six blocks, two bytes per source offset.
    beq StartApuProgram
    xba
    lda.l $C6001C,x
    sta.w APUIO2
    lda.l $C6001D,x
    sta.w APUIO3
    xba
    sta.w APUIO1
    sta.w APUIO0
AwaitApuBlockEcho:
    cmp.w APUIO0
    bne AwaitApuBlockEcho
    bra SelectApuBlock
StartApuProgram:
    xba
    lda.b #$02                  ; APU entry at 0200, transfer flag zero.
    sta.w APUIO3
    lda.b #$00
    sta.w APUIO2
    lda.b #$00
    sta.w APUIO1
    xba
    sta.w APUIO0
AwaitApuEntryEcho:
    cmp.w APUIO0
    bne AwaitApuEntryEcho
    xba
    sta.w APUIO0
    ldx.w #$0100                ; Clear 1C00 through 1CFF in bank zero.
ClearSoundWorkspace:
    sta.w wSoundCommand-1,x
    dex
    bne ClearSoundWorkspace
    rep #$20
    lda.l $C6489C
    clc
    adc.w #$4F00
    sta.b $F8
    sta.b $60
    sta.b $F6
    ldx.w #$0800
DelayAfterApuStart:
    dex
    bne DelayAfterApuStart
    sep #$20
    lda.b #$00
    sta.b $FA
    lda.b #$C6
    sta.b $FB
    lda.b #$05
    sta.b $F0
    asl a                       ; F2 receives F1 minus eight times F0 modulo 256.
    asl a
    asl a
    eor.b #$FF
    inc a
    clc
    adc.b #$F1
    sta.b $F2
    stz.b $F1
    lda.b #$E0
    sta.b apuStatus
    jmp.w FinishSoundCommand
UploadInitialApuBlocksEnd:
.ENDS

; Use the bootstrap stack layout. A clear status high bit bypasses command work.
; The command path through F3 is observed. Other dispatch cases are static.
.BANK 6 SLOT 0
.ORG $0140
.SECTION "DispatchSoundCommand" FORCE
DispatchSoundCommand:
    phb
    phd
    php
    rep #$30
    pha
    phx
    phy
    sep #$20
    lda.b #$00
    pha
    plb
    ldx.w #wSoundCommand
    phx
    pld
    sep #$20
    lda.b apuStatus
    bpl FinishSoundCommand
    lda.b apuCommand
    beq FinishSoundCommand
    bmi SendApuPacket
    cmp.b #$10
    bcc FinishSoundCommand
    cmp.b #$18
    bcs CheckApuPortCommand
    and.b #$0F                  ; Commands 10 through 17 select eight bank-local word slots.
    asl a
    xba
    lda.b #$00
    pha
    xba
    pha
    plx
    jmp (ApuCommands,x)
CheckApuPortCommand:
    cmp.b #$20
    bcs CheckSoundCommand70
SendApuPacket:
    jmp.w ExchangeApuPacket
CheckSoundCommand70:
    cmp.b #$70
    bne CheckSoundCommand71
    jmp.w SelectApuExtra
CheckSoundCommand71:
    cmp.b #$71
    bne CheckSoundCommand72
    jmp.w CheckApuReplacement
CheckSoundCommand72:
    cmp.b #$72
    bne FinishSoundCommand
    jmp.w CheckApuEffect
DispatchSoundCommandEnd:
.ENDS

; Shared epilogue. Restore the saved widths after the full-width pulls.
.BANK 6 SLOT 0
.ORG $0190
.SECTION "FinishSoundCommand" FORCE
FinishSoundCommand:
    rep #$30
    stz.b apuCommand            ; A16 clears the command and first argument.
    ply
    plx
    pla
    plp
    pld
    plb
    rtl
FinishSoundCommandEnd:
.ENDS

; Exchange the four mailbox bytes. A8, X16, D=1C00, DBR=00.
; A timeout does not imply success. Test the mailbox before retrying.
.BANK 6 SLOT 0
.ORG $0614
.SECTION "ExchangeApuPacket" FORCE
ExchangeApuPacket:
    sep #$20
    lda.b apuCommand+3
    sta.w APUIO3
    lda.b apuCommand+2
    sta.w APUIO2
    lda.b apuCommand+1
    sta.w APUIO1
    xba
    lda.b apuCommand
    ldx.w #$0400
    ldy.b apuCommand+2
    sta.w APUIO0                ; Write the command last, then compare both port pairs.
    rep #$20
CompareApuReply:
    cpy.w APUIO2
    bne WaitForApuReply
    cmp.w APUIO0
    beq CheckApuCommandFC
WaitForApuReply:
    dex
    bne CompareApuReply
    lda.b apuCommand            ; A16. Retry if the first word is still nonzero.
    beq EndApuExchange
    bra ExchangeApuPacket
CheckApuCommandFC:
    sep #$20
    cmp.b #$FC
    bne EndApuExchange
    lda.b apuCommand+1
    and.b #$0F
    cmp.b $F0
    beq EndApuExchange
    jsr.w SetApuReservation
EndApuExchange:
    jmp.w FinishSoundCommand
ExchangeApuPacketEnd:
.ENDS

; Long-call wrapper with A8 and DBR=7E. Only commands 10 through 15
; can replace the first argument before submitting to bank C6.
.BANK 63 SLOT 0
.ORG $0640
.SECTION "SubmitSoundCommand" FORCE
SubmitSoundCommand:
    lda.w wSoundCommand
    cmp.b #$10
    bcc SubmitSoundMailbox
    cmp.b #$16
    bcs SubmitSoundMailbox
    lda.w wSoundArgument
    cmp.b #$13
    bne SubmitSoundMailbox
    lda.w wProtagonist          ; Substitute protagonist ID plus 13 for argument 13.
    clc
    adc.b #$13
    sta.w wSoundArgument
SubmitSoundMailbox:
    jsl.l ProcessSoundCommand
    rtl
SubmitSoundCommandEnd:
.ENDS
