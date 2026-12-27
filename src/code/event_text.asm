; 4F03 index a 24-bit pointer at 7E:C83A by byte offset and store one byte.
.BANK 0 SLOT 0
.ORG $1C9F
.SECTION "StoreEventPointerByte" FORCE
StoreEventPointerByte:
    lda.b #$7E
    sta.b dpEventPointer+$2
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    rep #$20
    and.w #$00FF
    clc
    adc.w #$C83A
    sta.b dpEventPointer
    lda [dpEventPointer]
    sta.b dpEventTemp
    inc.b dpEventPointer
    inc.b dpEventPointer
    sep #$20
    lda [dpEventPointer]
    sta.b dpEventTemp+$2
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta [dpEventTemp]
    jmp.w AdvanceEventByte
StoreEventPointerByteEnd:
.ENDS

; 4F04 same pointer, store a little-endian word.
.BANK 0 SLOT 0
.ORG $1CD1
.SECTION "StoreEventPointerWord" FORCE
StoreEventPointerWord:
    lda.b #$7E
    sta.b dpEventPointer+$2
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    rep #$20
    and.w #$00FF
    clc
    adc.w #$C83A
    sta.b dpEventPointer
    lda [dpEventPointer]
    sta.b dpEventTemp
    inc.b dpEventPointer
    inc.b dpEventPointer
    sep #$20
    lda [dpEventPointer]
    sta.b dpEventTemp+$2
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta [dpEventTemp]
    inc.b dpEventCursor
    sep #$20
    jmp.w AdvanceEventByte
StoreEventPointerWordEnd:
.ENDS

; 4F00 format a pointed byte in three two-byte glyphs.
.BANK 0 SLOT 0
.ORG $1D05
.SECTION "PrintEventPointerByte" FORCE
PrintEventPointerByte:
    lda.b #$7E
    sta.b dpEventPointer+$2
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    rep #$20
    and.w #$00FF
    clc
    adc.w #$C83A
    sta.b dpEventPointer
    lda [dpEventPointer]
    sta.b dpEventTemp
    inc.b dpEventPointer
    inc.b dpEventPointer
    sep #$20
    lda [dpEventPointer]
    sta.b dpEventTemp+$2
    lda [dpEventTemp]
    rep #$20
    and.w #$00FF
    sta.b dpEventTemp
    jsr.w FormatFiveDigits
    lda.w wDecimalGlyphs+$4
    sta.w wEventText
    lda.w wDecimalGlyphs+$6
    sta.w wEventText+$2
    lda.w wDecimalGlyphs+$8
    sta.w wEventText+$4
    ldy.w #$0006
    jmp.w EnterEventText
PrintEventPointerByteEnd:
.ENDS

; 4F01 format a pointed word in five two-byte glyphs.
.BANK 0 SLOT 0
.ORG $1D4E
.SECTION "PrintEventPointerWord" FORCE
PrintEventPointerWord:
    lda.b #$7E
    sta.b dpEventPointer+$2
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    rep #$20
    and.w #$00FF
    clc
    adc.w #$C83A
    sta.b dpEventPointer
    lda [dpEventPointer]
    sta.b dpEventTemp
    inc.b dpEventPointer
    inc.b dpEventPointer
    sep #$20
    lda [dpEventPointer]
    sta.b dpEventTemp+$2
    rep #$20
    lda [dpEventTemp]
    sta.b dpEventTemp
    jsr.w FormatFiveDigits
    lda.w wDecimalGlyphs
    sta.w wEventText
    lda.w wDecimalGlyphs+$2
    sta.w wEventText+$2
    lda.w wDecimalGlyphs+$4
    sta.w wEventText+$4
    lda.w wDecimalGlyphs+$6
    sta.w wEventText+$6
    lda.w wDecimalGlyphs+$8
    sta.w wEventText+$8
    ldy.w #$000A
    jmp.w EnterEventText
PrintEventPointerWordEnd:
.ENDS

