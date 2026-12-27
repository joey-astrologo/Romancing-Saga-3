; 4F26 transfer nonempty bag stacks and eligible equipment to storage.
; The member scan assumes a nonempty party.
.BANK 0 SLOT 0
.ORG $29E4
.SECTION "StorePartyItems" FORCE
StorePartyItems:
    ldx.w #$0000
CheckStackForStorage:
    lda.l wBagItemLong,x
    cmp.b #$FF
    beq NextStoredStack
    lda.l wBagCountLong,x
    beq NextStoredStack
    sta.b dpEventArgument
    lda.l wBagItemLong,x
    jsr.w AddToItemStorage
    lda.b #$FF
    sta.l wBagItemLong,x
    lda.b #$00
    sta.l wBagCountLong,x
NextStoredStack:
    inx
    inx
    cpx.w #$0040
    bne CheckStackForStorage
    lda.b #$01
    sta.b dpEventArgument
    ldx.w #$0000
    lda.l wPartyCountLong
    sta.b dpEventArgument+$2
StoreMemberSlots:
    phx
    lda.b #$08
    sta.b dpEventArgument+$1
CheckSlotForStorage:
    lda.l wEquipmentLong,x
    cmp.b #$FF
    beq NextStoredSlot
    jsr.w TestEquipmentRetention
    bne NextStoredSlot
    lda.l wEquipmentLong,x
    jsr.w AddToItemStorage
    lda.b #$FF
    sta.l wEquipmentLong,x
NextStoredSlot:
    inx
    dec.b dpEventArgument+$1
    bne CheckSlotForStorage
    rep #$20
    pla
    clc
    adc.w #$0080
    tax
    sep #$20
    dec.b dpEventArgument+$2
    bne StoreMemberSlots
    jmp.w AdvanceEventByte
StorePartyItemsEnd:
.ENDS

; Bit set in FE:9718 keeps this item equipped. X and Y preserved.
.BANK 0 SLOT 0
.ORG $2A53
.SECTION "TestEquipmentRetention" FORCE
TestEquipmentRetention:
    phx
    phy
    rep #$20
    and.w #$00FF
    pha
    lsr a
    lsr a
    lsr a
    tax
    pla
    and.w #$0007
    pha
    lda.l $FE9718,x
    ply
    beq MaskRetentionBit
ShiftRetentionBit:
    ror a
    dey
    bne ShiftRetentionBit
MaskRetentionBit:
    sep #$20
    ply
    plx
    and.b #$01
    rts
TestEquipmentRetentionEnd:
.ENDS

; Add the quantity in dpEventArgument to item A, capping at 99.
.BANK 0 SLOT 0
.ORG $2A76
.SECTION "AddToItemStorage" FORCE
AddToItemStorage:
    phx
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l wStorageLong,x
    clc
    adc.b dpEventArgument
    bcs LimitStoredCount
    cmp.b #$64
    bcc WriteStoredCount
LimitStoredCount:
    lda.b #$63
WriteStoredCount:
    sta.l wStorageLong,x
    plx
    rts
AddToItemStorageEnd:
.ENDS

; 4F27 try one of each nonzero ID count. Stop when an item has no
; matching or free bag slot. No count limit in the merge path here.
.BANK 0 SLOT 0
.ORG $2A94
.SECTION "TakeOnePerStoredItem" FORCE
TakeOnePerStoredItem:
    ldx.w #$0000
    stz.b dpEventArgument
CheckStoredItem:
    lda.l wStorageLong,x
    beq NextStorageID
    phx
    lda.b dpEventArgument
    ldx.w #$0000
SeekBagStack:
    cmp.l wBagItemLong,x
    beq MergeStoredCopy
    inx
    inx
    cpx.w #$0040
    bne SeekBagStack
    lda.b #$FF
    ldx.w #$0000
SeekBagSpace:
    cmp.l wBagItemLong,x
    beq StartStoredStack
    inx
    inx
    cpx.w #$0040
    bne SeekBagSpace
    bra StopAtFullBag
MergeStoredCopy:
    lda.l wBagCountLong,x
    inc a
    sta.l wBagCountLong,x
    bra DeductStoredCopy
StartStoredStack:
    lda.b dpEventArgument
    sta.l wBagItemLong,x
    lda.b #$01
    sta.l wBagCountLong,x
DeductStoredCopy:
    plx
    lda.l wStorageLong,x
    dec a
    sta.l wStorageLong,x
NextStorageID:
    inx
    inc.b dpEventArgument
    bne CheckStoredItem
    jmp.w AdvanceEventByte
StopAtFullBag:
    plx
    jmp.w AdvanceEventByte
TakeOnePerStoredItemEnd:
.ENDS

; Drop the saved member offset before entering the common test exit.
.BANK 0 SLOT 0
.ORG $2B85
.SECTION "FoundEquippedItem" FORCE
FoundEquippedItem:
    plx
PartyItemFound:
    jmp.w TakeFirstEntry
FoundEquippedItemEnd:
.ENDS

