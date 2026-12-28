; Reserve seventeen low OAM slots. Emit active entries from both arrays.
.BANK 1 SLOT 0
.ORG $BFCD
.SECTION "DrawAllBattleActors" FORCE
DrawAllBattleActors:
    jsr.w ClearBattleOam
    rep #$20
    lda.w #$0044
    sta.w wC1OamOffset
    lda.w #$0022
    sta.w wC1OamBits
    sep #$20
    ldy.w #$0000
DrawAllBattleActorsLoop16:
    lda.w wC1PartyFlags,y
    bit.b #$80
    beq DrawAllBattleActorsAt20
    jsr.w DrawPartyImage
DrawAllBattleActorsAt20:
    rep #$20
    tya
    clc
    adc.w #$0013
    tay
    sep #$20
    cpy.w #$0072
    bne DrawAllBattleActorsLoop16
    ldy.w #$0000
DrawAllBattleActorsLoop32:
    lda.w wC1EnemyFlags,y
    bit.b #$80
    beq DrawAllBattleActorsAt3C
    jsr.w DrawEnemySprites
DrawAllBattleActorsAt3C:
    rep #$20
    tya
    clc
    adc.w #$0024
    tay
    sep #$20
    cpy.w #$00B4
    bne DrawAllBattleActorsLoop32
    rts
DrawAllBattleActorsEnd:
.ENDS

; Interleave four 0100-byte E6 blocks with existing party data and send to VRAM 5C00.
.BANK 1 SLOT 0
.ORG $C019
.SECTION "UploadStatusTiles" FORCE
UploadStatusTiles:
    ldx.w #$0000
    ldy.w #$0000
UploadStatusTilesLoop06:
    lda.l $E6EE00,x
    sta.w $6F00,y
    lda.l $E6EF00,x
    sta.w $7100,y
    lda.l $E6F000,x
    sta.w $7300,y
    lda.l $E6F100,x
    sta.w $7500,y
    inx
    iny
    cpx.w #$0100
    bne UploadStatusTilesLoop06
    lda.b #$7E
    sta.w wC1DmaBank
    ldx.w #$6E00
    stx.w wC1DmaSource
    ldx.w #$5C00
    stx.w wC1DmaVram
    ldx.w #$0800
    stx.w wC1DmaBytes
    jmp.w TransferBattleFrame
UploadStatusTilesEnd:
.ENDS

; Transfer 0800 bytes from E6:F200 to 4000.
.BANK 1 SLOT 0
.ORG $C05C
.SECTION "UploadBattleSymbols" FORCE
UploadBattleSymbols:
    ldx.w #$F200
    stx.w wC1DmaSource
    ldx.w #$4000
    stx.w wC1DmaVram
    ldx.w #$0800
    stx.w wC1DmaBytes
    lda.b #$E6
    sta.w wC1DmaBank
    jmp.w TransferBattleFrame
UploadBattleSymbolsEnd:
.ENDS

; Compose the current sprite list before the common frame wait.
.BANK 1 SLOT 0
.ORG $C076
.SECTION "ShowEffectFrame" FORCE
ShowEffectFrame:
    jsr.w ComposeBattleFrame
    jmp.w WaitPresentationFrame
ShowEffectFrameEnd:
.ENDS

; Mode bit 1 leaves OAM alone. Bit 0 selects unsorted tracks first.
; Default order is four passes, from three down to zero.
.BANK 1 SLOT 0
.ORG $C07C
.SECTION "ComposeBattleFrame" FORCE
ComposeBattleFrame:
    lda.w wC1EffectMode
    bit.b #$02
    beq ComposeBattleFrameAt08
    rts
ComposeBattleFrameAt08:
    jsr.w ClearBattleOam
    rep #$20
    lda.w #$0044
    sta.w wC1OamOffset
    lda.w #$0022
    sta.w wC1OamBits
    sep #$20
    lda.w wC1EffectMode
    bit.b #$01
    bne DrawUnsortedTracks
    lda.b #$03
    sta.w wC1DrawPass
ComposeBattleFrameLoop27:
    jsr.w DrawTrackPass
    jsr.w DrawPartyPass
    jsr.w DrawEnemyPass
    dec.w wC1DrawPass
    lda.w wC1DrawPass
    cmp.b #$FF
    bne ComposeBattleFrameLoop27
    rts
ComposeBattleFrameEnd:
.ENDS

