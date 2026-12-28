; FF service argument chooses one of four special IDs.
; Otherwise filter six three-byte offers per school
; against all eight equipped slots.
.BANK 5 SLOT 0
.ORG $5094
.SECTION "ListSchoolOffers" FORCE
ListSchoolOffers:
    php
    rep #$20
    lda.w wMagicSelected
    jsr.w ResolveSchoolRow
    and.w #$000F
    asl a
    asl a
    asl a
    clc
    adc.w #$003E
    sta.b $0E
    sep #$20
    lda.b #$14
    sta.b menuResult
    lda.b #$03
    sta.b $08
    ldy.w #$4C00
    sty.b $0A
    lda.b #$02
    sta.b $0C
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$05
    sta.b $38
    ldx.w #$002C
    lda.b #$E0
ListSchoolOffersLoop39:
    sta.w $2129,x
    inx
    inx
    inx
    inx
    dec.b $38
    bne ListSchoolOffersLoop39
    lda.w wMagicSelected
    jsr.w ResolveSchoolRow
    clc
    adc.b #$05
    sta.b menuResult
    lda.b #$0A
    sta.b $07
    lda.b #$8E
    sta.b $08
    lda.b #$18
    sta.b $09
    jsr.w PositionPanelSprite
    ldx.w #$0000
    lda.b #$FF
ListSchoolOffersLoop63:
    sta.w wArtList,x
    inx
    cpx.w #$0008
    bne ListSchoolOffersLoop63
    lda.b menuArgument
    cmp.b #$FF
    bne ListSchoolOffersAtA8
    stz.w wMagicOffers
    lda.w wMagicSelected
    rep #$20
    and.w #$000F
    tax
    sep #$20
    lda.l $C55090,x
    sta.b $40
    lda.b #$08
    sta.b $3D
    ldx.b menuGearOffset
ListSchoolOffersLoop8C:
    lda.w wMemberSpells,x
    cmp.b $40
    beq ListSchoolOffersAtA0
    inx
    dec.b $3D
    bne ListSchoolOffersLoop8C
    lda.b $40
    sta.w wArtList
    inc.w wMagicOffers
ListSchoolOffersAtA0:
    lda.b #$01
    sta.w wMagicOfferPage
    brl ListSchoolOffersAtFC
ListSchoolOffersAtA8:
    lda.w wMagicSelected
    rep #$20
    and.w #$000F
    asl a
    sta.b $38
    asl a
    asl a
    asl a
    clc
    adc.b $38
    tax
    sep #$20
    lda.b #$06
    sta.b $3C
    stz.w wMagicOffers
    ldy.w #$0000
ListSchoolOffersLoopC6:
    lda.l $FE9CA6,x
    sta.b $40
    cmp.b #$FF
    beq ListSchoolOffersAtF0
    phx
    lda.b #$08
    sta.b $3D
    ldx.b menuGearOffset
ListSchoolOffersLoopD7:
    lda.w wMemberSpells,x
    cmp.b $40
    bne ListSchoolOffersAtE1
    plx
    bra ListSchoolOffersAtF0
ListSchoolOffersAtE1:
    inx
    dec.b $3D
    bne ListSchoolOffersLoopD7
    plx
    inc.w wMagicOffers
    lda.b $40
    sta.w wArtList,y
    iny
ListSchoolOffersAtF0:
    inx
    inx
    inx
    dec.b $3C
    bne ListSchoolOffersLoopC6
    lda.b #$01
    sta.w wMagicOfferPage
ListSchoolOffersAtFC:
    jsr.w WaitMenuVBlank
    ldx.w #$4C00
    stx.b menuResult
    lda.b #$01
    sta.b $0A
    jsr.w RenderArtList
    jsr.w WaitMenuVBlank
    plp
    rts
ListSchoolOffersEnd:
.ENDS

