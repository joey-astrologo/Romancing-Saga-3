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
    lda.l romDescriptionsIndex,x
    sta.b $38
    lda.l $FD6002,x
    sec
    sbc.b $38
    sta.b $38
    lda.l romDescriptionsIndex,x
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