; Walk active effect tracks in allocation order before actors.
.BANK 1 SLOT 0
.ORG $C0B7
.SECTION "DrawUnsortedTracks" FORCE
DrawUnsortedTracks:
    ldy.w #$0000
    cpy.w wC1TrackBytes
    beq DrawVisibleActors
DrawUnsortedTracksLoop08:
    lda.w wC1TrackControl,y
    bit.b #$80
    beq DrawUnsortedTracksAt12
    jsr.w DrawActiveTrack
DrawUnsortedTracksAt12:
    rep #$20
    tya
    clc
    adc.w #$001F
    tay
    sep #$20
    cpy.w wC1TrackBytes
    bne DrawUnsortedTracksLoop08
DrawUnsortedTracksEnd:
.ENDS

; Require both active and display bits on six party and five enemy records.
.BANK 1 SLOT 0
.ORG $C0D8
.SECTION "DrawVisibleActors" FORCE
DrawVisibleActors:
    ldy.w #$0000
    lda.b #$06
DrawVisibleActorsLoop05:
    pha
    lda.w wC1PartyFlags,y
    and.b #$90
    cmp.b #$90
    bne DrawVisibleActorsAt12
    jsr.w DrawPartyImage
DrawVisibleActorsAt12:
    rep #$20
    tya
    clc
    adc.w #$0013
    tay
    sep #$20
    pla
    dec a
    bne DrawVisibleActorsLoop05
    ldy.w #$0000
    lda.b #$05
DrawVisibleActorsLoop25:
    pha
    lda.w wC1EnemyFlags,y
    and.b #$90
    cmp.b #$90
    bne DrawVisibleActorsAt32
    jsr.w DrawEnemySprites
DrawVisibleActorsAt32:
    rep #$20
    tya
    clc
    adc.w #$0024
    tay
    sep #$20
    pla
    dec a
    bne DrawVisibleActorsLoop25
    rts
DrawVisibleActorsEnd:
.ENDS

; Prefer the tracked party image for bit 5, then test bit 6 for an E8 effect.
.BANK 1 SLOT 0
.ORG $C119
.SECTION "DrawActiveTrack" FORCE
DrawActiveTrack:
    bit.b #$20
    beq DrawActiveTrackAt07
    jmp.w DrawTrackedPartyImage
DrawActiveTrackAt07:
    bit.b #$40
    beq DrawActiveTrackAt0E
    jmp.w DrawEffectSprite
DrawActiveTrackAt0E:
    rts
DrawActiveTrackEnd:
.ENDS

; Iterate active tracks and select those belonging to this pass.
.BANK 1 SLOT 0
.ORG $C128
.SECTION "DrawTrackPass" FORCE
DrawTrackPass:
    ldy.w #$0000
DrawTrackPassLoop03:
    lda.w wC1TrackControl,y
    bit.b #$80
    beq DrawTrackPassAt0D
    jsr.w DrawMatchingTrack
DrawTrackPassAt0D:
    rep #$20
    tya
    clc
    adc.w #$001F
    tay
    sep #$20
    cpy.w wC1TrackBytes
    bne DrawTrackPassLoop03
    rts
DrawTrackPassEnd:
.ENDS

; Test the low two control bits against the pass for both draw modes.
.BANK 1 SLOT 0
.ORG $C145
.SECTION "DrawMatchingTrack" FORCE
DrawMatchingTrack:
    bit.b #$20
    bne DrawMatchingTrackAt14
    bit.b #$40
    bne DrawMatchingTrackAt09
    rts
DrawMatchingTrackAt09:
    and.b #$03
    cmp.w wC1DrawPass
    bne DrawMatchingTrackAt13
    jmp.w DrawEffectSprite
DrawMatchingTrackAt13:
    rts
DrawMatchingTrackAt14:
    and.b #$03
    cmp.w wC1DrawPass
    bne DrawMatchingTrackAt1E
    jmp.w DrawTrackedPartyImage
DrawMatchingTrackAt1E:
    rts
DrawMatchingTrackEnd:
.ENDS

; Check display, active and pass bits on the party records.
.BANK 1 SLOT 0
.ORG $C164
.SECTION "DrawPartyPass" FORCE
DrawPartyPass:
    ldy.w #$0000
    lda.b #$06
DrawPartyPassLoop05:
    pha
    lda.w wC1PartyFlags,y
    bit.b #$80
    beq DrawPartyPassAt1B
    bit.b #$10
    beq DrawPartyPassAt1B
    and.b #$03
    cmp.w wC1DrawPass
    bne DrawPartyPassAt1B
    jsr.w DrawPartyImage
