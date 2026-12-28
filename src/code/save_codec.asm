; Preserve status, bank and indices. D=0600. Operation zero
; loads, one saves and other values inspect the slot.
.BANK 5 SLOT 0
.ORG $ECCA
.SECTION "RunSlotService" FORCE
RunSlotService:
    phb
    php
    sep #$20
    phx
    phy
    lda.b #$7E
    pha
    plb
    ldx.w #wSaveBuffer
    stx.b saveBufferPointer
    lda.b #$7E
    sta.b saveBufferBank
    lda.b saveOperation
    bne CheckSaveOperation
    jsr.w LoadSelectedSlot
    bra EndSlotService
CheckSaveOperation:
    dec a
    bne InspectSlot
    jsr.w SaveSelectedSlot
    bra EndSlotService
InspectSlot:
    jsr.w ValidateSlotPreview
EndSlotService:
    ply
    plx
    plp
    plb
    rts
RunSlotServiceEnd:
.ENDS

; Pack six 41-byte records starting at offset two, then the
; common fields. Store the zero-based cursor after the copy.
.BANK 5 SLOT 0
.ORG $ECF6
.SECTION "SaveSelectedSlot" FORCE
SaveSelectedSlot:
    ldy.w #$0002
    ldx.w #$0000
    lda.b #$06
    sta.b saveMemberCount
PackPartyMember:
    jsr.w PackReserveMember
    rep #$20
    txa
    clc
    adc.w #$0080
    tax
    sep #$20
    dec.b saveMemberCount
    bne PackPartyMember
    jsr.w PackSharedSaveFields
    jsr.w WaitMenuVBlank
    ldx.w #wSaveBuffer
    stx.b saveBufferPointer
    lda.b #$7E
    sta.b saveBufferBank
    jsr.w StoreSlotWithSum
    lda.b saveIndex
    sta.l sLastSlot
    rts
SaveSelectedSlotEnd:
.ENDS

; DBR=30. Seed with index + 1. Four little-endian additions
; share carry. CPY clears it before the next group of four.
; Return 1 before touching the preview on mismatch.
.BANK 5 SLOT 0
.ORG $ED2A
.SECTION "ValidateSlotPreview" FORCE
ValidateSlotPreview:
    phb
    lda.b #$30
    sta.b saveSlotBank
    pha
    plb
    rep #$20
    lda.b saveIndex
    and.w #$0003
    asl a
    tax
    lda.l SaveSlotOffsets,x
    clc
    adc.w #$6002
    sta.b saveSlotPointer
    tay
    phy
    clc
    adc.w #$0AAA
    sta.b saveSlotEnd
    lda.w $0000,y
    sta.b saveScratch
    iny
    iny
    lda.b saveIndex
    and.w #$0003
    inc a
    clc
SumPreviewGroup:
    adc.w $0000,y
    iny
    iny
    adc.w $0000,y
    iny
    iny
    adc.w $0000,y
    iny
    iny
    adc.w $0000,y
    iny
    iny
    cpy.b saveSlotEnd
    bne SumPreviewGroup
    ply
    plb
    cmp.b saveScratch
    beq ReadSlotPreview
    lda.w #$0001
    brl ReturnPreviewStatus
ValidateSlotPreviewEnd:
.ENDS

