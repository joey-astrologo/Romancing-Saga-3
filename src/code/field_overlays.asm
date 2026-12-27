; Bracket the incremental redraw with field effects F1E5
; and F2AD, each separated from the redraw by a frame.
.BANK 0 SLOT 0
.ORG $AB87
.SECTION "RefreshMovingOverlay" FORCE
RefreshMovingOverlay:
    jsr.w ShrinkFieldIris
    jsl.l WaitForVBlank
    jsr.w PaintMovingOverlay
    jsl.l WaitForVBlank
    jsr.w GrowFieldIris
    rts
RefreshMovingOverlayLoop12:
    rts
RefreshMovingOverlayEnd:
.ENDS

; Apply the active layer mask at the primary NW cell,
; submit all rows at once and reevaluate actors.
.BANK 0 SLOT 0
.ORG $AB9A
.SECTION "PaintInitialOverlay" FORCE
PaintInitialOverlay:
    lda.w wMapLayerGate
    beq RefreshMovingOverlayLoop12
    lda.w wLayerLeft
    sta.b $93
    lda.w wLayerTop
    sta.b $94
    jsr.w ComposeFieldOverlay
    rep #$20
    lda.w wLayerNW
    sta.b $9C
    sep #$20
    lda.w wLayerRingLeft
    sta.b $9E
    jsr.w QueueFieldOverlay
    jsr.w RefreshOverlayActors
    rts
PaintInitialOverlayEnd:
.ENDS

; Use the same source as the initial overlay, spacing out
; the transfers while the field is running.
.BANK 0 SLOT 0
.ORG $ABC1
.SECTION "PaintMovingOverlay" FORCE
PaintMovingOverlay:
    lda.w wMapLayerGate
    beq RefreshMovingOverlayLoop12
    lda.w wLayerLeft
    sta.b $93
    lda.w wLayerTop
    sta.b $94
    jsr.w ComposeFieldOverlay
    jsl.l WaitForVBlank
    rep #$20
    lda.w wLayerNW
    sta.b $9C
    sep #$20
    lda.w wLayerRingLeft
    sta.b $9E
    jsr.w PaceFieldOverlay
    jsr.w RefreshOverlayActors
    rts
PaintMovingOverlayEnd:
.ENDS

; Examine occupied slots 1 through 31. Where the pattern
; replaces a tile, clear floor bit 08 and adjust priority.
; Otherwise reread the floor, then recompose sprites.
.BANK 0 SLOT 0
.ORG $ABEC
.SECTION "RefreshOverlayActors" FORCE
RefreshOverlayActors:
    lda.b #$1F
    sta.b $8D
    ldy.w #$0040
RefreshOverlayActorsLoop07:
    lda.w wFieldObjects,y
    beq RefreshOverlayActorsAt83
    rep #$20
    lda.w wObjectX,y
    lsr a
    lsr a
    lsr a
    sta.b dpTileX
    lda.w wObjectY,y
    lsr a
    lsr a
    lsr a
    sta.b dpTileY
    sep #$20
RefreshOverlayActorsLoop20:
    lda.b dpTileX
    sec
    sbc.w wMapWidth
    bcc RefreshOverlayActorsAt2C
    sta.b dpTileX
    bra RefreshOverlayActorsLoop20
RefreshOverlayActorsAt2C:
    lda.b dpTileY
    sec
    sbc.w wMapHeight
    bcc RefreshOverlayActorsAt38
    sta.b dpTileY
    bra RefreshOverlayActorsAt2C
RefreshOverlayActorsAt38:
    phy
    lda.w wMapWidth
    sta.l WRMPYA
    lda.b dpTileY
    sta.l WRMPYB
    rep #$20
    lda.b dpTileX
    and.w #$00FF
    clc
    adc.l RDMPYL
    tay
    sep #$20
    lda [dpMapCells],y
    ply
    and.b #$30
    cmp.w wMapLayerBits
    beq RefreshOverlayActorsAt85
    eor.b #$10
    cmp.w wMapLayerBits
    beq RefreshOverlayActorsAt85
    eor.b #$20
    cmp.w wMapLayerBits
    beq RefreshOverlayActorsAt85
    lda.w wObjectFloorFlags,y
    bit.b #$08
    beq RefreshOverlayActorsAt97
    and.b #$F7
    sta.w wObjectFloorFlags,y
    lda.w wObjectLayer,y
    and.b #$CF
    ora.b #$20
    sta.w wObjectLayer,y
