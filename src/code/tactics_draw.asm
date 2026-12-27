; Hide 22 markers starting at sprite index 74.
.BANK 5 SLOT 0
.ORG $B895
.SECTION "HideFormationDiagram" FORCE
HideFormationDiagram:
    sep #$20
    lda.b #$16
    sta.b $38
    ldx.w #$0000
    lda.b #$E0
HideFormationDiagramLoop0B:
    sta.w $2129,x
    inx
    inx
    inx
    inx
    dec.b $38
    bne HideFormationDiagramLoop0B
    rts
HideFormationDiagramEnd:
.ENDS

; Resolve 22-byte layouts at EF:D59E. Rank up to 21
; positions on a 192-byte grid and choose marker graphics
; using the commander position, divider and neighbor.
.BANK 5 SLOT 0
.ORG $B8AC
.SECTION "DrawFormationDiagram" FORCE
DrawFormationDiagram:
    sep #$20
    pha
    jsr.w HideFormationDiagram
    pla
    cmp.b #$FF
    bne DrawFormationDiagramAt0C
    rts
DrawFormationDiagramAt0C:
    rep #$20
    and.w #$00FF
    asl a
    sta.b $38
    asl a
    sta.b $3A
    asl a
    asl a
    clc
    adc.b $38
    adc.b $3A
    adc.w #$D59E
    sta.b menuWorkPtr
    sep #$20
    lda.b #$EF
    sta.b $77
    lda.b #$C0
    sta.b $44
    ldx.w #$0000
    lda.b #$00
DrawFormationDiagramLoop32:
    sta.w wPrepGrid,x
    inx
    dec.b $44
    bne DrawFormationDiagramLoop32
    lda.b #$01
    sta.b $44
    ldy.w #$0001
DrawFormationDiagramLoop41:
    lda [menuWorkPtr],y
    cmp.b #$FF
    beq DrawFormationDiagramAt56
    eor.b #$0F
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b $44
    sta.w wPrepGrid,x
DrawFormationDiagramAt56:
    iny
    inc.b $44
    cpy.w #$0016
    bne DrawFormationDiagramLoop41
    ldx.w #$012C
    stx.b $1A
    ldx.w #$0000
DrawFormationDiagramLoop66:
    lda.w wPrepGrid,x
    bne DrawFormationDiagramAt6E
    brl DrawFormationDiagramAtF6
DrawFormationDiagramAt6E:
    sta.b $44
    rep #$20
    and.w #$00FF
    tay
    sep #$20
    lda [menuWorkPtr],y
    sta.b $38
    and.b #$0F
    asl a
    sta.b $40
    asl a
    asl a
    clc
    adc.b #$74
    sta.b $3C
    lda.b $38
    and.b #$F0
    lsr a
    clc
    adc.b $40
    adc.b #$08
    sta.b $38
    stz.b $46
    lda.w wPrepNeighbor,x
    beq DrawFormationDiagramAt9F
    lda.b #$06
    sta.b $46
DrawFormationDiagramAt9F:
    phx
    ldx.b $1A
    lda.b $38
    sta.w wMenuOam,x
    lda.b $3C
    sta.w $2001,x
    lda.b $44
    dec a
    bne DrawFormationDiagramAtD1
    lda.b $38
    sta.w $2128
    lda.b $3C
    sec
    sbc.b #$04
    sta.w $2129
    lda.b #$34
    sta.w $212A
    lda.b #$2C
    sta.w $212B
    lda.b #$34
    sta.w $2002,x
    lda.b #$2C
    bra DrawFormationDiagramAtEC
DrawFormationDiagramAtD1:
    dec a
    cmp [menuWorkPtr]
    bcs DrawFormationDiagramAtE2
    lda.b #$30
    clc
    adc.b $46
    sta.w $2002,x
    lda.b #$2C
    bra DrawFormationDiagramAtEC
DrawFormationDiagramAtE2:
    lda.b #$32
    clc
    adc.b $46
    sta.w $2002,x
    lda.b #$2C
