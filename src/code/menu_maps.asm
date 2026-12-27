; Static entry. The computed address goes to 38 while
; the shared writer actually uses 50. Verify caller setup.
.BANK 5 SLOT 0
.ORG $D94A
.SECTION "AlternateNameStrip" FORCE
AlternateNameStrip:
    sep #$20
    lda.b #$80
    sta.l VMAIN
    lda.b menuTextBase
    and.b #$FF
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b menuPageTile
    stz.b $3D
    rep #$20
    lda.w #$0067
    clc
    adc.b menuPageBase
    sta.b menuPageColumn
    jsr.w WriteNameStrip
    sep #$20
    rts
AlternateNameStripEnd:
.ENDS

; Draw each strip at base plus 67, advancing 128 words
; per slot. Alternate with the paired vital statistics.
.BANK 5 SLOT 0
.ORG $D96F
.SECTION "DrawMemberNames" FORCE
DrawMemberNames:
    rep #$20
    lda.b menuPageBase
    sta.b $54
    lda.w #$0067
    clc
    adc.b menuPageBase
    sta.b menuPageNameAddress
    lda.w #$00E6
    sta.b menuPageTile
    lda.l wPartyCountLong
    and.w #$0007
    sta.b menuPageNames
DrawMemberNamesLoop1C:
    jsr.w WriteNameStrip
    lda.b menuPageNameAddress
    clc
    adc.w #$0080
    sta.b menuPageNameAddress
    lda.l wPartyCountLong
    sec
    sbc.b menuPageNames
    sta.b menuPageBase
    lda.b $54
    sta.b menuTextBase
    jsr.w RefreshMemberVitals
    dec.b menuPageNames
    bne DrawMemberNamesLoop1C
    sep #$20
    rts
DrawMemberNamesEnd:
.ENDS

; Write eight tile pairs to consecutive columns. Tile
; numbers advance by two per half and VRAM rows by 32.
.BANK 5 SLOT 0
.ORG $D9AD
.SECTION "WriteNameStrip" FORCE
WriteNameStrip:
    lda.b menuPageNameAddress
    sta.b menuPageDestination
    lda.w #$0008
    sta.b menuPageRemaining
WriteNameStripLoop09:
    lda.b menuPageDestination
    sta.l VMADDL
    lda.b menuPageTile
    ora.w #$2000
    sta.l VMDATAL
    inc.b menuPageTile
    inc.b menuPageTile
    lda.b menuPageDestination
    clc
    adc.w #$0020
    sta.l VMADDL
    lda.b menuPageTile
    ora.w #$2000
    sta.l VMDATAL
    inc.b menuPageTile
    inc.b menuPageTile
    inc.b menuPageDestination
    dec.b menuPageRemaining
    bne WriteNameStripLoop09
    rts
WriteNameStripEnd:
.ENDS

; Render the protagonist name from F300 and subsequent
; members from FD:1480 using eight-byte records. Send all
; six reserved 512-byte blocks from 2B28.
.BANK 5 SLOT 0
.ORG $D9E7
.SECTION "UploadMemberNames" FORCE
UploadMemberNames:
    sep #$20
    lda.b #$7E
    sta.b $77
    rep #$20
    stz.b $16
    lda.l wPartyCountLong
    and.w #$00FF
    sta.b $18
    ldx.w #$0000
    phx
    lda.w #$F300
    sta.b menuWorkPtr
    bra UploadMemberNamesAt37
UploadMemberNamesLoop1E:
    phx
    sep #$20
    lda.b #$FD
    sta.b $77
    rep #$20
    lda.l wPartyLeaderLong,x
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w #$1480
    sta.b menuWorkPtr
UploadMemberNamesAt37:
    lda.b $16
    sta.b menuTextBase
    lda.w #$0008
    sta.b menuPageCells
    jsr.w RenderMenuField
    plx
    txa
    clc
    adc.w #$0080
    tax
    lda.b $16
    clc
    adc.w #$0200
    sta.b $16
    dec.b $18
    bne UploadMemberNamesLoop1E
    sep #$20
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w #$0730
    sta.l VMADDL
    lda.w #$2B28
    sta.l A1TL0
    lda.w #$0C00
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rts
UploadMemberNamesEnd:
.ENDS

