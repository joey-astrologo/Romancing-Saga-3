; Command four. Set up the header, build the list and
; allow scrolling by one entry within its bounds.
.BANK 5 SLOT 0
.ORG $7A42
.SECTION "OpenJournal" FORCE
OpenJournal:
    php
    sep #$20
    lda.b #$01
    sta.b $A7
    sta.b $A8
    lda.b #$04
    sta.b menuResult
    lda.b #$01
    sta.b menuTextBase
    jsr.w LoadMenuGraphic
    jsr.w HideMenuSprites
    lda.b #$50
    sta.b $8D
    lda.b #$27
    sta.b $8E
    rep #$20
    lda.w #$0100
    sta.b $91
    sep #$20
    lda.b #$E0
    sta.w $2001
    jsr.w WaitMenuVBlank
    lda.b #$04
    sta.w wMenuLayer
    lda.b #$0B
    sta.b menuResult
    lda.b #$04
    sta.b menuTextLine
    ldy.w #$5000
    sty.b menuTextBase
    lda.b #$0A
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTileCursor
    ldy.w #$00BA
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$0A
    sta.b menuResult
    stz.b $07
    lda.b #$0B
    sta.b menuTextLine
    lda.b #$04
    sta.b $09
    jsr.w DrawLateMenuBar
    lda.b #$2E
    jsr.w SelectMenuString
    rep #$20
    lda.w #$25D0
    sta.w wMenuTransferB
    lda.w #$0300
    sta.w $2B26
    stz.b menuTextBase
    lda.w #$000C
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    jsr.w GatherJournalEntries
    stz.b menuResult
    jsr.w DrawJournalEntries
    lda.b #$13
    sta.b $A7
    sta.b $A8
    stz.w wJournalFirst
OpenJournalLoop97:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne OpenJournalAtB5
    lda.w wJournalFirst
    beq OpenJournalAtB5
    dec.w wJournalFirst
    lda.w wJournalFirst
    sta.b menuResult
    jsr.w DrawJournalEntries
    bra OpenJournalAtC9
OpenJournalAtB5:
    cmp.b #$02
    bne OpenJournalAtC9
    lda.w wJournalMore
    beq OpenJournalAtC9
    inc.w wJournalFirst
    lda.w wJournalFirst
    sta.b menuResult
    jsr.w DrawJournalEntries
OpenJournalAtC9:
    jsr.w ReadMenuButtons
    lda.b menuResult
    bne CloseJournal
    brl OpenJournalLoop97
OpenJournalEnd:
.ENDS

; Reset the scroll and mark all menu buffers empty.
.BANK 5 SLOT 0
.ORG $7B15
.SECTION "CloseJournal" FORCE
CloseJournal:
    jsr.w WaitMenuVBlank
    lda.b #$07
    sta.b $8E
    rep #$20
    lda.w #$0000
    sta.b $91
    sep #$20
    lda.b #$01
    sta.b $A7
    sta.b $A8
    jsr.w WaitMenuVBlank
    lda.b #$FF
    sta.w wMenuTransferB
    sta.w wMenuTransferC
    sta.w wMenuTransferA
    sta.w wMenuTiles
    sta.w wMenuColors
    plp
    rts
CloseJournalEnd:
.ENDS

; Scan 41 triples at FD:FD46. Even flag numbers select
; the high nibble, odd the low. Accept the inclusive
; range and save the difference from its upper limit.
.BANK 5 SLOT 0
.ORG $7B41
.SECTION "GatherJournalEntries" FORCE
GatherJournalEntries:
    php
    sep #$20
    ldy.w #$FD46
    sty.b menuWorkPtr
    lda.b #$FD
    sta.b $77
    ldy.w #$0000
    sty.b $3E
    lda.b #$29
    sta.b $3C
GatherJournalEntriesLoop15:
    lda [menuWorkPtr],y
    iny
    sta.b $38
    lsr a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b $38
    and.b #$01
    beq GatherJournalEntriesAt30
    lda.w wPackedFlags,x
    and.b #$0F
    bra GatherJournalEntriesAt37
GatherJournalEntriesAt30:
    lda.w wPackedFlags,x
    lsr a
    lsr a
    lsr a
    lsr a
