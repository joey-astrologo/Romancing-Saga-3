; Draw one portrait, request the selected member tiles
; and palette and queue the eight-cell name. Keep the
; member offset at 22 for subsequent menu operations.
.BANK 5 SLOT 0
.ORG $3CC7
.SECTION "ShowGearMember" FORCE
ShowGearMember:
    php
    sep #$20
    stz.b menuResult
    stz.b $0A
    stz.b $0B
    lda.b #$14
    sta.b $0E
    lda.b #$0B
    sta.b $0F
    stz.b $12
    jsr.w DrawFixedPortrait
    lda.b menuMember
    sta.b menuResult
    stz.b $0A
    ldx.w #$6000
    stx.b $0E
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w LoadPortraitBySlot
    lda.b menuMember
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tax
    stx.b menuGearOffset
    sep #$20
    lda.l $7EF001,x
    sta.b menuResult
    lda.b #$80
    sta.b $0A
    ldx.w #$0000
    stx.b $0E
    jsr.w QueuePortraitPalette
    lda.b menuMember
    sta.b menuResult
    jsr.w QueueMemberName
    jsr.w WaitMenuVBlank
    plp
    rts
ShowGearMemberEnd:
.ENDS

; Return to slot zero, clear the sprite state and signal
; the ends of the four menu buffers.
.BANK 5 SLOT 0
.ORG $3D1C
.SECTION "ResetGearMember" FORCE
ResetGearMember:
    php
    sep #$20
    ldx.w #$0000
    stx.b menuGearOffset
    lda.l $7EF001,x
    sta.b menuResult
    lda.b #$80
    sta.b $0A
    ldx.w #$0000
    stx.b $0E
    jsr.w QueuePortraitPalette
    jsr.w HideMenuSprites
    jsr.w WaitMenuVBlank
    lda.b #$07
    sta.b $8E
    lda.b #$11
    sta.b $A7
    sta.b $A8
    jsr.w WaitMenuVBlank
    stz.w wMenuRedraw
    lda.b #$FF
    sta.w wMenuTransferB
    sta.w wMenuTransferA
    sta.w wMenuTiles
    sta.w wMenuColors
    plp
    rts
ResetGearMemberEnd:
.ENDS

; Menu command one, layer three. Ten categories wrap
; in both directions. Left opens reorder. L and R select
; another member, B returns to the main menu.
.BANK 5 SLOT 0
.ORG $3D5C
.SECTION "OpenTechniqueMenu" FORCE
OpenTechniqueMenu:
    php
    sep #$20
    lda.b #$03
    sta.w wMenuLayer
    stz.b menuArtCategory
    lda.b #$01
    sta.b $A7
    sta.b $A8
    stz.b menuResult
    jsr.w PrepareTechniquePanel
OpenTechniqueMenuLoop15:
    jsr.w HideMenuSprites
    jsr.w DrawTechniqueIcons
    jsr.w ShowGearMember
    jsr.w PackTechniqueSlots
    ldx.w #$4C00
    stx.b menuResult
    lda.b #$00
    sta.b $0A
    jsr.w RenderArtList
    rep #$20
    lda.w #$3A50
    sta.w wMenuTransferB
    lda.w #$0080
    sta.w $2B26
    lda.w #$0000
    sta.b $0A
    sep #$20
    jsr.w DrawArtSeparator
    lda.b #$4C
    sta.b $8D
    lda.b #$27
    sta.b $8E
    jsr.w WaitMenuVBlank
    lda.b #$13
    sta.b $A7
    sta.b $A8
    stz.w wMenuRedraw
    stz.w wArtRow
    stz.w wArtOther
    stz.w wArtBlink
OpenTechniqueMenuLoop62:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne OpenTechniqueMenuAt7C
    dec.b menuArtCategory
    lda.b menuArtCategory
    cmp.b #$FF
    bne OpenTechniqueMenuAt7A
    lda.b #$09
    sta.b menuArtCategory
OpenTechniqueMenuAt7A:
    bra OpenTechniqueMenuAt8E
OpenTechniqueMenuAt7C:
    lda.b menuResult
    cmp.b #$02
    bne OpenTechniqueMenuAt8E
    inc.b menuArtCategory
    lda.b menuArtCategory
    cmp.b #$0A
    bne OpenTechniqueMenuAt8E
    lda.b #$00
    sta.b menuArtCategory
OpenTechniqueMenuAt8E:
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    cmp.b #$01
    bne OpenTechniqueMenuAtA0
    lda.b menuPadHeld
    and.b #$30
    bne OpenTechniqueMenuAtA0
    jsr.w ReorderTechniques
OpenTechniqueMenuAtA0:
    jsr.w ReadMenuShoulders
    lda.b menuResult
    cmp.b #$01
    bne OpenTechniqueMenuAtBE
    dec.b menuMember
    lda.b menuMember
    cmp.b #$FF
    bne OpenTechniqueMenuAtB8
    lda.l wPartyCountLong
    dec a
    sta.b menuMember
OpenTechniqueMenuAtB8:
    jsr.w WaitMenuVBlank
    brl OpenTechniqueMenuLoop15
OpenTechniqueMenuAtBE:
    lda.b menuResult
    cmp.b #$02
    bne OpenTechniqueMenuAtD8
    inc.b menuMember
    lda.b menuMember
    cmp.l wPartyCountLong
    bne OpenTechniqueMenuAtD2
    lda.b #$00
    sta.b menuMember
