; Select two scanline heights from the number of blank
; lines and set the help window control byte to 10.
.BANK 5 SLOT 0
.ORG $6997
.SECTION "FitItemWindow" FORCE
FitItemWindow:
    sep #$20
    cmp.b #$00
    bne FitItemWindowAt12
    lda.b #$6C
    sta.w wHelpUpper
    lda.b #$18
    sta.w wHelpLower
    bra EnableHelpWindow
FitItemWindowAt12:
    dec a
    bne FitItemWindowAt21
    lda.b #$6C
    sta.w wHelpUpper
    lda.b #$08
    sta.w wHelpLower
    bra EnableHelpWindow
FitItemWindowAt21:
    dec a
    bne FitItemWindowAt30
    lda.b #$64
    sta.w wHelpUpper
    lda.b #$28
    sta.w wHelpLower
    bra EnableHelpWindow
FitItemWindowAt30:
    dec a
    bne FitItemWindowAt3F
    lda.b #$64
    sta.w wHelpUpper
    lda.b #$18
    sta.w wHelpLower
    bra EnableHelpWindow
FitItemWindowAt3F:
    lda.b #$64
    sta.w wHelpUpper
    lda.b #$08
    sta.w wHelpLower
EnableHelpWindow:
    lda.b #$10
    sta.b $AB
    rts
FitItemWindowEnd:
.ENDS

; Switch the window byte back to 30.
.BANK 5 SLOT 0
.ORG $69E5
.SECTION "CloseItemWindow" FORCE
CloseItemWindow:
    sep #$20
    lda.b #$30
    sta.b $AB
    rts
CloseItemWindowEnd:
.ENDS

; Copy 64 bytes from ED:BE80 plus glyph times 64 to
; the caller offset within the font buffer.
.BANK 5 SLOT 0
.ORG $69EC
.SECTION "CopyHelpGlyph" FORCE
CopyHelpGlyph:
    phx
    phy
    rep #$20
    lda.b menuTextColumn
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    ldy.b menuTextBase
    lda.b #$20
    sta.b $38
CopyHelpGlyphLoop18:
    lda.l $EDBE80,x
    inx
    sta.w wMenuFontBuffer,y
    iny
    lda.l $EDBE80,x
    inx
    sta.w wMenuFontBuffer,y
    iny
    dec.b $38
    bne CopyHelpGlyphLoop18
    ply
    plx
    rts
CopyHelpGlyphEnd:
.ENDS

; Append two fixed tile indices and patch the span
; length just before the preceding row.
.BANK 5 SLOT 0
.ORG $6A1D
.SECTION "AppendHelpSeparator" FORCE
AppendHelpSeparator:
    ldx.b menuTileCursor
    rep #$20
    and.w #$000F
    pha
    asl a
    asl a
    inc a
    sta.b $38
    lda.w #$202A
    sta.w wMenuTiles,x
    inx
    inx
    lda.w #$202C
    sta.w wMenuTiles,x
    inx
    inx
    stx.b menuTileCursor
    txa
    sec
    sbc.b $38
    tax
    pla
    sep #$20
    sta.w wMenuTiles,x
    rts
AppendHelpSeparatorEnd:
.ENDS

; Clear three rows of fourteen cells, stepping Y by two.
.BANK 5 SLOT 0
.ORG $6A58
.SECTION "BlankItemHelp" FORCE
BlankItemHelp:
    php
    sep #$20
    lda.w wHelpRow
    sta.b menuTextLine
    lda.w wHelpColumn
    sta.b menuTextColumn
    ldy.b menuHelpBase
    sty.b menuTextBase
    lda.b #$0E
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b menuTextLine
    inc a
    inc a
    sta.b menuTextLine
    lda.b #$0E
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b menuTextLine
    inc a
    inc a
    sta.b menuTextLine
    lda.b #$0E
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    plp
    rts
BlankItemHelpEnd:
.ENDS

; Set page 5800 for the shared item detail builder.
.BANK 5 SLOT 0
.ORG $6A9B
.SECTION "DescribeInventoryItem" FORCE
DescribeInventoryItem:
    php
    phx
    sep #$20
    ldx.w #$5800
    stx.b menuHelpBase
    bra SelectItemHelp
DescribeInventoryItemEnd:
.ENDS