; Build a preview at 43DE from the leading member, its
; template LP, location, clock and eight name bytes.
.BANK 5 SLOT 0
.ORG $ED7E
.SECTION "ReadSlotPreview" FORCE
ReadSlotPreview:
    sep #$20
    ldy.w #$0002
    lda [saveSlotPointer],y
    sta.b saveScratch
    ldy.w #$0000
    sta [saveBufferPointer],y
    ldy.w #$0003
    lda [saveSlotPointer],y
    ldy.w #$0001
    sta [saveBufferPointer],y
    rep #$20
    ldy.w #$0004
    lda [saveSlotPointer],y
    ldy.w #$0002
    sta [saveBufferPointer],y
    sep #$20
    ldy.w #$0006
    lda [saveSlotPointer],y
    ldy.w #$0004
    sta [saveBufferPointer],y
    lda.b saveScratch
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b saveScratch
    asl a
    clc
    adc.b saveScratch
    adc.w #$0005
    tay
    lda.w #$0600
    sta.b saveSlotEnd
    sep #$20
    lda.b #$FE
    sta.b saveTemplateBank
    lda [saveSlotEnd],y
    ldy.w #$0005
    sta [saveBufferPointer],y
    ldy.w #$0105
    lda [saveSlotPointer],y
    ldy.w #$0006
    sta [saveBufferPointer],y
    rep #$20
    ldy.w #$0102
    lda [saveSlotPointer],y
    ldy.w #$0008
    sta [saveBufferPointer],y
    ldy.w #$00F8
    lda [saveSlotPointer],y
    ldy.w #$000A
    sta [saveBufferPointer],y
    ldy.w #$00FA
    lda [saveSlotPointer],y
    ldy.w #$000C
    sta [saveBufferPointer],y
    ldy.w #$00FC
    lda [saveSlotPointer],y
    ldy.w #$000E
    sta [saveBufferPointer],y
    ldy.w #$00FE
    lda [saveSlotPointer],y
    ldy.w #$0010
    sta [saveBufferPointer],y
    sep #$20
    lda.b #$00
ReturnPreviewStatus:
    sep #$20
    rts
ReadSlotPreviewEnd:
.ENDS

; The UI already validated. Copy before expanding the party
; and globals, then refresh the leader again with restored traits.
; EEB4 restores P, so BNE here sees the caller's Z.
.BANK 5 SLOT 0
.ORG $EE1A
.SECTION "LoadSelectedSlot" FORCE
LoadSelectedSlot:
    jsr.w CopySlotToBuffer
    bne ReturnLoadStatus
    jsr.w WaitMenuVBlank
    ldx.w #wSaveBuffer
    stx.b saveBufferPointer
    lda.b #$7E
    sta.b saveBufferBank
    ldy.w #$0002
    ldx.w #$0000
    lda.b #$06
    sta.b saveMemberCount
ExpandSavedMember:
    jsr.w UnpackReserveMember
    rep #$20
    txa
    clc
    adc.w #$0080
    tax
    sep #$20
    dec.b saveMemberCount
    bne ExpandSavedMember
    jsr.w UnpackSharedSaveFields
    stz.b saveOperation
    jsr.w RestoreMemberTemplateFields
    lda.b saveIndex
    sta.l sLastSlot
    lda.b #$00
ReturnLoadStatus:
    rts
LoadSelectedSlotEnd:
.ENDS

; Copy bytes 2..AA9, check in groups of four words and commit
; the sum at +0 last. Preserve status and X.
.BANK 5 SLOT 0
.ORG $EE57
.SECTION "StoreSlotWithSum" FORCE
StoreSlotWithSum:
    php
    phx
    rep #$20
    lda.b saveIndex
    and.w #$0003
    asl a
    tax
    lda.l SaveSlotOffsets,x
    clc
    adc.w #$6002
    sta.b saveSlotPointer
    sep #$20
    lda.b #$30
    sta.b saveSlotBank
    rep #$20
    ldy.w #$0002
    lda.b saveIndex
    and.w #$0003
    inc a
    sta.b saveSum
    clc
StoreSlotGroup:
    lda [saveBufferPointer],y
    sta [saveSlotPointer],y
    iny
    iny
    adc.b saveSum
    sta.b saveSum
    lda [saveBufferPointer],y
    sta [saveSlotPointer],y
    iny
    iny
    adc.b saveSum
    sta.b saveSum
    lda [saveBufferPointer],y
    sta [saveSlotPointer],y
    iny
    iny
    adc.b saveSum
    sta.b saveSum
    lda [saveBufferPointer],y
    sta [saveSlotPointer],y
    iny
    iny
    adc.b saveSum
    sta.b saveSum
    cpy.w #$0AAA
    bne StoreSlotGroup
    lda.b saveSum
    sta [saveSlotPointer]
    plx
    plp
    rts