; Convert eight row IDs to six school indices.
.BANK 5 SLOT 0
.ORG $51B4
.SECTION "ResolveSchoolRow" FORCE
ResolveSchoolRow:
    php
    sep #$20
    phx
    xba
    lda.b #$00
    xba
    tax
    lda.l $C551A4,x
    plx
    plp
    rts
ResolveSchoolRowEnd:
.ENDS

; Combine shop availability with character restrictions.
; Use the two active school IDs for color and add the
; forget entry unless the mask is 3F.
.BANK 5 SLOT 0
.ORG $51C4
.SECTION "ListAvailableSchools" FORCE
ListAvailableSchools:
    php
    sep #$20
    ldy.w #$4C00
    sty.b $0A
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b menuArgument
    xba
    lda.b #$00
    xba
    tax
    lda.l $FE9D36,x
    sta.b $1A
    lda.b menuArgument
    cmp.b #$FF
    bne ListAvailableSchoolsAt25
    lda.w $0730
    sta.b $1A
ListAvailableSchoolsAt25:
    ldy.w #$0000
    lda.b #$E0
ListAvailableSchoolsLoop2A:
    sta.w $2151,y
    iny
    iny
    iny
    iny
    cpy.w #$0018
    bne ListAvailableSchoolsLoop2A
    stz.w wMagicRows
    stz.b $64
    lda.b #$08
    sta.b $65
    lda.b #$03
    sta.b $66
    lda.b #$80
    sta.b $67
    ldx.w #$0000
    ldy.w #$0000
ListAvailableSchoolsLoop4D:
    lda.b $67
    and.b $1A
    beq ListAvailableSchoolsAtD0
    lda.l $C551AC,x
    and.w wMagicBanned
    bne ListAvailableSchoolsAtD0
    stz.b $3C
    lda.b $64
    jsr.w ResolveSchoolRow
    cmp.w wMagicFirst
    beq ListAvailableSchoolsAt6D
    cmp.w wMagicSecond
    bne ListAvailableSchoolsAt6F
ListAvailableSchoolsAt6D:
    inc.b $3C
ListAvailableSchoolsAt6F:
    lda.l $C551A4,x
    clc
    adc.b #$05
    sta.b menuResult
    tya
    clc
    adc.b #$0A
    sta.b $07
    lda.b #$8E
    sta.b $08
    lda.b $66
    asl a
    asl a
    asl a
    sta.b $09
    jsr.w PositionPanelSprite
    lda.b #$14
    sta.b menuResult
    lda.l $C551A4,x
    asl a
    asl a
    asl a
    clc
    adc.b #$3E
    sta.b $0E
    stz.b $0F
    lda.b $66
    sta.b $08
    inc.b $66
    inc.b $66
    lda.b #$02
    sta.b $0C
    phx
    phy
    lda.b $3C
    bne ListAvailableSchoolsAtB5
    jsr.w QueueMenuText
    bra ListAvailableSchoolsAtB8
ListAvailableSchoolsAtB5:
    jsr.w QueueMenuHighlight
ListAvailableSchoolsAtB8:
    lda.b #$02
    sta.b $0C
    inc.b menuResult
    inc.b menuResult
    stz.b $0E
    jsr.w QueueMenuText
    ply
    plx
    inc.w wMagicRows
    lda.b $64
    sta.w wMagicSchools,y
    iny
ListAvailableSchoolsAtD0:
    lsr.b $67
    inx
    inc.b $64
    dec.b $65
    beq ListAvailableSchoolsAtDC
    brl ListAvailableSchoolsLoop4D
ListAvailableSchoolsAtDC:
    lda.w wMagicBanned
    cmp.b #$3F
    beq ListAvailableSchoolsAt10D
    inc.w wMagicRows
    lda.b #$0A
    sta.w wMagicSchools,y
    lda.b #$76
    sta.b $0E
    stz.b $0F
    lda.b #$14
    sta.b menuResult
    lda.b $66
    sta.b $08
    lda.b #$04
    sta.b $0C
    jsr.w QueueMenuHighlight
    inc.b $66
    inc.b $66
    lda.b menuSchoolRow
    cmp.w wMagicRows
    bcc ListAvailableSchoolsAt10D
    stz.b menuSchoolRow