; Use page 5400 instead.
.BANK 5 SLOT 0
.ORG $6AA6
.SECTION "DescribeGearItem" FORCE
DescribeGearItem:
    php
    phx
    sep #$20
    ldx.w #$5400
    stx.b menuHelpBase
DescribeGearItemEnd:
.ENDS

; Clear the window for FF or absent descriptions.
; Read indices from FE:9778 for E0 and up, FE:95C3 for
; the first eight. Otherwise choose by equipment range.
.BANK 5 SLOT 0
.ORG $6AAF
.SECTION "SelectItemHelp" FORCE
SelectItemHelp:
    ldy.b menuHelpBase
    sty.b menuTextBase
    ldy.w #$0000
    sty.b menuTileCursor
    cmp.b #$FF
    bne SelectItemHelpAt16
    jsr.w BlankItemHelp
    jsr.w CloseItemWindow
    brl FinishArmorHelpAt5F
SelectItemHelpAt16:
    cmp.b #$E0
    bcc SelectItemHelpAt3A
    sec
    sbc.b #$E0
    rep #$20
    and.w #$00FF
    tax
    lda.l $FE9778,x
    and.w #$00FF
    cmp.w #$00FF
    bne SelectItemHelpAt48
    sep #$20
    jsr.w BlankItemHelp
    jsr.w CloseItemWindow
    brl FinishArmorHelpAt5F
SelectItemHelpAt3A:
    cmp.b #$08
    bcs DescribeWeapon
    rep #$20
    and.w #$00FF
    tax
    lda.l $FE95C3,x
SelectItemHelpAt48:
    pha
    jsr.w BlankItemHelp
    pla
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
    lda.w wHelpRow
    sta.b menuTextLine
    lda.w wHelpColumn
    sta.b menuTextColumn
    ldy.b menuHelpBase
    sty.b menuTextWidth
    ldy.w #$02BE
    sty.b menuTextValue
    rep #$20
    lda.w $068D
    and.w #$2000
    sta.w wMenuTransferB
    sep #$20
    lda.b $38
    jsr.w DrawMenuDescription
    lda.b #$05
    sec
    sbc.b $4C
    jsr.w FitItemWindow
    brl FinishArmorHelpAt5F
SelectItemHelpEnd:
.ENDS

; Display the low seven power bits from FE:0001.
; For two optional arts, test the known bit before
; queuing the ten-character name.
.BANK 5 SLOT 0
.ORG $6B50
.SECTION "DescribeWeapon" FORCE
DescribeWeapon:
    pha
    rep #$20
    and.w #$00FF
    asl a
    asl a
    sta.b menuHelpRecord
    sep #$20
    pla
    cmp.b #$50
    bcc DescribeWeaponAt14
    brl SelectGuardHelp
DescribeWeaponAt14:
    lda.w wHelpRow
    sta.b menuTextLine
    lda.w wHelpColumn
    sta.b menuTextColumn
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$039C
    sty.b menuTextValue
    jsr.w QueueMenuText
    inc.b menuTextColumn
    inc.b menuTextColumn
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$03B0
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$03
    jsr.w AppendHelpSeparator
    lda.w wHelpColumn
    clc
    adc.b #$07
    sta.b menuTextColumn
    lda.b #$06
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.w wHelpColumn
    clc
    adc.b #$05
    sta.b menuTextColumn
    lda.w wHelpRow
    sta.b menuTextLine
    lda.b #$02
    sta.b menuTextWidth
    ldx.b menuHelpRecord
    lda.l $FE0001,x
    and.b #$7F
    sta.b menuTextValue
    stz.b $0F
    jsr.w QueueMenuNumber
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b #$02
    sta.b $1D
    lda.b #$02
    sta.b $1A
    lda.w wHelpRow
    clc
    adc.b #$02
    sta.b $1B
    ldx.w #$0000
    stx.b $1E
    ldx.w #$02BE
    stx.b $20
    ldx.b menuHelpRecord
DescribeWeaponLoop97:
    lda.l $FE0002,x
    inx
    phx
    cmp.b #$FF
    bne DescribeWeaponAtA6
    inc.b $1D
    brl DescribeWeaponAt123
DescribeWeaponAtA6:
    sta.b $1C
    jsr.w TestKnownArt
    cmp.b #$00
    bne DescribeWeaponAtB4
    inc.b $1D
    brl DescribeWeaponAt123
