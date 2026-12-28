.ORG $10FD

; FE transfer. The next positive token acknowledges a destination and transfer method.
ReceiveTransfer:
    mov a,x
    inc a
    and a,#$7F
    mov WorkIndex,a
WaitTransferSequence:
    mov a,HostToken
    cmp a,HostToken
    bne WaitTransferSequence
    cmp x,HostToken
    bne CheckNextToken
    mov HostToken,x
CheckNextToken:
    cmp a,WorkIndex
    bne WaitTransferSequence
    mov x,a
NextTransfer:
    bbc DriverFlags.0,LatchUploadAddress
    call !AccumulateEchoTime
LatchUploadAddress:
    movw ya,HostArg2
    movw TransferPtr,ya
    mov a,HostArg1
    cmp a,#$E0
    beq RestoreMixerCall
    mov HostArg1,a
    mov HostToken,x
    and a,#$07
    asl a
    cmp y,#$20
    bcc ForceLowRamReceiver
    cmp y,#$31
    bne CheckSpecialBuffer
    push x
    push a
    set1 MixerFlags.2
    mov a,#$0F
StopVoicesForUpload:
    mov RequestArg,a
    call !StopSelectedEffects
    pop a
    pop x
    bra StackTransferReturns
CheckSpecialBuffer:
    cmp y,!$20C1
    bne StackTransferReturns
    mov y,SpecialMask
    beq StackTransferReturns
    push x
    push a
    mov a,#$C0
    tclr1 !SpecialMask
    tset1 !EffectMask
    mov a,#$10
    bra StopVoicesForUpload
ForceLowRamReceiver:
    mov a,#$00
StackTransferReturns:
    mov y,a

; Return to NextTransfer after the selected handler, with two stacked addresses.
    mov a,#$11
    push a
    mov a,#$14
    push a
    mov a,!$1646+y
    push a
    mov a,!TransferOps+y
    push a
    mov a,!MixerPatchAddress+1
    mov y,!MixerPatchAddress+2
    movw ScanPtr,ya
    ; Replace CALL abs with MOV Y,abs. The two operand bytes remain unchanged.
    mov a,#$EC
    mov y,#$00
    mov [ScanPtr]+y,a
WaitReceiverReady:
    cmp x,HostToken
    beq WaitReceiverReady
SampleReceiverToken:
    mov x,HostToken
    cmp x,HostToken
    bne SampleReceiverToken
    mov a,#$EE
    mov HostArg1,a
    ret
RestoreMixerCall:
    mov a,!MixerPatchAddress+1
    mov y,!MixerPatchAddress+2
    movw ScanPtr,ya
    mov a,#$3F
    mov y,#$00
    mov [ScanPtr]+y,a
    mov HostArg1,#$00
    mov HostToken,x
    jmp !RestartTimers

; Patch all three store addresses, then receive ports 1..3 and echo the token on port 0.
ReceiveTriples:
    movw ya,TransferPtr
    mov !TripleFirstPort+1,a
    mov !TripleFirstPort+2,y
    mov !TripleSecondPort+1,a
    mov !TripleSecondPort+2,y
    mov !TripleThirdPort+1,a
    mov !TripleThirdPort+2,y
    mov y,#$00
    bra ReceivePortBytes
CheckTripleToken:
    cmp x,HostToken
    bne ReadTripleToken
ReceivePortBytes:
    mov a,HostArg1
TripleFirstPort:
    mov !TransferPtr+y,a
    inc y
    mov HostToken,x
    mov a,HostArg2
TripleSecondPort:
    mov !TransferPtr+y,a
    inc y
    mov a,HostArg3
TripleThirdPort:
    mov !TransferPtr+y,a
    inc y
    bmi AdvanceTripleHalfPage
WaitNextTriple:
    cmp x,HostToken
    beq WaitNextTriple
ReadTripleToken:
    mov x,HostToken
    bpl CheckTripleToken
    cmp x,HostToken
    bne ReadTripleToken
    cmp x,#$E0
    beq FinishTriples
    cmp x,#$FF
    bne WaitNextTriple
    mov a,#$F0
    cbne HostArg1,WaitNextTriple
    mov RequestArg,a
    jmp !CheckIplReset