ListAvailableSchoolsAt10D:
    lda.w wMagicRows
    sta.b $64
ListAvailableSchoolsLoop112:
    lda.b #$14
    sta.b menuResult
    stz.b $0E
    stz.b $0F
    lda.b $66
    sta.b $08
    inc.b $66
    inc.b $66
    lda.b #$04
    sta.b $0C
    jsr.w QueueMenuText
    inc.b $64
    lda.b $64
    cmp.b #$08
    bne ListAvailableSchoolsLoop112
    lda.b #$12
    sta.b menuResult
    lda.b #$13
    sta.b $08
    lda.b #$0C
    sta.b $0C
    ldy.w #$0302
    sty.b $0E
    jsr.w QueueMenuText
    jsr.w WaitMenuVBlank
    plp
    rts
ListAvailableSchoolsEnd:
.ENDS

; Skip FF slots in the active school pair. Return the
; corresponding art ID for the label.
.BANK 5 SLOT 0
.ORG $5314
.SECTION "GetSchoolLabel" FORCE
GetSchoolLabel:
    php
    phx
    sep #$20
    xba
    lda.b #$00
    xba
    tax
GetSchoolLabelLoop09:
    lda.w wMagicFirst,x
    cmp.b #$FF
    bne GetSchoolLabelAt13
    inx
    bra GetSchoolLabelLoop09
GetSchoolLabelAt13:
    tax
    clc
    adc.b #$05
    sta.b menuResult
    lda.l $C5530E,x
    plx
    plp
    rts
GetSchoolLabelEnd:
.ENDS

; Blank the unused positions above the regular spell list.
.BANK 5 SLOT 0
.ORG $5334
.SECTION "ClearUnusedSchoolRows" FORCE
ClearUnusedSchoolRows:
    php
    sep #$20
    ldx.w #$0000
    stx.b menuTileCursor
    stx.b $1E
    lda.b #$03
    sta.b $21
    lda.b #$02
    sec
    sbc.w wMagicLabels
    beq ClearUnusedSchoolRowsAt3D
    sta.b $62
    lda.b #$18
    sta.b $63
    ldy.w #$4C00
    sty.b $0A
    ldx.w #$0000
    stx.b $0E
ClearUnusedSchoolRowsLoop26:
    lda.b $21
    sta.b menuResult
    lda.b $63
    sta.b $08
    dec.b $63
    dec.b $63
    lda.b #$0C
    sta.b $0C
    jsr.w QueueMenuText
    dec.b $62
    bne ClearUnusedSchoolRowsLoop26
ClearUnusedSchoolRowsAt3D:
    lda.w wMagicLabels
    bne DrawLearnedSchools
    jsr.w WaitMenuVBlank
    plp
    rts
ClearUnusedSchoolRowsEnd:
.ENDS

; Render the one or two special labels and their icons.
.BANK 5 SLOT 0
.ORG $537B
.SECTION "DrawLearnedSchools" FORCE
DrawLearnedSchools:
    ldx.w #$2FD0
    stx.w wMenuTransferB
    ldx.w #$01FA
    stx.b $0E
    lda.b #$30
    sta.b $63
    stz.b $62
    ldx.w #$0000