DrawFormationDiagramAtEC:
    sta.w $2003,x
    inx
    inx
    inx
    inx
    stx.b $1A
    plx
DrawFormationDiagramAtF6:
    inx
    cpx.w #$00C0
    beq DrawFormationDiagramAtFF
    brl DrawFormationDiagramLoop66
DrawFormationDiagramAtFF:
    rts
DrawFormationDiagramEnd:
.ENDS

; Move the cursor onto the last populated row.
.BANK 5 SLOT 0
.ORG $B9AC
.SECTION "ClampPrepRow" FORCE
ClampPrepRow:
    sep #$20
    lda.b prepRow
    cmp.w wPrepRows
    bcc ClampPrepRowAt0F
    lda.w wPrepRows
    dec a
    sta.b prepRow
ClampPrepRowAt0F:
    rts
ClampPrepRowEnd:
.ENDS

; Active IDs use help offset three.
.BANK 5 SLOT 0
.ORG $B9BC
.SECTION "DescribeFormationSlot" FORCE
DescribeFormationSlot:
    rep #$20
    lda.b prepSlot
    and.w #$000F
    tax
    sep #$20
    lda.w wPrepFormations,x
    cmp.b #$FF
    beq DescribeFormationSlotAt14
    clc
    adc.b #$03
DescribeFormationSlotAt14:
    phx
    ldx.w #$4800
    jsr.w DrawPrepHelp
    plx
    lda.w wPrepFormations,x
    jsr.w DrawFormationDiagram
    rts
DescribeFormationSlotEnd:
.ENDS

; Preview the candidate diagram and the same help text.
.BANK 5 SLOT 0
.ORG $B9DF
.SECTION "DescribeFormationChoice" FORCE
DescribeFormationChoice:
    rep #$20
    lda.w wPrepPage
    and.w #$000F
    asl a
    asl a
    asl a
    clc
    adc.b prepRow
    and.w #$00FF
    tax
    sep #$20
    lda.w wPrepList,x
    cmp.b #$FF
    beq DescribeFormationChoiceAt1E
    clc
    adc.b #$03
DescribeFormationChoiceAt1E:
    phx
    ldx.w #$4800
    jsr.w DrawPrepHelp
    plx
    lda.w wPrepList,x
    jsr.w DrawFormationDiagram
    rts
DescribeFormationChoiceEnd:
.ENDS

; Active order IDs use help offset nineteen.
.BANK 5 SLOT 0
.ORG $BA0C
.SECTION "DescribeOrderSlot" FORCE
DescribeOrderSlot:
    rep #$20
    lda.b prepSlot
    and.w #$000F
    tax
    sep #$20
    lda.w wPrepOrders,x
    cmp.b #$FF
    beq DescribeOrderSlotAt14
    clc
    adc.b #$13
DescribeOrderSlotAt14:
    ldx.w #$4C00
    jsr.w DrawPrepHelp
    rts
DescribeOrderSlotEnd:
.ENDS

; Use the candidate on the current page.
.BANK 5 SLOT 0
.ORG $BA27
.SECTION "DescribeOrderChoice" FORCE
DescribeOrderChoice:
    rep #$20
    lda.w wPrepPage
    and.w #$000F
    asl a
    asl a
    asl a
    clc
    adc.b prepRow
    and.w #$00FF
    tax
    sep #$20
    lda.w wPrepList,x
    cmp.b #$FF
    beq DescribeOrderChoiceAt1E
    clc
    adc.b #$13
DescribeOrderChoiceAt1E:
    ldx.w #$4C00
    jsr.w DrawPrepHelp
    rts
DescribeOrderChoiceEnd:
.ENDS