GatherJournalEntriesAt37:
    sta.b $3A
    lda [menuWorkPtr],y
    iny
    sta.b $39
    and.b #$0F
    sta.b $38
    lda.b $39
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b $39
    lda.b $38
    cmp.b $3A
    bcc GatherJournalEntriesAt69
    lda.b $3A
    cmp.b $39
    bcc GatherJournalEntriesAt69
    ldx.b $3E
    lda [menuWorkPtr],y
    sta.w wJournalEntries,x
    lda.b $38
    sec
    sbc.b $3A
    sta.w wJournalDelta,x
    inx
    inx
    stx.b $3E
GatherJournalEntriesAt69:
    iny
    dec.b $3C
    bne GatherJournalEntriesLoop15
    lda.b $3E
    lsr a
    sta.w wJournalCount
    plp
    rts
GatherJournalEntriesEnd:
.ENDS

; Six lines from FD:4C40, 26 cells per line. Use
; the alternate color for zero difference. The arrow
; checks whether a seventh entry remains.
.BANK 5 SLOT 0
.ORG $7BB7
.SECTION "DrawJournalEntries" FORCE
DrawJournalEntries:
    php
    sep #$20
    lda.w wJournalCount
    sta.b $66
    lda.b #$06
    sta.b $67
    lda.b menuResult
    inc a
    sta.b $68
    lda.b #$0C
    sta.b $69
    ldy.w #$012C
    sty.b menuTextValue
    lda.b menuResult
    sta.b $40
    rep #$20
    lda.b menuResult
    and.w #$00FF
    asl a
    tax
    sep #$20
    phx
DrawJournalEntriesLoop2A:
    lda.b $66
    bne DrawJournalEntriesAt35
    ldy.w #$0000
    sty.b menuTextValue
    bra DrawJournalEntriesAt4D
DrawJournalEntriesAt35:
    dec.b $66
    rep #$20
    lda.b menuTextValue
    asl a
    asl a
    asl a
    clc
    adc.w #$2000
    sta.w wMenuTransferB
    lda.w #$0680
    sta.w $2B26
    sep #$20
DrawJournalEntriesAt4D:
    lda.b #$06
    sta.b menuResult
    lda.b $69
    sta.b menuTextLine
    ldy.w #$5000
    sty.b menuTextBase
    lda.b #$1A
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTileCursor
    plx
    lda.w wJournalDelta,x
    phx
    cmp.b #$00
    bne DrawJournalEntriesAt71
    jsr.w QueueMenuHighlight
    bra DrawJournalEntriesAt74
DrawJournalEntriesAt71:
    jsr.w QueueMenuText
DrawJournalEntriesAt74:
    inc.b $69
    inc.b $69
    lda.b #$03
    sta.b menuResult
    lda.b #$02
    sta.b menuTextWidth
    ldy.b menuTextValue
    phy
    lda.b $68
    sta.b menuTextValue
    stz.b $0F
    jsr.w QueueMenuNumber
    inc.b $68
    ply
    sty.b menuTextValue
    plx
    lda.w wJournalEntries,x
    inx
    inx
    phx
    rep #$20
    and.w #$00FF
    asl a
    sta.b $38
    asl a
    asl a
    sta.b $3A
    asl a
    clc
    adc.b $38
    adc.b $3A
    adc.w #$4C40
    sta.b menuWorkPtr
    stz.b menuTextBase
    sep #$20
    lda.b #$1A
    sta.b menuResult
    lda.b #$FD
    sta.b $77
    jsr.w RenderMenuField
    jsr.w WaitMenuVBlank
    dec.b $67
    beq DrawJournalEntriesAtC8
    brl DrawJournalEntriesLoop2A
DrawJournalEntriesAtC8:
    plx
    lda.w wJournalCount
    sec
    sbc.b $40
    cmp.b #$07
    bcs DrawJournalEntriesAtDD
    stz.w wJournalMore
    ldy.w #$0000
    sty.b menuTextValue
    bra DrawJournalEntriesAtE7
DrawJournalEntriesAtDD:
    lda.b #$01
    sta.w wJournalMore
    ldy.w #$00E2
    sty.b menuTextValue
DrawJournalEntriesAtE7:
    lda.b #$0F
    sta.b menuResult
    lda.b $69
    sta.b menuTextLine
    ldy.w #$5000
    sty.b menuTextBase
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuHighlight
    jsr.w WaitMenuVBlank
    plp
    rts