DescribeWeaponAtB4:
    lda.b $1B
    sta.b menuTextLine
    lda.w wHelpColumn
    sta.b menuTextColumn
    ldy.b menuHelpBase
    sty.b menuTextBase
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$03BC
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$03
    jsr.w AppendHelpSeparator
    lda.b $1B
    sta.b menuTextLine
    lda.w wHelpColumn
    clc
    adc.b #$03
    sta.b menuTextColumn
    lda.b #$0A
    sta.b menuTextWidth
    rep #$20
    lda.b $20
    sta.b menuTextValue
    clc
    adc.w #$0028
    sta.b $20
    sep #$20
    jsr.w QueueMenuText
    inc.b $1B
    inc.b $1B
    lda.b $1C
    rep #$20
    and.w #$00FF
    asl a
    sta.b $38
    asl a
    asl a
    clc
    adc.b $38
    adc.w #$27C0
    sta.b menuWorkPtr
    lda.b $1E
    sta.b menuTextBase
    clc
    adc.w #$0280
    sta.b $1E
    lda.w #$000A
    sta.b menuTextColumn
    sep #$20
    lda.b #$FD
    sta.b $77
    jsr.w RenderMenuField
DescribeWeaponAt123:
    plx
    dec.b $1A
    beq DescribeWeaponAt12B
    brl DescribeWeaponLoop97
DescribeWeaponAt12B:
    lda.b $1D
    dec a
    sta.b $1A
    lda.w wHelpRow
    clc
    adc.b #$04
    sta.b $1B
    ldy.w #$0000
    sty.b menuTextValue
DescribeWeaponLoop13D:
    dec.b $1A
    beq DescribeWeaponAt15B
    lda.b $1B
    sta.b menuTextLine
    lda.w wHelpColumn
    sta.b menuTextColumn
    ldy.b menuHelpBase
    sty.b menuTextBase
    lda.b #$0D
    sta.b menuTextWidth
    jsr.w QueueMenuText
    dec.b $1B
    dec.b $1B
    bra DescribeWeaponLoop13D
DescribeWeaponAt15B:
    rep #$20
    lda.w $068D
    and.w #$2000
    ora.w #$15F0
    sta.w wMenuTransferB
    lda.w #$0500
    sta.w $2B26
    sep #$20
    lda.b $1D
    jsr.w FitItemWindow
    brl FinishArmorHelpAt5F
DescribeWeaponEnd:
.ENDS

; IDs 50..5F use the guard layout. Larger IDs use armor.
.BANK 5 SLOT 0
.ORG $6CC9
.SECTION "SelectGuardHelp" FORCE
SelectGuardHelp:
    cmp.b #$60
    bcc DescribeGuard
    brl DescribeArmor
SelectGuardHelpEnd:
.ENDS

; Bit seven of byte two selects the numeric field.
; Use the low bits and the eight flags in byte three
; for the second and third lines.
.BANK 5 SLOT 0
.ORG $6CD0
.SECTION "DescribeGuard" FORCE
DescribeGuard:
    lda.b #$02
    jsr.w FitItemWindow
    lda.w wHelpRow
    sta.b menuTextLine
    lda.w wHelpColumn
    sta.b menuTextColumn
    lda.b #$03
    sta.b menuTextWidth
    ldy.w #$03C8
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$04
    jsr.w AppendHelpSeparator
    lda.w wHelpColumn
    clc
    adc.b #$06
    sta.b menuTextColumn
    lda.b #$07
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.w wHelpColumn
    clc
    adc.b #$04
    sta.b menuTextColumn
    lda.w wHelpRow
    sta.b menuTextLine
    lda.b #$02
    sta.b menuTextWidth
    ldx.b menuHelpRecord
    lda.l $FE0002,x
    and.b #$80
    beq DescribeGuardAt5E
    lda.l $FE0001,x
    and.b #$7F
    sta.b menuTextValue
    stz.b $0F
    jsr.w QueueMenuNumber
    bra DescribeGuardAt66
DescribeGuardAt5E:
    ldy.w #$03D4
    sty.b menuTextValue
    jsr.w QueueMenuText