OpenTechniqueMenuAtD2:
    jsr.w WaitMenuVBlank
    brl OpenTechniqueMenuLoop15
OpenTechniqueMenuAtD8:
    ldy.w #$1080
    sty.b menuResult
    lda.b menuArtCategory
    jsr.w PositionMenuCursor
    stz.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne OpenTechniqueMenuAtF3
    brl CloseTechniqueMenu
OpenTechniqueMenuAtF3:
    cmp.b #$01
    beq TestRemoveTechnique
    brl OpenTechniqueMenuLoop62
OpenTechniqueMenuEnd:
.ENDS

; Row nine removes a known slot. Reject an empty list.
.BANK 5 SLOT 0
.ORG $3E56
.SECTION "TestRemoveTechnique" FORCE
TestRemoveTechnique:
    lda.b menuArtCategory
    cmp.b #$09
    beq TestRemoveTechniqueAt09
    brl BrowseTechniques
TestRemoveTechniqueAt09:
    jsr.w CountTechniques
    cmp.b #$00
    bne SelectRemovedTechnique
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    brl OpenTechniqueMenuLoop62
TestRemoveTechniqueEnd:
.ENDS

; Animate two cursors. On A set the byte to FF and
; compact the eight slots before updating the panel.
.BANK 5 SLOT 0
.ORG $3E73
.SECTION "SelectRemovedTechnique" FORCE
SelectRemovedTechnique:
    jsr.w WaitMenuVBlank
    lda.b $39
    sta.b $24
    stz.w wArtRow
    jsr.w DescribeFirstTechnique
SelectRemovedTechniqueLoop0D:
    jsr.w WaitMenuVBlank
    jsr.w MoveArtRow
    ldy.w #$107E
    sty.b menuResult
    lda.b menuArtCategory
    jsr.w PositionMenuCursor
    lda.w wArtBlink
    inc a
    and.b #$01
    sta.w wArtBlink
    beq SelectRemovedTechniqueAt2D
    lda.b #$E0
    sta.w $2001
SelectRemovedTechniqueAt2D:
    ldy.w #$3802
    sty.b menuResult
    lda.w wArtRow
    jsr.w PositionSecondCursor
    stz.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne SelectRemovedTechniqueAt56
    lda.b #$E0
    sta.w wMenuSecondCursorY
    lda.b #$FF
    jsr.w DrawArtHelp
    jsr.w WaitMenuVBlank
    brl OpenTechniqueMenuLoop62
SelectRemovedTechniqueAt56:
    cmp.b #$01
    bne SelectRemovedTechniqueAt96
    lda.w wArtRow
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.b #$FF
    sta.w wMemberTechs,x
    jsr.w PackTechniqueSlots
    lda.b #$05
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    ldx.w #$4C00
    stx.b menuResult
    lda.b #$00
    sta.b $0A
    jsr.w RenderArtList
    lda.b #$E0
    sta.w wMenuSecondCursorY
    lda.b #$FF
    jsr.w DrawArtHelp
    jsr.w WaitMenuVBlank
    brl OpenTechniqueMenuLoop62
SelectRemovedTechniqueAt96:
    brl SelectRemovedTechniqueLoop0D
SelectRemovedTechniqueEnd:
.ENDS

; Rebuild candidates, wait for cancellation on an empty
; page or wrap the row and clamp the page on navigation.
.BANK 5 SLOT 0
.ORG $3F0C
.SECTION "BrowseTechniques" FORCE
BrowseTechniques:
    lda.b #$E0
    sta.w $2001
    lda.b #$FF
    sta.b $A4
    jsr.w WaitMenuVBlank
    lda.b #$14
    sta.b menuResult
    lda.b #$14
    sta.b $08
    lda.b #$04
    sta.b $0C
    ldy.w #$4C00
    sty.b $0A
    ldy.w #$0000
    sty.b $0E
    sty.b menuTileCursor
    jsr.w QueueMenuText
    jsr.w WaitMenuVBlank
    stz.w wArtOther
    jsr.w ShowTechniquePage
    stz.b $A4
    lda.w wArtRows
    bne BrowseTechniquesAt4D
BrowseTechniquesLoop37:
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne BrowseTechniquesLoop37
    brl EquipTechniqueAt46
BrowseTechniquesAt4D:
    stz.w wArtRow
    jsr.w DescribeArtCandidate
BrowseTechniquesLoop53:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne BrowseTechniquesAt75
    dec.w wArtRow
    lda.w wArtRow
    cmp.b #$FF
    bne BrowseTechniquesAt70
    lda.w wArtRows
    dec a
    sta.w wArtRow
BrowseTechniquesAt70:
    jsr.w DescribeArtCandidate
    bra BrowseTechniquesAt8C
BrowseTechniquesAt75:
    lda.b menuResult
    cmp.b #$02
    bne BrowseTechniquesAt8C
    inc.w wArtRow
    lda.w wArtRow
    cmp.w wArtRows
    bne BrowseTechniquesAt89
    stz.w wArtRow
BrowseTechniquesAt89:
    jsr.w DescribeArtCandidate
BrowseTechniquesAt8C:
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    cmp.b #$01
    bne BrowseTechniquesAtA4
    dec.w wArtOther
    lda.w wArtOther
    cmp.b #$FF
    bne BrowseTechniquesAtA2
    stz.w wArtOther
BrowseTechniquesAtA2:
    bra BrowseTechniquesAtB8