; 4F18 emit the high byte first, most significant nibble first.
.BANK 0 SLOT 0
.ORG $1DA0
.SECTION "PrintEventHexWord" FORCE
PrintEventHexWord:
    lda.b #$7E
    sta.b dpEventArgument+$2
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    rep #$20
    and.w #$00FF
    clc
    adc.w #$C83A
    sta.b dpEventArgument
    lda [dpEventArgument]
    sta.b dpEventTemp
    inc.b dpEventArgument
    inc.b dpEventArgument
    sep #$20
    lda [dpEventArgument]
    sta.b dpEventTemp+$2
    rep #$20
    lda [dpEventTemp]
    sta.b dpEventTemp
    sep #$20
    lda.b dpEventTemp+$1
    lsr a
    lsr a
    lsr a
    lsr a
    jsr.w HexEventGlyph
    rep #$20
    lda.b dpEventArgument
    sta.w wEventText
    sep #$20
    lda.b dpEventTemp+$1
    and.b #$0F
    jsr.w HexEventGlyph
    rep #$20
    lda.b dpEventArgument
    sta.w wEventText+$2
    sep #$20
    lda.b dpEventTemp
    lsr a
    lsr a
    lsr a
    lsr a
    jsr.w HexEventGlyph
    rep #$20
    lda.b dpEventArgument
    sta.w wEventText+$4
    sep #$20
    lda.b dpEventTemp
    and.b #$0F
    jsr.w HexEventGlyph
    rep #$20
    lda.b dpEventArgument
    sta.w wEventText+$6
    sep #$20
    ldy.w #$0008
    jmp.w EnterEventText
PrintEventHexWordEnd:
.ENDS

; 4F02 collect eight carry bits in order, alternating $23 with 0 or 1.
.BANK 0 SLOT 0
.ORG $1E17
.SECTION "PrintEventBinaryByte" FORCE
PrintEventBinaryByte:
    lda.b #$7E
    sta.b dpEventPointer+$2
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    rep #$20
    and.w #$00FF
    clc
    adc.w #$C83A
    sta.b dpEventPointer
    lda [dpEventPointer]
    sta.b dpEventTemp
    inc.b dpEventPointer
    inc.b dpEventPointer
    sep #$20
    lda [dpEventPointer]
    sta.b dpEventTemp+$2
    lda [dpEventTemp]
    sta.b dpEventTemp
    ldy.w #$0000
EmitEventBit:
    lda.b #$23
    sta.w wEventText,y
    iny
    lda.b #$00
    rol.b dpEventTemp
    adc.b #$00
    sta.w wEventText,y
    iny
    cpy.w #$0010
    bne EmitEventBit
    rep #$20
    jmp.w EnterEventText
PrintEventBinaryByteEnd:
.ENDS

; 3F add the argument to the slot column and twice it to a word offset.
; Reset one slot byte and synchronize the pointer via FF:1F78.
.BANK 0 SLOT 0
.ORG $1E5D
.SECTION "OffsetEventText" FORCE
OffsetEventText:
    ldy.w wTextSlotOffset
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    clc
    adc.w wSlotColumn,y
    sta.w wSlotColumn,y
    lda [dpEventCursor]
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.w wSlotVram,y
    sta.w wSlotVram,y
    sep #$20
    lda.b #$00
    sta.w wSlotGlyphPhase,y
    rep #$20
    lda.w wSlotNextTile,y
    sta.w wSlotTileStart,y
    sta.b $A5
    sep #$20
    jsl.l AllocateTextTileLong
    rep #$20
    lda.b $A5
    sta.w wSlotNextTile,y
    sep #$20
    jmp.w AdvanceEventByte
OffsetEventTextEnd:
.ENDS

; 4F11 feed the current location into the ten-byte lookup.
.BANK 0 SLOT 0
.ORG $30A3
.SECTION "PrintCurrentPlace" FORCE
PrintCurrentPlace:
    lda.b #$FD
    sta.b dpEventPointer+$2
    rep #$20
    lda.w #$1DC0
    sta.b dpEventPointer
    lda.w wCurrentPlace
    jmp.w ScaleEventName
PrintCurrentPlaceEnd:
.ENDS

; 3B direct place ID. The following byte of the word load is masked.
.BANK 0 SLOT 0
.ORG $30B4
.SECTION "PrintEventPlace" FORCE
PrintEventPlace:
    lda.b #$FD
    sta.b dpEventPointer+$2
    rep #$20
    lda.w #$1DC0
    sta.b dpEventPointer
    inc.b dpEventCursor
    lda [dpEventCursor]
    bra ScaleEventName
PrintEventPlaceEnd:
.ENDS

; 4F14 formation at FD:0000 indexed by a scratch byte.
.BANK 0 SLOT 0
.ORG $30C5
.SECTION "PrintEventFormation" FORCE
PrintEventFormation:
    lda.b #$FD
    sta.b dpEventPointer+$2
    rep #$20
    lda.w #$0000
    sta.b dpEventPointer
    bra IndexEventName