; Clear two lines. Resolve an FD:B000 index relative
; to B094 and use the adjacent offset for the byte limit.
.BANK 5 SLOT 0
.ORG $BA4C
.SECTION "DrawPrepHelp" FORCE
DrawPrepHelp:
    php
    sep #$20
    pha
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b #$05
    sta.b menuTextLine
    lda.b #$09
    sta.b menuResult
    stx.b menuTextBase
    lda.b #$0E
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    inc.b menuTextLine
    inc.b menuTextLine
    lda.b #$0E
    sta.b menuTextWidth
    jsr.w QueueMenuText
    jsr.w WaitMenuVBlank
    pla
    cmp.b #$FF
    beq DrawPrepHelpAt79
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FDB000,x
    sta.b $38
    lda.l $FDB002,x
    sec
    sbc.b $38
    sta.b $38
    lda.l $FDB000,x
    clc
    adc.w #$B094
    sta.b menuWorkPtr
    sep #$20
    lda.b #$FD
    sta.b $77
    lda.b $38
    beq DrawPrepHelpAt79
    ldy.w #$0000
    sty.b menuTileCursor
    ldx.b menuTextBase
    stx.b menuTextWidth
    lda.b #$05
    sta.b menuTextLine
    ldy.w #$026A
    sty.b menuTextValue
    ldy.w #$2000
    sty.w wMenuTransferB
    lda.b $38
    jsr.w DrawMenuDescription
DrawPrepHelpAt79:
    plp
    rts
DrawPrepHelpEnd:
.ENDS

; Wait until transfer B is empty. Choose a normal or
; active pose and update the fixed-position portrait.
.BANK 5 SLOT 0
.ORG $BAC7
.SECTION "AnimatePrepLeader" FORCE
AnimatePrepLeader:
    php
    sep #$20
    lda.w wMenuTransferB
    cmp.b #$FF
    bne AnimatePrepLeaderAt5B
    inc.w wPrepFrame
    lda.b menuResult
    bne AnimatePrepLeaderAt1D
    lda.w wPrepFrame
    and.b #$1F
    lsr a
    lsr a
    lsr a
    sta.b $38
    bra AnimatePrepLeaderAt31
AnimatePrepLeaderAt1D:
    lda.b #$04
    sta.b $38
    lda.w wPrepFrame
    and.b #$1F
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    bne AnimatePrepLeaderAt31
    lda.b #$12
    sta.b $38
AnimatePrepLeaderAt31:
    lda.b $38
    sta.b $68
    sta.b menuTextBase
    ldx.w #$6000
    stx.b menuTextValue
    ldx.w #$0000
    stx.b menuTileCursor
    lda.b prepPortrait
    jsr.w LoadPortraitByType
    lda.b $68
    sta.b $0B
    stz.b menuResult
    stz.b menuTextBase
    lda.b #$1C
    sta.b menuTextValue
    lda.b #$26
    sta.b $0F
    stz.b $12
    jsr.w DrawFixedPortrait
AnimatePrepLeaderAt5B:
    plp
    rts
AnimatePrepLeaderEnd:
.ENDS

; Count through the first 50 or eight bytes. Center
; the name with three cells of decoration at each end.
.BANK 5 SLOT 0
.ORG $BB24
.SECTION "DrawPrepName" FORCE
DrawPrepName:
    sep #$20
    ldy.w #$0000
    stz.b $40
    lda.b #$08
    sta.b $41
DrawPrepNameLoop0B:
    lda [menuWorkPtr],y
    cmp.b #$50
    beq DrawPrepNameAt13
    inc.b $40