BrowseTechniquesAtA4:
    lda.b menuResult
    cmp.b #$02
    bne BrowseTechniquesAtD3
    inc.w wArtOther
    lda.w wArtOther
    cmp.w wArtPages
    bne BrowseTechniquesAtB8
    dec.w wArtOther
BrowseTechniquesAtB8:
    jsr.w WaitMenuVBlank
    jsr.w ShowTechniquePage
    lda.w wArtRow
    cmp.w wArtRows
    bcc BrowseTechniquesAtCD
    lda.w wArtRows
    dec a
    sta.w wArtRow
BrowseTechniquesAtCD:
    jsr.w DescribeArtCandidate
    jsr.w WaitMenuVBlank
BrowseTechniquesAtD3:
    ldy.w #$2880
    sty.b menuResult
    lda.w wArtRow
    jsr.w PositionMenuCursor
    lda.b #$01
    sta.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne BrowseTechniquesAtF0
    bra EquipTechniqueAt46
BrowseTechniquesAtF0:
    cmp.b #$01
    beq EquipTechnique
    brl BrowseTechniquesLoop53
BrowseTechniquesEnd:
.ENDS

; Reject a full set. Copy the candidate into the first
; FF slot, then return to the category view.
.BANK 5 SLOT 0
.ORG $4003
.SECTION "EquipTechnique" FORCE
EquipTechnique:
    jsr.w CountTechniques
    cmp.b #$08
    bne EquipTechniqueAt14
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    brl BrowseTechniquesLoop53
EquipTechniqueAt14:
    ldx.b menuGearOffset
EquipTechniqueLoop16:
    lda.w wMemberTechs,x
    inx
    cmp.b #$FF
    bne EquipTechniqueLoop16
    dex
    lda.w wArtRow
    rep #$20
    and.w #$00FF
    tay
    sep #$20
    lda.w wArtList,y
    sta.w wMemberTechs,x
    lda.b #$04
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    ldx.w #$4C00
    stx.b menuResult
    lda.b #$00
    sta.b $0A
    jsr.w RenderArtList
EquipTechniqueAt46:
    lda.b #$E0
    sta.w $2001
    jsr.w WaitMenuVBlank
    lda.b #$01
    sta.b menuResult
    jsr.w PrepareTechniquePanel
    lda.b #$FF
    jsr.w DrawArtHelp
    jsr.w WaitMenuVBlank
    brl OpenTechniqueMenuLoop62
EquipTechniqueEnd:
.ENDS

; Return result two after restoring the first portrait.
.BANK 5 SLOT 0
.ORG $4063
.SECTION "CloseTechniqueMenu" FORCE
CloseTechniqueMenu:
    jsr.w ResetGearMember
    lda.b #$02
    plp
    rts
CloseTechniqueMenuEnd:
.ENDS

; Render a one-cell string and follow it by glyph four
; at the next 64-byte position.
.BANK 5 SLOT 0
.ORG $406A
.SECTION "DrawArtSeparator" FORCE
DrawArtSeparator:
    sep #$20
    ldx.b $0A
    phx
    lda.b #$2D
    jsr.w SelectMenuString
    lda.b #$01
    sta.b menuResult
    jsr.w RenderMenuString
    plx
    rep #$20
    txa
    clc
    adc.w #$0040
    sta.b $0A
    sep #$20
    lda.b #$04
    sta.b menuResult
    jsr.w CopyHelpGlyph
    rts
DrawArtSeparatorEnd:
.ENDS

; Wrap the primary selection using the count at 24.
.BANK 5 SLOT 0
.ORG $408F
.SECTION "MoveArtRow" FORCE
MoveArtRow:
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne MoveArtRowAt1E
    dec.w wArtRow
    lda.w wArtRow
    cmp.b #$FF
    bne MoveArtRowAt19
    lda.b $24
    dec a
    sta.w wArtRow
MoveArtRowAt19:
    jsr.w DescribeFirstTechnique
    bra MoveArtRowAt34
MoveArtRowAt1E:
    lda.b menuResult
    cmp.b #$02
    bne MoveArtRowAt34
    inc.w wArtRow
    lda.w wArtRow
    cmp.b $24
    bne MoveArtRowAt31
    stz.w wArtRow
MoveArtRowAt31:
    jsr.w DescribeFirstTechnique
MoveArtRowAt34:
    rts
MoveArtRowEnd:
.ENDS

; Reject empty sets immediately. A single choice cannot
; start a swap. Left/right and B can dismiss this mode.
.BANK 5 SLOT 0
.ORG $40C4
.SECTION "ReorderTechniques" FORCE
ReorderTechniques:
    php
    sep #$20
    jsr.w CountTechniques
    sta.b $24
    cmp.b #$00
    bne PickFirstTechnique
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    plp
    rts
ReorderTechniquesEnd:
.ENDS

; Scroll the first cursor and describe the selected ID.
.BANK 5 SLOT 0
.ORG $40DC
.SECTION "PickFirstTechnique" FORCE
PickFirstTechnique:
    jsr.w WaitMenuVBlank
    stz.w wArtRow
PickFirstTechniqueLoop06:
    jsr.w DescribeFirstTechnique
PickFirstTechniqueLoop09:
    jsr.w WaitMenuVBlank
    jsr.w MoveArtRow
    ldy.w #$3802
    sty.b menuResult
    lda.w wArtRow
    jsr.w PositionMenuCursor
    stz.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuHorizontal
    lda.b menuResult
    cmp.b #$02
    bne PickFirstTechniqueAt2E
    jsr.w WaitMenuVBlank
    brl ExchangeTechniquesAt4D
