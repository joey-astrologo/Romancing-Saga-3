; 40 stores a byte at a script-selected scratch offset.
.BANK 0 SLOT 0
.ORG $2226
.SECTION "EventStoreByte" FORCE
EventStoreByte:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.w wEventScratch,x
    jmp.w AdvanceEventByte
EventStoreByteEnd:
.ENDS

; 41 stores a little-endian word. Offsets are in bytes.
.BANK 0 SLOT 0
.ORG $223C
.SECTION "EventStoreWord" FORCE
EventStoreWord:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta.w wEventScratch,x
    inc.b dpEventCursor
    sep #$20
    jmp.w AdvanceEventByte
EventStoreWordEnd:
.ENDS

; 4E advances count + 2. Zero would wrap the 16-bit loop counter.
.BANK 0 SLOT 0
.ORG $2254
.SECTION "EventSkipBytes" FORCE
EventSkipBytes:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
SkipInlineEventByte:
    inc.b dpEventCursor
    dec a
    bne SkipInlineEventByte
    sep #$20
    jmp.w AdvanceEventByte
EventSkipBytesEnd:
.ENDS

; 4D selects preset 1.
.BANK 0 SLOT 0
.ORG $2267
.SECTION "SelectTextPresetOne" FORCE
SelectTextPresetOne:
    lda.b #$01
    sta.w wTextPreset
    jmp.w AdvanceEventByte
SelectTextPresetOneEnd:
.ENDS

; 4F1A selects preset 2.
.BANK 0 SLOT 0
.ORG $226F
.SECTION "SelectTextPresetTwo" FORCE
SelectTextPresetTwo:
    lda.b #$02
    sta.w wTextPreset
    jmp.w AdvanceEventByte
SelectTextPresetTwoEnd:
.ENDS

; 4F1B selects preset 3.
.BANK 0 SLOT 0
.ORG $2277
.SECTION "SelectTextPresetThree" FORCE
SelectTextPresetThree:
    lda.b #$03
    sta.w wTextPreset
    jmp.w AdvanceEventByte
SelectTextPresetThreeEnd:
.ENDS

; 4F1D restores preset 0.
.BANK 0 SLOT 0
.ORG $227F
.SECTION "ClearTextPreset" FORCE
ClearTextPreset:
    stz.w wTextPreset
    jmp.w AdvanceEventByte
ClearTextPresetEnd:
.ENDS

; 4F24 sets the text mode byte to $20.
.BANK 0 SLOT 0
.ORG $2285
.SECTION "SetEventTextMode" FORCE
SetEventTextMode:
    lda.b #$20
    sta.w wTextMode
    jmp.w AdvanceEventByte
SetEventTextModeEnd:
.ENDS

; 4F25 clears the mode byte.
.BANK 0 SLOT 0
.ORG $228D
.SECTION "ResetEventTextMode" FORCE
ResetEventTextMode:
    stz.w wTextMode
    jmp.w AdvanceEventByte
ResetEventTextModeEnd:
.ENDS

; 4F1C saves the two-byte action for the event tick's cancel path.
.BANK 0 SLOT 0
.ORG $2293
.SECTION "ArmEventCancel" FORCE
ArmEventCancel:
    lda.b #$01
    sta.w wEventCancelEnabled
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta.w wEventCancelAction
    inc.b dpEventCursor
    sep #$20
    jmp.w AdvanceEventByte
ArmEventCancelEnd:
.ENDS

; 4F17 reads a nibble and an immediate and writes their 16-bit sum.
.BANK 0 SLOT 0
.ORG $2782
.SECTION "AddFlagToImmediate" FORCE
AddFlagToImmediate:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    jsr.w ReadEventFlag
    rep #$20
    and.w #$00FF
    sta.b dpEventArgument
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    clc
    adc.b dpEventArgument
    sta.b dpEventArgument
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    lda.b dpEventArgument
    sta.w wEventScratch,x
    sep #$20
    jmp.w AdvanceEventByte
AddFlagToImmediateEnd:
.ENDS

; 4F3F requests the full byte range and stores the result.
.BANK 0 SLOT 0
.ORG $27B2
.SECTION "RandomEventByte" FORCE
RandomEventByte:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    sep #$20
    lda.b #$FF
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    sta.w wEventScratch,x
    jmp.w AdvanceEventByte
