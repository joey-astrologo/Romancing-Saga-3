; Map the request byte, check the exclusive limit and
; negotiate the reservation. Low three command bits select
; the optional cache invalidator.
.BANK 6 SLOT 0
.ORG $019B
.SECTION "RequestApuSet" FORCE
RequestApuSet:
    rep #$20
    lda.b apuRequest
    and.w #$00FF
    tax
    sep #$20
    lda.l $C62A2A,x
    sta.b apuRequest
    cmp.l $C60CE3
    bcs FinishSoundCommand
    jsr.w NegotiateApuSet
    rep #$20
    lda.b apuCommand
    and.w #$0007
    asl a
    tax
    jsr (ApuCachePolicies,x)
RequestApuSetEnd:
.ENDS

; Scan sixteen requested IDs. Write two lists at 1D00
; and 1D20. An empty missing list skips directly to the directory.
.BANK 6 SLOT 0
.ORG $01C0
.SECTION "CollectApuBlocks" FORCE
CollectApuBlocks:
    sep #$20
    lda.b $01
    sta.b apuCurrentSet
    rep #$20
    ldx.w #$0020
CollectApuBlocksLoop0B:
    stz.w wApuNeeded-2,x
    stz.w wApuMissing-2,x
    dex
    dex
    bne CollectApuBlocksLoop0B
    ldy.w #$0020
FindLastApuSlot:
    lda.w wApuSlotID-2,y
    bne CollectApuBlocksAt21
    dey
    dey
    bne FindLastApuSlot
CollectApuBlocksAt21:
    sty.b $0C
    lda.w #$1D00
    sta.b apuSource
    lda.w #$1D20
    sta.b apuMissingPtr
    lda.b $04
    and.w #$FF00
    lsr a
    lsr a
    lsr a
    tax
    adc.w #$0020
    sta.b apuListEnd
ReadApuRequirement:
    lda.l $C610DA,x
    beq CollectApuBlocksAt60
    sta (apuSource)
    inc.b apuSource
    inc.b apuSource
    ldy.b $0C
    beq CollectApuBlocksAt54
SearchApuCache:
    cmp.w wApuSlotID-2,y
    beq CollectApuBlocksAt5A
    dey
    dey
    bne SearchApuCache
CollectApuBlocksAt54:
    sta (apuMissingPtr)
    inc.b apuMissingPtr
    inc.b apuMissingPtr
CollectApuBlocksAt5A:
    inx
    inx
    cpx.b apuListEnd
    bne ReadApuRequirement
CollectApuBlocksAt60:
    lda.w wApuMissing
    bne DiscardApuBlocks
    jmp.w BuildApuDirectory
CollectApuBlocksEnd:
.ENDS

; Clear IDs absent from the new list and compare the
; first hole with the offset just beyond the last occupied slot.
.BANK 6 SLOT 0
.ORG $0228
.SECTION "DiscardApuBlocks" FORCE
DiscardApuBlocks:
    rep #$20
    ldx.w #$0000
CheckOldApuSlot:
    lda.b apuSlotID,x
    beq DiscardApuBlocksAt21
    ldy.w #$0000
FindApuRequirement:
    cmp.w wApuNeeded,y
    beq DiscardApuBlocksAt1A
    iny
    iny
    cpy.w #$0020
    bne FindApuRequirement
    stz.b apuSlotID,x
DiscardApuBlocksAt1A:
    inx
    inx
    cpx.w #$0020
    bne CheckOldApuSlot
DiscardApuBlocksAt21:
    ldx.w #$0000
FindApuHole:
    lda.b apuSlotID,x
    beq DiscardApuBlocksAt2F
    inx
    inx
    cpx.w #$0020
    bne FindApuHole
DiscardApuBlocksAt2F:
    stx.b $0C
    ldx.w #$0020
FindApuTail:
    lda.b apuSlotID-2,x
    bne DiscardApuBlocksAt3C
    dex
    dex
    bne FindApuTail
DiscardApuBlocksAt3C:
    cpx.b $0C
    bne PackApuSlots
    jmp.w FillApuSlots
DiscardApuBlocksEnd:
.ENDS

; Port command 07. Move occupied slots down into holes.
; Send the old address, new address and size in that order.
.BANK 6 SLOT 0
.ORG $026B
.SECTION "PackApuSlots" FORCE
PackApuSlots:
    sep #$20
    lda.b #$07
    sta.w APUIO1
    ldy.w #$0000
    sty.b $0C
NextPackingTarget:
    rep #$20
    lda.w wApuSlotID,y
    bne PackApuSlotsAt81
    tyx
    bra PackApuSlotsAt1A