PickFirstTechniqueAt2E:
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne PickFirstTechniqueAt3D
    jsr.w WaitMenuVBlank
    brl ExchangeTechniquesAt4D
PickFirstTechniqueAt3D:
    cmp.b #$01
    bne PickFirstTechniqueLoop09
    jsr.w CountTechniques
    cmp.b #$01
    bne PickSecondTechnique
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    bra PickFirstTechniqueLoop09
PickFirstTechniqueEnd:
.ENDS

; Wrap past the original slot in both directions.
; Exchange only after confirmation.
.BANK 5 SLOT 0
.ORG $4130
.SECTION "PickSecondTechnique" FORCE
PickSecondTechnique:
    lda.w wArtRow
    inc a
    sta.w wArtOther
    cmp.b $24
    bne PickSecondTechniqueAt0E
    stz.w wArtOther
PickSecondTechniqueAt0E:
    jsr.w DescribeSecondTechnique
PickSecondTechniqueLoop11:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne PickSecondTechniqueAt37
PickSecondTechniqueLoop1D:
    dec.w wArtOther
    lda.w wArtOther
    cmp.b #$FF
    bne PickSecondTechniqueAt2D
    lda.b $24
    dec a
    sta.w wArtOther
PickSecondTechniqueAt2D:
    cmp.w wArtRow
    beq PickSecondTechniqueLoop1D
    jsr.w DescribeSecondTechnique
    bra PickSecondTechniqueAt54
PickSecondTechniqueAt37:
    lda.b menuResult
    cmp.b #$02
    bne PickSecondTechniqueAt54
PickSecondTechniqueLoop3D:
    inc.w wArtOther
    lda.w wArtOther
    cmp.b $24
    bne PickSecondTechniqueAt4C
    lda.b #$00
    sta.w wArtOther
PickSecondTechniqueAt4C:
    cmp.w wArtRow
    beq PickSecondTechniqueLoop3D
    jsr.w DescribeSecondTechnique
PickSecondTechniqueAt54:
    ldy.w #$3802
    sty.b menuResult
    lda.w wArtOther
    jsr.w PositionMenuCursor
    ldy.w #$3800
    sty.b menuResult
    lda.w wArtRow
    jsr.w PositionSecondCursor
    lda.w wArtBlink
    inc a
    and.b #$01
    sta.w wArtBlink
    beq PickSecondTechniqueAt7A
    lda.b #$E0
    sta.w wMenuSecondCursorY
PickSecondTechniqueAt7A:
    stz.b menuResult
    jsr.w AnimateGearPortrait
    jsr.w ReadMenuButtons
    lda.b menuResult
    cmp.b #$02
    bne PickSecondTechniqueAt90
    lda.b #$E0
    sta.w wMenuSecondCursorY
    brl PickFirstTechniqueLoop06
PickSecondTechniqueAt90:
    cmp.b #$01
    beq ExchangeTechniques
    brl PickSecondTechniqueLoop11
PickSecondTechniqueEnd:
.ENDS

; Swap bytes in F037 and redraw the left-hand list.
.BANK 5 SLOT 0
.ORG $41C7
.SECTION "ExchangeTechniques" FORCE
ExchangeTechniques:
    lda.w wArtRow
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wMemberTechs,x
    sta.b $38
    phx
    lda.w wArtOther
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wMemberTechs,x
    sta.b $39
    lda.b $38
    sta.w wMemberTechs,x
    plx
    lda.b $39
    sta.w wMemberTechs,x
    lda.b #$04
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.b #$E0
    sta.w wMenuSecondCursorY
    jsr.w WaitMenuVBlank
    ldx.w #$4C00
    stx.b menuResult
    lda.b #$00
    sta.b $0A
    jsr.w RenderArtList
ExchangeTechniquesAt4D:
    lda.b #$FF
    jsr.w DrawArtHelp
    jsr.w WaitMenuVBlank
    plp
    rts
ExchangeTechniquesEnd:
.ENDS

; Use the second selection for help.
.BANK 5 SLOT 0
.ORG $421E
.SECTION "DescribeSecondTechnique" FORCE
DescribeSecondTechnique:
    php
    sep #$20
    lda.w wArtOther
    bra DescribeFirstTechniqueAt06
DescribeSecondTechniqueEnd:
.ENDS

; Add the menu member offset and read the technique ID.
.BANK 5 SLOT 0
.ORG $4226
.SECTION "DescribeFirstTechnique" FORCE
DescribeFirstTechnique:
    php
    sep #$20
    lda.w wArtRow
DescribeFirstTechniqueAt06:
    rep #$20
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wMemberTechs,x
    jsr.w DrawArtHelp
    plp
    rts
DescribeFirstTechniqueEnd:
.ENDS

; Read from the temporary list at 4F04.
.BANK 5 SLOT 0
.ORG $423F
.SECTION "DescribeArtCandidate" FORCE
DescribeArtCandidate:
    php
    sep #$20
    lda.w wArtRow
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wArtList,x
    jsr.w DrawArtHelp
    plp
    rts
DescribeArtCandidateEnd:
.ENDS