RandomEventByteEnd:
.ENDS

; 4F2D stores one immediate. Consumer remains to be traced.
.BANK 0 SLOT 0
.ORG $27CD
.SECTION "SetEventParam9D" FORCE
SetEventParam9D:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.w wEventParam9D
    jmp.w AdvanceEventByte
SetEventParam9DEnd:
.ENDS

; 4F36 obtains the flag ID from scratch. Reset to zero at eight.
.BANK 0 SLOT 0
.ORG $27DB
.SECTION "CycleEventFlag" FORCE
CycleEventFlag:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    sep #$20
    lda.w wEventScratch,x
    sta.b dpEventTemp
    jsr.w ReadEventFlag
    inc a
    cmp.b #$08
    bcc StoreCycledFlag
    lda.b #$00
StoreCycledFlag:
    pha
    lda.b dpEventTemp
    sta.b dpEventArgument
    pla
    jsr.w WriteEventFlag
    jmp.w AdvanceEventByte
CycleEventFlagEnd:
.ENDS

; 4F1E saturating add to a whole packed byte, ignoring nibble boundaries.
.BANK 0 SLOT 0
.ORG $2802
.SECTION "AddFlagByte" FORCE
AddFlagByte:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    clc
    adc.l wPackedFlagsLong,x
    bcc StoreFlagSum
    lda.b #$FF
StoreFlagSum:
    sta.l wPackedFlagsLong,x
    jmp.w AdvanceEventByte
AddFlagByteEnd:
.ENDS

; 4F1F writes a whole byte in the same array.
.BANK 0 SLOT 0
.ORG $2822
.SECTION "WriteFlagByte" FORCE
WriteFlagByte:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.l wPackedFlagsLong,x
    jmp.w AdvanceEventByte
WriteFlagByteEnd:
.ENDS

; 4F2B expand a single nibble to one scratch byte.
.BANK 0 SLOT 0
.ORG $2839
.SECTION "FlagToScratch" FORCE
FlagToScratch:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    jsr.w ReadEventFlag
    sta.b dpEventArgument
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    sep #$20
    lda.b dpEventArgument
    sta.w wEventScratch,x
    jmp.w AdvanceEventByte
FlagToScratchEnd:
.ENDS

; 4F2C clamp a scratch byte to 15 before writing a nibble.
.BANK 0 SLOT 0
.ORG $285A
.SECTION "ScratchToFlag" FORCE
ScratchToFlag:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    inc.b dpEventCursor
    sep #$20
    lda.w wEventScratch,x
    cmp.b #$10
    bcc PackScratchNibble
    lda.b #$0F
PackScratchNibble:
    pha
    lda [dpEventCursor]
    sta.b dpEventArgument
    pla
    jsr.w WriteEventFlag
    jmp.w AdvanceEventByte
ScratchToFlagEnd:
.ENDS

; 4F20 copy a raw byte to scratch.
.BANK 0 SLOT 0
.ORG $287D
.SECTION "ReadFlagByte" FORCE
ReadFlagByte:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tay
    sep #$20
    lda.l wPackedFlagsLong,x
    sta.w wEventScratch,y
    jmp.w AdvanceEventByte
ReadFlagByteEnd:
.ENDS

; 4F21 first entry if the packed byte is less than the immediate.
.BANK 0 SLOT 0
.ORG $289B
.SECTION "BranchOnFlagByte" FORCE
BranchOnFlagByte:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    inc.b dpEventCursor
    sep #$20
    lda.l wPackedFlagsLong,x
    cmp [dpEventCursor]
    bcc ChooseFlagByteEntry
    rep #$20
    inc.b dpEventCursor
    inc.b dpEventCursor
ChooseFlagByteEntry:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    cmp.b #$0C
    bcc TransferFlagByteEntry
    rts
TransferFlagByteEntry:
    rep #$20
    lda [dpEventCursor]
    xba
    sta.b dpEventArgument
    sep #$20
    jmp.w SelectEventRange
BranchOnFlagByteEnd:
.ENDS

; 4F28 writes max(0, left - right) as one byte.
.BANK 0 SLOT 0
.ORG $28D0
.SECTION "SubtractEventBytes" FORCE
SubtractEventBytes:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tay
    sep #$20
    lda.w wEventScratch,x
    sec
    sbc.w wEventScratch,y
    bcs KeepEventDifference
    lda.b #$00
