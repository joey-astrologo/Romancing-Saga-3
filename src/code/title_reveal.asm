; DBR=7F. Read 32 columns in turn. Age active cells
; six frames before opening the next column.
.BANK 63 SLOT 0
.ORG $639D
.SECTION "RevealTitleColumns" FORCE
RevealTitleColumns:
    lda.b #$7F
    pha
    plb
    jsr.w ClearTitleCells
    lda.b #$00
    sta.b dpRevealColumn
NextTitleColumn:
    jsr.w StartTitleColumn
    jsr.w TickTitleCells
    jsr.w WaitTitleRevealFrame
    jsr.w TickTitleCells
    jsr.w WaitTitleRevealFrame
    jsr.w TickTitleCells
    jsr.w WaitTitleRevealFrame
    jsr.w TickTitleCells
    jsr.w WaitTitleRevealFrame
    jsr.w TickTitleCells
    jsr.w WaitTitleRevealFrame
    jsr.w TickTitleCells
    jsr.w WaitTitleRevealFrame
    inc.b dpRevealColumn
    lda.b dpRevealColumn
    cmp.b #$20
    bne NextTitleColumn
    lda.b #$7E
    pha
    plb
    rtl
RevealTitleColumnsEnd:
.ENDS

; Switch to DBR 7E only while processing input and scroll.
.BANK 63 SLOT 0
.ORG $63DC
.SECTION "WaitTitleRevealFrame" FORCE
WaitTitleRevealFrame:
    lda.b #$7E
    pha
    plb
    jsl.l WaitForVBlank
    rep #$20
    lda.w wTextScrollX
    sec
    sbc.w #$0004
    sta.w wTextScrollX
    lda.w wTextScrollY
    sec
    sbc.w #$0004
    sta.w wTextScrollY
    sep #$20
    lda.b #$7F
    pha
    plb
    rts
WaitTitleRevealFrameEnd:
.ENDS

; Sample ten rows of 31 words. Skip zero tile indices.
.BANK 63 SLOT 0
.ORG $6401
.SECTION "StartTitleColumn" FORCE
StartTitleColumn:
    ldy.w #$0000
    lda.b #$00
    xba
    lda.b dpRevealColumn
    asl a
    tax
    lda.b #$0A
    sta.b dpRevealRows
NextTitleRow:
    rep #$20
    lda.w wRevealRow,x
    and.w #$01FF
    beq AdvanceTitleRow
    jsr.w StartTitleCell
AdvanceTitleRow:
    txa
    clc
    adc.w #$003E
    tax
    sep #$20
    dec.b dpRevealRows
    bne NextTitleRow
    rts
StartTitleColumnEnd:
.ENDS

; Claim the first free eight-byte slot. The scan
; itself is unbounded. Advance Y for the next row.
.BANK 63 SLOT 0
.ORG $6429
.SECTION "StartTitleCell" FORCE
StartTitleCell:
    pha
    sep #$20
FindTitleCell:
    lda.w wRevealActive,y
    beq ClaimTitleCell
    rep #$20
    tya
    clc
    adc.w #$0008
    tay
    sep #$20
    bra FindTitleCell
ClaimTitleCell:
    lda.b #$01
    sta.w wRevealActive,y
    lda.b #$00
    sta.w wRevealAge,y
    rep #$20
    pla
    sta.w wRevealTile,y
    tya
    clc
    adc.w #$0008
    tay
    rts
StartTitleCellEnd:
.ENDS

; Clear the active byte in each of 40 slots.
.BANK 63 SLOT 0
.ORG $6454
.SECTION "ClearTitleCells" FORCE
ClearTitleCells:
    ldx.w #$0000
ClearTitleCell:
    stz.w wRevealActive,x
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    sep #$20
    cpx.w #$0140
    bne ClearTitleCell
    rts
ClearTitleCellsEnd:
.ENDS

; Process slots in order. Queue six successive masks,
; each used twice before the cell expires.
.BANK 63 SLOT 0
.ORG $646A
.SECTION "TickTitleCells" FORCE
TickTitleCells:
    rep #$20
    lda.w #$C000
    sta.b dpRevealDestination
    sep #$20
    ldx.w #$0000
TickTitleCell:
    lda.w wRevealActive,x
    beq AdvanceTitleCell
    lda.w wRevealAge,x
    lsr a
    sta.b dpRevealStep
    rep #$20
    lda.w wRevealTile,x
    sta.b dpRevealTile
    sep #$20
    jsr.w ApplyTitleMask
    inc.w wRevealAge,x
    lda.w wRevealAge,x
    cmp.b #$0C
    bne AdvanceTitleCell
    stz.w wRevealActive,x
AdvanceTitleCell:
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    sep #$20
    cpx.w #$0140
    bne TickTitleCell
    rts
TickTitleCellsEnd:
.ENDS

; AND sixteen pattern words into the C000 scratch pool.
; Queue a 32-byte update at 09D0 + (tile - 9D) * 16.
.BANK 63 SLOT 0
.ORG $64AA
.SECTION "ApplyTitleMask" FORCE
ApplyTitleMask:
    phx
    lda.b #$00
    xba
    lda.b dpRevealStep
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    rep #$20
    lda.w #$0010
    sta.b dpRevealWords
    lda.b dpRevealDestination
    sta.b dpRevealStart
    lda.b dpRevealTile
    sec
    sbc.w #$009D
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b dpRevealOffset
    tay
CombineTitleWord:
    lda.w wRevealMask,x
    and.w wRevealSource,y
    sta (dpRevealDestination)
    inc.b dpRevealDestination
    inc.b dpRevealDestination
    inx
    inx
    iny
    iny
    dec.b dpRevealWords
    bne CombineTitleWord
    sep #$20
    ldx.b dpQueue1400Cursor
    lda.b #$20
    sta.b $00,x
    stz.b $06,x
    lda.b #$7F
    sta.b $05,x
    rep #$20
    lda.b dpRevealOffset
    lsr a
    clc
    adc.w #$09D0
    sta.b $01,x
    lda.b dpRevealStart
    sta.b $03,x
    txa
    clc
    adc.w #$0006
    sta.b dpQueue1400Cursor
    sep #$20
    plx
    rts
ApplyTitleMaskEnd:
.ENDS
