; Traverse length-prefixed pose groups. Clamp animation
; to the last frame, then use the selected byte to index
; four-byte E1 records.
.BANK 63 SLOT 0
.ORG $2AEC
.SECTION "QueueSpritePose" FORCE
QueueSpritePose:
    rep #$20
    lda [dpFieldGraphics]
    sta.b dpPoseDirectory
    sep #$20
    lda.b #$E1
    sta.b dpPosePatternBank
    sta.b dpPoseBank
    stz.b $8F
    ldy.w #$0002
    lda.b dpFieldPose
    beq QueueSpritePoseAt2C
QueueSpritePoseLoop17:
    lda [dpFieldGraphics],y
    rep #$20
    and.w #$00FF
    sta.b $93
    tya
    clc
    adc.b $93
    inc a
    tay
    sep #$20
    dec.b dpFieldPose
    bne QueueSpritePoseLoop17
QueueSpritePoseAt2C:
    lda [dpFieldGraphics],y
    sta.b dpPoseFrames
    cmp.b dpFieldAnimation
    beq QueueSpritePoseAt36
    bcs SelectSpritePattern
QueueSpritePoseAt36:
    lda.b dpPoseFrames
    dec a
    sta.b dpFieldAnimation
QueueSpritePoseEnd:
.ENDS

; The first word selects a tile pattern. Bit 15 offsets
; the source by 128 tiles. Return the second word at 9F
; for use as the piece list.
.BANK 63 SLOT 0
.ORG $2B27
.SECTION "SelectSpritePattern" FORCE
SelectSpritePattern:
    rep #$20
    tya
    clc
    adc.b dpFieldAnimation
    inc a
    tay
    lda [dpFieldGraphics],y
    and.w #$00FF
    asl a
    asl a
    tay
    stz.b dpPosePage
    lda [dpPoseDirectory],y
    bit.w #$8000
    beq SelectSpritePatternAt23
    and.w #$7FFF
    pha
    lda.w #$0080
    sta.b dpPosePage
    pla
SelectSpritePatternAt23:
    sta.b dpPosePattern
    iny
    iny
    lda [dpPoseDirectory],y
    sta.b dpPosePieces
    sep #$20
    lda [dpPosePattern]
    sta.b dpPoseDimensions
    pha
    and.b #$0F
    sta.b dpPoseColumns
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    sta.b dpPoseRowBytes
    sep #$20
    pla
    and.b #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b dpPoseRows
    ldy.w #$0001
    ldx.b dpQueue1400Cursor
SelectSpritePatternEnd:
.ENDS

; For each column skip FF, use a WRAM tile for FE or
; index 32-byte tiles at the object source. Each 1400
; entry is six bytes. Advance VRAM by 0100 per row.
.BANK 63 SLOT 0
.ORG $2B78
.SECTION "QueueSpritePatternRow" FORCE
QueueSpritePatternRow:
    lda.b dpPoseColumns
    sta.b dpPoseAcross
    rep #$20
    lda.b dpFieldTileSlot
    sta.b dpPoseDestination
    sep #$20
QueueSpritePatternRowLoop0C:
    lda [dpPosePattern],y
    inc a
    beq QueueSpritePatternRowAt19
    inc a
    bne QueueSpritePatternRowAt22
    jsr.w QueueSpriteBlankTile
    bra QueueSpritePatternRowAt53
QueueSpritePatternRowAt19:
    lda.b dpPoseDestination
    clc
    adc.b #$10
    sta.b dpPoseDestination
    bra QueueSpritePatternRowAt53
QueueSpritePatternRowAt22:
    lda.b #$20
    sta.b $00,x
    lda.b dpPoseSourceBank
    sta.b $05,x
    lda [dpPosePattern],y
    rep #$20
    and.w #$00FF
    clc
    adc.b dpPosePage
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b dpPoseSource
    sta.b $03,x
    lda.b dpPoseDestination
    sta.b $01,x
    clc
    adc.w #$0010
    sta.b dpPoseDestination
    txa
    clc
    adc.w #$0006
    tax
    sep #$20
    inc.w wFieldTileCount
QueueSpritePatternRowAt53:
    iny
    dec.b dpPoseAcross
    bne QueueSpritePatternRowLoop0C
    inc.b $AF
    dec.b dpPoseRows
    bne QueueSpritePatternRow
    stz.b $00,x
    stx.b dpQueue1400Cursor
    rtl
QueueSpritePatternRowEnd:
.ENDS

; FE selects the special 32-byte source at 7E:E2B6.
.BANK 63 SLOT 0
.ORG $2BDB
.SECTION "QueueSpriteBlankTile" FORCE
QueueSpriteBlankTile:
    lda.b #$7E
    sta.b $05,x
    lda.b #$20
    sta.b $00,x
    rep #$20
    lda.w #$E2B6
    sta.b $03,x
    lda.b dpPoseDestination
    sta.b $01,x
    clc
    adc.w #$0010
    sta.b dpPoseDestination
    txa
    clc
    adc.w #$0006
    tax
    sep #$20
    inc.w wFieldTileCount
    rts
QueueSpriteBlankTileEnd:
.ENDS