; 4F0F bag first, then eight equipment slots per party member.
; A match selects entry one. The bag scan compares IDs only.
.BANK 0 SLOT 0
.ORG $2B89
.SECTION "CheckPartyItem" FORCE
CheckPartyItem:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventArgument
    ldx.w #$0000
FindItemInBag:
    lda.l wBagItemLong,x
    cmp.b dpEventArgument
    beq PartyItemFound
    inx
    inx
    cpx.w #$0040
    bne FindItemInBag
    lda.l wPartyCountLong
    sta.b dpEventArgument+$1
    ldx.w #$0000
ScanMemberForItem:
    phx
    lda.b #$08
    sta.b dpEventArgument+$2
FindEquippedItem:
    lda.l wEquipmentLong,x
    cmp.b dpEventArgument
    beq FoundEquippedItem
    inx
    dec.b dpEventArgument+$2
    bne FindEquippedItem
    rep #$20
    pla
    clc
    adc.w #$0080
    tax
    sep #$20
    dec.b dpEventArgument+$1
    bne ScanMemberForItem
    rep #$20
    inc.b dpEventCursor
    inc.b dpEventCursor
    sep #$20
    jmp.w TakeFirstEntry
CheckPartyItemEnd:
.ENDS

; Decrement a stack and close the gap when it becomes empty.
.BANK 0 SLOT 0
.ORG $2BD9
.SECTION "ConsumeBagItem" FORCE
ConsumeBagItem:
    dec.w wBagCount,x
    bne EndBagConsumption
    jsr.w ShiftBagLeft
EndBagConsumption:
    jmp.w AdvanceEventByte
ConsumeBagItemEnd:
.ENDS

; Clear one equipped copy and balance the saved member offset.
.BANK 0 SLOT 0
.ORG $2BE4
.SECTION "ConsumeEquipment" FORCE
ConsumeEquipment:
    lda.b #$FF
    sta.l wEquipmentLong,x
    plx
    jmp.w AdvanceEventByte
ConsumeEquipmentEnd:
.ENDS

; 4F57 remove one matching copy from the bag or equipment.
; A miss advances to the same next command.
.BANK 0 SLOT 0
.ORG $2BEE
.SECTION "ConsumeFirstItem" FORCE
ConsumeFirstItem:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventArgument
    ldx.w #$0000
FindBagCopy:
    lda.l wBagItemLong,x
    cmp.b dpEventArgument
    beq ConsumeBagItem
    inx
    inx
    cpx.w #$0040
    bne FindBagCopy
    lda.l wPartyCountLong
    sta.b dpEventArgument+$1
    ldx.w #$0000
ScanMemberForCopy:
    phx
    lda.b #$08
    sta.b dpEventArgument+$2
FindEquippedCopy:
    lda.l wEquipmentLong,x
    cmp.b dpEventArgument
    beq ConsumeEquipment
    inx
    dec.b dpEventArgument+$2
    bne FindEquippedCopy
    rep #$20
    pla
    clc
    adc.w #$0080
    tax
    sep #$20
    dec.b dpEventArgument+$1
    bne ScanMemberForCopy
    jmp.w AdvanceEventByte
ConsumeFirstItemEnd:
.ENDS

; 4F4C move the first equipment slot into the bag or storage.
; The first FF item wins even if there is a later matching stack.
.BANK 0 SLOT 0
.ORG $2C36
.SECTION "UnequipLeaderSlot" FORCE
UnequipLeaderSlot:
    lda.l wEquipmentLong
    cmp.b #$FF
    beq EndLeaderUnequip
    ldx.w #$0000
CheckLeaderBagSlot:
    lda.l wBagItemLong,x
    cmp.b #$FF
    beq CreateLeaderStack
    lda.l wBagItemLong,x
    cmp.l wEquipmentLong
    beq MergeLeaderStack
    inx
    inx
    cpx.w #$0040
    bne CheckLeaderBagSlot
    lda.b #$01
    sta.b dpEventArgument
    lda.l wEquipmentLong
    jsr.w AddToItemStorage
    lda.b #$FF
    sta.l wEquipmentLong
EndLeaderUnequip:
    jmp.w AdvanceEventByte
CreateLeaderStack:
    lda.l wEquipmentLong
    sta.l wBagItemLong,x
    lda.b #$01
    sta.l wBagCountLong,x
    lda.b #$FF
    sta.l wEquipmentLong
    jmp.w AdvanceEventByte
MergeLeaderStack:
    lda.l wEquipmentLong
    sta.l wBagItemLong,x
    lda.l wBagCountLong,x
    inc a
    sta.l wBagCountLong,x
    lda.b #$FF
    sta.l wEquipmentLong
    jmp.w AdvanceEventByte
UnequipLeaderSlotEnd:
.ENDS

; 4F51 find a member by ID. Transfer all eight slots individually.
; An absent ID leaves the party unchanged.
.BANK 0 SLOT 0
.ORG $2C9F
.SECTION "UnequipMember" FORCE
UnequipMember:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventArgument
    lda.l wPartyCountLong
    sta.b dpEventArgument+$1
    ldx.w #$0000