FindPackingSource:
    lda.b apuSlotID,x
    bne MoveApuBlock
PackApuSlotsAt1A:
    inx
    inx
    cpx.w #$0020
    bne FindPackingSource
    brl ResetApuToken
MoveApuBlock:
    lda.b apuSlotAddress,x
    sep #$20
    sta.w APUIO2
    xba
    sta.w APUIO3
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b $0C
    bne PackApuSlotsAt43
    inc.b $0C
    lda.b #$07
    cmp.w APUIO1
    bne ResetApuPacking
PackApuSlotsAt43:
    rep #$20
    lda.b apuSlotID,x
    sta.w wApuSlotID,y
    stz.b apuSlotID,x
    lda.w wApuSlotAddress,y
    sep #$20
    sta.w APUIO2
    xba
    sta.w APUIO3
    xba
    rep #$20
    clc
    adc.b apuSlotBytes,x
    sta.w wApuSlotLimit,y
    sep #$20
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    rep #$20
    lda.b apuSlotBytes,x
    sta.w wApuSlotBytes,y
    sep #$20
    sta.w APUIO2
    xba
    sta.w APUIO3
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
PackApuSlotsAt81:
    iny
    iny
    cpy.w #$0020
    bne NextPackingTarget
    bra ResetApuToken
PackApuSlotsEnd:
.ENDS

; On refusal, send a zero word and mark every requested
; block missing. Clear all sizes and all addresses after slot zero.
.BANK 6 SLOT 0
.ORG $02F5
.SECTION "ResetApuPacking" FORCE
ResetApuPacking:
    sep #$20
    lda.b #$00
    sta.w APUIO2
    sta.w APUIO3
    lda.b apuToken
    jsr.w ExchangeApuToken
    rep #$20
    ldy.w #$0020
    lda.b apuCurrentSet
    inc a
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
ResetApuPackingLoop20:
    lda.l $C610D8,x
    sta.w wApuNeeded-2,y
    sta.w wApuMissing-2,y
    lda.w #$0000
    sta.w wApuSlotID-2,y
    sta.w wApuSlotBytes-2,y
    sta.w wApuSlotAddress,y
    dex
    dex
    dey
    dey
    bne ResetApuPackingLoop20
ResetApuPackingEnd:
.ENDS

; The next packet starts with token E0.
.BANK 6 SLOT 0
.ORG $0331
.SECTION "ResetApuToken" FORCE
ResetApuToken:
    sep #$20
    lda.b #$E0
    sta.b apuToken
ResetApuTokenEnd:
.ENDS

; Append missing blocks at the first free slot. A full
; table clears the 32 ID bytes. Cache the free address at F6.
.BANK 6 SLOT 0
.ORG $0337
.SECTION "FillApuSlots" FORCE
FillApuSlots:
    sep #$20
    stz.b $0A
    ldx.w #$0000
FillApuSlotsLoop07:
    lda.b apuSlotID,x
    beq FillApuSlotsAt19
    inx
    inx
    cpx.w #$0020
    bne FillApuSlotsLoop07
    lda.b #$00
FillApuSlotsLoop14:
    sta.b $1F,x
    dex
    bne FillApuSlotsLoop14
FillApuSlotsAt19:
    ldy.w #$0000
AppendApuBlock:
    rep #$20
    lda.w wApuMissing,y
    beq SaveApuFreeSpace
    sta.b apuSlotID,x
    stx.b apuSlotIndex
    sty.b apuNewIndex
    jsr.w UploadApuSlot
    ldx.b apuSlotIndex
    ldy.b apuNewIndex
    iny
    iny
    inx
    inx
    cpy.w #$0020
    bne AppendApuBlock
    bra FillApuSlotsAt4F
SaveApuFreeSpace:
    rep #$20
    lda.b apuSlotAddress,x
    sta.b apuFree
FillApuSlotsLoop41:
    lda.w #$0000
    sta.b apuSlotLimit,x
    sta.b apuSlotBytes,x
    inx
    inx
    cpx.w #$0020
    bne FillApuSlotsLoop41
FillApuSlotsAt4F:
    sep #$20
    lda.b #$E0
    sta.b apuToken
FillApuSlotsEnd:
.ENDS

; For each of sixteen requested blocks, emit a start
; word and start plus the C6:0DDA adjustment. Unmatched
; entries receive two zero words. The search spans 40 hex bytes,
; including the size plane beyond the ID list.
.BANK 6 SLOT 0
.ORG $038C
.SECTION "BuildApuDirectory" FORCE
BuildApuDirectory:
    rep #$20
    lda.w #$1D80
    sta.b apuSource
    ldx.w #$0000