; Six tiles at FF:C1EB, one per page starting at 60F0.
.BANK 63 SLOT 0
.ORG $2C00
.SECTION "LoadFieldMarkerTiles" FORCE
LoadFieldMarkerTiles:
    lda.b dpAlternateVramClear
    bne QueueFieldMarkerTiles
    lda.b #$80
    sta.l VMAIN
    lda.b #$06
    sta.b $92
    rep #$20
    lda.w #$60F0
    sta.b $8D
    ldx.w #$0000
LoadFieldMarkerTilesLoop18:
    rep #$20
    lda.b $8D
    sta.l VMADDL
    lda.w #$0010
    sta.b $90
LoadFieldMarkerTilesLoop25:
    lda.l $FFC1EB,x
    sta.l VMDATAL
    inx
    inx
    dec.b $90
    bne LoadFieldMarkerTilesLoop25
    sep #$20
    inc.b $8E
    dec.b $92
    bne LoadFieldMarkerTilesLoop18
    rtl
LoadFieldMarkerTilesEnd:
.ENDS

; Preserve the unusual alternate path exactly. Initial A16
; reaches the first mode store. The subsequent FF overwrites
; offset 3, the source low byte. Check live use separately.
.BANK 63 SLOT 0
.ORG $2C3C
.SECTION "QueueFieldMarkerTiles" FORCE
QueueFieldMarkerTiles:
    lda.b #$06
    sta.b $92
    rep #$20
    lda.w #$60F0
    sta.b $8D
    ldy.w #$C1EB
QueueFieldMarkerTilesLoop0E:
    ldx.b dpQueue0100Cursor
    sta.b $00,x
    stz.b $08,x
    rep #$20
    tya
    sta.b $03,x
    clc
    adc.w #$0020
    tay
    lda.b $8D
    sta.b $01,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    lda.b #$FF
    sta.b $03,x
    jsl.l WaitForVBlank
    inc.b $8E
    dec.b $92
    bne QueueFieldMarkerTilesLoop0E
    rtl
QueueFieldMarkerTilesEnd:
.ENDS

; Reject flag bits 30 and object bit 02. Bit 40 enables
; three additional pieces using one of two tile triples
; selected by VBlank bit 4.
.BANK 63 SLOT 0
.ORG $2C7B
.SECTION "DrawActorMarker" FORCE
DrawActorMarker:
    lda.w wObjectFlags,x
    and.b #$30
    bne DrawActorMarkerAt12
    lda.w wFieldObjects,x
    bit.b #$02
    bne DrawActorMarkerAt12
    bit.b #$40
    bne DrawActorMarkerAt13
DrawActorMarkerAt12:
    rtl
DrawActorMarkerAt13:
    lda.b dpVBlankCounter
    rep #$20
    and.w #$0010
    sta.b dpFieldBaseTile
    asl a
    clc
    adc.b dpFieldBaseTile
    ora.w #$000F
    sta.b dpFieldBaseTile
    lda.w wObjectOamFlags,x
    sta.b dpFieldAttribute
    sep #$20
    lda.b #$03
    sta.b dpFieldPieceCount
DrawActorMarkerLoop30:
    lda.b dpFieldPieceCount
    rep #$20
    and.w #$00FF
    eor.w #$FFFF
    inc a
    inc a
    inc a
    asl a
    asl a
    asl a
    clc
    adc.b dpFieldScreenX
    cmp.w #$0100
    bcc DrawActorMarkerAt4D
    cmp.w #$FFE1
    bcc DrawActorMarkerAtA8
DrawActorMarkerAt4D:
    sep #$20
    sta.b dpFieldPieceX
    xba
    and.b dpFieldPairMask
    sta.b dpFieldXHigh
    rep #$20
    lda.b dpFieldScreenY
    sec
    sbc.w #$0008
    cmp.w #$00E0
    bcc DrawActorMarkerAt68
    cmp.w #$FFE0
    bcc DrawActorMarkerAtA8
DrawActorMarkerAt68:
    sep #$20
    sta.b dpFieldPieceY
    rep #$20
    lda.b dpFieldPieceX
    sta (dpOamCursor)
    inc.b dpOamCursor
    inc.b dpOamCursor
    lda.b dpFieldBaseTile
    ora.b dpFieldAttribute
    sta (dpOamCursor)
    lda.b dpFieldBaseTile
    clc
    adc.w #$0010
    sta.b dpFieldBaseTile
    inc.b dpOamCursor
    inc.b dpOamCursor
    sep #$20
    lda.b dpFieldXHigh
    ora (dpOamHighCursor)
    sta (dpOamHighCursor)
    asl.b $BC
    asl.b $BC
    asl.b dpFieldPairMask
    asl.b dpFieldPairMask
    bcc DrawActorMarkerAtAA
    rep #$20
    inc.b dpOamHighCursor
    sep #$20
    lda.b #$01
    sta.b dpFieldPairMask
    lda.b #$FC
    sta.b $BC
DrawActorMarkerAtA8:
    sep #$20
DrawActorMarkerAtAA:
    dec.b dpFieldPieceCount
    beq DrawActorMarkerAtB1
    jmp.w DrawActorMarkerLoop30
DrawActorMarkerAtB1:
    rtl
DrawActorMarkerEnd:
.ENDS