DescribeGuardAt66:
    lda.w wHelpRow
    clc
    adc.b #$02
    sta.b menuTextLine
    lda.w wHelpColumn
    sta.b menuTextColumn
    lda.b #$03
    sta.b menuTextWidth
    ldy.w #$03D4
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$04
    jsr.w AppendHelpSeparator
    lda.w wHelpColumn
    clc
    adc.b #$07
    sta.b menuTextColumn
    lda.b #$06
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.w wHelpColumn
    clc
    adc.b #$06
    sta.b menuTextColumn
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$03E0
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.w wHelpColumn
    clc
    adc.b #$04
    sta.b menuTextColumn
    lda.b #$02
    sta.b menuTextWidth
    ldx.b menuHelpRecord
    lda.l $FE0002,x
    and.b #$7F
    sta.b menuTextValue
    stz.b $0F
    jsr.w QueueMenuNumber
    jsr.w WaitMenuVBlank
    lda.b #$18
    jsr.w SelectMenuString
    lda.b #$0C
    sta.b menuTextColumn
    rep #$20
    lda.w $068D
    and.w #$2000
    ora.w #$15F0
    sta.w wMenuTransferB
    lda.w #$0300
    sta.w $2B26
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    lda.w wHelpRow
    clc
    adc.b #$04
    sta.b menuTextLine
    lda.w wHelpColumn
    sta.b menuTextColumn
    ldy.b menuHelpBase
    sty.b menuTextBase
    lda.b #$03
    sta.b menuTextWidth
    ldy.w #$02BE
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$04
    jsr.w AppendHelpSeparator
    ldx.b menuHelpRecord
    lda.b #$80
    sta.b $44
    ldy.w #$02CE
    sty.b $48
    lda.w wHelpColumn
    clc
    adc.b #$04
    sta.b menuTextColumn
DescribeGuardLoop128:
    ldy.w #$02CA
    lda.l $FE0003,x
    phx
    and.b $44
    beq DescribeGuardAt136
    ldy.b $48
DescribeGuardAt136:
    sty.b menuTextValue
    lda.b #$01
    sta.b menuTextWidth
    jsr.w QueueMenuHighlight
    plx
    rep #$20
    lda.b $48
    clc
    adc.w #$0004
    sta.b $48
    sep #$20
    inc.b menuTextColumn
    lsr.b $44
    bne DescribeGuardLoop128
    lda.w wHelpColumn
    clc
    adc.b #$0C
    sta.b menuTextColumn
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    brl FinishArmorHelpAt5F
DescribeGuardEnd:
.ENDS

; Read two seven-bit stats at FE:0180 and 0182 with
; a nine-byte stride. Bit seven in the final field can
; suppress the detail section.
.BANK 5 SLOT 0
.ORG $6E39
.SECTION "DescribeArmor" FORCE
DescribeArmor:
    sec
    sbc.b #$60
    rep #$20
    and.w #$00FF
    sta.b $38
    asl a
    asl a
    asl a
    clc
    adc.b $38
    sta.b menuHelpRecord
    sep #$20
    lda.w wHelpRow
    sta.b menuTextLine
    lda.w wHelpColumn
    sta.b menuTextColumn
    lda.b #$04
    sta.b menuTextWidth
    ldy.w #$03E4
    sty.b menuTextValue
    jsr.w QueueMenuText
    inc.b menuTextColumn
    inc.b menuTextColumn
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$03C8
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$03
    jsr.w AppendHelpSeparator
    inc.b menuTextLine
    inc.b menuTextLine
    lda.w wHelpColumn
    sta.b menuTextColumn
    lda.b #$04
    sta.b menuTextWidth
    ldy.w #$03EC
    sty.b menuTextValue
    jsr.w QueueMenuText
    inc.b menuTextColumn
    inc.b menuTextColumn
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$03C8
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$03
    jsr.w AppendHelpSeparator
    lda.w wHelpColumn
    clc
    adc.b #$05
    sta.b menuTextColumn
    lda.w wHelpRow
    sta.b menuTextLine
    lda.b #$02
    sta.b menuTextWidth
    ldx.b menuHelpRecord
    lda.l romArmor,x
    and.b #$7F
    sta.b menuTextValue
    stz.b $0F
    jsr.w QueueMenuNumber
    lda.w wHelpColumn
    clc
    adc.b #$05
    sta.b menuTextColumn
    lda.w wHelpRow
    inc a
    inc a
    sta.b menuTextLine
    lda.b #$02
    sta.b menuTextWidth
    ldx.b menuHelpRecord
    lda.l romArmor+$2,x
    and.b #$7F
    sta.b menuTextValue
    stz.b $0F
    jsr.w QueueMenuNumber
    jsr.w WaitMenuVBlank
    ldx.w #$0000
    stx.b menuTileCursor
    lda.w wHelpColumn
    clc
    adc.b #$07
    sta.b menuTextColumn
    lda.w wHelpRow
    sta.b menuTextLine
    ldy.b menuHelpBase
    sty.b menuTextBase
    lda.b #$06
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    inc.b menuTextLine
    inc.b menuTextLine
    lda.b #$06
    sta.b menuTextWidth
    jsr.w QueueMenuText
    inc.b menuTextLine
    inc.b menuTextLine
    lda.w wHelpColumn
    sta.b menuTextColumn
    lda.b #$0D
    sta.b menuTextWidth
    jsr.w QueueMenuText
    ldx.b menuHelpRecord
    lda.l romArmor+$8,x
    and.b #$80
    beq DrawArmorAttributes
    lda.b #$03
    jsr.w FitItemWindow
    brl FinishArmorHelpAt5F