DrawPrepNameAt13:
    inx
    iny
    dec.b $41
    bne DrawPrepNameLoop0B
    ldx.w #$0000
    stx.b menuTextBase
    lda.b #$08
    sta.b menuResult
    jsr.w RenderMenuField
    ldx.w #$24D0
    stx.w wMenuTransferB
    ldx.w #$0200
    stx.w $2B26
    lda.b $40
    clc
    adc.b #$06
    lsr a
    sta.b $38
    lda.b #$10
    sec
    sbc.b $38
    pha
    sta.b menuResult
    lda.b #$02
    sta.b menuTextLine
    ldy.b $1A
    sty.b menuTextBase
    ldy.w #$0000
    sty.b menuTileCursor
    ldy.w #$0398
    sty.b menuTextValue
    lda.b #$03
    sta.b menuTextWidth
    jsr.w QueueMenuText
    lda.b menuResult
    clc
    adc.b #$03
    sta.b menuResult
    ldy.w #$009A
    sty.b menuTextValue
    lda.b $40
    sta.b menuTextWidth
    jsr.w QueueMenuText
    lda.b menuResult
    clc
    adc.b $40
    sta.b menuResult
    ldy.w #$03A4
    sty.b menuTextValue
    lda.b #$03
    sta.b menuTextWidth
    jsr.w QueueMenuText
    pla
    sta.b menuTextLine
    lda.b #$02
    sta.b $09
    stz.b $07
    lda.b $40
    sec
    adc.b #$06
    sta.b menuResult
    jsr.w DrawEarlyMenuBar
    jsr.w WaitMenuVBlank
    rts
DrawPrepNameEnd:
.ENDS

; Multiply the army selection by eleven.
.BANK 5 SLOT 0
.ORG $BBBB
.SECTION "ScalePrepRecord" FORCE
ScalePrepRecord:
    rep #$20
    and.w #$00FF
    sta.b $38
    asl a
    sta.b $3A
    asl a
    asl a
    clc
    adc.b $38
    adc.b $3A
    tax
    sep #$20
    rts
ScalePrepRecordEnd:
.ENDS

; For guest previews restore the original ten bytes.
.BANK 5 SLOT 0
.ORG $BBD0
.SECTION "RestoreGuestOrders" FORCE
RestoreGuestOrders:
    sep #$20
    lda.b prepEditable
    bne RestoreGuestOrdersAt18
    lda.b #$0A
    sta.b $38
    ldx.w #$0000
RestoreGuestOrdersLoop0D:
    lda.w wPrepBackup,x
    sta.w wPrepFormations,x
    inx
    dec.b $38
    bne RestoreGuestOrdersLoop0D
RestoreGuestOrdersAt18:
    rts
RestoreGuestOrdersEnd:
.ENDS

; Look up the selector at FAC9. Keep the live orders
; and protagonist name if this ID matches the lead.
.BANK 5 SLOT 0
.ORG $BBE9
.SECTION "SelectPrepLeader" FORCE
SelectPrepLeader:
    rep #$20
    lda.b menuArgument
    and.w #$00FF
    tax
    sep #$20
    stz.b prepEditable
    lda.w wPrepLeaderIDs,x
    sta.b $3C
    cmp.w wPartyMembers
    bne PreviewGuestLeader
    inc.b prepEditable
    lda.w wMemberType
    sta.b prepPortrait
    ldx.w #$F300
    stx.b menuWorkPtr
    lda.b #$7E
    sta.b $77
    brl PreviewGuestLeaderAtA3
SelectPrepLeaderEnd:
.ENDS

; Back up the ten-byte region. Use EF:82A2 to select
; EF:8E90 formations and orders. Guest portraits at ID
; 30 and above use a separate EF table.
.BANK 5 SLOT 0
.ORG $BC12
.SECTION "PreviewGuestLeader" FORCE
PreviewGuestLeader:
    lda.b #$0A
    sta.b $38
    ldx.w #$0000
PreviewGuestLeaderLoop07:
    lda.w wPrepFormations,x
    sta.w wPrepBackup,x
    inx
    dec.b $38
    bne PreviewGuestLeaderLoop07
    lda.b $3C
    rep #$20
    and.w #$00FF
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    tax
    lda.l $EF82A2,x
    sta.b $3D
    sep #$20
    lda.b $3D
    jsr.w ScalePrepRecord
    lda.l $EF8E90,x
    sta.w wPrepFormations
    lda.b #$06
    sta.b $38
    ldy.w #$0000