PrintEventFormationEnd:
.ENDS

; 4F15 title at FD:1C80. Same scratch addressing as formations.
.BANK 0 SLOT 0
.ORG $30D2
.SECTION "PrintEventTitle" FORCE
PrintEventTitle:
    lda.b #$FD
    sta.b dpEventPointer+$2
    rep #$20
    lda.w #$1C80
    sta.b dpEventPointer
    bra IndexEventName
PrintEventTitleEnd:
.ENDS

; Read an indirect index. Common entry at 30EA accepts the ID in A16.
.BANK 0 SLOT 0
.ORG $30DF
.SECTION "IndexEventName" FORCE
IndexEventName:
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    lda.w wEventScratch,x
ScaleEventName:
    and.w #$00FF
    asl a
    sta.b dpEventTemp
    asl a
    asl a
    clc
    adc.b dpEventTemp
    tay
    ldx.w #$0000
    sep #$20
    bra CopyTenByteName
IndexEventNameEnd:
.ENDS

; 4F13 use twelve bits of the scratch word for a skill at FD:27C0.
.BANK 0 SLOT 0
.ORG $30FD
.SECTION "PrintEventSkill" FORCE
PrintEventSkill:
    lda.b #$FD
    sta.b dpEventPointer+$2
    rep #$20
    lda.w #$27C0
    sta.b dpEventPointer
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    lda.w wEventScratch,x
    and.w #$0FFF
    asl a
    sta.b dpEventTemp
    asl a
    asl a
    clc
    adc.b dpEventTemp
    tay
    ldx.w #$0000
    sep #$20
    bra CopyTenByteName
PrintEventSkillEnd:
.ENDS

; Stop before a zero or $50 at a glyph boundary. The second byte of
; a pair is copied unconditionally. Length is checked before the lead.
.BANK 0 SLOT 0
.ORG $3126
.SECTION "CopyTenByteName" FORCE
CopyTenByteName:
    cpx.w #$000A
    bcs EndTenByteName
    lda [dpEventPointer],y
    beq EndTenByteName
    cmp.b #$50
    beq EndTenByteName
    sta.w wEventText,x
    inx
    iny
    cmp.b #$50
    bcs CopyTenByteName
    lda [dpEventPointer],y
    sta.w wEventText,x
    inx
    iny
    bra CopyTenByteName
EndTenByteName:
    txy
    jmp.w EnterEventText
CopyTenByteNameEnd:
.ENDS

; 4F12 enemy record at FD:0A80 indexed by a scratch byte.
.BANK 0 SLOT 0
.ORG $3149
.SECTION "PrintEventEnemy" FORCE
PrintEventEnemy:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    lda.w wEventScratch,x
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    ldy.w #$0000
    sep #$20
NextEnemyGlyph:
    cpy.w #$0008
    bcs EndEnemyName
    lda.l $FD0A80,x
    beq EndEnemyName
    cmp.b #$50
    beq EndEnemyName
    sta.w wEventText,y
    inx
    iny
    cmp.b #$50
    bcs NextEnemyGlyph
    lda.l $FD0A80,x
    sta.w wEventText,y
    inx
    iny
    bra NextEnemyGlyph
EndEnemyName:
    jmp.w EnterEventText
PrintEventEnemyEnd:
.ENDS

; 4A choose the player name when the literal ID matches the leader.
.BANK 0 SLOT 0
.ORG $3188
.SECTION "PrintEventCharacter" FORCE
PrintEventCharacter:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    sep #$20
    cmp.l wPartyLeaderLong
    beq CopyPlayerName
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    ldy.w #$0000
    sep #$20
    bra CopyFixedName
PrintEventCharacterEnd:
.ENDS

; 4F2F same decision with an indirect character ID.
.BANK 0 SLOT 0
.ORG $31A6
.SECTION "PrintScratchCharacter" FORCE
PrintScratchCharacter:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    sep #$20
    lda.w wEventScratch,x
    cmp.l wPartyLeaderLong
    beq CopyPlayerName
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    ldy.w #$0000
    sep #$20
    bra CopyFixedName
PrintScratchCharacterEnd:
.ENDS

; Copy the eight-byte player field to the nested stream.
.BANK 0 SLOT 0
.ORG $31CB
.SECTION "CopyPlayerName" FORCE
CopyPlayerName:
    ldx.w #$0000
    ldy.w #$0000