DescribeArmorEnd:
.ENDS

; Decode each three-bit modifier and four upper flags
; for both types of defense. Use the modifier to select
; the adjacent glyph and its palette.
.BANK 5 SLOT 0
.ORG $6F36
.SECTION "DrawArmorAttributes" FORCE
DrawArmorAttributes:
    stz.b $28
    ldy.w #$02BE
    sty.b $2C
    ldy.w #$0000
    sty.b $2E
    stz.b $4C
    lda.b #$02
    sta.b $4D
DrawArmorAttributesLoop12:
    ldx.b menuHelpRecord
    lda.l romArmor+$1,x
    sta.b $38
    and.b #$07
    bne DrawArmorAttributesAt21
    brl DrawArmorAttributesAtF3
DrawArmorAttributesAt21:
    rep #$20
    and.w #$00FF
    tax
    lda.l $C56A48,x
    sta.b menuTextColumn
    sta.b $40
    lda.b $2E
    sta.b menuTextBase
    clc
    adc.w #$0040
    sta.b $2E
    sep #$20
    jsr.w CopyHelpGlyph
    lda.w wHelpRow
    clc
    adc.b $4C
    sta.b menuTextLine
    lda.w wHelpColumn
    clc
    adc.b #$08
    sta.b menuTextColumn
    ldy.b menuHelpBase
    sty.b menuTextBase
    lda.b #$01
    sta.b menuTextWidth
    rep #$20
    lda.b $2C
    sta.b menuTextValue
    clc
    adc.w #$0004
    sta.b $2C
    sep #$20
    lsr.b $40
    lda.b $40
    beq DrawArmorAttributesAt6F
    jsr.w QueueMenuHighlight
    bra DrawArmorAttributesAt72
DrawArmorAttributesAt6F:
    jsr.w QueueMenuAlternate
DrawArmorAttributesAt72:
    inc.b $28
    lda.b #$80
    sta.b $48
    stz.b $49
    lda.w wHelpColumn
    clc
    adc.b #$0A
    sta.b $4A
    lda.b #$04
    sta.b $4B
DrawArmorAttributesLoop86:
    ldx.b menuHelpRecord
    lda.l romArmor+$1,x
    and.b $48
    beq DrawArmorAttributesAtEB
    lda.b #$0D
    sta.b $38
    lda.b $4C
    beq DrawArmorAttributesAt9C
    lda.b #$11
    sta.b $38
DrawArmorAttributesAt9C:
    lda.b $49
    clc
    adc.b $38
    jsr.w SelectMenuString
    lda.b #$01
    sta.b menuTextColumn
    rep #$20
    lda.b $2E
    sta.b menuTextBase
    clc
    adc.w #$0040
    sta.b $2E
    sep #$20
    jsr.w RenderMenuString
    inc.b $28
    lda.w wHelpRow
    clc
    adc.b $4C
    sta.b menuTextLine
    lda.b $4A
    inc.b $4A
    sta.b menuTextColumn
    ldy.b menuHelpBase
    sty.b menuTextBase
    lda.b #$01
    sta.b menuTextWidth
    rep #$20
    lda.b $2C
    sta.b menuTextValue
    clc
    adc.w #$0004
    sta.b $2C
    sep #$20
    lda.b $40
    beq DrawArmorAttributesAtE8
    jsr.w QueueMenuHighlight
    bra DrawArmorAttributesAtEB