KeepEventDifference:
    sta.b dpEventArgument
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    sep #$20
    lda.b dpEventArgument
    sta.w wEventScratch,x
    jmp.w AdvanceEventByte
SubtractEventBytesEnd:
.ENDS

; 4F2E add immediate to a word addressed through scratch, clamp to FFFF.
.BANK 0 SLOT 0
.ORG $2905
.SECTION "AddThroughScratchPointer" FORCE
AddThroughScratchPointer:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    lda.w wEventScratch,x
    sta.b dpEventTemp
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    sta.b dpEventArgument
    lda (dpEventTemp)
    clc
    adc.b dpEventArgument
    bcc StoreIndirectSum
    lda.w #$FFFF
StoreIndirectSum:
    sta (dpEventTemp)
    sep #$20
    jmp.w AdvanceEventByte
AddThroughScratchPointerEnd:
.ENDS

; 4F22 add two zero-extended scratch bytes to produce a word.
.BANK 0 SLOT 0
.ORG $292E
.SECTION "SumEventBytes" FORCE
SumEventBytes:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tay
    sep #$20
    lda.w wEventScratch,x
    rep #$20
    and.w #$00FF
    sta.b dpEventArgument
    lda.w wEventScratch,y
    and.w #$00FF
    clc
    adc.b dpEventArgument
    sta.b dpEventArgument
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    lda.b dpEventArgument
    sta.w wEventScratch,x
    sep #$20
    jmp.w AdvanceEventByte
SumEventBytesEnd:
.ENDS

; 4F23 schedule the hardware product while reading its destination.
.BANK 0 SLOT 0
.ORG $2969
.SECTION "MultiplyEventBytes" FORCE
MultiplyEventBytes:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tay
    sep #$20
    lda.w wEventScratch,x
    sta.l WRMPYA
    lda.w wEventScratch,y
    sta.l WRMPYB
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    lda.l RDMPYL
    sta.w wEventScratch,x
    sep #$20
    jmp.w AdvanceEventByte
MultiplyEventBytesEnd:
.ENDS

; 4F10 subtract scratch word 0 with a zero floor.
.BANK 0 SLOT 0
.ORG $29A1
.SECTION "DebitPartyFunds" FORCE
DebitPartyFunds:
    rep #$20
    lda.l wPartyFunds
    sec
    sbc.w wEventScratch
    bcs StorePartyBalance
    lda.w #$0000
StorePartyBalance:
    sta.l wPartyFunds
    sep #$20
    jmp.w AdvanceEventByte
DebitPartyFundsEnd:
.ENDS

; 4F3C subtract the double word at offset 1, preserving the low borrow.
.BANK 0 SLOT 0
.ORG $29B9
.SECTION "DebitReserveFunds" FORCE
DebitReserveFunds:
    rep #$20
    lda.l wReserveFunds
    sec
    sbc.w wEventScratch+$1
    sta.l wReserveFunds
    lda.l wReserveFunds+$2
    sbc.w wEventScratch+$3
    sta.l wReserveFunds+$2
    bcs EndReserveDebit
    lda.w #$0000
    sta.l wReserveFunds
    sta.l wReserveFunds+$2
EndReserveDebit:
    sep #$20
    jmp.w AdvanceEventByte
DebitReserveFundsEnd:
.ENDS

; 4F42 assumes a nonempty party. Any unequal pair selects entry two.
.BANK 0 SLOT 0
.ORG $2AF3
.SECTION "CompareMemberPairs" FORCE
CompareMemberPairs:
    lda.w wPartyCount
    sta.b dpEventArgument
    ldx.w #$0000
TestNextMemberPairs:
    lda.w wMemberPairs,x
    cmp.w wMemberPairs+$1,x
    bne MemberPairMismatch
    lda.w wMemberPairs+$2,x
    cmp.w wMemberPairs+$3,x
    bne MemberPairMismatch
    lda.w wMemberPairs+$4,x
    cmp.w wMemberPairs+$5,x
    bne MemberPairMismatch
    rep #$20
    txa
    clc
    adc.w #$0080
    tax
    sep #$20
    dec.b dpEventArgument
    bne TestNextMemberPairs
    jmp.w TakeFirstEntry
MemberPairMismatch:
    jmp.w TakeSecondEntry