StoreSlotWithSumEnd:
.ENDS

; Same word groups, reversed copy. A is zero on success, 1
; otherwise. PLP restores incoming flags including Z. The ECE1 call
; requires operation zero, so EE1D sees Z set even after a bad sum.
; Slot validation before selecting load is significant.
.BANK 5 SLOT 0
.ORG $EEB4
.SECTION "CopySlotToBuffer" FORCE
CopySlotToBuffer:
    php
    phx
    rep #$20
    lda.b saveIndex
    and.w #$0003
    asl a
    tax
    lda.l SaveSlotOffsets,x
    clc
    adc.w #$6002
    sta.b saveSlotPointer
    sep #$20
    lda.b #$30
    sta.b saveSlotBank
    rep #$20
    ldy.w #$0002
    lda.b saveIndex
    and.w #$0003
    inc a
    sta.b saveSum
    clc
CopySlotGroup:
    lda [saveSlotPointer],y
    sta [saveBufferPointer],y
    iny
    iny
    adc.b saveSum
    sta.b saveSum
    lda [saveSlotPointer],y
    sta [saveBufferPointer],y
    iny
    iny
    adc.b saveSum
    sta.b saveSum
    lda [saveSlotPointer],y
    sta [saveBufferPointer],y
    iny
    iny
    adc.b saveSum
    sta.b saveSum
    lda [saveSlotPointer],y
    sta [saveBufferPointer],y
    iny
    iny
    adc.b saveSum
    sta.b saveSum
    cpy.w #$0AAA
    bne CopySlotGroup
    lda.b saveSum
    sec
    sbc [saveSlotPointer]
    beq RestoreCopyFlags
    lda.w #$0001
RestoreCopyFlags:
    plx
    plp
    rts
CopySlotToBufferEnd:
.ENDS

; Skip F30D. Pack pairs of nibbles around sixteen full bytes.
; The stored range begins at F372.
.BANK 5 SLOT 0
.ORG $F0D3
.SECTION "PackSharedSaveFields" FORCE
PackSharedSaveFields:
    stz.b rosterField
    ldx.w #$0300
    lda.b #$0D
    sta.b rosterLength
    jsr.w PackMemberRun
    ldx.w #$030E
    lda.b #$64
    sta.b rosterLength
    jsr.w PackMemberRun
    ldx.w #$0008
    lda.b #$6C
    sta.b saveScratch
PackFirstNibbleRange:
    lda.w $F36A,x
    inx
    and.b #$0F
    sta.b $39
    lda.w $F36A,x
    inx
    and.b #$0F
    asl a
    asl a
    asl a
    asl a
    ora.b $39
    sta [saveBufferPointer],y
    iny
    dec.b saveScratch
    bne PackFirstNibbleRange
    lda.b #$10
    sta.b saveScratch
PackWholeByteRange:
    lda.w $F36A,x
    inx
    sta [saveBufferPointer],y
    iny
    dec.b saveScratch
    bne PackWholeByteRange
    lda.b #$08
    sta.b saveScratch
PackLastNibbleRange:
    lda.w $F36A,x
    inx
    and.b #$0F
    sta.b $39
    lda.w $F36A,x
    inx
    and.b #$0F
    asl a
    asl a
    asl a
    asl a
    ora.b $39
    sta [saveBufferPointer],y
    iny
    dec.b saveScratch
    bne PackLastNibbleRange
PackSharedSaveFieldsEnd:
.ENDS