DrawPartyPassAt1B:
    rep #$20
    tya
    clc
    adc.w #$0013
    tay
    sep #$20
    pla
    dec a
    bne DrawPartyPassLoop05
    rts
DrawPartyPassEnd:
.ENDS

; Repeat on the enemy array with stride 36.
.BANK 1 SLOT 0
.ORG $C18E
.SECTION "DrawEnemyPass" FORCE
DrawEnemyPass:
    ldy.w #$0000
    lda.b #$05
DrawEnemyPassLoop05:
    pha
    lda.w wC1EnemyFlags,y
    bit.b #$80
    beq DrawEnemyPassAt1B
    bit.b #$10
    beq DrawEnemyPassAt1B
    and.b #$03
    cmp.w wC1DrawPass
    bne DrawEnemyPassAt1B
    jsr.w DrawEnemySprites
DrawEnemyPassAt1B:
    rep #$20
    tya
    clc
    adc.w #$0024
    tay
    sep #$20
    pla
    dec a
    bne DrawEnemyPassLoop05
    rts
DrawEnemyPassEnd:
.ENDS

; Hide existing sprites, draw visible actors and synchronize.
.BANK 1 SLOT 0
.ORG $C1B8
.SECTION "RefreshBattleActors" FORCE
RefreshBattleActors:
    jsr.w ClearBattleOam
    rep #$20
    lda.w #$0044
    sta.w wC1OamOffset
    lda.w #$0022
    sta.w wC1OamBits
    sep #$20
    jsr.w DrawVisibleActors
    jmp.w WaitPresentationFrame
RefreshBattleActorsEnd:
.ENDS

; Read E8 dimensions, center on track coordinates and combine attributes
; with control bit 3 and the tile bias in the track's final byte.
.BANK 1 SLOT 0
.ORG $C1D1
.SECTION "DrawEffectSprite" FORCE
DrawEffectSprite:
    phy
    ldx.w wC1TrackTile,y
    rep #$20
    lda.l $E80000,x
    sta.w $0D7C
    sta.w $0D79
    asl a
    asl a
    asl a
    pha
    and.w #$00FF
    sta.w $0D64
    lda.w wC1TrackX,y
    sec
    sbc.w $0D64
    sta.w $0D64
    sta.w $0D6E
    pla
    xba
    and.w #$00FF
    sta.w $0D66
    lda.w wC1TrackY,y
    sec
    sbc.w $0D66
    sta.w $0D66
    sep #$20
    lda.w wC1TrackAttrs,y
    bit.b #$01
    beq DrawEffectSpriteAt45
    jsr.w ResolveTrackPalette
DrawEffectSpriteAt45:
    and.b #$3E
    sta.w $0D69
    stz.w $0D68
    inx
    inx
    lda.w wC1TrackControl,y
    lsr a
    lsr a
    lsr a
    and.b #$01
    ora.w $0D69
    sta.w $0D69
    lda.w wC1TrackFlip,y
    and.b #$38
    sta.w $0D6B
    lda.w wC1TrackAttrs,y
    bit.b #$40
    beq EmitEffectRows
    jmp.w EmitFlippedEffectRows
DrawEffectSpriteEnd:
.ENDS

; Choose the indexed palette or use the actor ID directly.
.BANK 1 SLOT 0
.ORG $C240
.SECTION "ResolveTrackPalette" FORCE
ResolveTrackPalette:
    bit.b #$08
    bne ResolveTrackPaletteAt1E
    pha
    phx
    lsr a
    rep #$20
    and.w #$0007
    tax
    sep #$20
    lda.w wC1PaletteSlots,x
    asl a
    sta.w $0D6A
    plx
    pla
    and.b #$30
    ora.w $0D6A
    rts
ResolveTrackPaletteAt1E:
    and.b #$30
    sta.w $0D6A
    lda.w wC1TrackActor,y
    asl a
    ora.w $0D6A
    rts
ResolveTrackPaletteEnd:
.ENDS

; Read E8 cells left to right. Skip FF. Map six-bit indices to OBJ tiles
; and advance the position sixteen pixels for every cell.
.BANK 1 SLOT 0
.ORG $C26B
.SECTION "EmitEffectRows" FORCE
EmitEffectRows:
    jsr.w ClipEffectSpriteY
    lda.w $0D7C
    sta.w $0D79