CompareMemberPairsEnd:
.ENDS

; 4F32 compare high bytes then the low word, unsigned.
.BANK 0 SLOT 0
.ORG $2B27
.SECTION "CheckReserveFunds" FORCE
CheckReserveFunds:
    lda.l wReserveFunds+$3
    cmp.w wEventScratch+$4
    bcc TakeSecondEntry
    beq CompareReserveThirdByte
    bra TakeFirstEntry
CompareReserveThirdByte:
    lda.l wReserveFunds+$2
    cmp.w wEventScratch+$3
    bcc TakeSecondEntry
    beq CompareReserveLowWord
    bra TakeFirstEntry
CompareReserveLowWord:
    rep #$20
    lda.l wReserveFunds
    cmp.w wEventScratch+$1
    bcc TakeSecondEntry
    bra TakeFirstEntry
CheckReserveFundsEnd:
.ENDS

; 4C select first slot for funds at least the word at offset 1.
.BANK 0 SLOT 0
.ORG $2B4E
.SECTION "CheckPartyFunds" FORCE
CheckPartyFunds:
    rep #$20
    lda.l wPartyFunds
    cmp.w wEventScratch+$1
    bcc TakeSecondEntry
    bra TakeFirstEntry
CheckPartyFundsEnd:
.ENDS

; 49 select the first slot below 10000.
.BANK 0 SLOT 0
.ORG $2B5B
.SECTION "CheckFundsLimit" FORCE
CheckFundsLimit:
    rep #$20
    lda.l wPartyFunds
    cmp.w #$2710
    bcc TakeFirstEntry
CheckFundsLimitEnd:
.ENDS

; Skip one two-byte entry. A can arrive narrow or wide.
.BANK 0 SLOT 0
.ORG $2B66
.SECTION "TakeSecondEntry" FORCE
TakeSecondEntry:
    rep #$20
    inc.b dpEventCursor
    inc.b dpEventCursor
TakeSecondEntryEnd:
.ENDS

; Enter inline commands at the chosen cursor or replace the script
; with the big-endian ID there. No new return frame.
.BANK 0 SLOT 0
.ORG $2B6C
.SECTION "TakeFirstEntry" FORCE
TakeFirstEntry:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    cmp.b #$0C
    bcc TransferChosenEntry
    rts
TransferChosenEntry:
    rep #$20
    lda [dpEventCursor]
    xba
    sta.b dpEventArgument
    sep #$20
    jmp.w SelectEventRange
TakeFirstEntryEnd:
.ENDS

; 4F55 saturate at FF by suppressing a wrapping write.
.BANK 0 SLOT 0
.ORG $2DD5
.SECTION "IncrementEventByte" FORCE
IncrementEventByte:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    sep #$20
    lda.w wEventScratch,x
    inc a
    beq EndEventIncrement
    sta.w wEventScratch,x
EndEventIncrement:
    jmp.w AdvanceEventByte
IncrementEventByteEnd:
.ENDS

; 4F56 equal scratch bytes select the first entry.
.BANK 0 SLOT 0
.ORG $2DED
.SECTION "CompareEventBytes" FORCE
CompareEventBytes:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tay
    sep #$20
    lda.w wEventScratch,y
    cmp.w wEventScratch,x
    beq ChooseComparedEntry
    rep #$20
    inc.b dpEventCursor
    inc.b dpEventCursor
ChooseComparedEntry:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    cmp.b #$0C
    bcc TakeComparedTransfer
    rts
TakeComparedTransfer:
    jmp.w TransferReply
CompareEventBytesEnd:
.ENDS

; 42 select one of three entries. First free count or matching ID wins.
; Success +0, no space +2, count already at least 99 +4.
.BANK 0 SLOT 0
.ORG $2E1F
.SECTION "GrantEventItem" FORCE
GrantEventItem:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    sep #$20
    lda.w wEventScratch,x
    sta.b dpEventArgument
    ldx.w #$0000
ScanEventBag:
    lda.l wBagCountLong,x
    beq StoreGrantedItem
    lda.l wBagItemLong,x
    cmp.b dpEventArgument
    beq CheckGrantLimit
    inx
    inx
    cpx.w #$0040
    bne ScanEventBag
    rep #$20                    ; Full bag
    inc.b dpEventCursor
    inc.b dpEventCursor
    bra DecodeReplyEntry