; Clear three rows. Look up FE:94C3 by art number, then
; use adjacent FD:6000 offsets to bound the description.
.BANK 5 SLOT 0
.ORG $4255
.SECTION "DrawArtHelp" FORCE
DrawArtHelp:
    php
    sep #$20
    pha
    lda.b #$16
    sta.b $08
    lda.b #$11
    sta.b menuResult
    ldy.w #$4C00
    sty.b $0A
    lda.b #$0E
    sta.b $0C
    ldy.w #$0000
    sty.b $0E
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$18
    sta.b $08
    lda.b #$0E
    sta.b $0C
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    lda.b #$1A
    sta.b $08
    lda.b #$0E
    sta.b $0C
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    pla
    cmp.b #$FF
    beq DrawArtHelpAtA1
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l $FE94C3,x
    cmp.b #$FF
    beq DrawArtHelpAtA1
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD6000,x
    sta.b $38
    lda.l $FD6002,x
    sec
    sbc.b $38
    sta.b $38
    lda.l $FD6000,x
    clc
    adc.w #$6200
    sta.b menuWorkPtr
    sep #$20
    lda.b #$FD
    sta.b $77
    lda.b #$16
    sta.b $08
    lda.b #$11
    sta.b menuResult
    ldy.w #$4C00
    sty.b $0C
    ldy.w #$0376
    sty.b $0E
    ldy.w #$2000
    sty.w wMenuTransferB
    lda.b $38
    jsr.w DrawMenuDescription
    lda.b #$02
    sec
    sbc.b $4C
    jsr.w FitItemWindow
    bra DrawArtHelpAtA4
DrawArtHelpAtA1:
    jsr.w CloseItemWindow
DrawArtHelpAtA4:
    jsr.w WaitMenuVBlank
    plp
    rts
DrawArtHelpEnd:
.ENDS

; Count non-FF entries, including any after a gap.
.BANK 5 SLOT 0
.ORG $42FE
.SECTION "CountTechniques" FORCE
CountTechniques:
    php
    sep #$20
    lda.b #$08
    sta.b $38
    stz.b $39
    ldx.b menuGearOffset
CountTechniquesLoop0B:
    lda.w wMemberTechs,x
    inx
    cmp.b #$FF
    beq CountTechniquesAt15
    inc.b $39
CountTechniquesAt15:
    dec.b $38
    bne CountTechniquesLoop0B
    lda.b $39
    plp
    rts
CountTechniquesEnd:
.ENDS

; Stable compaction via eight bytes at 4F0C. Also
; used with member offset plus eight for spells.
.BANK 5 SLOT 0
.ORG $431B
.SECTION "PackTechniqueSlots" FORCE
PackTechniqueSlots:
    php
    sep #$20
    ldx.b menuGearOffset
    ldy.w #$0000
    lda.b #$08
    sta.b $38
    sta.b $39
PackTechniqueSlotsLoop0E:
    lda.w wMemberTechs,x
    inx
    cmp.b #$FF
    beq PackTechniqueSlotsAt1C
    sta.w wArtScratch,y
    iny
    dec.b $39
PackTechniqueSlotsAt1C:
    dec.b $38
    bne PackTechniqueSlotsLoop0E
    lda.b $39
    beq PackTechniqueSlotsAt2E
PackTechniqueSlotsLoop24:
    lda.b #$FF
    sta.w wArtScratch,y
    iny
    dec.b $39
    bne PackTechniqueSlotsLoop24
PackTechniqueSlotsAt2E:
    ldx.b menuGearOffset
    ldy.w #$0000
    lda.b #$08
    sta.b $38
PackTechniqueSlotsLoop37:
    lda.w wArtScratch,y
    iny
    sta.w wMemberTechs,x
    inx
    dec.b $38
    bne PackTechniqueSlotsLoop37
    plp
    rts
PackTechniqueSlotsEnd:
.ENDS

; Optionally clear ten rows, then queue both label
; streams and place nine category icons.
.BANK 5 SLOT 0
.ORG $43BD
.SECTION "PrepareTechniquePanel" FORCE
PrepareTechniquePanel:
    php
    sep #$20
    lda.b menuResult
    beq PrepareTechniquePanelAt3F
    lda.b #$12
    sta.b menuResult
    lda.b #$02
    sta.b $08
    ldy.w #$4C00
    sty.b $0A
    ldy.w #$0000
    sty.b $0E
    sty.b menuTileCursor
    lda.b #$0A
    sta.b $40
PrepareTechniquePanelLoop1F:
    lda.b #$0C
    sta.b $0C
    jsr.w QueueMenuText
    inc.b $08
    inc.b $08
    lda.b $40
    cmp.b #$05
    bne PrepareTechniquePanelAt38
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b menuTileCursor
PrepareTechniquePanelAt38:
    dec.b $40
    bne PrepareTechniquePanelLoop1F
    jsr.w WaitMenuVBlank
PrepareTechniquePanelAt3F:
    ldy.w #$4C02
    sty.b $0A
    ldy.w #$FFFF
    sty.b $0E
    ldy.w #$0000
    sty.b menuTileCursor
    ldy.w #$4360
    sty.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    jsr.w QueueMenuText
    ldy.w #$FFFF
    sty.b $0E
    ldy.w #$43A8
    sty.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    jsr.w QueueMenuHighlight
    lda.b #$16
    sta.b menuResult
    lda.b #$02
    sta.b $08
    lda.b #$06
    sta.b $0C
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    jsr.w DrawTechniqueIcons
    jsr.w WaitMenuVBlank
    plp
    rts
PrepareTechniquePanelEnd:
.ENDS

; Vertical strip starting at X=144 and Y=16.
.BANK 5 SLOT 0
.ORG $4444
.SECTION "DrawTechniqueIcons" FORCE
DrawTechniqueIcons:
    sep #$20
    ldx.w #$0000
    stz.b $40
    lda.b #$10
    sta.b $41