; Select the same name sources for a single update at
; 24D0 in transfer B.
.BANK 5 SLOT 0
.ORG $DA71
.SECTION "QueueMemberName" FORCE
QueueMemberName:
    php
    rep #$20
    lda.b menuPortraitSlot
    and.w #$00FF
    xba
    lsr a
    tax
    lda.w #$0730
    sta.b $16
    lda.b menuPortraitSlot
    and.w #$00FF
    beq QueueMemberNameAt33
    sep #$20
    lda.b #$FD
    sta.b $77
    stz.b $07
    rep #$20
    lda.l wPartyLeaderLong,x
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w #$1480
    sta.b menuWorkPtr
    bra QueueMemberNameAt42
QueueMemberNameAt33:
    sep #$20
    lda.b #$7E
    sta.b $77
    stz.b $07
    rep #$20
    lda.w #$F300
    sta.b menuWorkPtr
QueueMemberNameAt42:
    stz.b menuTextBase
    lda.w #$0008
    sta.b menuPageCells
    jsr.w RenderMenuField
    lda.w #$24D0
    sta.w wMenuTransferB
    lda.w #$0200
    sta.w $2B26
    plp
    rts
QueueMemberNameEnd:
.ENDS

; Draw just the 4800 page using menu A strings.
.BANK 5 SLOT 0
.ORG $DACB
.SECTION "DrawMenuSecondPage" FORCE
DrawMenuSecondPage:
    sep #$20
    lda.b #$80
    sta.l VMAIN
    ldx.w #$4800
    stx.b menuPageBase
    ldx.w #StatusPage
    stx.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    ldx.w #$0000
    stx.b menuPageSet
    jsr.w DrawMenuPage
    sep #$20
    rts
DrawMenuSecondPageEnd:
.ENDS

; Three direct pages at 4400, 4800 and 4C00. Use the
; second string directory for the first two.
.BANK 5 SLOT 0
.ORG $DAEC
.SECTION "DrawTacticsPages" FORCE
DrawTacticsPages:
    sep #$20
    lda.b #$80
    sta.l VMAIN
    ldx.w #$4400
    stx.b menuPageBase
    ldx.w #TacticsPage
    stx.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    ldx.w #$0001
    stx.b menuPageSet
    jsr.w DrawMenuPage
    sep #$20
    ldx.w #$4800
    stx.b menuPageBase
    ldx.w #TacticsLeft
    stx.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    ldx.w #$0001
    stx.b menuPageSet
    jsr.w DrawMenuPage
    sep #$20
    ldx.w #$4C00
    stx.b menuPageBase
    ldx.w #TacticsRight
    stx.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    ldx.w #$0001
    stx.b menuPageSet
    jsr.w DrawMenuPage
    sep #$20
    rts
DrawTacticsPagesEnd:
.ENDS

; Write pages, wallet, names and vitals. Update names
; and load all six actor palettes before returning.
.BANK 5 SLOT 0
.ORG $DB3D
.SECTION "DrawInitialMenuPages" FORCE
DrawInitialMenuPages:
    sep #$20
    lda.b #$80
    sta.l VMAIN
    ldx.w #$4400
    stx.b menuPageBase
    ldx.w #CommandPage
    stx.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    ldx.w #$0000
    stx.b menuPageSet
    jsr.w DrawMenuPage
    rep #$20
    lda.w #$0016
    sta.b menuTextColumn
    lda.w #$0018
    sta.b menuTextLine
    lda.w #$4400
    sta.b menuTextBase
    lda.w #$0005
    sta.b menuTextWidth
    lda.l wPartyFunds
    sta.b menuTextValue
    stz.b menuTileCursor
    jsr.w QueueMenuNumber
    jsr.w DrainMenuTileRows
    ldx.w #$4400
    stx.b menuPageBase
    jsr.w DrawMemberNames
    ldx.w #$4800
    stx.b menuPageBase
    ldx.w #StatusPage
    stx.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    ldx.w #$0000
    stx.b menuPageSet
    jsr.w DrawMenuPage
    ldx.w #$4800
    stx.b menuPageBase
    jsr.w DrawMemberNames
    ldx.w #$4C00
    stx.b menuPageBase
    ldx.w #NameFieldPage
    stx.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    ldx.w #$0001
    stx.b menuPageSet
    jsr.w DrawMenuPage
    sep #$20
    ldx.w #$5400
    stx.b menuPageBase
    ldx.w #DetailPage
    stx.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    jsr.w DrawMenuPage
    sep #$20
    ldx.w #$5800
    stx.b menuPageBase
    ldx.w #PartyPage
    stx.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    ldx.w #$0000
    stx.b menuPageSet
    jsr.w DrawMenuPage
    ldx.w #$5800
    stx.b menuPageBase
    jsr.w DrawMemberNames
    ldx.w #$5C00
    stx.b menuPageBase
    ldx.w #FooterPage
    stx.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    ldx.w #$0000
    stx.b menuPageSet
    jsr.w DrawMenuPage
    jsr.w UploadMemberNames
    jsr.w LoadPortraitPalettes
    sep #$20
    rts