CheckGrantLimit:
    lda.l wBagCountLong,x
    cmp.b #$63
    bcs GrantAtLimit
StoreGrantedItem:
    inc a                       ; A came from the count, including zero
    sta.l wBagCountLong,x
    lda.b dpEventArgument
    sta.l wBagItemLong,x
    rep #$20
    bra DecodeReplyEntry
GrantAtLimit:
    rep #$20
    inc.b dpEventCursor
    inc.b dpEventCursor
    inc.b dpEventCursor
    inc.b dpEventCursor
    bra DecodeReplyEntry
GrantEventItemEnd:
.ENDS

; 2F select a two-byte entry. FF uses the last row. The entry can
; begin an inline command longer than the slot.
.BANK 0 SLOT 0
.ORG $2E73
.SECTION "FollowEventChoice" FORCE
FollowEventChoice:
    lda.w wMenuChoice
    cmp.b #$FF
    bne ScaleReplyIndex
    lda.w wMenuRows
    dec a
ScaleReplyIndex:
    rep #$20
    and.w #$00FF
    beq DecodeReplyEntry
StepReplyPair:
    inc.b dpEventCursor
    inc.b dpEventCursor
    dec a
    bne StepReplyPair
DecodeReplyEntry:
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    cmp.b #$0C
    bcc TransferReply
    rts
TransferReply:
    rep #$20
    lda [dpEventCursor]
    xba
    sta.b dpEventArgument
    sep #$20
    jmp.w SelectEventRange
FollowEventChoiceEnd:
.ENDS

; 30 queue one pair then resume past all rows, including unchosen ones.
.BANK 0 SLOT 0
.ORG $2EA3
.SECTION "QueueEventChoice" FORCE
QueueEventChoice:
    rep #$20
    lda.b dpEventCursor
    sta.b dpEventArgument       ; Remember opcode address, not selected pair
    sep #$20
    lda.w wMenuChoice
    cmp.b #$FF
    bne ScaleQueuedReply
    lda.w wMenuRows
    dec a
ScaleQueuedReply:
    rep #$20
    and.w #$00FF
    beq ReadQueuedReply
StepQueuedPair:
    inc.b dpEventCursor
    inc.b dpEventCursor
    dec a
    bne StepQueuedPair
ReadQueuedReply:
    inc.b dpEventCursor
    ldy.w #$FFFF
    lda.w wEventActor
    and.w #$00FF
    cmp.w #$00FF
    beq SubmitReply
    xba
    lsr a
    lsr a
    tay
SubmitReply:
    lda [dpEventCursor]
    jsr.w EnqueueFieldAction
    lda.w wMenuRows
    and.w #$00FF
    asl a
    inc a
    clc
    adc.b dpEventArgument
    sta.b dpEventCursor
    sep #$20
    rts
QueueEventChoiceEnd:
.ENDS

; 4F16 offset zero continues. Nonzero replaces the event by current + A.
.BANK 0 SLOT 0
.ORG $2EED
.SECTION "RandomEventTransfer" FORCE
RandomEventTransfer:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    dec a
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    cmp.b #$00
    beq NoRandomTransfer
    rep #$20
    and.w #$00FF
    clc
    adc.w wCurrentEvent
    sta.b dpEventArgument
    sep #$20
    jmp.w SelectEventRange
NoRandomTransfer:
    jmp.w AdvanceEventByte
RandomEventTransferEnd:
.ENDS

; 32 use an explicit big-endian event ID. Retain the existing stack.
.BANK 0 SLOT 0
.ORG $2F14
.SECTION "ReplaceEvent" FORCE
ReplaceEvent:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    xba
    sta.b dpEventArgument
    sep #$20
    jmp.w SelectEventRange
ReplaceEventEnd:
.ENDS

; 45 scratch word points into WRAM. Equality selects the first slot.
.BANK 0 SLOT 0
.ORG $2F22
.SECTION "CompareIndirectEventByte" FORCE
CompareIndirectEventByte:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    inc.b dpEventCursor
    and.w #$00FF
    tax
    lda.w wEventScratch,x
    tax
    sep #$20
    lda.l $7E0000,x
    cmp [dpEventCursor]
    bne SkipIndirectEntry
    bra ChooseIndirectEntry
SkipIndirectEntry:
    rep #$20
    inc.b dpEventCursor
    inc.b dpEventCursor
    sep #$20