NextPlayerGlyph:
    cpy.w #$0008
    bcs EnterEventText
    lda.w wPlayerName,x
    beq EnterEventText
    cmp.b #$50
    beq EnterEventText
    sta.w wEventText,y
    inx
    iny
    cmp.b #$50
    bcs NextPlayerGlyph
    lda.w wPlayerName,x
    sta.w wEventText,y
    inx
    iny
    bra NextPlayerGlyph
CopyPlayerNameEnd:
.ENDS

; 39 member number times $80 selects a character ID in WRAM.
.BANK 0 SLOT 0
.ORG $31F2
.SECTION "PrintPartyCharacter" FORCE
PrintPartyCharacter:
    ldx.w #$0000
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    xba
    lsr a
    clc
    adc.w #$F000
    sta.b dpEventPointer
    sep #$20
    lda.b #$7E
    sta.b dpEventPointer+$2
    lda [dpEventPointer]
    cmp.l wPartyLeaderLong
    beq CopyPlayerName
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    ldy.w #$0000
    sep #$20
PrintPartyCharacterEnd:
.ENDS

; FD:1480 plus eight times the character ID. Handle two-byte glyphs.
.BANK 0 SLOT 0
.ORG $3222
.SECTION "CopyFixedName" FORCE
CopyFixedName:
    cpy.w #$0008
    bcs EnterEventText
    lda.l $FD1480,x
    beq EnterEventText
    cmp.b #$50
    beq EnterEventText
    sta.w wEventText,y
    inx
    iny
    cmp.b #$50
    bcs CopyFixedName
    lda.l $FD1480,x
    sta.w wEventText,y
    inx
    iny
    bra CopyFixedName
CopyFixedNameEnd:
.ENDS

; Suspend the parent at cursor + 1. The new Bank 7E stream ends at
; D56D + Y. Callers supply the length in bytes. Zero is an empty range.
.BANK 0 SLOT 0
.ORG $3245
.SECTION "EnterEventText" FORCE
EnterEventText:
    rep #$20
    tya
    clc
    adc.w #$D56D
    sta.b dpEventTemp
    sep #$20
    lda.b dpEventDepth
    asl a
    asl a
    clc
    adc.b dpEventDepth
    rep #$20
    and.w #$00FF
    tax
    lda.b dpEventCursor
    inc a
    sta.w wEventStack,x
    lda.b dpEventEnd
    sta.w wEventStack+$3,x
    lda.w #$D56D
    sta.b dpEventCursor
    lda.b dpEventTemp
    sta.b dpEventEnd
    sep #$20
    lda.b dpEventBank
    sta.w wEventStack+$2,x
    inc.b dpEventDepth
    lda.b #$7E
    sta.b dpEventBank
    rts
EnterEventTextEnd:
.ENDS

; 4F2A little-endian pointer through DBR. Accept one byte above $50
; or a pair with lead $20..23. Skip zero, $50 and other controls.
.BANK 0 SLOT 0
.ORG $327F
.SECTION "PrintIndirectGlyph" FORCE
PrintIndirectGlyph:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta.b dpEventPointer
    inc.b dpEventCursor
    sep #$20
    ldy.w #$0000
    lda (dpEventPointer),y
    beq SkipEventGlyph
    cmp.b #$50
    beq SkipEventGlyph
    sta.w wEventText,y
    iny
    cmp.b #$50
    bcs EnterEventText
    cmp.b #$20
    bcc SkipEventGlyph
    cmp.b #$24
    bcs SkipEventGlyph
    lda (dpEventPointer),y
    sta.w wEventText,y
    iny
    jmp.w EnterEventText
SkipEventGlyph:
    jmp.w AdvanceEventByte
PrintIndirectGlyphEnd:
.ENDS

; 4F29 call a Bank 7E stream with end word FFFF. Save cursor + 2
; because the input word has already been fetched at cursor.
.BANK 0 SLOT 0
.ORG $32B2
.SECTION "EnterEventPointer" FORCE
EnterEventPointer:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta.b dpEventArgument
    sep #$20
    lda.b dpEventDepth
    asl a
    asl a
    clc
    adc.b dpEventDepth
    rep #$20
    and.w #$00FF
    tax
    lda.b dpEventCursor
    inc a
    inc a
    sta.w wEventStack,x
    lda.b dpEventEnd
    sta.w wEventStack+$3,x
    lda.b dpEventArgument
    sta.b dpEventCursor
    lda.w #$FFFF
    sta.b dpEventEnd
    sep #$20
    lda.b dpEventBank
    sta.w wEventStack+$2,x
    inc.b dpEventDepth
    lda.b #$7E
    sta.b dpEventBank
    rts