DrawJournalEntriesEnd:
.ENDS

; Command six. Show the sound and repeat options.
; Submit command F3 immediately after changing F545.
.BANK 5 SLOT 0
.ORG $7CBC
.SECTION "OpenMenuOptions" FORCE
OpenMenuOptions:
    php
    sep #$20
    lda.b #$01
    sta.b $A7
    sta.b $A8
    lda.b #$04
    sta.b menuTextColumn
    lda.b #$01
    sta.b menuTextBase
    jsr.w LoadMenuGraphic
    jsr.w HideMenuSprites
    lda.b #$50
    sta.b $8D
    lda.b #$27
    sta.b $8E
    rep #$20
    lda.w #$0100
    sta.b $91
    sep #$20
    lda.b #$E0
    sta.w $2001
    jsr.w WaitMenuVBlank
    ldy.w #$5000
    sty.b menuTextBase
    jsr.w ClearOptionPage
    lda.b #$0E
    sta.b menuTextColumn
    lda.b #$04
    sta.b menuTextLine
    ldy.w #$5000
    sty.b menuTextBase
    lda.b #$04
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTileCursor
    ldy.w #$00BA
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$04
    sta.b menuTextColumn
    stz.b $07
    lda.b #$0E
    sta.b menuTextLine
    lda.b #$04
    sta.b $09
    jsr.w DrawLateMenuBar
    lda.b #$3E
    jsr.w SelectMenuString
    rep #$20
    lda.w #$25D0
    sta.w wMenuTransferB
    lda.w #$0400
    sta.w $2B26
    stz.b menuTextBase
    lda.w #$0010
    sta.b menuTextColumn
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b #$46
    jsr.w SelectMenuString
    rep #$20
    lda.w #$27D0
    sta.w wMenuTransferB
    lda.w #$0400
    sta.w $2B26
    stz.b menuTextBase
    lda.w #$0010
    sta.b menuTextColumn
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    jsr.w DrawOptionValues
    lda.b #$0E
    sta.b menuTextColumn
    lda.b #$0C
    sta.b menuTextLine
    ldy.w #$5000
    sty.b menuTextBase
    lda.b #$04
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTileCursor
    ldy.w #$00CA
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$0A
    sta.b menuTextColumn
    lda.b #$12
    sta.b menuTextLine
    lda.b #$0C
    sta.b menuTextWidth
    ldy.w #$00FA
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$13
    sta.b $A7
    sta.b $A8
    stz.w wOptionRow
OpenMenuOptionsLoopE9:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuHorizontal
    lda.w wOptionRow
    bne ToggleMenuRepeat
    lda.b #$7C
    sta.w $2001
    lda.b #$48
    sta.w wMenuOam
    lda.w wSoundMode
    beq OpenMenuOptionsAt108
    lda.b #$78
    sta.w wMenuOam
OpenMenuOptionsAt108:
    lda.b menuTextColumn
    beq OpenMenuOptionsAt12C
    lda.w wSoundMode
    inc a
    and.b #$01
    sta.w wSoundMode
    jsr.w DrawOptionValues
    lda.w wSoundMode
    lda.b #$F3
    sta.l cpuMailbox
    lda.w wSoundMode
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
OpenMenuOptionsAt12C:
    brl ToggleMenuRepeatAt27
OpenMenuOptionsEnd:
.ENDS

; Change F544 and apply the new delay and repeat rate.
.BANK 5 SLOT 0
.ORG $7DEB
.SECTION "ToggleMenuRepeat" FORCE
ToggleMenuRepeat:
    lda.b #$AC
    sta.w $2001
    lda.b #$50
    sta.w wMenuOam
    lda.w wMenuRepeatOption
    beq ToggleMenuRepeatAt14
    lda.b #$80
    sta.w wMenuOam
ToggleMenuRepeatAt14:
    lda.b menuTextColumn
    beq ToggleMenuRepeatAt27
    lda.w wMenuRepeatOption
    inc a
    and.b #$01
    sta.w wMenuRepeatOption
    jsr.w DrawOptionValues
    jsr.w ConfigureMenuRepeat