PreviewGuestLeaderLoop3D:
    lda.l $EF8E93,x
    sta.w wPrepOrders,y
    inx
    iny
    dec.b $38
    bne PreviewGuestLeaderLoop3D
    lda.b $3E
    cmp.b #$FF
    beq PreviewGuestLeaderAt57
    jsr.w ScalePrepRecord
    lda.l $EF8E90,x
PreviewGuestLeaderAt57:
    sta.w $FAEF
    lda.b $3C
    cmp.b #$30
    bcs PreviewGuestLeaderAt7A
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
    lda.l $FE0600,x
    sta.b prepPortrait
    bra PreviewGuestLeaderAt8B
PreviewGuestLeaderAt7A:
    sec
    sbc.b #$30
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l $EFD6FE,x
    sta.b prepPortrait
PreviewGuestLeaderAt8B:
    lda.b $3C
    sta.b prepLeader
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w #$1480
    sta.b menuWorkPtr
    sep #$20
    lda.b #$FD
    sta.b $77
PreviewGuestLeaderAtA3:
    ldx.w #$4400
    stx.b $1A
    jsr.w DrawPrepName
    ldx.w #$4800
    stx.b $1A
    jsr.w DrawPrepName
    ldx.w #$4C00
    stx.b $1A
    jsr.w DrawPrepName
    rts
PreviewGuestLeaderEnd:
.ENDS

; Visit 48 candidates in EF:D7C9 order. Require the
; known bit at FADE and skip all six current entries.
.BANK 5 SLOT 0
.ORG $BCCE
.SECTION "GatherPrepOrders" FORCE
GatherPrepOrders:
    sep #$20
    lda.b #$30
    sta.b $44
    stz.w wPrepCount
    ldx.w #$0000
    ldy.w #$0000
GatherPrepOrdersLoop0F:
    lda.b #$80
    sta.b $49
    lda.l $EFD7C9,x
    sta.b $48
    phx
    pha
    lsr a
    lsr a
    lsr a
    rep #$20
    and.w #$000F
    tax
    sep #$20
    pla
    and.b #$07
    beq GatherPrepOrdersAt30
GatherPrepOrdersLoop2B:
    lsr.b $49
    dec a
    bne GatherPrepOrdersLoop2B
GatherPrepOrdersAt30:
    lda.b $49
    and.w wPrepKnownOrders,x
    beq GatherPrepOrdersAt50
    ldx.w #$0000
GatherPrepOrdersLoop3A:
    lda.w wPrepOrders,x
    inx
    cmp.b $48
    beq GatherPrepOrdersAt50
    cpx.w #$0006
    bne GatherPrepOrdersLoop3A
    inc.w wPrepCount
    lda.b $48
    sta.w wPrepList,y
    iny
GatherPrepOrdersAt50:
    plx
    inx
    dec.b $44
    bne GatherPrepOrdersLoop0F
    lda.b #$FF
GatherPrepOrdersLoop58:
    sta.w wPrepList,y
    iny
    cpy.w #$0032
    bne GatherPrepOrdersLoop58
    ldx.w #$4C00
    stx.b $1A
    stz.b $1C
    jsr.w DrawPrepChoices
    rts
GatherPrepOrdersEnd:
.ENDS

; Visit sixteen bits starting at FAEA. Omit both
; currently equipped formations.
.BANK 5 SLOT 0
.ORG $BD3A
.SECTION "GatherPrepFormations" FORCE
GatherPrepFormations:
    sep #$20
    lda.b #$10
    sta.b $44
    stz.b $48
    lda.b #$80
    sta.b $49
    stz.w wPrepCount
    ldx.w #$0000
    ldy.w #$0000
GatherPrepFormationsLoop15:
    lda.b $49
    and.w wPrepKnownFormations,x
    beq GatherPrepFormationsAt2F
    lda.b $48
    cmp.w wPrepFormations
    beq GatherPrepFormationsAt2F
    cmp.w $FAEF
    beq GatherPrepFormationsAt2F
    sta.w wPrepList,y
    iny
    inc.w wPrepCount