DrawLearnedSchoolsLoop14:
    lda.b $21
    sta.b menuResult
    lda.b $63
    lsr a
    lsr a
    lsr a
    sta.b $08
    ldy.w #$4C00
    sty.b $0A
    lda.b #$0A
    sta.b $0C
    jsr.w QueueMenuHighlight
    lda.b menuResult
    clc
    adc.b #$0B
    sta.b menuResult
    lda.b #$01
    sta.b $0C
    ldx.b $0E
    phx
    ldx.w #$0006
    stx.b $0E
    jsr.w QueueMenuHighlight
    dec.b menuResult
    lda.b #$01
    sta.b $0C
    ldx.w #$0000
    stx.b $0E
    jsr.w QueueMenuText
    lda.b $62
    jsr.w GetSchoolLabel
    sta.b $20
    lda.b $62
    clc
    adc.b #$08
    sta.b $07
    lda.b #$08
    sta.b $08
    lda.b $63
    sta.b $09
    jsr.w PositionPanelSprite
    lda.b $63
    clc
    adc.b #$10
    sta.b $63
    lda.b $20
    sta.b menuResult
    ldx.b $1E
    stx.b $0A
    jsr.w RenderMenuTenByteName
    rep #$20
    lda.w #$0280
    clc
    adc.b $1E
    sta.b $1E
    sep #$20
    plx
    stx.b $0E
    lda.b $62
    inc a
    sta.b $62
    cmp.w wMagicLabels
    bne DrawLearnedSchoolsLoop14
    ldx.b $1E
    stx.w $2B26
    jsr.w WaitMenuVBlank
    plp
    rts
DrawLearnedSchoolsEnd:
.ENDS

; Recount, then render without separate school labels.
.BANK 5 SLOT 0
.ORG $5418
.SECTION "RefreshSpellCounterList" FORCE
RefreshSpellCounterList:
    jsr.w CountSpellSlots
    bra RefreshSpellBookAt06
RefreshSpellCounterListEnd:
.ENDS

; Recount and render both labels and spell names.
.BANK 5 SLOT 0
.ORG $541D
.SECTION "RefreshSpellBook" FORCE
RefreshSpellBook:
    jsr.w CountSpellSlots
    jsr.w ClearUnusedSchoolRows
RefreshSpellBookAt06:
    ldx.w #$4C00
    stx.b menuResult
    lda.b #$02
    sta.b $0A
    lda.w wMagicLabels
    sta.b $0B
    jsr.w RenderArtList
    rts
RefreshSpellBookEnd:
.ENDS

; Blank twelve lines in two batches of six.
.BANK 5 SLOT 0
.ORG $5435
.SECTION "ClearSpellChoices" FORCE
ClearSpellChoices:
    sep #$20
    lda.b #$12
    sta.b menuResult
    lda.b #$01
    sta.b $08
    ldy.w #$4C00
    sty.b $0A
    ldy.w #$0000
    sty.b $0E
    sty.b menuTileCursor
    lda.b #$0C
    sta.b $40
ClearSpellChoicesLoop1A:
    lda.b #$0D
    sta.b $0C
    jsr.w QueueMenuText
    inc.b $08
    inc.b $08
    lda.b $40
    cmp.b #$06
    bne ClearSpellChoicesAt33
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b menuTileCursor
ClearSpellChoicesAt33:
    dec.b $40
    bne ClearSpellChoicesLoop1A
    jsr.w WaitMenuVBlank
    rts
ClearSpellChoicesEnd:
.ENDS

; Treat labels and spells as one circular list.
.BANK 5 SLOT 0
.ORG $5470
.SECTION "MoveSpellRow" FORCE
MoveSpellRow:
    php
    sep #$20
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne MoveSpellRowAt26
    dec.w wArtRow
    lda.w wArtRow
    cmp.b #$FF
    bne MoveSpellRowAt21
    lda.w wMagicCount
    clc
    adc.w wMagicLabels
    dec a
    sta.w wArtRow
MoveSpellRowAt21:
    jsr.w DescribeFirstSpell
    bra MoveSpellRowAt43
MoveSpellRowAt26:
    lda.b menuResult
    cmp.b #$02
    bne MoveSpellRowAt43
    inc.w wArtRow
    lda.w wMagicCount
    clc
    adc.w wMagicLabels
    cmp.w wArtRow
    bne MoveSpellRowAt40
    lda.b #$00
    sta.w wArtRow
MoveSpellRowAt40:
    jsr.w DescribeFirstSpell