ChooseIndirectEntry:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    cmp.b #$0C
    bcs ContinueIndirectInline
    rep #$20
    lda [dpEventCursor]
    xba
    sta.b dpEventArgument
    sep #$20
    jmp.w SelectEventRange
ContinueIndirectInline:
    rts
CompareIndirectEventByteEnd:
.ENDS

; 33 test high nibble <= flag <= low nibble, inclusive.
.BANK 0 SLOT 0
.ORG $2F5F
.SECTION "BranchOnFlagRange" FORCE
BranchOnFlagRange:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    jsr.w ReadEventFlag
    pha
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventArgument
    lsr.b dpEventArgument
    lsr.b dpEventArgument
    lsr.b dpEventArgument
    lsr.b dpEventArgument
    and.b #$0F
    sta.b dpEventArgument+$1
    inc.b dpEventArgument+$1
    pla
    cmp.b dpEventArgument
    bcc SkipRangeEntry
    cmp.b dpEventArgument+$1    ; Upper endpoint was incremented before compare
    bcs SkipRangeEntry
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    cmp.b #$0C
    bcs ContinueRangeInline
    rep #$20
    lda [dpEventCursor]
    xba
    sta.b dpEventArgument
    sep #$20
    jmp.w SelectEventRange
ContinueRangeInline:
    rts
SkipRangeEntry:
    rep #$20
    inc.b dpEventCursor
    inc.b dpEventCursor
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    cmp.b #$0C
    bcs ContinueRangeInline
    rep #$20
    lda [dpEventCursor]
    xba
    sta.b dpEventArgument
    sep #$20
    jmp.w SelectEventRange
BranchOnFlagRangeEnd:
.ENDS

; 34 any set mask bit selects first. Bit 7 reverses the test.
.BANK 0 SLOT 0
.ORG $2FC1
.SECTION "BranchOnFlagMask" FORCE
BranchOnFlagMask:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    jsr.w ReadEventFlag
    pha
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventArgument+$1
    and.b #$0F
    sta.b dpEventArgument
    pla
    and.b dpEventArgument
    beq TestInvertedMiss
    lda.b dpEventArgument+$1
    bmi SkipMaskEntry
    bra ChooseMaskEntry
TestInvertedMiss:
    lda.b dpEventArgument+$1
    bmi ChooseMaskEntry
SkipMaskEntry:
    rep #$20
    inc.b dpEventCursor
    inc.b dpEventCursor
ChooseMaskEntry:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    cmp.b #$0C
    bcs ContinueMaskInline
    rep #$20
    lda [dpEventCursor]
    xba
    sta.b dpEventArgument
    sep #$20
    jmp.w SelectEventRange
ContinueMaskInline:
    rts
BranchOnFlagMaskEnd:
.ENDS

; 35 bit 7 chooses OR, otherwise AND. Only low four bits contribute.
.BANK 0 SLOT 0
.ORG $3009
.SECTION "MaskEventFlag" FORCE
MaskEventFlag:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventTemp
    jsr.w ReadEventFlag
    pha
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    bmi SetEventFlagBits
    and.b #$0F
    sta.b dpEventArgument
    pla
    and.b dpEventArgument
    bra MergeEventFlag
SetEventFlagBits:
    and.b #$0F
    sta.b dpEventArgument
    pla
    ora.b dpEventArgument
MergeEventFlag:
    pha
    lda.b dpEventTemp
    sta.b dpEventArgument
    pla
    jsr.w WriteEventFlag
    jmp.w AdvanceEventByte
MaskEventFlagEnd:
.ENDS

; 4F46 passes scratch byte zero to FF:069C.
.BANK 0 SLOT 0
.ORG $303D
.SECTION "EventCallFF069C" FORCE
EventCallFF069C:
    lda.w wEventScratch
    jsl.l ClearChestFlagLong
    jmp.w AdvanceEventByte
EventCallFF069CEnd:
.ENDS

; 47 passes scratch byte zero to the adjacent entry.
.BANK 0 SLOT 0
.ORG $3047
.SECTION "EventCallFF06A0" FORCE
EventCallFF06A0:
    lda.w wEventScratch
    jsl.l SetChestFlagLong
    jmp.w AdvanceEventByte
EventCallFF06A0End:
.ENDS