DrawTechniqueIconsLoop0B:
    lda.l $C543B4,x
    sta.b menuResult
    lda.b $40
    clc
    adc.b #$0A
    sta.b $07
    lda.b #$90
    sta.b $08
    lda.b $41
    sta.b $09
    jsr.w PositionPanelSprite
    inx
    lda.b $41
    clc
    adc.b #$10
    sta.b $41
    inc.b $40
    cpx.w #$0009
    bne DrawTechniqueIconsLoop0B
    rts
DrawTechniqueIconsEnd:
.ENDS

; Move all nine Y entries off the visible area.
.BANK 5 SLOT 0
.ORG $4477
.SECTION "HideTechniqueIcons" FORCE
HideTechniqueIcons:
    sep #$20
    ldx.w #$0000
    lda.b #$09
    sta.b $40
HideTechniqueIconsLoop09:
    lda.b #$E0
    sta.w $2151,x
    inx
    inx
    inx
    inx
    dec.b $40
    bne HideTechniqueIconsLoop09
    rts
HideTechniqueIconsEnd:
.ENDS

; Map the category to a counted list in FE. Require
; the MSB-first known bit and reject equipped IDs. Page
; the result eight at a time, padding with FF.
.BANK 5 SLOT 0
.ORG $448E
.SECTION "GatherKnownArts" FORCE
GatherKnownArts:
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    phb
    lda.b #$FE
    pha
    plb
    lda.l $C545F7,x
    sta.b $3E
    inc a
    sta.b $38
    ldy.w #$0000
GatherKnownArtsLoop19:
    iny
    lda.w $37FF,y
    sta.b $39
    stz.b $3A
    dec.b $38
    beq GatherKnownArtsAt30
    rep #$20
    tya
    sec
    adc.b $39
    tay
    sep #$20
    bra GatherKnownArtsLoop19
GatherKnownArtsAt30:
    ldx.w #$0000
    stz.b $40
    lda.w $37FF,y
    sta.b $38
    iny
GatherKnownArtsLoop3B:
    lda.w $37FF,y
    iny
    sta.b $3C
    sta.b $39
    lsr a
    lsr a
    lsr a
    phx
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b #$80
    sta.b $3A
    lda.b $39
    and.b #$07
    sta.b $39
    beq GatherKnownArtsAt64
    lda.b #$80
GatherKnownArtsLoop5D:
    lsr a
    dec.b $39
    bne GatherKnownArtsLoop5D
    sta.b $3A
GatherKnownArtsAt64:
    lda.l wKnownArtsLong,x
    plx
    and.b $3A
    beq GatherKnownArtsAtA2
    phx
    ldx.b menuGearOffset
    lda.b $3E
    cmp.b #$08
    bcc GatherKnownArtsAt84
    cmp.b #$0E
    beq GatherKnownArtsAt84
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    sep #$20
GatherKnownArtsAt84:
    lda.b #$08
    sta.b $3A
GatherKnownArtsLoop88:
    lda.l $7EF037,x
    inx
    cmp.b $3C
    beq GatherKnownArtsAtA1
    dec.b $3A
    bne GatherKnownArtsLoop88
    plx
    lda.b $3C
    sta.l $7E4F04,x
    inx
    inc.b $40
    bra GatherKnownArtsAtA2
GatherKnownArtsAtA1:
    plx
GatherKnownArtsAtA2:
    dec.b $38
    bne GatherKnownArtsLoop3B
    plb
    lda.b $40
    beq GatherKnownArtsAt108
    sta.b $38
    dec a
    lsr a
    lsr a
    lsr a
    inc a
    sta.b $41
    lda.b $38
    and.b #$07
    sta.b $40
    bne GatherKnownArtsAtC0
    lda.b #$08
    sta.b $40
GatherKnownArtsAtC0:
    lda.b $41
    cmp.b #$01
    beq GatherKnownArtsAt108
    ldy.w #$4C00
    sty.b $0A
    ldy.w #$FFFF
    sty.b $0E
    ldy.w #$45E9
    sty.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    jsr.w QueueMenuText
    lda.b #$1B
    sta.b menuResult
    lda.b #$03
    sta.b $08
    lda.b #$01
    sta.b $0C
    lda.w wArtOther
    inc a
    sta.b $0E
    stz.b $0F
    jsr.w QueueMenuNumber
    lda.b #$1D
    sta.b menuResult
    lda.b #$03
    sta.b $08
    lda.b #$01
    sta.b $0C
    lda.b $41
    sta.b $0E
    stz.b $0F
    jsr.w QueueMenuNumber
GatherKnownArtsAt108:
    lda.b $40
    bne CopyArtPage
    lda.b #$08
    sta.b $39
    ldy.w #$0000
    bra CopyArtPageAt3B
GatherKnownArtsEnd:
.ENDS

; Copy from the selected offset toward the beginning
; of the same buffer. Shorten the final page if necessary.
.BANK 5 SLOT 0
.ORG $45A3
.SECTION "CopyArtPage" FORCE
CopyArtPage:
    ldy.w #$0000
    lda.w wArtOther
    asl a
    asl a
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b #$08
    sta.b $39
    lda.b $41
    dec a
    cmp.w wArtOther
    bne CopyArtPageAt23
    lda.b $40
    sta.b $38
    bra CopyArtPageAt29
CopyArtPageAt23:
    lda.b #$08
    sta.b $38
    sta.b $40