RefreshOverlayActorsAt83:
    bra RefreshOverlayActorsAt97
RefreshOverlayActorsAt85:
    jsr.w ReadTerrainCell
    lda.w $D8FD
    bit.b #$08
    beq RefreshOverlayActorsAt97
    lda.w wObjectFloorFlags,y
    ora.b #$08
    sta.w wObjectFloorFlags,y
RefreshOverlayActorsAt97:
    rep #$20
    tya
    clc
    adc.w #$0040
    tay
    sep #$20
    dec.b $8D
    beq RefreshOverlayActorsAtA8
    jmp.w RefreshOverlayActorsLoop07
RefreshOverlayActorsAtA8:
    jsr.w HideAllSprites
    jsr.w BuildSpriteShadow
    rts
RefreshOverlayActorsEnd:
.ENDS

; Populate BB25 with the full 35 by 31 viewport. Preserve
; the original BG1 word when the 30 mask or either alternate
; matches. Otherwise select the CB9F pattern by cell and plane.
.BANK 0 SLOT 0
.ORG $AC9B
.SECTION "ComposeFieldOverlay" FORCE
ComposeFieldOverlay:
    lda.w wMapWidth
    sta.l WRMPYA
    lda.b $94
    sta.l WRMPYB
    rep #$20
    lda.b $93
    and.w #$00FF
    clc
    adc.l RDMPYL
    tay
    lda.w wMapLayerOne
    sta.b $99
    sep #$20
    lda.b #$7F
    sta.b $9B
    lda.b #$1F
    sta.b $92
    ldx.w #$BB25
ComposeFieldOverlayLoop2C:
    phy
    lda.b #$23
    sta.b $95
    lda.b $93
    sta.b $9F
ComposeFieldOverlayLoop35:
    lda [dpMapCells],y
    and.b #$30
    cmp.w wMapLayerBits
    beq ComposeFieldOverlayAt7B
    eor.b #$10
    cmp.w wMapLayerBits
    beq ComposeFieldOverlayAt7B
    eor.b #$20
    cmp.w wMapLayerBits
    beq ComposeFieldOverlayAt7B
    lda.b $9F
    and.b #$07
    sta.b $90
    lda.b $94
    and.b #$07
    asl a
    asl a
    asl a
    ora.b $90
    rep #$20
    and.w #$00FF
    asl a
    sta.b $90
    lda [dpMapCells],y
    and.w #$0030
    asl a
    asl a
    asl a
    clc
    adc.b $90
    clc
    adc.w #$CB9F
    sta.b $90
    lda ($90)
    sta.w $0000,x
    bra ComposeFieldOverlayAt87
ComposeFieldOverlayAt7B:
    rep #$20
    phy
    tya
    asl a
    tay
    lda [$99],y
    sta.w $0000,x
    ply
ComposeFieldOverlayAt87:
    sep #$20
    inx
    inx
    iny
    inc.b $9F
    lda.w wMapWidth
    cmp.b $9F
    bne ComposeFieldOverlayAtA1
    stz.b $9F
    rep #$20
    tya
    sec
    sbc.w wMapWidth
    tay
    sep #$20
ComposeFieldOverlayAtA1:
    dec.b $95
    bne ComposeFieldOverlayLoop35
    rep #$20
    pla
    clc
    adc.w wMapWidth
    tay
    sep #$20
    inc.b $94
    lda.w wMapHeight
    cmp.b $94
    bne ComposeFieldOverlayAtC4
    stz.b $94
    lda.b $93
    rep #$20
    and.w #$00FF
    tay
    sep #$20