DrawInitialMenuPagesEnd:
.ENDS

; Read column, row, width and string ID. Column FF ends
; the list. ID FF instead supplies an inline tile word.
.BANK 5 SLOT 0
.ORG $DC0D
.SECTION "DrawMenuPage" FORCE
DrawMenuPage:
    lda.b #$FD
    sta.b menuPageBank
    ldy.w #$0000
DrawMenuPageLoop07:
    lda [menuWorkPtr],y
    iny
    cmp.b #$FF
    bne DrawMenuPageAt11
    brl DrawMenuPageAt9B
DrawMenuPageAt11:
    sta.b menuPageColumn
    stz.b $39
    lda [menuWorkPtr],y
    iny
    sta.b menuPageRow
    stz.b $0F
    lda [menuWorkPtr],y
    iny
    sta.b menuPageWidth
    stz.b $3D
    lda [menuWorkPtr],y
    iny
    sta.b menuPageKind
    stz.b $41
    rep #$20
    lda.b menuPageRow
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b menuPageColumn
    adc.b menuPageBase
    sta.b menuPageVram
    sta.l VMADDL
    lda.b menuPageKind
    cmp.w #$00FF
    bne DrawMenuPageAt48
    brl DrawPageTileRun
DrawMenuPageAt48:
    lda.b menuPageSet
    bne DrawMenuPageAt53
    lda.b menuPageKind
    jsr.w SelectPageStringA
    bra DrawMenuPageAt58
DrawMenuPageAt53:
    lda.b menuPageKind
    jsr.w SelectPageStringB
DrawMenuPageAt58:
    sta.b menuPageSource
    sep #$20
    phy
    ldy.w #$0000
DrawMenuPageLoop60:
    lda [menuPageSource],y
    iny
    rep #$20
    jsr.w PageTileNumber
    sta.b menuPageColumn
    ora.w #$2000
    pha
    lda.b menuPageVram
    sta.l VMADDL
    pla
    sta.l VMDATAL
    ldx.b menuPageColumn
    beq DrawMenuPageAt7F
    inc a
    inc a
DrawMenuPageAt7F:
    pha
    lda.b menuPageVram
    clc
    adc.w #$0020
    sta.l VMADDL
    pla
    sta.l VMDATAL
    inc.b menuPageVram
    dec.b menuPageWidth
    bne DrawMenuPageLoop60
    ply
    sep #$20
    brl DrawMenuPageLoop07
DrawMenuPageAt9B:
    rts
DrawMenuPageEnd:
.ENDS

; Write two rows of sequential tile pairs. Increment the
; tile number twice after each store.
.BANK 5 SLOT 0
.ORG $DCA9
.SECTION "DrawPageTileRun" FORCE
DrawPageTileRun:
    lda [menuWorkPtr],y
    iny
    iny
    ora.w #$2000
    sta.b menuPageColumn
DrawPageTileRunLoop09:
    lda.b menuPageVram
    sta.l VMADDL
    lda.b menuPageColumn
    sta.l VMDATAL
    inc a
    inc a
    pha
    lda.b menuPageVram
    clc
    adc.w #$0020
    sta.l VMADDL
    pla
    sta.l VMDATAL
    inc a
    inc a
    sta.b menuPageColumn
    inc.b menuPageVram
    dec.b menuPageWidth
    bne DrawPageTileRunLoop09
    sep #$20
    brl DrawMenuPageLoop07
DrawPageTileRunEnd:
.ENDS

; Word offsets relative to FD:F897. Index into 24 strings.
.BANK 5 SLOT 0
.ORG $DCDF
.SECTION "SelectPageStringA" FORCE
SelectPageStringA:
    rep #$20
    phx
    and.w #$00FF
    asl a
    tax
    lda.l $FDF800,x
    clc
    adc.w #$F897
    plx
    rts
SelectPageStringAEnd:
.ENDS

; Index into fourteen offsets relative to FD:F943.
.BANK 5 SLOT 0
.ORG $DCF1
.SECTION "SelectPageStringB" FORCE
SelectPageStringB:
    rep #$20
    phx
    and.w #$00FF
    asl a
    tax
    lda.l $FDF8E3,x
    clc
    adc.w #$F943
    plx
    rts