CopyArtPageAt29:
    lda.w wArtList,x
    inx
    sta.w wArtList,y
    iny
    dec.b $39
    dec.b $38
    bne CopyArtPageAt29
    lda.b $39
    beq CopyArtPageAt45
CopyArtPageAt3B:
    lda.b #$FF
    sta.w wArtList,y
    iny
    dec.b $39
    bne CopyArtPageAt3B
CopyArtPageAt45:
    rts
CopyArtPageEnd:
.ENDS

; Render the category name, selected icon, page count
; and up to eight entries.
.BANK 5 SLOT 0
.ORG $4606
.SECTION "ShowTechniquePage" FORCE
ShowTechniquePage:
    php
    sep #$20
    jsr.w HideTechniqueIcons
    lda.b menuArtCategory
    clc
    adc.b #$30
    jsr.w SelectMenuString
    rep #$20
    lda.w #$39D0
    sta.w wMenuTransferB
    lda.w #$0100
    sta.w $2B26
    stz.b $0A
    lda.w #$0004
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b menuArtCategory
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l $C543B4,x
    sta.b menuResult
    lda.b #$0A
    sta.b $07
    lda.b #$90
    sta.b $08
    lda.b #$18
    sta.b $09
    jsr.w PositionPanelSprite
    lda.b #$14
    sta.b menuResult
    lda.b #$03
    sta.b $08
    ldy.w #$4C00
    sty.b $0A
    lda.b #$04
    sta.b $0C
    ldy.w #$033A
    sty.b $0E
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$14
    sta.b menuResult
    lda.b #$01
    sta.b $08
    lda.b #$04
    sta.b $0C
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    lda.b menuArtCategory
    jsr.w GatherKnownArts
    lda.b $40
    sta.w wArtRows
    lda.b $41
    sta.w wArtPages
    jsr.w WaitMenuVBlank
    ldx.w #$4C00
    stx.b menuResult
    lda.b #$01
    sta.b $0A
    jsr.w RenderArtList
    jsr.w WaitMenuVBlank
    plp
    rts
ShowTechniquePageEnd:
.ENDS

; Search sixteen FE groups. Use the two classification
; maps for type and icon. Read the five-bit cost from a
; fourteen-byte record, returning FF if bit six is set.
.BANK 5 SLOT 0
.ORG $46C5
.SECTION "FindArtClass" FORCE
FindArtClass:
    php
    phb
    sep #$20
    sta.b $38
    lda.b #$FE
    pha
    plb
    ldx.w #$0000
    ldy.w #$0000
FindArtClassLoop10:
    iny
    lda.w $37FF,y
    sta.b $39
    iny
FindArtClassLoop17:
    lda.w $37FF,y
    iny
    cmp.b $38
    beq FindArtClassAt2C
    dec.b $39
    bne FindArtClassLoop17
    inx
    cpx.w #$0010
    bne FindArtClassLoop10
    plb
    bra FindArtClassAt68
FindArtClassAt2C:
    plb
    lda.l $C546A5,x
    sta.b menuResult
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l $C546B5,x
    sta.b $07
    lda.b $38
    rep #$20
    and.w #$00FF
    asl a
    sta.b $39
    asl a
    asl a
    asl a
    sec
    sbc.b $39
    tax
    sep #$20
    lda.l $FE0F0D,x
    sta.b $39
    and.b #$1F
    sta.b $08
    lda.b $39
    and.b #$40
    beq FindArtClassAt68
    lda.b #$FF
    sta.b $08
FindArtClassAt68:
    plp
    rts
FindArtClassEnd:
.ENDS

; Mode zero uses F037, one the temporary list and two
; F03F. Render eight 10-cell names in batches of 3,3,2.
.BANK 5 SLOT 0
.ORG $472F
.SECTION "RenderArtList" FORCE
RenderArtList:
    php
    sep #$20
    ldx.w #$25D0
    stx.b $1C
    stx.w wMenuTransferB
    ldx.w #$0000
    stx.b $1E
    ldx.w #$0000
    stx.b menuTileCursor
    ldx.w #$00BA
    stx.b $0E
    lda.b #$38
    sta.b $63
    lda.b #$03
    sta.b $21
    lda.b $0A
    sta.b $20
    cmp.b #$01
    bne RenderArtListAt3F
    ldx.w #$2FD0
    stx.b $1C
    stx.w wMenuTransferB
    ldx.w #$01FA
    stx.b $0E
    lda.b #$28
    sta.b $63
    lda.b #$12
    sta.b $21
RenderArtListAt3F:
    lda.b $20
    cmp.b #$02
    bne RenderArtListAt52
    lda.b $0B
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b $63
    sbc.b #$07
    sta.b $63
RenderArtListAt52:
    ldx.b menuResult
    stx.b $1A
    lda.b #$00
    sta.b $64
    lda.b #$08
    sta.b $62
    ldx.b menuGearOffset
    lda.b $20
    beq RenderArtListAt77
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    sep #$20
    lda.b $20
    cmp.b #$02
    beq RenderArtListAt77
    ldx.w #$0000
RenderArtListAt77:
    lda.b $20
    cmp.b #$01
    beq RenderArtListAt82
    lda.w wMemberTechs,x
    bra RenderArtListAt85
RenderArtListAt82:
    lda.w wArtList,x
