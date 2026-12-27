; Shared slots jump to the invalid-action scan with Y still stacked.
.BANK 0 SLOT 0
.ORG $B1B3
.SECTION "SkipReservedFieldAction" FORCE
SkipReservedFieldAction:
    jmp.w SkipInvalidAction
SkipReservedFieldActionEnd:
.ENDS

; Action 17 uses its second byte as a bank-local word index. No range
; check here. The physical vector run stops at this entry minus three.
.BANK 0 SLOT 0
.ORG $B1B6
.SECTION "DispatchExtendedAction" FORCE
DispatchExtendedAction:
    lda.w wActionQueue+1,y
    rep #$20
    and.w #$00FF
    asl a
    tax                         ; X ranges beyond the table for unrecognized high arguments.
    sep #$20
    jmp (ExtendedActionHandlers,x)
DispatchExtendedActionEnd:
.ENDS

; Action 11. Save the lead actor facing and tile position with the map ID.
; Read FC:FB00 + 5 * argument, retire this action, then tail-jump to C22B.
.BANK 0 SLOT 0
.ORG $C109
.SECTION "QueueLocationTransfer" FORCE
QueueLocationTransfer:
    lda.w wFieldObjects+$F
    and.b #$03
    eor.b #$01
    sta.w wPreviousLocation
    rep #$20
    lda.w wFieldMap
    sta.w wPreviousLocation+$1
    lda.w wFieldObjects+$10
    lsr a
    lsr a
    lsr a
    sta.w wPreviousLocation+$3  ; Word store. The next byte store at FE04 overlaps its high byte.
    lda.w wFieldObjects+$12
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wPreviousLocation+$4
    lda.w wActionQueue+1,y
    beq RequestQuickBlank
    stz.w wSkipFadeOut
    bra ReadMapDescriptor
RequestQuickBlank:
    inc.w wSkipFadeOut
ReadMapDescriptor:
    ply
    rep #$20
    and.w #$00FF
    sta.b dpEventArgument
    asl a
    asl a
    clc
    adc.b dpEventArgument
    clc
    adc.w #$FB00
    sta.b dpMapDescriptor
    sep #$20
    lda.b #$FC
    sta.b dpMapDescriptor+$2
    lda [dpMapDescriptor]
    sta.w wNextMapByte
    lda.w $F46A
    and.b #$7F
    sta.w $F46A
    jsr.w RemoveActionAtY
    jmp.w BeginMapTransfer
QueueLocationTransferEnd:
.ENDS

; Static 17/54. Retire this action and run a frame without the VM
; before falling through to EnableLine112Irq.
.BANK 0 SLOT 0
.ORG $CF6B
.SECTION "QueueLineIrq" FORCE
QueueLineIrq:
    ply
    jsr.w RemoveActionAtY
    jsr.w RunFrameWithoutVm
QueueLineIrqEnd:
.ENDS

; 17/22. Remove the packet before running EDE4 on the caller stack.
.BANK 0 SLOT 0
.ORG $D48C
.SECTION "RunOpeningAction22" FORCE
RunOpeningAction22:
    ply
    jsr.w RemoveActionAtY
    jsr.w InitializeChosenLeader
    rts
RunOpeningAction22End:
.ENDS