; 36 write an immediate nibble to an immediate ID.
.BANK 0 SLOT 0
.ORG $3051
.SECTION "AssignEventFlag" FORCE
AssignEventFlag:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventArgument
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    jsr.w WriteEventFlag
    jmp.w AdvanceEventByte
AssignEventFlagEnd:
.ENDS

; 37 suppress overflow at 15.
.BANK 0 SLOT 0
.ORG $3069
.SECTION "IncrementEventFlag" FORCE
IncrementEventFlag:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventTemp
    jsr.w ReadEventFlag
    inc a
    cmp.b #$10
    bcs EndFlagIncrement
    pha
    lda.b dpEventTemp
    sta.b dpEventArgument
    pla
    jsr.w WriteEventFlag
EndFlagIncrement:
    jmp.w AdvanceEventByte
IncrementEventFlagEnd:
.ENDS

; 38 suppress underflow at zero.
.BANK 0 SLOT 0
.ORG $3087
.SECTION "DecrementEventFlag" FORCE
DecrementEventFlag:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventTemp
    jsr.w ReadEventFlag
    dec a
    bmi EndFlagDecrement
    pha
    lda.b dpEventTemp
    sta.b dpEventArgument
    pla
    jsr.w WriteEventFlag
EndFlagDecrement:
    jmp.w AdvanceEventByte
DecrementEventFlagEnd:
.ENDS

; 4F52 invokes the packed flag cleanup.
.BANK 0 SLOT 0
.ORG $36D9
.SECTION "NormalizeEventFlags" FORCE
NormalizeEventFlags:
    jsr.w ClearSentinelNibbles
    jmp.w AdvanceEventByte
NormalizeEventFlagsEnd:
.ENDS

; Replace each F nibble with 0 in byte offsets 18..27.
.BANK 0 SLOT 0
.ORG $36DF
.SECTION "ClearSentinelNibbles" FORCE
ClearSentinelNibbles:
    ldx.w #$0018
NormalizeFlagPair:
    lda.w wPackedFlags,x
    sta.b dpEventArgument
    and.b #$F0
    cmp.b #$F0
    bne CheckLowerNibble
    lda.b dpEventArgument
    and.b #$0F
    sta.b dpEventArgument
CheckLowerNibble:
    lda.b dpEventArgument
    and.b #$0F
    cmp.b #$0F
    bne StoreNormalizedPair
    lda.b dpEventArgument
    and.b #$F0
    sta.b dpEventArgument
StoreNormalizedPair:
    lda.b dpEventArgument
    sta.w wPackedFlags,x
    inx
    cpx.w #$0028
    bne NormalizeFlagPair
    rts
ClearSentinelNibblesEnd:
.ENDS

; A8 = ID. Preserve X. The low ID bit is carried across the indexed load.
.BANK 0 SLOT 0
.ORG $370D
.SECTION "ReadEventFlag" FORCE
ReadEventFlag:
    sta.b dpFlagPair
    stz.b dpFlagPair+$1
    lsr.b dpFlagPair
    php                         ; Preserve parity
    phx
    ldx.b dpFlagPair
    lda.l wPackedFlagsLong,x
    plx
    plp
    bcs ExtractLowerNibble
    lsr a
    lsr a
    lsr a
    lsr a
    rts
ExtractLowerNibble:
    and.b #$0F
    rts
ReadEventFlagEnd:
.ENDS

; A8 = new value, argument = ID. Keep the other nibble unchanged.
.BANK 0 SLOT 0
.ORG $3727
.SECTION "WriteEventFlag" FORCE
WriteEventFlag:
    and.b #$0F
    sta.b dpEventTemp
    stz.b dpEventArgument+$1
    lsr.b dpEventArgument
    phx
    php
    ldx.b dpEventArgument
    lda.l wPackedFlagsLong,x
    plp
    bcs ReplaceLowerNibble
    and.b #$0F
    asl.b dpEventTemp
    asl.b dpEventTemp
    asl.b dpEventTemp
    asl.b dpEventTemp
    ora.b dpEventTemp
    sta.l wPackedFlagsLong,x
    plx
    rts
ReplaceLowerNibble:
    and.b #$F0
    ora.b dpEventTemp
    sta.l wPackedFlagsLong,x
    plx
    rts
WriteEventFlagEnd:
.ENDS