EnterEventPointerEnd:
.ENDS

; 3A item ID from scratch selects one of the eight-byte records.
.BANK 0 SLOT 0
.ORG $32EC
.SECTION "PrintEventItem" FORCE
PrintEventItem:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    sep #$20
    lda.w wEventScratch,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    sep #$20
    ldy.w #$0000
NextItemGlyph:
    cpy.w #$0008
    bcs EndItemName
    lda.l $FD0280,x
    beq EndItemName
    cmp.b #$50
    beq EndItemName
    sta.w wEventText,y
    inx
    iny
    cmp.b #$50
    bcs NextItemGlyph
    lda.l $FD0280,x
    sta.w wEventText,y
    inx
    iny
    bra NextItemGlyph
EndItemName:
    jmp.w EnterEventText
PrintEventItemEnd:
.ENDS

; 3C inspect the high bit at +3 before closing the current slot.
; An FF first operand skips the Y fetch. The archive excludes this case.
.BANK 0 SLOT 0
.ORG $332F
.SECTION "OpenEventTextSlot" FORCE
OpenEventTextSlot:
    ldy.w #$0003
    lda [dpEventCursor],y
    bmi SetWindowHighBit
    lda.b #$00
    bra PrepareTextSlot
SetWindowHighBit:
    lda.b #$01
PrepareTextSlot:
    jsr.w SelectTextSlot
    ldy.w wTextSlotOffset
    lda.w wFieldSlots,y
    beq OpenNewTextSlot
    jsr.w CloseCurrentSlot
OpenNewTextSlot:
    jsr.w RunSpriteFrame
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.w wWindowX
    cmp.b #$FF
    beq ReadWindowSpec
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.w wWindowY
ReadWindowSpec:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.w wWindowSpec
    jsr.w OpenPositionedWindow
    jsr.w RunLightFrame
    jmp.w AdvanceEventByte
OpenEventTextSlotEnd:
.ENDS

; 3D big-endian WRAM address. Format its low byte in three places.
.BANK 0 SLOT 0
.ORG $337B
.SECTION "PrintEventByte" FORCE
PrintEventByte:
    lda.b #$7E
    sta.b dpEventPointer+$2
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    inc.b dpEventCursor
    xba
    sta.b dpEventPointer
    lda [dpEventPointer]
    and.w #$00FF
    sta.b dpEventTemp
    jsr.w FormatFiveDigits
    lda.w wDecimalGlyphs+$4
    sta.w wEventText
    lda.w wDecimalGlyphs+$6
    sta.w wEventText+$2
    lda.w wDecimalGlyphs+$8
    sta.w wEventText+$4
    ldy.w #$0006
    jmp.w EnterEventText
PrintEventByteEnd:
.ENDS

; 4F43 suppress leading space pairs. Retain at least the ones digit.
.BANK 0 SLOT 0
.ORG $33AC
.SECTION "PrintCompactScratchByte" FORCE
PrintCompactScratchByte:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    sep #$20
    lda.w wEventScratch,x
    rep #$20
    and.w #$00FF
    sta.b dpEventTemp
    jsr.w FormatFiveDigits
    lda.w wDecimalGlyphs+$4
    cmp.w #$0020
    bne PrintAllThreeDigits
    lda.w wDecimalGlyphs+$6
    cmp.w #$0020
    bne PrintLastTwoDigits
    lda.w wDecimalGlyphs+$8
    sta.w wEventText
    ldy.w #$0002
    jmp.w EnterEventText
PrintLastTwoDigits:
    lda.w wDecimalGlyphs+$6
    sta.w wEventText
    lda.w wDecimalGlyphs+$8
    sta.w wEventText+$2
    ldy.w #$0004
    jmp.w EnterEventText
PrintAllThreeDigits:
    lda.w wDecimalGlyphs+$4
    sta.w wEventText
    lda.w wDecimalGlyphs+$6
    sta.w wEventText+$2
    lda.w wDecimalGlyphs+$8
    sta.w wEventText+$4
    ldy.w #$0006
    jmp.w EnterEventText
PrintCompactScratchByteEnd:
.ENDS