AdvanceTripleHalfPage:
    mov a,y
    and a,#$7F
    mov y,a
    mov a,!TripleFirstPort+1
    eor a,#$80
    bmi PatchTripleLowBytes
    inc !TripleFirstPort+2
    inc !TripleSecondPort+2
    inc !TripleThirdPort+2
PatchTripleLowBytes:
    mov !TripleFirstPort+1,a
    mov !TripleSecondPort+1,a
    mov !TripleThirdPort+1,a
    bra WaitNextTriple
FinishTriples:
    ret

; The second receiver services the mixer during the transfer.
ReceiveAndService:
    movw ya,TransferPtr
    mov !ServicedFirstPort+1,a
    mov !ServicedFirstPort+2,y
    mov !ServicedSecondPort+1,a
    mov !ServicedSecondPort+2,y
    mov !ServicedThirdPort+1,a
    mov !ServicedThirdPort+2,y
    mov y,#$00
    bra ReceiveServicedPorts
CheckServicedToken:
    cmp x,HostToken
    bne At124E
ReceiveServicedPorts:
    mov a,HostArg1
ServicedFirstPort:
    mov !TransferPtr+y,a
    inc y
    mov a,HostArg2
    mov HostToken,x
ServicedSecondPort:
    mov !TransferPtr+y,a
    inc y
    mov a,HostArg3
ServicedThirdPort:
    mov !TransferPtr+y,a
    inc y
    bmi At1268
At123F:
    mov a,Timer0Count
    beq At124A
    push x
    push y
    call !ServiceDuringTransfer
    pop y
    pop x
At124A:
    cmp x,HostToken
    beq At123F
At124E:
    mov x,HostToken
    bpl CheckServicedToken
    cmp x,HostToken
    bne At124E
    cmp x,#$E0
    beq At1287
    cmp x,#$FF
    bne At123F
    mov a,#$F0
    cbne HostArg1,At123F
    mov RequestArg,a
    jmp !CheckIplReset
At1268:
    mov a,y
    and a,#$7F
    mov y,a
    mov a,!ServicedFirstPort+1
    eor a,#$80
    bmi At127C
    inc !ServicedFirstPort+2
    inc !ServicedSecondPort+2
    inc !ServicedThirdPort+2
At127C:
    mov !ServicedFirstPort+1,a
    mov !ServicedSecondPort+1,a
    mov !ServicedThirdPort+1,a
    bra At123F
At1287:
    ret

; Self-modified absolute source operands follow the destination supplied by the host.
SendBlock:
    movw ya,TransferPtr
    mov !$12A1,a
    mov !$12A2,y
    mov !$12A9,a
    mov !$12AA,y
    mov y,#$00
    bra At129E
At129A:
    cmp x,HostToken
    bne At12B8
At129E:
    mov a,HostArg1
    mov !TransferPtr+y,a
    inc y
    mov a,HostArg2
    mov HostToken,x
    mov !TransferPtr+y,a
    inc y
    bne At12B4
    inc !$12A2
    inc !$12AA
At12B4:
    cmp x,HostToken
    beq At12B4
At12B8:
    mov x,HostToken
    bpl At129A
    cmp x,HostToken
    bne At12B8
    cmp x,#$E0
    beq At12D2
    cmp x,#$FF
    bne At12B4
    mov a,#$F0
    cbne HostArg1,At12B4
    mov RequestArg,a
    jmp !CheckIplReset
At12D2:
    ret
ExchangeBlock:
    movw ya,TransferPtr
    mov !$12EC,a
    mov !$12ED,y
    mov !$12F4,a
    mov !$12F5,y
    mov y,#$00
    bra At12E9
At12E5:
    cmp x,HostToken
    bne At130E
At12E9:
    mov a,HostArg2
    mov !TransferPtr+y,a
    inc y
    mov a,HostArg3
    mov HostToken,x
    mov !TransferPtr+y,a
    inc y
    bne At12FF
    inc !$12ED
    inc !$12F5