NextApuEntry:
    lda.w wApuNeeded,x
    beq SendApuDirectory
    ldy.w #$0000
FindApuDirectorySlot:
    cmp.w wApuSlotID,y
    beq ResolveApuAddress
    iny
    iny
    cpy.w #$0040
    bne FindApuDirectorySlot
    lda.w #$0000
    bra ClearApuEntry
ResolveApuAddress:
    phx
    dec a
    asl a
    tax
    lda.w wApuSlotAddress,y
    sta (apuSource)
    inc.b apuSource
    inc.b apuSource
    clc
    adc.l $C60DDA,x
    sta (apuSource)
    plx
    bra BuildApuDirectoryAt42
ClearApuEntry:
    sta (apuSource)
    inc.b apuSource
    inc.b apuSource
    sta (apuSource)
BuildApuDirectoryAt42:
    inc.b apuSource
    inc.b apuSource
    inx
    inx
    cpx.w #$0020
    bne NextApuEntry
BuildApuDirectoryEnd:
.ENDS

; Upload 32 words to 2080. Retry a rejected destination.
.BANK 6 SLOT 0
.ORG $03D9
.SECTION "SendApuDirectory" FORCE
SendApuDirectory:
    sep #$20
    lda.b #$20
    sta.w APUIO3
    lda.b #$80
    sta.w APUIO2
    lda.b #$02
    sta.w APUIO1
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b #$02
    cmp.w APUIO1
    beq SendApuDirectoryAt24
    jsr.w RetryApuTransfer
    bra SendApuDirectory
SendApuDirectoryAt24:
    ldx.w #$0000
SendApuDirectoryLoop27:
    lda.w wApuDirectory,x
    sta.w APUIO1
    lda.w $1D81,x
    sta.w APUIO2
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    inx
    inx
    cpx.w #$0040
    bne SendApuDirectoryLoop27
    lda.b #$E0
    sta.b apuToken
SendApuDirectoryEnd:
.ENDS

; First attribute plane at 2140. Index by twice ID minus two.
.BANK 6 SLOT 0
.ORG $041E
.SECTION "SendApuAttributes" FORCE
SendApuAttributes:
    sep #$20
    lda.b #$21
    sta.w APUIO3
    lda.b #$40
    sta.w APUIO2
    lda.b #$02
    sta.w APUIO1
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b #$02
    cmp.w APUIO1
    beq SendApuAttributesAt24
    jsr.w RetryApuTransfer
    bra SendApuAttributes
SendApuAttributesAt24:
    ldy.w #$0000
SendApuAttributesLoop27:
    rep #$20
    lda.w wApuNeeded,y
    dec a
    asl a
    tax
    lda.l $C60E7E,x
    sep #$20
    sta.w APUIO1
    xba
    sta.w APUIO2
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    iny
    iny
    cpy.w #$0020
    bne SendApuAttributesLoop27
    lda.b #$E0
    sta.b apuToken
SendApuAttributesEnd:
.ENDS

; Second attribute plane at 21C0 with the same indexing.
.BANK 6 SLOT 0
.ORG $046C
.SECTION "SendSecondApuAttributes" FORCE
SendSecondApuAttributes:
    sep #$20
    lda.b #$21
    sta.w APUIO3
    lda.b #$C0
    sta.w APUIO2
    lda.b #$02
    sta.w APUIO1
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b #$02
    cmp.w APUIO1
    beq SendSecondApuAttributesAt24
    jsr.w RetryApuTransfer
    bra SendSecondApuAttributes
SendSecondApuAttributesAt24:
    ldy.w #$0000
SendSecondApuAttributesLoop27:
    rep #$20
    lda.w wApuNeeded,y
    dec a
    asl a
    tax
    lda.l $C60F22,x
    sep #$20
    sta.w APUIO1
    xba
    sta.w APUIO2
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    iny
    iny
    cpy.w #$0020
    bne SendSecondApuAttributesLoop27
    lda.b #$E0
    sta.b apuToken
SendSecondApuAttributesEnd:
.ENDS

; Find the first requested ID by its low byte. Cache the
; slot offset for command 71. Reload the extra block on change.
.BANK 6 SLOT 0
.ORG $04BA
.SECTION "SelectApuReplacement" FORCE
SelectApuReplacement:
    lda.w wApuNeeded
    beq SelectApuReplacementAt14
    ldx.w #$0020
SelectApuReplacementLoop08:
    cmp.b apuSlotID-2,x
    beq SelectApuReplacementAt10
    dex
    dex
    bne SelectApuReplacementLoop08