ComposeFieldOverlayAtC4:
    dec.b $92
    beq ComposeFieldOverlayAtCB
    jmp.w ComposeFieldOverlayLoop2C
ComposeFieldOverlayAtCB:
    rts
ComposeFieldOverlayEnd:
.ENDS

; Append two 1400 records per row. Wrap destination rows
; in the same screen and advance source by 70 bytes.
.BANK 0 SLOT 0
.ORG $AD67
.SECTION "QueueFieldOverlay" FORCE
QueueFieldOverlay:
    rep #$20
    lda.w #$BB25
    sta.b $9F
    sep #$20
    lda.b #$1F
    sta.b $90
    ldx.b dpQueue1400Cursor
    lda.b $9E
    cmp.b #$1E
    bcs QueueWideOverlay
QueueFieldOverlayLoop15:
    rep #$20
    lda.b $9F
    sta.b $03,x
    lda.b $9C
    sta.b $01,x
    and.w #$FFE0
    eor.w #$0400
    sta.b $07,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    sta.b $0B,x
    lda.b #$20
    sec
    sbc.b $9E
    asl a
    sta.b $00,x
    sta.b $8D
    lda.b #$46
    sec
    sbc.b $8D
    sta.b $06,x
    lda.b $8D
    rep #$20
    and.w #$00FF
    clc
    adc.b $9F
    sta.b $09,x
    txa
    clc
    adc.w #$000C
    tax
    lda.b $9F
    clc
    adc.w #$0046
    sta.b $9F
    lda.b $9C
    clc
    adc.w #$0020
    and.w #$53FF
    sta.b $96
    lda.b $9C
    and.w #$0400
    ora.b $96
    sta.b $9C
    sep #$20
    dec.b $90
    bne QueueFieldOverlayLoop15
    stx.b dpQueue1400Cursor
    stz.b $00,x
    rts
QueueFieldOverlayEnd:
.ENDS

; Ring column 30 or 31 needs a third record on each row.
.BANK 0 SLOT 0
.ORG $ADE0
.SECTION "QueueWideOverlay" FORCE
QueueWideOverlay:
    rep #$20
    lda.b $9F
    sta.b $03,x
    lda.b $9C
    sta.b $01,x
    and.w #$FFE0
    sta.b $0D,x
    eor.w #$0400
    sta.b $07,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    sta.b $0B,x
    sta.b $11,x
    lda.b #$20
    sec
    sbc.b $9E
    asl a
    sta.b $00,x
    sta.b $8D
    lda.b #$06
    sec
    sbc.b $8D
    sta.b $0C,x
    lda.b #$40
    sta.b $06,x
    lda.b $8D
    rep #$20
    and.w #$00FF
    clc
    adc.b $9F
    sta.b $09,x
    clc
    adc.w #$0040
    sta.b $0F,x
    txa
    clc
    adc.w #$0012
    tax
    lda.b $9F
    clc
    adc.w #$0046
    sta.b $9F
    lda.b $9C
    clc
    adc.w #$0020
    and.w #$53FF
    sta.b $96
    lda.b $9C
    and.w #$0400
    ora.b $96
    sta.b $9C
    sep #$20
    dec.b $90
    bne QueueWideOverlay
    stx.b dpQueue1400Cursor
    stz.b $00,x
    rts
QueueWideOverlayEnd:
.ENDS

; Wait before queuing. Process rows in groups of eight,
; flushing the final seven with one more frame.
.BANK 0 SLOT 0
.ORG $AE52
.SECTION "PaceFieldOverlay" FORCE
PaceFieldOverlay:
    jsl.l WaitForVBlank
    rep #$20
    lda.w #$BB25
    sta.b $9F
    sep #$20
    lda.b #$1F
    sta.b $90
    lda.b $9E
    cmp.b #$1E
    bcs PaceWideOverlay
    lda.b #$08
    sta.b $91