MoveSpellRowAt43:
    plp
    rts
MoveSpellRowEnd:
.ENDS

; Temporarily move the member offset from F037 to F03F.
.BANK 5 SLOT 0
.ORG $54B5
.SECTION "PackSpellSlots" FORCE
PackSpellSlots:
    php
    rep #$20
    lda.b menuGearOffset
    clc
    adc.w #$0008
    sta.b menuGearOffset
    jsr.w PackTechniqueSlots
    lda.b menuGearOffset
    sec
    sbc.w #$0008
    sta.b menuGearOffset
    plp
    rts
PackSpellSlotsEnd:
.ENDS

; Count eight spell slots, scan six school levels, and
; load the template restriction mask. Only layer four
; uses separate label rows.
.BANK 5 SLOT 0
.ORG $54CD
.SECTION "CountSpellSlots" FORCE
CountSpellSlots:
    php
    sep #$20
    lda.b #$08
    sta.b $40
    stz.w wMagicCount
    ldx.b menuGearOffset
CountSpellSlotsLoop0C:
    lda.w wMemberSpells,x
    inx
    cmp.b #$FF
    beq CountSpellSlotsAt17
    inc.w wMagicCount
CountSpellSlotsAt17:
    dec.b $40
    bne CountSpellSlotsLoop0C
    lda.b #$FF
    sta.w wMagicFirst
    sta.w wMagicSecond
    lda.b #$06
    sta.b $40
    stz.b $41
    ldx.b menuGearOffset
CountSpellSlotsLoop2B:
    lda.w wSchoolLevels,x
    cmp.b #$00
    beq CountSpellSlotsAt40
    lda.b $41
    cmp.b #$04
    bcs CountSpellSlotsAt3D
    sta.w wMagicFirst
    bra CountSpellSlotsAt40
CountSpellSlotsAt3D:
    sta.w wMagicSecond
CountSpellSlotsAt40:
    inx
    inc.b $41
    dec.b $40
    bne CountSpellSlotsLoop2B
    stz.w wMagicLabels
    lda.w wMenuLayer
    cmp.b #$04
    bne CountSpellSlotsAt65
    lda.w wMagicFirst
    cmp.b #$FF
    beq CountSpellSlotsAt5B
    inc.w wMagicLabels
CountSpellSlotsAt5B:
    lda.w wMagicSecond
    cmp.b #$FF
    beq CountSpellSlotsAt65
    inc.w wMagicLabels
CountSpellSlotsAt65:
    ldx.b menuGearOffset
    lda.w wPartyMembers,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    tax
    sep #$20
    lda.l $FE062D,x
    sta.w wMagicBanned
    cmp.b #$FF
    bne CountSpellSlotsAt8A
    stz.w wMagicBanned
CountSpellSlotsAt8A:
    plp
    rts
CountSpellSlotsEnd:
.ENDS

; The second selection already excludes the label count.
.BANK 5 SLOT 0
.ORG $5559
.SECTION "DescribeSecondSpell" FORCE
DescribeSecondSpell:
    php
    sep #$20
    lda.w wArtOther
    bra DescribeSpellByIndex
DescribeSecondSpellEnd:
.ENDS

; Resolve labels separately, subtracting their count
; before reading a spell.
.BANK 5 SLOT 0
.ORG $5561
.SECTION "DescribeFirstSpell" FORCE
DescribeFirstSpell:
    php
    sep #$20
    lda.w wArtRow
    sec
    sbc.w wMagicLabels
    bcs DescribeSpellByIndex
    lda.w wArtRow
    jsr.w GetSchoolLabel
    bra DescribeFirstSpellAt22
DescribeSpellByIndex:
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wMemberSpells,x
DescribeFirstSpellAt22:
    jsr.w DrawArtHelp
    plp
    rts
DescribeFirstSpellEnd:
.ENDS