SelectApuReplacementAt10:
    dex
    dex
    stx.b apuReplaceIndex
SelectApuReplacementAt14:
    sep #$20
    lda.b apuExtraBlock
    cmp.b apuLastBlock
    beq SelectApuReplacementAt20
    sta.b apuLastBlock
    inc.b apuReloadExtra
SelectApuReplacementAt20:
    lda.b apuReloadExtra
    beq SendApuSet
    jsr.w SendApuExtra
SelectApuReplacementEnd:
.ENDS

; Address 2200. Load a 24-bit pointer at C6:0FC6 + 3 * ID.
; A length of at least 0F00 also invalidates the extra block.
; This loop stops on negative X, unlike the slot transfer.
.BANK 6 SLOT 0
.ORG $04E1
.SECTION "SendApuSet" FORCE
SendApuSet:
    sep #$20
    lda.b #$22
    sta.w APUIO3
    lda.b #$00
    sta.w APUIO2
    lda.b #$03
    sta.w APUIO1
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b #$03
    cmp.w APUIO1
    beq SendApuSetAt24
    jsr.w RetryApuTransfer
    bra SendApuSet
SendApuSetAt24:
    rep #$20
    lda.b apuCurrentSet
    and.w #$00FF
    sta.b apuTemp
    asl a
    clc
    adc.b apuTemp
    tax
    sep #$20
    lda.l $C60FC6,x
    sta.b apuSource
    lda.l $C60FC7,x
    sta.b apuSourceHigh
    lda.l $C60FC8,x
    sta.b apuSourceBank
    ldy.b apuSource
    stz.b apuSource
    stz.b apuSourceHigh
    lda [apuSource],y
    sta.b apuRemaining
    iny
    bne SendApuSetAt55
    inc.b apuSourceBank
SendApuSetAt55:
    lda [apuSource],y
    sta.b apuRemainingHigh
    iny
    bne SendApuSetAt5E
    inc.b apuSourceBank
SendApuSetAt5E:
    ldx.b apuRemaining
    cpx.w #$0F00
    bcc SendApuSetAt67
    inc.b apuReloadExtra
SendApuSetAt67:
    rep #$20
    tya
    clc
    adc.b apuRemaining
    sep #$20
    bcc SendApuSetInBank
SendApuSetAcrossBank:
    lda [apuSource],y
    sta.w APUIO1
    iny
    bne SendApuSetAt7B
    inc.b apuSourceBank
SendApuSetAt7B:
    lda [apuSource],y
    sta.w APUIO2
    iny
    bne SendApuSetAt85
    inc.b apuSourceBank
SendApuSetAt85:
    lda [apuSource],y
    sta.w APUIO3
    iny
    bne SendApuSetAt8F
    inc.b apuSourceBank
SendApuSetAt8F:
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    dex
    dex
    dex
    bpl SendApuSetAcrossBank
    bra SendApuSetAtBB
SendApuSetInBank:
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
    bpl SendApuSetInBank
SendApuSetAtBB:
    lda.b #$E0
    sta.b apuToken
SendApuSetEnd:
.ENDS

; Send twelve triples from 1C5A + 36 * ID to F120.
; End the session, restore ready status and clip the cache.
.BANK 6 SLOT 0
.ORG $05A0
.SECTION "SendApuSetTrailer" FORCE
SendApuSetTrailer:
    rep #$20
    lda.b apuCurrentSet
    and.w #$00FF
    sta.b apuTemp
    asl a
    clc
    adc.b apuTemp
    asl a
    asl a
    sta.b apuTemp
    asl a
    clc
    adc.b apuTemp
    tay
    sep #$20
    lda.b #$5A
    sta.b apuSource
    lda.b #$1C
    sta.b apuSourceHigh
    lda.b #$C6
    sta.b apuSourceBank
    lda.b #$F1
    sta.w APUIO3
    lda.b #$20
    sta.w APUIO2
    lda.b #$03
    sta.w APUIO1
    lda.b apuToken
    jsr.w ExchangeApuToken
    sta.b apuToken
    lda.b #$03
    cmp.w APUIO1
    beq SendApuSetTrailerAt46
    jsr.w RetryApuTransfer
    bra SendApuSetTrailer
SendApuSetTrailerAt46:
    ldx.w #$000C
SendApuSetTrailerLoop49:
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
    bne SendApuSetTrailerLoop49
    jsr.w EndApuSession
    sep #$20
    lda.b #$E0
    sta.b apuStatus
    jsr.w TrimApuSlots
    jmp.w FinishSoundCommand
SendApuSetTrailerEnd:
.ENDS