; F46A..F55F contains story state. Wait before copying the
; first 21 reserve records in five chunks. Omit F560.
.BANK 5 SLOT 0
.ORG $F139
.SECTION "PackFlagsAndReserve" FORCE
PackFlagsAndReserve:
    stz.b rosterField
    ldx.w #$046A
    lda.b #$F6
    sta.b rosterLength
    jsr.w PackMemberRun
    jsr.w WaitMenuVBlank
    ldx.w #wSaveBuffer
    stx.b saveBufferPointer
    lda.b #$7E
    sta.b saveBufferBank
    stz.b rosterField
    ldx.w #$0561
    lda.b #$FA
    sta.b rosterLength
    jsr.w PackMemberRun
    stz.b rosterField
    ldx.w #$065B
    lda.b #$FA
    sta.b rosterLength
    jsr.w PackMemberRun
    ldx.w #$0755
    lda.b #$FA
    sta.b rosterLength
    jsr.w PackMemberRun
    ldx.w #$084F
    lda.b #$D2
    sta.b rosterLength
    jsr.w PackMemberRun
    ldx.w #$0921
    lda.b #$30
    sta.b rosterLength
    jsr.w PackMemberRun
    ldx.w #$0951
    stz.b saveScratch
    phy
    ldy.w #$0002
PackFlagsAndReserveEnd:
.ENDS

; Unused party slots carry bytes 0..40 of reserve entries
; starting at 21. Only a copy advances the reserve pointer.
.BANK 5 SLOT 0
.ORG $F190
.SECTION "PackInactiveSlots" FORCE
PackInactiveSlots:
    lda.b saveScratch
    cmp.w wPartyCount
    bcc AdvanceInactiveSlot
    lda.b #$29
    sta.b rosterLength
    phy
    jsr.w PackMemberRun
    ply
    rep #$20
    txa
    clc
    adc.w #$0030
    tax
    sep #$20
AdvanceInactiveSlot:
    rep #$20
    tya
    clc
    adc.w #$0029
    tay
    sep #$20
    inc.b saveScratch
    lda.b saveScratch
    cmp.b #$06
    bne PackInactiveSlots
PackInactiveSlotsEnd:
.ENDS

; Copy FA41..FA5B and FA49..FAFF including the overlap,
; then three pages FB00..FDFF. Stop at AA5, five bytes short.
.BANK 5 SLOT 0
.ORG $F1BC
.SECTION "PackSaveTail" FORCE
PackSaveTail:
    ply
    ldx.w #$0A41
    lda.b #$1B
    sta.b rosterLength
    jsr.w PackMemberRun
    ldx.w #$0A49
    lda.b #$80
    sta.b rosterLength
    jsr.w PackMemberRun
    ldx.w #$0AC9
    lda.b #$37
    sta.b rosterLength
    jsr.w PackMemberRun
    stz.b rosterField
    ldx.w #$0B00
    lda.b #$00
    sta.b rosterLength
    jsr.w PackMemberRun
    ldx.w #$0C00
    lda.b #$00
    sta.b rosterLength
    jsr.w PackMemberRun
    ldx.w #$0D00
    lda.b #$00
    sta.b rosterLength
    jsr.w PackMemberRun
    rts
PackSaveTailEnd:
.ENDS

; Skip play frames, expand nibble pairs and retain the full-byte
; island in between. Exact inverse on the stored domains.
.BANK 5 SLOT 0
.ORG $F1FC
.SECTION "UnpackSharedSaveFields" FORCE
UnpackSharedSaveFields:
    stz.b rosterField
    ldx.w #$0300
    lda.b #$0D
    sta.b rosterLength
    jsr.w UnpackMemberRun
    ldx.w #$030E
    lda.b #$64
    sta.b rosterLength
    jsr.w UnpackMemberRun
    ldx.w #$0008
    lda.b #$6C
    sta.b saveScratch
UnpackFirstNibbleRange:
    lda [saveBufferPointer],y
    iny
    sta.b $39
    and.b #$0F
    sta.w $F36A,x
    inx
    lda.b $39
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w $F36A,x
    inx
    dec.b saveScratch
    bne UnpackFirstNibbleRange
    lda.b #$10
    sta.b saveScratch