GatherPrepFormationsAt2F:
    lsr.b $49
    bne GatherPrepFormationsAt38
    inx
    lda.b #$80
    sta.b $49
GatherPrepFormationsAt38:
    inc.b $48
    dec.b $44
    bne GatherPrepFormationsLoop15
    lda.b #$08
    sta.b $44
    lda.b #$FF
GatherPrepFormationsLoop44:
    sta.w wPrepList,y
    iny
    dec.b $44
    bne GatherPrepFormationsLoop44
    ldx.w #$4800
    stx.b $1A
    lda.b #$01
    sta.b $1C
    jsr.w DrawPrepChoices
    rts
GatherPrepFormationsEnd:
.ENDS

; Eight rows per page. Draw page numerals directly into
; the tile buffer and clamp the current page.
.BANK 5 SLOT 0
.ORG $BD93
.SECTION "DrawPrepChoices" FORCE
DrawPrepChoices:
    sep #$20
    lda.b #$18
    sta.b $1D
    lda.b $1C
    bne DrawPrepChoicesAt0E
    lda.b #$08
    sta.b $1D
DrawPrepChoicesAt0E:
    lda.w wPrepCount
    beq DrawPrepChoicesAt19
    dec a
    lsr a
    lsr a
    lsr a
    bne DrawPrepChoicesAt43
DrawPrepChoicesAt19:
    lda.b $1D
    sec
    sbc.b #$07
    sta.b menuResult
    lda.b #$0A
    sta.b menuTextLine
    ldx.b $1A
    stx.b menuTextBase
    lda.b #$06
    sta.b menuTextWidth
    ldx.w #$0000
    stx.b menuTextValue
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$01
    sta.w wPrepPages
    stz.w wPrepPage
    bra WritePrepChoiceNames
DrawPrepChoicesAt43:
    lda.b $1D
    sec
    sbc.b #$07
    sta.b menuResult
    lda.b #$0A
    sta.b menuTextLine
    ldx.b $1A
    stx.b menuTextBase
    lda.b #$06
    sta.b menuTextWidth
    ldx.w #$0032
    stx.b menuTextValue
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w QueueMenuText
    ldx.w #$202E
    stx.w $3FF1
    ldx.w #$2030
    stx.w $3FF3
    lda.w wPrepCount
    dec a
    lsr a
    lsr a
    lsr a
    sta.w wPrepPages
    inc.w wPrepPages
    asl a
    asl a
    clc
    adc.b #$06
    sta.w $3FF5
    inc a
    inc a
    sta.w $3FF7
    lda.b #$20
    sta.w $3FF6
    sta.w $3FF8
    lda.w wPrepPage
    cmp.w wPrepPages
    bcc DrawPrepChoicesAtA0
    lda.w wPrepPages
    dec a
    sta.w wPrepPage
DrawPrepChoicesAtA0:
    lda.w wPrepPage
    asl a
    asl a
    clc
    adc.b #$06
    sta.w $3FED
    inc a
    inc a
    sta.w $3FEF
    lda.b #$20
    sta.w $3FEE
    sta.w $3FF0
DrawPrepChoicesEnd:
.ENDS

; Four labels per upload. Advance 384 bytes for each
; label. Order rows can also have a class glyph.
.BANK 5 SLOT 0
.ORG $BE4B
.SECTION "WritePrepChoiceNames" FORCE
WritePrepChoiceNames:
    lda.w wPrepPage
    asl a
    asl a
    asl a
    sta.b $38
    lda.w wPrepCount
    sec
    sbc.b $38
    cmp.b #$08
    bcc WritePrepChoiceNamesAt14
    lda.b #$08