; 3E big-endian WRAM address. Format its word in five places.
.BANK 0 SLOT 0
.ORG $340B
.SECTION "PrintEventWord" FORCE
PrintEventWord:
    lda.b #$7E
    sta.b dpEventPointer+$2
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    inc.b dpEventCursor
    xba
    sta.b dpEventPointer
    lda [dpEventPointer]
    sta.b dpEventTemp
    jsr.w FormatFiveDigits
    lda.w wDecimalGlyphs
    sta.w wEventText
    lda.w wDecimalGlyphs+$2
    sta.w wEventText+$2
    lda.w wDecimalGlyphs+$4
    sta.w wEventText+$4
    lda.w wDecimalGlyphs+$6
    sta.w wEventText+$6
    lda.w wDecimalGlyphs+$8
    sta.w wEventText+$8
    ldy.w #$000A
    jmp.w EnterEventText
PrintEventWordEnd:
.ENDS

; 44 format the 24-bit value at scratch + 1. Only copy the last six places.
.BANK 0 SLOT 0
.ORG $3445
.SECTION "PrintScratchTotal" FORCE
PrintScratchTotal:
    rep #$20
    lda.w wEventScratch+$1
    sta.b dpEventTemp
    sep #$20
    lda.w wEventScratch+$3
    sta.b dpEventTemp+$2
FormatScratchTotal:
    jsr.w FormatEightDigits
    rep #$20
    lda.w wDecimalGlyphs+$4
    sta.w wEventText
    lda.w wDecimalGlyphs+$6
    sta.w wEventText+$2
    lda.w wDecimalGlyphs+$8
    sta.w wEventText+$4
    lda.w wDecimalGlyphs+$A
    sta.w wEventText+$6
    lda.w wDecimalGlyphs+$C
    sta.w wEventText+$8
    lda.w wDecimalGlyphs+$E
    sta.w wEventText+$A
    ldy.w #$000C
    jmp.w EnterEventText
PrintScratchTotalEnd:
.ENDS

; Use 24-bit divisors down to ten thousand, then switch to words.
; Mask at most seven leading zeroes with $20,$00 pairs.
.BANK 0 SLOT 0
.ORG $3482
.SECTION "FormatEightDigits" FORCE
FormatEightDigits:
    ldx.w #$0000
    rep #$20
    lda.w #$9680
    sta.b dpEventDivisor
    sep #$20
    lda.b #$98
    sta.b dpEventDivisor+$2
    jsr.w EmitDecimalDigit24
    rep #$20
    lda.w #$4240
    sta.b dpEventDivisor
    sep #$20
    lda.b #$0F
    sta.b dpEventDivisor+$2
    jsr.w EmitDecimalDigit24
    rep #$20
    lda.w #$86A0
    sta.b dpEventDivisor
    sep #$20
    lda.b #$01
    sta.b dpEventDivisor+$2
    jsr.w EmitDecimalDigit24
    rep #$20
    lda.w #$2710
    sta.b dpEventDivisor
    sep #$20
    lda.b #$00
    sta.b dpEventDivisor+$2
    jsr.w EmitDecimalDigit24
    rep #$20
    lda.w #$03E8
    sta.b dpEventDivisor
    jsr.w EmitDecimalDigit16
    lda.w #$0064
    sta.b dpEventDivisor
    jsr.w EmitDecimalDigit16
    lda.w #$000A
    sta.b dpEventDivisor
    jsr.w EmitDecimalDigit16
    lda.b dpEventTemp
    clc
    adc.w #$2300
    xba
    sta.w wDecimalGlyphs,x
    ldx.w #$0000
    ldy.w #$0007
CheckWideLeadingZero:
    lda.w wDecimalGlyphs,x
    cmp.w #$0023
    bne EndWideFormat
    lda.w #$0020
    sta.w wDecimalGlyphs,x
    inx
    inx
    dey
    bne CheckWideLeadingZero
EndWideFormat:
    rts
FormatEightDigitsEnd:
.ENDS

; A16. Convert an unsigned word to five pairs. Replace up to four
; leading zeroes with spaces and leave X at the first retained pair.
.BANK 0 SLOT 0
.ORG $3503
.SECTION "FormatFiveDigits" FORCE
FormatFiveDigits:
    ldx.w #$0000
    lda.w #$2710
    sta.b dpEventDivisor
    jsr.w EmitDecimalDigit16
    lda.w #$03E8
    sta.b dpEventDivisor
    jsr.w EmitDecimalDigit16
    lda.w #$0064
    sta.b dpEventDivisor
    jsr.w EmitDecimalDigit16
    lda.w #$000A
    sta.b dpEventDivisor
    jsr.w EmitDecimalDigit16
    lda.b dpEventTemp
    clc
    adc.w #$2300
    xba
    sta.w wDecimalGlyphs,x
    ldx.w #$0000
    ldy.w #$0004