UnpackWholeByteRange:
    lda [saveBufferPointer],y
    iny
    sta.w $F36A,x
    inx
    dec.b saveScratch
    bne UnpackWholeByteRange
    lda.b #$08
    sta.b saveScratch
UnpackLastNibbleRange:
    lda [saveBufferPointer],y
    iny
    sta.b $39
    and.b #$0F
    sta.w $F36A,x
    inx
    lda.b $39
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w $F36A,x
    inx
    dec.b saveScratch
    bne UnpackLastNibbleRange
UnpackSharedSaveFieldsEnd:
.ENDS

; Restore the flag area then the first 21 reserve records.
.BANK 5 SLOT 0
.ORG $F25E
.SECTION "UnpackFlagsAndReserve" FORCE
UnpackFlagsAndReserve:
    stz.b rosterField
    ldx.w #$046A
    lda.b #$F6
    sta.b rosterLength
    jsr.w UnpackMemberRun
    jsr.w WaitMenuVBlank
    ldx.w #wSaveBuffer
    stx.b saveBufferPointer
    lda.b #$7E
    sta.b saveBufferBank
    stz.b rosterField
    ldx.w #$0561
    lda.b #$FA
    sta.b rosterLength
    jsr.w UnpackMemberRun
    stz.b rosterField
    ldx.w #$065B
    lda.b #$FA
    sta.b rosterLength
    jsr.w UnpackMemberRun
    ldx.w #$0755
    lda.b #$FA
    sta.b rosterLength
    jsr.w UnpackMemberRun
    ldx.w #$084F
    lda.b #$D2
    sta.b rosterLength
    jsr.w UnpackMemberRun
    ldx.w #$0921
    lda.b #$30
    sta.b rosterLength
    jsr.w UnpackMemberRun
    ldx.w #$0951
    stz.b saveScratch
    phy
    ldy.w #$0002
UnpackFlagsAndReserveEnd:
.ENDS

; Only unused party slots copy into successive reserve entries at F951.
.BANK 5 SLOT 0
.ORG $F2B5
.SECTION "UnpackInactiveSlots" FORCE
UnpackInactiveSlots:
    lda.b saveScratch
    cmp.w wPartyCount
    bcc AdvanceInactiveRead
    lda.b #$29
    sta.b rosterLength
    phy
    jsr.w UnpackMemberRun
    ply
    rep #$20
    txa
    clc
    adc.w #$0030
    tax
    sep #$20
AdvanceInactiveRead:
    rep #$20
    tya
    clc
    adc.w #$0029
    tay
    sep #$20
    inc.b saveScratch
    lda.b saveScratch
    cmp.b #$06
    bne UnpackInactiveSlots
UnpackInactiveSlotsEnd:
.ENDS

; Second FA49 copy wins in the overlap. Remainder AA5..AA9
; is checked by the caller but never read here.
.BANK 5 SLOT 0
.ORG $F2E1
.SECTION "UnpackSaveTail" FORCE
UnpackSaveTail:
    ply
    ldx.w #$0A41
    lda.b #$1B
    sta.b rosterLength
    jsr.w UnpackMemberRun
    ldx.w #$0A49
    lda.b #$80
    sta.b rosterLength
    jsr.w UnpackMemberRun
    ldx.w #$0AC9
    lda.b #$37
    sta.b rosterLength
    jsr.w UnpackMemberRun
    stz.b rosterField
    ldx.w #$0B00
    lda.b #$00
    sta.b rosterLength
    jsr.w UnpackMemberRun
    ldx.w #$0C00
    lda.b #$00
    sta.b rosterLength
    jsr.w UnpackMemberRun
    ldx.w #$0D00
    lda.b #$00
    sta.b rosterLength
    jsr.w UnpackMemberRun
    rts
UnpackSaveTailEnd:
.ENDS