FindMemberToUnequip:
    lda.w wPartyMembers,x
    cmp.b dpEventArgument
    beq StartMemberSlots
    rep #$20
    txa
    clc
    adc.w #$0080
    tax
    sep #$20
    dec.b dpEventArgument+$1
    bne FindMemberToUnequip
    jmp.w AdvanceEventByte
StartMemberSlots:
    lda.b #$08
    sta.b dpEventTemp
CheckMemberEquipment:
    lda.w wEquipment,x
    cmp.b #$FF
    beq NextMemberSlot
    ldy.w #$0000
CheckMemberBagSlot:
    lda.w wBagItem,y
    cmp.b #$FF
    beq CreateMemberStack
    lda.w wBagItem,y
    cmp.w wEquipment,x
    beq MergeMemberStack
    iny
    iny
    cpy.w #$0040
    bne CheckMemberBagSlot
    lda.b #$01
    sta.b dpEventArgument
    lda.w wEquipment,x
    jsr.w AddToItemStorage
    lda.b #$FF
    sta.w wEquipment,x
NextMemberSlot:
    inx
    dec.b dpEventTemp
    bne CheckMemberEquipment
    jmp.w AdvanceEventByte
CreateMemberStack:
    lda.w wEquipment,x
    sta.w wBagItem,y
    lda.b #$01
    sta.w wBagCount,y
    lda.b #$FF
    sta.w wEquipment,x
    inx
    dec.b dpEventTemp
    bne CheckMemberEquipment
    jmp.w AdvanceEventByte
MergeMemberStack:
    lda.w wEquipment,x
    sta.w wBagItem,y
    lda.w wBagCount,y
    inc a
    sta.w wBagCount,y
    lda.b #$FF
    sta.w wEquipment,x
    inx
    dec.b dpEventTemp
    bne CheckMemberEquipment
    jmp.w AdvanceEventByte
UnequipMemberEnd:
.ENDS

; 4F50 uses a different limit from AddToItemStorage. Clamp at FF.
.BANK 0 SLOT 0
.ORG $2D37
.SECTION "AddStorageByte" FORCE
AddStorageByte:
    rep #$20
    lda.w wEventScratch
    and.w #$00FF
    tax
    sep #$20
    lda.w wStorage,x
    clc
    adc.w wEventScratch+$1
    bcc WriteStorageByte
    lda.b #$FF
WriteStorageByte:
    sta.w wStorage,x
    jmp.w AdvanceEventByte
AddStorageByteEnd:
.ENDS

; 4F44 clear all matching slots, advancing $80 per member.
.BANK 0 SLOT 0
.ORG $2D53
.SECTION "RemoveMatchingEquipment" FORCE
RemoveMatchingEquipment:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventArgument
    lda.l wPartyCountLong
    sta.b dpEventArgument+$1
    ldx.w #$0000
CheckEquippedMember:
    phx
    lda.b #$08
    sta.b dpEventArgument+$2
CheckEquipmentID:
    lda.l wEquipmentLong,x
    cmp.b dpEventArgument
    bne NextEquipmentID
    lda.b #$FF
    sta.l wEquipmentLong,x
NextEquipmentID:
    inx
    dec.b dpEventArgument+$2
    bne CheckEquipmentID
    rep #$20
    pla
    clc
    adc.w #$0080
    tax
    sep #$20
    dec.b dpEventArgument+$1
    bne CheckEquippedMember
    jmp.w AdvanceEventByte
RemoveMatchingEquipmentEnd:
.ENDS

; 4F0E remove a matching stack. The scan still advances after a
; shift, so adjacent duplicate stacks could be skipped.
.BANK 0 SLOT 0
.ORG $2D8F
.SECTION "RemoveBagStacks" FORCE
RemoveBagStacks:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.b dpEventArgument
    ldx.w #$0000
CheckBagRemovalID:
    lda.l wBagItemLong,x
    cmp.b dpEventArgument
    bne NextBagRemovalID
    phx
    jsr.w ShiftBagLeft
    plx
NextBagRemovalID:
    inx
    inx
    cpx.w #$0040
    bne CheckBagRemovalID
    jmp.w AdvanceEventByte
RemoveBagStacksEnd:
.ENDS

; X is the even byte offset to remove. Fill the last pair with FF,00.
.BANK 0 SLOT 0
.ORG $2DB3
.SECTION "ShiftBagLeft" FORCE
ShiftBagLeft:
    cpx.w #$003E
    beq ClearLastBagSlot
    rep #$20
    lda.l wBagItemLong+$2,x
    sta.l wBagItemLong,x
    sep #$20
    inx
    inx
    bra ShiftBagLeft
ClearLastBagSlot:
    lda.b #$FF
    sta.l wBagItemLong,x
    lda.b #$00
    sta.l wBagCountLong,x
    rts
ShiftBagLeftEnd:
.ENDS