RenderArtListAt85:
    inx
    phx
    sta.b $42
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
    lda.b $42
    cmp.b #$FF
    bne DrawArtCost
    lda.b $21
    sta.b menuResult
    lda.b $63
    lsr a
    lsr a
    lsr a
    sta.b $08
    ldy.b $1A
    sty.b $0A
    lda.b #$0A
    sta.b $0C
    lda.b $20
    cmp.b #$01
    bne RenderArtListAtD4
    lda.w wMenuLayer
    cmp.b #$29
    bne RenderArtListAtD4
    ldy.b $0E
    phy
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    ply
    sty.b $0E
    bra RenderArtListAtD7
RenderArtListAtD4:
    jsr.w QueueMenuText
RenderArtListAtD7:
    lda.b $21
    clc
    adc.b #$0A
    sta.b menuResult
    lda.b #$02
    sta.b $0C
    ldy.b $0E
    phy
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    ply
    sty.b $0E
    lda.b $20
    cmp.b #$01
    beq RenderArtListAt107
    lda.b $64
    asl a
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b #$E0
    sta.w $2129,x
RenderArtListAt107:
    brl DrawArtCostAtC4
RenderArtListEnd:
.ENDS

; Use the known bit to select the name color. Handle
; the special class and missing cost separately.
.BANK 5 SLOT 0
.ORG $4839
.SECTION "DrawArtCost" FORCE
DrawArtCost:
    jsr.w FindArtClass
    stz.b $40
    lda.b menuResult
    cmp.b #$08
    bne DrawArtCostAt0D
    inc.b $40
DrawArtCostAt0D:
    lda.b $08
    sta.b $41
    lda.b $20
    cmp.b #$01
    beq DrawArtCostAt2A
    lda.b $07
    sta.b menuResult
    lda.b $64
    sta.b $07
    lda.b #$08
    sta.b $08
    lda.b $63
    sta.b $09
    jsr.w PositionPanelSprite
DrawArtCostAt2A:
    lda.b $21
    sta.b menuResult
    lda.b $63
    lsr a
    lsr a
    lsr a
    sta.b $08
    ldy.b $1A
    sty.b $0A
    lda.b #$0A
    sta.b $0C
    lda.b $42
    jsr.w TestKnownArt
    cmp.b #$00
    beq DrawArtCostAt4B
    jsr.w QueueMenuText
    bra DrawArtCostAt4E
DrawArtCostAt4B:
    jsr.w QueueMenuAlternate
DrawArtCostAt4E:
    lda.b $40
    bne DrawArtCostAt9D
    lda.b $41
    cmp.b #$FF
    bne DrawArtCostAt81
    lda.b $21
    clc
    adc.b #$0B
    sta.b menuResult
    lda.b #$01
    sta.b $0C
    ldy.b $0E
    phy
    ldy.w #$034E
    sty.b $0E
    jsr.w QueueMenuText
    dec.b menuResult
    lda.b #$01
    sta.b $0C
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    ply
    sty.b $0E
    bra DrawArtCostAtC4
DrawArtCostAt81:
    lda.b $21
    clc
    adc.b #$0A
    sta.b menuResult
    lda.b #$02
    sta.b $0C
    ldy.b $0E
    phy
    lda.b $41
    sta.b $0E
    stz.b $0F
    jsr.w QueueMenuNumber
    ply
    sty.b $0E
    bra DrawArtCostAtC4
DrawArtCostAt9D:
    lda.b $21
    clc
    adc.b #$0B
    sta.b menuResult
    lda.b #$01
    sta.b $0C
    ldy.b $0E
    phy
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuHighlight
    dec.b menuResult
    lda.b #$01
    sta.b $0C
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    ply
    sty.b $0E
DrawArtCostAtC4:
    plx
    inc.b $64
    lda.b $63
    clc
    adc.b #$10
    sta.b $63
    lda.b $62
    cmp.b #$06
    beq DrawArtCostAtD8
    cmp.b #$03
    bne DrawArtCostAt10C
DrawArtCostAtD8:
    ldy.w #$0780
    sty.w $2B26
    jsr.w WaitMenuVBlank
    rep #$20
    lda.b $1C
    clc
    adc.w #$03C0
    sta.w wMenuTransferB
    sta.b $1C
    stz.b $1E
    stz.b menuTileCursor
    sep #$20
    lda.b $20
    cmp.b #$01
    bne DrawArtCostAt10C
    lda.w wMenuLayer
    cmp.b #$29
    bne DrawArtCostAt10C
    lda.b $62
    cmp.b #$03
    bne DrawArtCostAt10C
    lda.b #$FF
    sta.w wMenuTransferB
DrawArtCostAt10C:
    dec.b $62
    beq DrawArtCostAt113
    brl RenderArtListAt77
DrawArtCostAt113:
    ldy.w #$0500
    sty.w $2B26
    jsr.w WaitMenuVBlank
    plp
    rts
DrawArtCostEnd:
.ENDS

; Test bit 80 shifted right by the low three bits in
; F50A plus ID divided by eight. Restore X and flags.
.BANK 5 SLOT 0
.ORG $4957
.SECTION "TestKnownArt" FORCE
TestKnownArt:
    php
    phx
    sta.b $38
    rep #$20
    and.w #$00FF
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b #$80
    sta.b $39
    lda.b $38
    and.b #$07
    beq TestKnownArtAt1E
TestKnownArtLoop19:
    lsr.b $39
    dec a
    bne TestKnownArtLoop19
TestKnownArtAt1E:
    lda.b $39
    and.w wKnownArts,x
    plx
    plp
    rts
TestKnownArtEnd:
.ENDS