CheckLeadingZero:
    lda.w wDecimalGlyphs,x
    cmp.w #$0023
    bne EndWordFormat
    lda.w #$0020
    sta.w wDecimalGlyphs,x
    inx
    inx
    dey
    bne CheckLeadingZero
EndWordFormat:
    rts
FormatFiveDigitsEnd:
.ENDS

; A16. Repeated subtraction until borrow, restore one divisor.
; Y starts one short of the base glyph because the loop increments first.
.BANK 0 SLOT 0
.ORG $354A
.SECTION "EmitDecimalDigit16" FORCE
EmitDecimalDigit16:
    ldy.w #$22FF
    lda.b dpEventTemp
SubtractDigit16:
    iny
    sec
    sbc.b dpEventDivisor
    bcs SubtractDigit16
    clc
    adc.b dpEventDivisor
    sta.b dpEventTemp
    tya
    xba
    sta.w wDecimalGlyphs,x
    inx
    inx
    rts
EmitDecimalDigit16End:
.ENDS

; A8. Only commit subtractions that produce no final borrow.
.BANK 0 SLOT 0
.ORG $3562
.SECTION "EmitDecimalDigit24" FORCE
EmitDecimalDigit24:
    ldy.w #$2300
SubtractDigit24:
    rep #$20
    lda.b dpEventTemp
    sec
    sbc.b dpEventDivisor
    sta.b dpEventArgument
    sep #$20
    bcc PropagateDigitBorrow
    lda.b dpEventTemp+$2
    sec
    sbc.b dpEventDivisor+$2
    bra CheckDigitBorrow
PropagateDigitBorrow:
    lda.b dpEventTemp+$2
    clc
    sbc.b dpEventDivisor+$2
CheckDigitBorrow:
    sta.b dpEventArgument+$2
    bcc StoreWideDigit
    rep #$20
    lda.b dpEventArgument
    sta.b dpEventTemp
    sep #$20
    lda.b dpEventArgument+$2
    sta.b dpEventTemp+$2
    iny
    bra SubtractDigit24
StoreWideDigit:
    rep #$20
    tya
    xba
    sta.w wDecimalGlyphs,x
    sep #$20
    inx
    inx
    rts
EmitDecimalDigit24End:
.ENDS

; 4F3E count successful 100,000,000 subtractions. Copy two places.
.BANK 0 SLOT 0
.ORG $359D
.SECTION "PrintReserveHighDigits" FORCE
PrintReserveHighDigits:
    rep #$20
    lda.w wLocalReserve
    sta.b dpEventArgument
    lda.w wLocalReserve+$2
    sta.b dpEventTemp
    stz.b dpEventDivisor
SubtractReserveUnit:
    inc.b dpEventDivisor
    lda.b dpEventArgument
    sec
    sbc.w #$E100
    sta.b dpEventArgument
    lda.b dpEventTemp
    sbc.w #$05F5
    sta.b dpEventTemp
    bcs SubtractReserveUnit
    lda.b dpEventDivisor
    dec a
    sta.b dpEventTemp
    jsr.w FormatFiveDigits
    lda.w wDecimalGlyphs+$6
    sta.w wEventText
    lda.w wDecimalGlyphs+$8
    sta.w wEventText+$2
    ldy.w #$0004
    jmp.w EnterEventText
PrintReserveHighDigitsEnd:
.ENDS

; 4F3D shift the four-byte reserve left through a word remainder.
; Subtract 10000 only when the remainder is strictly larger.
.BANK 0 SLOT 0
.ORG $35D8
.SECTION "PrintReserveQuotient" FORCE
PrintReserveQuotient:
    rep #$20
    lda.w wLocalReserve
    sta.b dpEventArgument
    lda.w wLocalReserve+$2
    sta.b dpEventTemp
    stz.b dpEventDivisor
    stz.b dpEventQuotient
    stz.b dpEventQuotientHi
    lda.w #$0020
    sta.b dpEventBitCount