; Display the price unless the service argument is FF.
; The successful price lookup returns A16.
.BANK 5 SLOT 0
.ORG $5588
.SECTION "DescribeSpellOffer" FORCE
DescribeSpellOffer:
    php
    sep #$20
    lda.w wArtRow
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wArtList,x
    pha
    jsr.w SpellPrice
DescribeSpellOfferEnd:
.ENDS

; Word return. Restore narrow mode before formatting.
.BANK 5 SLOT 0
.ORG $559D
.SECTION "ShowSpellPrice" FORCE
ShowSpellPrice:
    sta.b $0E
    lda.w #$4C00
    sta.b $0A
    stz.b menuTileCursor
    sep #$20
    lda.b #$12
    sta.b menuResult
    lda.b #$12
    sta.b $08
    lda.b #$05
    sta.b $0C
    jsr.w QueueMenuNumber
    lda.b #$17
    sta.b menuResult
    lda.b #$12
    sta.b $08
    lda.b #$06
    sta.b $0C
    ldy.w #$02EA
    sty.b $0E
    jsr.w QueueMenuText
    lda.b menuArgument
    cmp.b #$FF
    bne ShowSpellPriceAt37
    sta.w wMenuTiles
ShowSpellPriceAt37:
    jsr.w WaitMenuVBlank
    pla
    jsr.w DrawArtHelp
    plp
    rts
ShowSpellPriceEnd:
.ENDS

; Zero for FF or a free service. On a hit return A16.
; The miss exit at 5607 leaves A8. Callers rely on hits.
.BANK 5 SLOT 0
.ORG $55DD
.SECTION "SpellPrice" FORCE
SpellPrice:
    sep #$20
    sta.b $39
    cmp.b #$FF
    beq SpellPriceAt0E
    lda.b menuArgument
    cmp.b #$FF
    bne SpellPriceAt14
SpellPriceAt0E:
    rep #$20
    lda.w #$0000
    rts
SpellPriceAt14:
    ldx.w #$0000
    lda.b #$30
    sta.b $38
SpellPriceLoop1B:
    lda.l $FE9CA6,x
    cmp.b $39
    beq SpellPriceAt2B
    inx
    inx
    inx
    dec.b $38
    bne SpellPriceLoop1B
    rts
SpellPriceAt2B:
    rep #$20
    lda.l $FE9CA7,x
    rts
SpellPriceEnd:
.ENDS

; Reject an empty selection. Nonzero 24 is the counter
; view, where horizontal movement can return early.
.BANK 5 SLOT 0
.ORG $560F
.SECTION "ReorderSpells" FORCE
ReorderSpells:
    php
    sep #$20
    stz.b $25
    lda.w wMagicCount
    clc
    adc.w wMagicLabels
    bne PickFirstSpell
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    plp
    rts
ReorderSpellsEnd:
.ENDS

; Do not allow swaps with either label or with only one
; equipped spell. Return member-direction changes via 25.
.BANK 5 SLOT 0
.ORG $5629
.SECTION "PickFirstSpell" FORCE
PickFirstSpell:
    jsr.w WaitMenuVBlank
PickFirstSpellLoop03:
    jsr.w DescribeFirstSpell
PickFirstSpellLoop06:
    jsr.w WaitMenuVBlank
    jsr.w MoveSpellRow
    lda.b $24
    bne PickFirstSpellAt1F
    jsr.w ReadMenuShoulders
    lda.b menuResult
    beq PickFirstSpellAt1F
    sta.b $25
    jsr.w WaitMenuVBlank
    brl ExchangeSpellsAt48
PickFirstSpellAt1F:
    ldy.w #$3102
    sty.b menuResult
    lda.w wArtRow
    jsr.w PositionMenuCursor
    stz.b menuResult
    jsr.w AnimateGearPortrait
    lda.b $24
    beq PickFirstSpellAt42
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    cmp.b #$02
    bne PickFirstSpellAt42
    jsr.w WaitMenuVBlank
    brl ExchangeSpellsAt48