At12FF:
    mov a,Timer0Count
    beq At130A
    push x
    push y
    call !ServiceDuringTransfer
    pop y
    pop x
At130A:
    cmp x,HostToken
    beq At12FF
At130E:
    mov x,HostToken
    bpl At12E5
    cmp x,HostToken
    bne At130E
    cmp x,#$E0
    beq At1328
    cmp x,#$FF
    bne At12FF
    mov a,#$F0
    cbne HostArg1,At12FF
    mov RequestArg,a
    jmp !CheckIplReset
At1328:
    ret
WaitTransferToken:
    mov HostToken,x
At132B:
    cmp x,HostToken
    beq At132B
At132F:
    mov x,HostToken
    cmp x,HostToken
    bne At132F
    mov a,x
    bpl WaitTransferToken
    cmp x,#$E0
    beq At134A
    cmp x,#$FF
    bne WaitTransferToken
    mov a,#$F0
    cbne HostArg1,WaitTransferToken
    mov RequestArg,a
    jmp !CheckIplReset
At134A:
    ret

; Copy a resident range. Source and destination are operands inside the copy loop.
CopyResidentBlock:
    movw ya,HostArg2
    movw $9A,ya
    mov HostToken,x
    call !TestTransferAck
    bcs At13B9
    movw ya,HostArg2
    movw WorkIndex,ya
    mov HostToken,x
    mov a,y
    beq At1387
    movw ya,TransferPtr
    mov !$1372,a
    mov !$1373,y
    movw ya,$9A
    mov !$1375,a
    mov !$1376,y
    mov y,#$00
At1371:
    mov a,!TransferPtr+y
    mov !TransferPtr+y,a
    inc y
    bne At1371
    inc $99
    inc $9B
    inc !$1373
    inc !$1376
    dbnz $9D,At1371
At1387:
    decw TransferPtr
    decw $9A
    movw ya,TransferPtr
    mov !$13A0,a
    mov !$13A1,y
    movw ya,$9A
    mov !$13A3,a
    mov !$13A4,y
    mov y,WorkIndex
    beq At13A7
At139F:
    mov a,!TransferPtr+y
    mov !TransferPtr+y,a
    dbnz y,At139F
At13A7:
    call !TestTransferAck
    bcs At13B9
    movw ya,HostArg2
    movw TransferPtr,ya
    mov HostToken,x
    call !TestTransferAck
    bcs At13B9
    bra CopyResidentBlock
At13B9:
    ret
TestTransferAck:
    cmp x,HostToken
    beq TestTransferAck
At13BE:
    mov x,HostToken
    bpl At13D8
    cmp x,HostToken
    bne At13BE
    cmp x,#$E0
    beq At13DE
    cmp x,#$FF
    bne TestTransferAck
    mov a,#$F0
    cbne HostArg1,TestTransferAck
    mov RequestArg,a
    jmp !CheckIplReset
At13D8:
    cmp x,HostToken
    beq Overlap13DF+1
    bra TestTransferAck
At13DE:
    setc
Overlap13DF:
    mov y,#$60    ; Branch to +1 executes clrc
    ret
SetTimerRate:
    mov a,RequestArg
    clrc
    adc a,#$FF
    mov1 $0089.5,c
    bcs Overlap13EE+1
    mov a,#$27
Overlap13EE:
    mov y,!$01E8    ; Branch to +1 executes mov a,#$01
    mov ApuControl,#$02
    mov Timer0Target,a
    mov ApuControl,#$03
    ret
SetTransferNibble:
    mov a,RequestArg
    and a,#$0F
    mov $D3,a
    ret
CheckIplReset:
    mov a,RequestArg
    cmp a,#$01
    bne At1410
    mov a,RequestWord
    clrc
    adc a,#$FF
    mov1 $0089.7,c
At140F:
    ret
At1410:
    cmp a,#$F0
    bne At140F

; Restore the boot ROM before transferring control back to FFC0.
    mov a,#$E0
    mov y,#$6C
    call !WriteDsp
    mov ApuControl,#$80
    jmp !IplEntry