WritePrepChoiceNamesAt14:
    sta.w wPrepRows
    ldx.w #$2D50
    stx.w wMenuTransferB
    ldx.w #$0600
    stx.w $2B26
    lda.b #$0A
    sta.b $1E
    ldx.w #$0000
    stx.b $20
    ldx.w #$01AA
    stx.b menuTextValue
    lda.b #$08
    sta.b $48
    lda.w wPrepPage
    rep #$20
    and.w #$000F
    asl a
    asl a
    asl a
    tay
    sep #$20
WritePrepChoiceNamesLoop43:
    lda.w wPrepList,y
    phy
    sta.b $1F
    lda.b $1C
    bne WritePrepChoiceNamesAt76
    lda.b $1F
    sta.b menuResult
    ldx.b $20
    stx.b menuTextBase
    jsr.w RenderOrderName
    lda.b $1D
    clc
    adc.b #$07
    sta.b menuResult
    lda.b $1E
    sta.b menuTextLine
    ldx.b $1A
    stx.b menuTextBase
    ldx.b menuTextValue
    phx
    lda.b $1F
    sta.b menuTextValue
    jsr.w WriteOrderGlyph
    plx
    stx.b menuTextValue
    bra WritePrepChoiceNamesAt81
WritePrepChoiceNamesAt76:
    lda.b $1F
    sta.b menuResult
    ldx.b $20
    stx.b menuTextBase
    jsr.w RenderFormationName
WritePrepChoiceNamesAt81:
    lda.b $1D
    sta.b menuResult
    lda.b $1E
    sta.b menuTextLine
    ldx.b $1A
    stx.b menuTextBase
    lda.b #$06
    sta.b menuTextWidth
    jsr.w QueueMenuText
    rep #$20
    lda.b $20
    clc
    adc.w #$0180
    sta.b $20
    sep #$20
    inc.b $1E
    inc.b $1E
    ply
    iny
    lda.b $48
    cmp.b #$05
    bne WritePrepChoiceNamesAtC2
    jsr.w WaitMenuVBlank
    ldx.w #$0000
    stx.b $20
    stx.b menuTileCursor
    ldx.w #$3050
    stx.w wMenuTransferB
    ldx.w #$0600
    stx.w $2B26
WritePrepChoiceNamesAtC2:
    dec.b $48
    beq WritePrepChoiceNamesAtC9
    brl WritePrepChoiceNamesLoop43
WritePrepChoiceNamesAtC9:
    jsr.w WaitMenuVBlank
    rts
WritePrepChoiceNamesEnd:
.ENDS

; Redraw six orders followed by both formation names.
.BANK 5 SLOT 0
.ORG $BF18
.SECTION "DrawActiveOrders" FORCE
DrawActiveOrders:
    sep #$20
    ldx.w #$2750
    stx.w wMenuTransferB
    ldx.w #$0600
    stx.w $2B26
    lda.b #$0A
    sta.b $1E
    ldx.w #$0000
    stx.b $20
    stx.b menuTileCursor
    ldy.w #$0000
DrawActiveOrdersLoop1C:
    lda.w wPrepOrders,y
    phy
    sta.b menuResult
    sta.b $1F
    ldx.b $20
    stx.b menuTextBase
    jsr.w RenderOrderName
    rep #$20
    lda.b $20
    clc
    adc.w #$0180
    sta.b $20
    sep #$20
    lda.b #$1C
    sta.b menuResult
    lda.b $1E
    sta.b menuTextLine
    inc.b $1E
    inc.b $1E
    ldx.b $1A
    cpx.w #$4800
    beq DrawActiveOrdersAt53
    stx.b menuTextBase
    lda.b $1F
    sta.b menuTextValue
    jsr.w WriteOrderGlyph
DrawActiveOrdersAt53:
    ply
    iny
    cpy.w #$0004
    bne DrawActiveOrdersAt70
    jsr.w WaitMenuVBlank
    ldx.w #$0000
    stx.b $20
    stx.b menuTileCursor
    ldx.w #$2A50
    stx.w wMenuTransferB
    ldx.w #$0600
    stx.w $2B26