PickFirstSpellAt42:
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne PickFirstSpellAt55
    lda.b #$03
    sta.b $25
    jsr.w WaitMenuVBlank
    brl ExchangeSpellsAt48
PickFirstSpellAt55:
    cmp.b #$01
    bne PickFirstSpellLoop06
    lda.w wArtRow
    cmp.w wMagicLabels
    bcc PickFirstSpellAt68
    lda.w wMagicCount
    cmp.b #$01
    bne PickSecondSpell
PickFirstSpellAt68:
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    bra PickFirstSpellLoop06
PickFirstSpellEnd:
.ENDS

; Skip the first selection on wrap, using actual spell
; indices underneath the school labels.
.BANK 5 SLOT 0
.ORG $569D
.SECTION "PickSecondSpell" FORCE
PickSecondSpell:
    lda.w wArtRow
    sec
    sbc.w wMagicLabels
    inc a
    sta.w wArtOther
    cmp.w wMagicCount
    bne PickSecondSpellAt13
    stz.w wArtOther
PickSecondSpellAt13:
    jsr.w DescribeSecondSpell
PickSecondSpellLoop16:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne PickSecondSpellAt44
PickSecondSpellLoop22:
    dec.w wArtOther
    lda.w wArtOther
    cmp.b #$FF
    bne PickSecondSpellAt33
    lda.w wMagicCount
    dec a
    sta.w wArtOther
PickSecondSpellAt33:
    lda.w wArtRow
    sec
    sbc.w wMagicLabels
    cmp.w wArtOther
    beq PickSecondSpellLoop22
    jsr.w DescribeSecondSpell
    bra PickSecondSpellAt69
PickSecondSpellAt44:
    lda.b menuResult
    cmp.b #$02
    bne PickSecondSpellAt69
PickSecondSpellLoop4A:
    inc.w wArtOther
    lda.w wArtOther
    cmp.w wMagicCount
    bne PickSecondSpellAt5A
    lda.b #$00
    sta.w wArtOther
PickSecondSpellAt5A:
    lda.w wArtRow
    sec
    sbc.w wMagicLabels
    cmp.w wArtOther
    beq PickSecondSpellLoop4A
    jsr.w DescribeSecondSpell
PickSecondSpellAt69:
    ldy.w #$3102
    sty.b menuResult
    lda.w wArtOther
    clc
    adc.w wMagicLabels
    jsr.w PositionMenuCursor
    ldy.w #$3100
    sty.b menuResult
    lda.w wArtRow
    jsr.w PositionSecondCursor
    lda.w wArtBlink
    inc a
    and.b #$01
    sta.w wArtBlink
    beq PickSecondSpellAt93
    lda.b #$E0
    sta.w wMenuSecondCursorY
PickSecondSpellAt93:
    stz.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne PickSecondSpellAtA9
    lda.b #$E0
    sta.w wMenuSecondCursorY
    brl PickFirstSpellLoop03
PickSecondSpellAtA9:
    cmp.b #$01
    beq ExchangeSpells
    brl PickSecondSpellLoop16
PickSecondSpellEnd:
.ENDS

; Exchange the two bytes in F03F and refresh the book.
.BANK 5 SLOT 0
.ORG $574D
.SECTION "ExchangeSpells" FORCE
ExchangeSpells:
    lda.w wArtRow
    sec
    sbc.w wMagicLabels
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wMemberSpells,x
    sta.b $38
    phx
    lda.w wArtOther
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wMemberSpells,x
    sta.b $39
    lda.b $38
    sta.w wMemberSpells,x
    plx
    lda.b $39
    sta.w wMemberSpells,x
    lda.b #$04
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.b #$E0
    sta.w wMenuSecondCursorY
    jsr.w WaitMenuVBlank
    jsr.w RefreshSpellBook
ExchangeSpellsAt48:
    lda.b #$FF
    jsr.w DrawArtHelp
    jsr.w WaitMenuVBlank
    plp
    rts
ExchangeSpellsEnd:
.ENDS