PaceFieldOverlayLoop1B:
    ldx.b dpQueue1400Cursor
    rep #$20
    lda.b $9F
    sta.b $03,x
    lda.b $9C
    sta.b $01,x
    and.w #$FFE0
    eor.w #$0400
    sta.b $07,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    sta.b $0B,x
    lda.b #$20
    sec
    sbc.b $9E
    asl a
    sta.b $00,x
    sta.b $8D
    lda.b #$46
    sec
    sbc.b $8D
    sta.b $06,x
    lda.b $8D
    rep #$20
    and.w #$00FF
    clc
    adc.b $9F
    sta.b $09,x
    txa
    clc
    adc.w #$000C
    tax
    lda.b $9F
    clc
    adc.w #$0046
    sta.b $9F
    lda.b $9C
    clc
    adc.w #$0020
    and.w #$53FF
    sta.b $96
    lda.b $9C
    and.w #$0400
    ora.b $96
    sta.b $9C
    sep #$20
    stx.b dpQueue1400Cursor
    stz.b $00,x
    dec.b $91
    bne PaceFieldOverlayAt88
    jsl.l WaitForVBlank
    lda.b #$08
    sta.b $91
PaceFieldOverlayAt88:
    dec.b $90
    bne PaceFieldOverlayLoop1B
    jsl.l WaitForVBlank
    rts
PaceFieldOverlayEnd:
.ENDS

; Same pacing at the three-transfer horizontal boundary.
.BANK 0 SLOT 0
.ORG $AEE3
.SECTION "PaceWideOverlay" FORCE
PaceWideOverlay:
    lda.b #$08
    sta.b $91
PaceWideOverlayLoop04:
    ldx.b dpQueue1400Cursor
    rep #$20
    lda.b $9F
    sta.b $03,x
    lda.b $9C
    sta.b $01,x
    and.w #$FFE0
    sta.b $0D,x
    eor.w #$0400
    sta.b $07,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    sta.b $0B,x
    sta.b $11,x
    lda.b #$20
    sec
    sbc.b $9E
    asl a
    sta.b $00,x
    sta.b $8D
    lda.b #$06
    sec
    sbc.b $8D
    sta.b $0C,x
    lda.b #$40
    sta.b $06,x
    lda.b $8D
    rep #$20
    and.w #$00FF
    clc
    adc.b $9F
    sta.b $09,x
    clc
    adc.w #$0040
    sta.b $0F,x
    txa
    clc
    adc.w #$0012
    tax
    lda.b $9F
    clc
    adc.w #$0046
    sta.b $9F
    lda.b $9C
    clc
    adc.w #$0020
    and.w #$53FF
    sta.b $96
    lda.b $9C
    and.w #$0400
    ora.b $96
    sta.b $9C
    sep #$20
    stx.b dpQueue1400Cursor
    stz.b $00,x
    dec.b $91
    bne PaceWideOverlayAt7F
    jsl.l WaitForVBlank
    lda.b #$08
    sta.b $91
PaceWideOverlayAt7F:
    dec.b $90
    bne PaceWideOverlayLoop04
    jsl.l WaitForVBlank
    rts
PaceWideOverlayEnd:
.ENDS

; Skip the lead. Mark attributes dirty on all 31 entries
; with nonzero layer bits in the high nibble.
.BANK 0 SLOT 0
.ORG $AF6B
.SECTION "MarkLayerActorsDirty" FORCE
MarkLayerActorsDirty:
    ldx.w #$0040
MarkLayerActorsDirtyLoop03:
    lda.w wObjectAttr,x
    and.b #$30
    beq MarkLayerActorsDirtyAt12
    lda.w wObjectAttr,x
    ora.b #$80
    sta.w wObjectAttr,x
MarkLayerActorsDirtyAt12:
    rep #$20
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    cpx.w #$0800
    bne MarkLayerActorsDirtyLoop03
    rts
MarkLayerActorsDirtyEnd:
.ENDS

; FF:B2B7 calls the normal queue append through this wrapper.
.BANK 0 SLOT 0
.ORG $AF8D
.SECTION "EnqueueFieldActionLong" FORCE
EnqueueFieldActionLong:
    jsr.w EnqueueFieldAction
    rtl
EnqueueFieldActionLongEnd:
.ENDS