SelectPageStringBEnd:
.ENDS

; Alternate width-setting prefix before the A16 entry.
.BANK 5 SLOT 0
.ORG $DD1F
.SECTION "ExpandPageTileByte" FORCE
ExpandPageTileByte:
    rep #$20
ExpandPageTileByteEnd:
.ENDS

; Zero stays blank. Other codes map to 2 plus four times
; the index above 10 hex.
.BANK 5 SLOT 0
.ORG $DD21
.SECTION "PageTileNumber" FORCE
PageTileNumber:
    and.w #$00FF
    beq PageTileNumberAt0D
    sec
    sbc.w #$0010
    asl a
    asl a
    inc a
    inc a
PageTileNumberAt0D:
    rts
PageTileNumberEnd:
.ENDS

; Count one or two bytes per cell. Split on 50 or the
; length limit. Flush after fifteen occupied cells and
; advance the destination two rows per line.
.BANK 5 SLOT 0
.ORG $DD2F
.SECTION "DrawMenuDescription" FORCE
DrawMenuDescription:
    php
    sep #$20
    phx
    phy
    sta.b menuHelpLeft
    stz.b menuHelpDone
    stz.b menuHelpUsed
    stz.b menuHelpPage
DrawMenuDescriptionLoop0D:
    lda.b menuHelpUsed
    bne DrawMenuDescriptionAt29
    rep #$20
    lda.b menuTextValue
    asl a
    asl a
    asl a
    clc
    adc.w wMenuTransferB
    sta.w wMenuTransferB
    lda.w #$0700
    sta.w $2B26
    stz.b $1C
    sep #$20
DrawMenuDescriptionAt29:
    ldy.w #$0000
    stz.b $38
DrawMenuDescriptionLoop2E:
    lda [menuWorkPtr],y
    cmp.b #$50
    beq DrawMenuDescriptionAt48
    bcs DrawMenuDescriptionAt39
    iny
    dec.b menuHelpLeft
DrawMenuDescriptionAt39:
    inc.b $38
    iny
    inc.b menuHelpUsed
    dec.b menuHelpLeft
    beq DrawMenuDescriptionAt44
    bra DrawMenuDescriptionLoop2E
DrawMenuDescriptionAt44:
    lda.b #$FF
    sta.b menuHelpDone
DrawMenuDescriptionAt48:
    lda.b $38
    bne DrawMenuDescriptionAt4E
    bra DrawMenuDescriptionAtCB
DrawMenuDescriptionAt4E:
    sta.b menuHelpWidth
    iny
    dec.b menuHelpLeft
    phy
    lda.b menuTextColumn
    sta.b $1A
    lda.b menuTextLine
    sta.b $1B
    ldy.b menuTextWidth
    sty.b $1E
    sty.b menuTextBase
    lda.b menuHelpWidth
    sta.b menuTextWidth
    jsr.w QueueMenuText
    ldy.b $1C
    sty.b menuTextBase
    lda.b menuHelpWidth
    sta.b menuTextColumn
    jsr.w RenderMenuString
    rep #$20
    lda.b menuHelpWidth
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b $1C
    sta.b $1C
    sep #$20
    lda.b menuHelpUsed
    cmp.b #$0F
    bcc DrawMenuDescriptionAtA2
    stz.b menuHelpUsed
    jsr.w WaitMenuVBlank
    rep #$20
    stz.b menuTileCursor
    lda.w wMenuTransferB
    and.w #$2000
    sta.w wMenuTransferB
    sep #$20
DrawMenuDescriptionAtA2:
    inc.b menuHelpPage
    lda.b $1A
    sta.b menuTextColumn
    lda.b $1B
    inc a
    inc a
    sta.b menuTextLine
    ldy.b $1E
    sty.b menuTextWidth
    ply
    rep #$20
    tya
    clc
    adc.b menuWorkPtr
    sta.b menuWorkPtr
    sep #$20
    lda.b menuHelpDone
    bne DrawMenuDescriptionAtC4
    brl DrawMenuDescriptionLoop0D
DrawMenuDescriptionAtC4:
    lda.b menuHelpUsed
    beq DrawMenuDescriptionAtCB
    jsr.w WaitMenuVBlank
DrawMenuDescriptionAtCB:
    lda.b #$FF
    sta.w wMenuTransferB
    ply
    plx
    plp
    rts
DrawMenuDescriptionEnd:
.ENDS