DrawActiveOrdersAt70:
    cpy.w #$0006
    bne DrawActiveOrdersLoop1C
    jsr.w WaitMenuVBlank
    ldx.w #$0000
    stx.b menuTextBase
    lda.w wPrepFormations
    sta.b menuResult
    jsr.w RenderFormationName
    ldx.w #$0180
    stx.b menuTextBase
    lda.w $FAEF
    sta.b menuResult
    jsr.w RenderFormationName
    ldx.w #$25D0
    stx.w wMenuTransferB
    ldx.w #$0300
    stx.w $2B26
    jsr.w WaitMenuVBlank
    rts
DrawActiveOrdersEnd:
.ENDS

; The high nibble in EF:D471 selects one of ten tiles.
; Use a blank for FF or an out-of-range nibble.
.BANK 5 SLOT 0
.ORG $BFBA
.SECTION "WriteOrderGlyph" FORCE
WriteOrderGlyph:
    phx
    rep #$20
    lda.b menuTextValue
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.b #$01
    sta.b menuTextWidth
    lda.b menuTextValue
    cmp.b #$FF
    bcc WriteOrderGlyphAt21
    ldx.w #$0000
    stx.b menuTextValue
    jsr.w QueueMenuText
    bra WriteOrderGlyphAt41
WriteOrderGlyphAt21:
    lda.l $EFD471,x
    and.b #$F0
    cmp.b #$A0
    bcc WriteOrderGlyphAt35
    ldx.w #$0000
    stx.b menuTextValue
    jsr.w QueueMenuText
    bra WriteOrderGlyphAt41
WriteOrderGlyphAt35:
    lsr a
    lsr a
    clc
    adc.b #$02
    sta.b menuTextValue
    stz.b $0F
    jsr.w QueueMenuText
WriteOrderGlyphAt41:
    plx
    rts
WriteOrderGlyphEnd:
.ENDS

; FD:52C0 plus twelve bytes per ID. Render six cells.
.BANK 5 SLOT 0
.ORG $BFFD
.SECTION "RenderOrderName" FORCE
RenderOrderName:
    php
    phx
    rep #$20
    lda.b menuResult
    and.w #$00FF
    cmp.w #$00FF
    beq RenderEmptyOrder
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    adc.w #$52C0
    sta.b menuWorkPtr
    sep #$20
    lda.b #$06
    sta.b menuResult
    lda.b #$FD
    sta.b $77
    jsr.w RenderMenuString
    plx
    plp
    rts
RenderOrderNameEnd:
.ENDS

; Use menu string 42 for a blank order.
.BANK 5 SLOT 0
.ORG $C028
.SECTION "RenderEmptyOrder" FORCE
RenderEmptyOrder:
    sep #$20
    lda.b #$42
    jsr.w SelectMenuString
    lda.b #$06
    sta.b menuResult
    jsr.w RenderMenuString
    plx
    plp
    rts
RenderEmptyOrderEnd:
.ENDS

; Same record size at FD:5740.
.BANK 5 SLOT 0
.ORG $C039
.SECTION "RenderFormationName" FORCE
RenderFormationName:
    php
    phx
    rep #$20
    lda.b menuResult
    and.w #$00FF
    cmp.w #$00FF
    beq RenderEmptyFormation
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    adc.w #$5740
    sta.b menuWorkPtr
    sep #$20
    lda.b #$06
    sta.b menuResult
    lda.b #$FD
    sta.b $77
    jsr.w RenderMenuString
    plx
    plp
    rts
RenderFormationNameEnd:
.ENDS

; Use the same fallback for an empty formation.
.BANK 5 SLOT 0
.ORG $C064
.SECTION "RenderEmptyFormation" FORCE
RenderEmptyFormation:
    sep #$20
    lda.b #$42
    jsr.w SelectMenuString
    lda.b #$06
    sta.b menuResult
    jsr.w RenderMenuString
    plx
    plp
    rts
RenderEmptyFormationEnd:
.ENDS