EmitEffectRowsLoop09:
    ldy.w wC1OamOffset
    lda.l $E80000,x
    inx
    cmp.b #$FF
    beq EmitEffectRowsAt52
    phx
    clc
    adc.w $0D6B
    pha
    rep #$20
    and.w #$003F
    tax
    sep #$20
    lda.l EffectObjTiles,x
    sta.w $CC02,y
    pla
    and.b #$C0
    ora.w $0D69
    sta.w $CC03,y
    lda.w $0D64
    sta.w wC1Sprites,y
    lda.w $0D7F
    sta.w $CC01,y
    jsr.w PackEffectSpriteX
    plx
    iny
    iny
    iny
    iny
    sty.w wC1OamOffset
    rep #$20
    inc.w wC1OamBits
    inc.w wC1OamBits
EmitEffectRowsAt52:
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0010
    sta.w $0D64
    sep #$20
    dec.w $0D79
    bne EmitEffectRowsLoop09
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    clc
    adc.w #$0010
    sta.w $0D66
    sep #$20
    dec.w $0D7A
    bne EmitEffectRows
    ply
    rts
EmitEffectRowsEnd:
.ENDS

; Clear the high byte of the width and process each row from right to left,
; inverting the horizontal flip bit on emitted cells.
.BANK 1 SLOT 0
.ORG $C32B
.SECTION "EmitFlippedEffectRows" FORCE
EmitFlippedEffectRows:
    stz.w $0D7D
EmitFlippedEffectRowsLoop03:
    rep #$20
    txa
    clc
    adc.w $0D7C
    tax
    sep #$20
    phx
    dex
    lda.w $0D7C
    sta.w $0D79
    jsr.w ClipEffectSpriteY
EmitFlippedEffectRowsLoop18:
    ldy.w wC1OamOffset
    lda.l $E80000,x
    dex
    cmp.b #$FF
    beq EmitFlippedEffectRowsAt63
    phx
    clc
    adc.w $0D6B
    pha
    rep #$20
    and.w #$003F
    tax
    sep #$20
    lda.l EffectObjTiles,x
    sta.w $CC02,y
    pla
    and.b #$C0
    eor.b #$40
    ora.w $0D69
    sta.w $CC03,y
    lda.w $0D64
    sta.w wC1Sprites,y
    lda.w $0D7F
    sta.w $CC01,y
    jsr.w PackEffectSpriteX
    plx
    iny
    iny
    iny
    iny
    sty.w wC1OamOffset
    rep #$20
    inc.w wC1OamBits
    inc.w wC1OamBits
EmitFlippedEffectRowsAt63:
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0010
    sta.w $0D64
    sep #$20
    dec.w $0D79
    bne EmitFlippedEffectRowsLoop18
    plx
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    clc
    adc.w #$0010
    sta.w $0D66
    sep #$20
    dec.w $0D7A
    beq EmitFlippedEffectRowsAt93
    jmp.w EmitFlippedEffectRowsLoop03
EmitFlippedEffectRowsAt93:
    ply
    rts
EmitFlippedEffectRowsEnd:
.ENDS

; Force E0 for a clipped signed position.
.BANK 1 SLOT 0
.ORG $C3C0
.SECTION "ClipEffectSpriteY" FORCE
ClipEffectSpriteY:
    lda.w $0D66
    sta.w $0D7F
    lda.w $0D67
    bit.b #$01
    bne ClipEffectSpriteYAt1B
    lda.w $0D66
    cmp.b #$E0
    bcs ClipEffectSpriteYAt15
    rts
ClipEffectSpriteYAt15:
    lda.b #$E0
    sta.w $0D7F
    rts
ClipEffectSpriteYAt1B:
    lda.w $0D66
    cmp.b #$E0
    bcc ClipEffectSpriteYAt23
    rts
ClipEffectSpriteYAt23:
    lda.b #$E0
    sta.w $0D7F
    rts
ClipEffectSpriteYEnd:
.ENDS

; OR the high X mask into the corresponding packed OAM byte.
.BANK 1 SLOT 0
.ORG $C3E9
.SECTION "PackEffectSpriteX" FORCE
PackEffectSpriteX:
    ldx.w wC1OamBits
    stz.w $0D6C
    lda.w $0D65
    bit.b #$01
    beq PackEffectSpriteXAt14
    lda.l $E6BB40,x
    sta.w $0D6C
PackEffectSpriteXAt14:
    rep #$20
    lda.l $E6BA40,x
    tax
    sep #$20
    lda.w wC1HighOam,x
    ora.w $0D6C
    sta.w wC1HighOam,x
    rts
PackEffectSpriteXEnd:
.ENDS