DrawArmorAttributesAtE8:
    jsr.w QueueMenuAlternate
DrawArmorAttributesAtEB:
    lsr.b $48
    inc.b $49
    dec.b $4B
    bne DrawArmorAttributesLoop86
DrawArmorAttributesAtF3:
    inc.b $4C
    inc.b $4C
    rep #$20
    inc.b menuHelpRecord
    inc.b menuHelpRecord
    sep #$20
    dec.b $4D
    beq DrawArmorFlags
    brl DrawArmorAttributesLoop12
DrawArmorAttributesEnd:
.ENDS

; Use eight variable cell counts for set bits in byte
; four. Charge one extra cell of spacing after each.
.BANK 5 SLOT 0
.ORG $703C
.SECTION "DrawArmorFlags" FORCE
DrawArmorFlags:
    lda.b #$80
    sta.b $48
    lda.b #$03
    sta.b $4E
    stz.b $49
    lda.w wHelpColumn
    clc
    adc.b #$05
    sta.b $4A
    lda.b #$08
    sta.b $4B
DrawArmorFlagsLoop16:
    ldx.b menuHelpRecord
    lda.l romArmor,x
    and.b $48
    beq DrawArmorFlagsAt94
    lda.b #$02
    sta.b $4E
    lda.b $49
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l $C56A50,x
    sta.b $4C
    clc
    adc.b $28
    sta.b $28
    lda.b $49
    clc
    adc.b #$05
    jsr.w SelectMenuString
    lda.b $4C
    sta.b menuTextColumn
    rep #$20
    lda.b $4C
    and.w #$00FF
    xba
    lsr a
    lsr a
    sta.b $38
    lda.b $2E
    sta.b menuTextBase
    clc
    adc.b $38
    sta.b $2E
    sep #$20
    jsr.w RenderMenuString
    lda.w wHelpRow
    clc
    adc.b #$04
    sta.b menuTextLine
    lda.b $4A
    sta.b menuTextColumn
    ldy.b menuHelpBase
    sty.b menuTextBase
    lda.b $4C
    sta.b menuTextWidth
    rep #$20
    lda.b $4C
    and.w #$00FF
    asl a
    asl a
    sta.b $38
    lda.b $2C
    sta.b menuTextValue
    clc
    adc.b $38
    sta.b $2C
    sep #$20
    jsr.w QueueMenuHighlight
    lda.b $4C
    inc a
    clc
    adc.b $4A
    sta.b $4A
DrawArmorFlagsAt94:
    lsr.b $48
    inc.b $49
    dec.b $4B
    beq FinishArmorHelp
    brl DrawArmorFlagsLoop16
DrawArmorFlagsEnd:
.ENDS

; Write the final heading if needed. Terminate the tile
; packet and transfer 64 bytes per occupied cell.
.BANK 5 SLOT 0
.ORG $70DB
.SECTION "FinishArmorHelp" FORCE
FinishArmorHelp:
    lda.b $4E
    jsr.w FitItemWindow
    lda.b $4E
    cmp.b #$02
    bne FinishArmorHelpAt40
    lda.w wHelpRow
    clc
    adc.b #$04
    sta.b menuTextLine
    lda.w wHelpColumn
    sta.b menuTextColumn
    lda.b #$04
    sta.b menuTextWidth
    ldy.w #$03F4
    sty.b menuTextValue
    jsr.w QueueMenuText
    inc.b menuTextColumn
    inc.b menuTextColumn
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$03C8
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$03
    jsr.w AppendHelpSeparator
    ldx.b menuTileCursor
    lda.b #$FF
    sta.w wMenuTiles,x
FinishArmorHelpAt40:
    lda.b $28
    beq FinishArmorHelpAt5F
    rep #$20
    lda.w $068D
    and.w #$2000
    ora.w #$15F0
    sta.w wMenuTransferB
    lda.b $28
    and.w #$00FF
    xba
    lsr a
    lsr a
    sta.w $2B26
    sep #$20
FinishArmorHelpAt5F:
    plx
    plp
    rts
FinishArmorHelpEnd:
.ENDS