ShiftReserveDividend:
    asl.b dpEventArgument
    rol.b dpEventTemp
    rol.b dpEventDivisor
    lda.w #$2710
    cmp.b dpEventDivisor
    bcc SetReserveQuotientBit
    asl.b dpEventQuotient
    rol.b dpEventQuotientHi
    bra NextReserveBit
SetReserveQuotientBit:
    lda.b dpEventDivisor
    sec
    sbc.w #$2710
    sta.b dpEventDivisor
    sec
    rol.b dpEventQuotient
    rol.b dpEventQuotientHi
NextReserveBit:
    dec.b dpEventBitCount
    bne ShiftReserveDividend
    lda.b dpEventQuotient
    sta.b dpEventTemp
    sep #$20
    lda.b dpEventQuotientHi
    sta.b dpEventTemp+$2
    jmp.w FormatScratchTotal
PrintReserveQuotientEnd:
.ENDS

; 4F39 select one of four 32-byte blocks from FD:E800 and append
; an eight-byte descriptor at the direct-page queue cursor.
.BANK 0 SLOT 0
.ORG $3620
.SECTION "QueueEventTileSet" FORCE
QueueEventTileSet:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    and.b #$03
    sta.w wEventTileSet
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$E800
    ldx.b dpQueue0100Cursor
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    lda.w #$0000
    sta.b $01,x
    sep #$20
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$FD
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jmp.w AdvanceEventByte
QueueEventTileSetEnd:
.ENDS

; 4F3B read through a scratch pointer into a second scratch byte.
.BANK 0 SLOT 0
.ORG $3663
.SECTION "LoadScratchIndirect" FORCE
LoadScratchIndirect:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    lda.w wEventScratch,x
    sta.b dpEventPointer
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    sep #$20
    lda.b #$7E
    sta.b dpEventPointer+$2
    lda [dpEventPointer]
    sta.w wEventScratch,x
    jmp.w AdvanceEventByte
LoadScratchIndirectEnd:
.ENDS

; 4F45 store a scratch byte through a pointer at the second offset.
.BANK 0 SLOT 0
.ORG $3688
.SECTION "StoreScratchIndirect" FORCE
StoreScratchIndirect:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tay
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    lda.w wEventScratch,x
    sta.b dpEventPointer
    sep #$20
    lda.b #$7E
    sta.b dpEventPointer+$2
    lda.w wEventScratch,y
    sta [dpEventPointer]
    jmp.w AdvanceEventByte
StoreScratchIndirectEnd:
.ENDS

; 4F4E count set bits in a nibble. Save the result to scratch.
.BANK 0 SLOT 0
.ORG $36AD
.SECTION "CountFlagBits" FORCE
CountFlagBits:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    jsr.w ReadEventFlag
    stz.b dpEventArgument
    ldx.w #$0004
ShiftFlagBit:
    lsr a
    bcc NextFlagBit
    inc.b dpEventArgument
NextFlagBit:
    dex
    bne ShiftFlagBit
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    sep #$20
    lda.b dpEventArgument
    sta.w wEventScratch,x
    jmp.w AdvanceEventByte
CountFlagBitsEnd:
.ENDS

; A8 nibble to a two-byte code in dpEventArgument. 0..9 are contiguous.
; Hex letters have distinct encodings. Inputs above E use the F glyph.
.BANK 0 SLOT 0
.ORG $3A88
.SECTION "HexEventGlyph" FORCE
HexEventGlyph:
    cmp.b #$0A
    bcc EventHexDigit
    sec
    sbc.b #$0A
    beq EventHexA
    dec a
    beq EventHexB
    dec a
    beq EventHexC
    dec a
    beq EventHexD
    dec a
    beq EventHexE
    rep #$20
    lda.w #$201C
    bra StoreHexGlyph
EventHexA:
    rep #$20
    lda.w #$2001
    bra StoreHexGlyph
EventHexB:
    rep #$20
    lda.w #$2078
    bra StoreHexGlyph
EventHexC:
    rep #$20
    lda.w #$200C
    bra StoreHexGlyph
EventHexD:
    rep #$20
    lda.w #$2075
    bra StoreHexGlyph
EventHexE:
    rep #$20
    lda.w #$2002
    bra StoreHexGlyph
EventHexDigit:
    rep #$20
    and.w #$00FF
    clc
    adc.w #$2300
StoreHexGlyph:
    xba
    sta.b dpEventArgument
    sep #$20
    rts
HexEventGlyphEnd:
.ENDS