ToggleMenuRepeatAt27:
    jsr.w ReadMenuVertical
    lda.b menuTextColumn
    beq ToggleMenuRepeatAt37
    lda.b #$01
    sec
    sbc.w wOptionRow
    sta.w wOptionRow
ToggleMenuRepeatAt37:
    jsr.w ReadMenuButtons
    lda.b menuTextColumn
    bne ExitMenuOptions
    brl OpenMenuOptionsLoopE9
ToggleMenuRepeatEnd:
.ENDS

; Hide the cursor and clear the 5000 layer.
.BANK 5 SLOT 0
.ORG $7E2C
.SECTION "ExitMenuOptions" FORCE
ExitMenuOptions:
    jsr.w WaitMenuVBlank
    lda.b #$E0
    sta.w $2001
    lda.b #$07
    sta.b $8E
    rep #$20
    lda.w #$0000
    sta.b $91
    sep #$20
    lda.b #$01
    sta.b $A7
    sta.b $A8
    jsr.w WaitMenuVBlank
    ldy.w #$5000
    sty.b menuTextBase
    jsr.w ClearOptionPage
    lda.b #$FF
    sta.w wMenuTransferB
    sta.w wMenuTransferC
    sta.w wMenuTransferA
    sta.w wMenuTiles
    sta.w wMenuColors
    plp
    rts
ExitMenuOptionsEnd:
.ENDS

; Invert which of the two spans is highlighted for each
; binary choice. Wait for the packet to drain.
.BANK 5 SLOT 0
.ORG $7E65
.SECTION "DrawOptionValues" FORCE
DrawOptionValues:
    sep #$20
    lda.b #$0B
    sta.b menuTextColumn
    lda.b #$0F
    sta.b menuTextLine
    ldy.w #$5000
    sty.b menuTextBase
    lda.b #$04
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTileCursor
    ldy.w #$00DA
    sty.b menuTextValue
    lda.w wSoundMode
    beq DrawOptionValuesAt27
    jsr.w QueueMenuText
    bra DrawOptionValuesAt2A
DrawOptionValuesAt27:
    jsr.w QueueMenuHighlight
DrawOptionValuesAt2A:
    lda.b #$11
    sta.b menuTextColumn
    lda.b #$04
    sta.b menuTextWidth
    lda.w wSoundMode
    bne DrawOptionValuesAt3C
    jsr.w QueueMenuText
    bra DrawOptionValuesAt3F
DrawOptionValuesAt3C:
    jsr.w QueueMenuHighlight
DrawOptionValuesAt3F:
    lda.b #$0C
    sta.b menuTextColumn
    lda.b #$15
    sta.b menuTextLine
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$012A
    sty.b menuTextValue
    lda.w wMenuRepeatOption
    beq DrawOptionValuesAt5A
    jsr.w QueueMenuText
    bra DrawOptionValuesAt5D
DrawOptionValuesAt5A:
    jsr.w QueueMenuHighlight
DrawOptionValuesAt5D:
    lda.b #$12
    sta.b menuTextColumn
    lda.b #$02
    sta.b menuTextWidth
    lda.w wMenuRepeatOption
    bne DrawOptionValuesAt6F
    jsr.w QueueMenuText
    bra DrawOptionValuesAt72
DrawOptionValuesAt6F:
    jsr.w QueueMenuHighlight
DrawOptionValuesAt72:
    jsr.w WaitMenuVBlank
    rts
DrawOptionValuesEnd:
.ENDS

; Four batches of three 29-cell spans.
.BANK 5 SLOT 0
.ORG $7EDB
.SECTION "ClearOptionPage" FORCE
ClearOptionPage:
    php
    sep #$20
    ldy.w #$0000
    sty.b menuTextValue
    sty.b menuTileCursor
    lda.b #$04
    sta.b $66
    lda.b #$02
    sta.b menuTextColumn
    sta.b menuTextLine
ClearOptionPageLoop14:
    lda.b #$03
    sta.b $67
ClearOptionPageLoop18:
    lda.b #$1D
    sta.b menuTextWidth
    jsr.w QueueMenuText
    inc.b menuTextLine
    inc.b menuTextLine
    dec.b $67
    bne ClearOptionPageLoop18
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b menuTileCursor
    dec.b $66
    bne ClearOptionPageLoop14
    plp
    rts
ClearOptionPageEnd:
.ENDS
