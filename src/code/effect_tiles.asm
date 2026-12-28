; E8 at the track tile word supplies repeat width and height followed by
; block dimensions and cells. Repeat the same block from the parameter offset.
.BANK 1 SLOT 0
.ORG $A8D0
.SECTION "StampEffectPattern" FORCE
StampEffectPattern:
    phy
    lda.w wC1TrackAttrs,y
    asl a
    and.b #$3C
    sta.w $0D69
    rep #$20
    lda.w wC1Param1
    sta.w $0D64
    ldx.w wC1TrackTile,y
    lda.l $E80000,x
    sta.w $0D7E
    sep #$20
    inx
    inx
StampEffectPatternLoop20:
    ldy.w $0D64
    lda.w $0D7E
StampEffectPatternLoop26:
    pha
    jsr.w StampEffectBlock
    lda.l $E80000,x
    rep #$20
    and.w #$00FF
    asl a
    sta.w $0D66
    tya
    clc
    adc.w $0D66
    tay
    sep #$20
    pla
    dec a
    bne StampEffectPatternLoop26
    lda.l $E80001,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w $0D64
    sta.w $0D64
    sep #$20
    dec.w $0D7F
    bne StampEffectPatternLoop20
    ply
    rts
StampEffectPatternEnd:
.ENDS

; Copy an E8 block with 64-byte row stride, combining cell flips and track attributes.
.BANK 1 SLOT 0
.ORG $A932
.SECTION "StampEffectBlock" FORCE
StampEffectBlock:
    phx
    phy
    rep #$20
    lda.l $E80000,x
    sta.w $0D7C
    sep #$20
    inx
    inx
StampEffectBlockLoop0F:
    phy
    lda.w $0D7C
StampEffectBlockLoop13:
    pha
    lda.l $E80000,x
    pha
    asl a
    pha
    asl a
    and.b #$E0
    sta.w $0D6A
    pla
    and.b #$0E
    ora.w $0D6A
    clc
    adc.b #$20
    sta.w wC1EffectBuffer,y
    pla
    and.b #$C0
    ora.w $0D69
    sta.w $9601,y
    inx
    iny
    iny
    pla
    dec a
    bne StampEffectBlockLoop13
    ply
    rep #$20
    tya
    clc
    adc.w #$0040
    tay
    sep #$20
    dec.w $0D7D
    bne StampEffectBlockLoop0F
    ply
    plx
    rts
StampEffectBlockEnd:
.ENDS

; Offset by Y*128+X. Expand a non-FF cell into four adjacent Mode 7 indices.
.BANK 1 SLOT 0
.ORG $A982
.SECTION "StampMode7Block" FORCE
StampMode7Block:
    phy
    ldx.w wC1TrackTile,y
    rep #$20
    lda.l $E80000,x
    sta.w $0D7C
    lda.w wC1Param1
    and.w #$00FF
    sta.w $0D64
    lda.w wC1Param2
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w $0D64
    tay
    sep #$20
StampMode7BlockLoop2A:
    phy
    lda.w $0D7C
StampMode7BlockLoop2E:
    pha
    lda.l $E80002,x
    cmp.b #$FF
    beq StampMode7BlockAt59
    pha
    and.b #$38
    asl a
    asl a
    sta.w $0D6A
    pla
    and.b #$07
    asl a
    clc
    adc.w $0D6A
    inc a
    sta.w wC1EffectBuffer,y
    inc a
    sta.w $9601,y
    clc
    adc.b #$0F
    sta.w $9680,y
    inc a
    sta.w $9681,y
StampMode7BlockAt59:
    inx
    iny
    iny
    pla
    dec a
    bne StampMode7BlockLoop2E
    ply
    rep #$20
    tya
    clc
    adc.w #$0100
    tay
    sep #$20
    dec.w $0D7D
    bne StampMode7BlockLoop2A
    ply
    rts
StampMode7BlockEnd:
.ENDS

; Expand 32 two-plane tiles to a 1024-byte four-plane page.
.BANK 1 SLOT 0
.ORG $A9F4
.SECTION "ExpandPaddedPage" FORCE
ExpandPaddedPage:
    phx
    phy
    jsr.w LocateEffectPage
    rep #$20
    lda.w #$0010
    sta.w $0D69
    sep #$20
    lda.b #$20
    sta.w $0D68
    ldy.w #$0000
ExpandPaddedPageLoop17:
    jsr.w DecodeEffectTile
    ldx.w $0D64
    jsr.w PadTwoPlaneTile
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0020
    sta.w $0D64
    sep #$20
    dec.w $0D68
    bne ExpandPaddedPageLoop17
    ply
    plx
    rts
ExpandPaddedPageEnd:
.ENDS

; Retain the two-plane format for a 512-byte page.
.BANK 1 SLOT 0
.ORG $AA2A
.SECTION "ExpandCompactPage" FORCE
ExpandCompactPage:
    phx
    phy
    jsr.w LocateEffectPage
    rep #$20
    lda.w #$0010
    sta.w $0D69
    sep #$20
    lda.b #$20
    sta.w $0D68
    ldy.w #$0000
ExpandCompactPageLoop17:
    jsr.w DecodeEffectTile
    ldx.w $0D64
    jsr.w InterleaveTwoPlanes
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0010
    sta.w $0D64
    sep #$20
    dec.w $0D68
    bne ExpandCompactPageLoop17
    ply
    plx
    rts
ExpandCompactPageEnd:
.ENDS

; Pad three planes to four, then advance the source selector.
.BANK 1 SLOT 0
.ORG $AA60
.SECTION "ExpandThreePlanePage" FORCE
ExpandThreePlanePage:
    phx
    phy
    jsr.w LocateEffectPage
    rep #$20
    lda.w #$0018
    sta.w $0D69
    sep #$20
    lda.b #$20
    sta.w $0D68
    ldy.w #$0000
ExpandThreePlanePageLoop17:
    jsr.w DecodeEffectTile
    ldx.w $0D64
    jsr.w InterleaveThreePlanes
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0020
    sta.w $0D64
    sep #$20
    dec.w $0D68
    bne ExpandThreePlanePageLoop17
    inc.w $0D66
    ply
    plx
    rts
ExpandThreePlanePageEnd:
.ENDS

; Multiply selector by three for the E2:8000 long pointer directory.
.BANK 1 SLOT 0
.ORG $AA99
.SECTION "LocateEffectPage" FORCE
LocateEffectPage:
    phx
    lda.w $0D66
    sta.l WRMPYA
    lda.b #$03
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    tax
    lda.l $E28000,x
    sta.w wC1Source
    sep #$20
    lda.l $E28002,x
    sta.w $1049
    plx
    rts
LocateEffectPageEnd:
.ENDS

; Unpack 32 tiles into 64 pixel bytes apiece with no palette bias.
.BANK 1 SLOT 0
.ORG $AAC3
.SECTION "ExpandChunkyPage" FORCE
ExpandChunkyPage:
    stz.w $0D78
ExpandChunkyPageLoop03:
    phx
    phy
    jsr.w LocateEffectPage
    rep #$20
    lda.w #$0018
    sta.w $0D69
    sep #$20
    lda.b #$20
    sta.w $0D68
    ldy.w #$0000
ExpandChunkyPageLoop1A:
    jsr.w DecodeEffectTile
    phy
    ldy.w $0D64
    jsr.w ExpandChunkyTile
    ply
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0040
    sta.w $0D64
    sep #$20
    dec.w $0D68
    bne ExpandChunkyPageLoop1A
    ply
    plx
    rts
ExpandChunkyPageEnd:
.ENDS

; Add 16 to nonzero pixels via the common loop.
.BANK 1 SLOT 0
.ORG $AAFE
.SECTION "ExpandBiasedPage" FORCE
ExpandBiasedPage:
    lda.b #$10
    sta.w $0D78
    bra ExpandChunkyPageLoop03
ExpandBiasedPageEnd:
.ENDS

; Decode horizontal mirrors in reversed pairs without a bias.
.BANK 1 SLOT 0
.ORG $AB05
.SECTION "ExpandMirroredPairs" FORCE
ExpandMirroredPairs:
    stz.w $0D78
ExpandMirroredPairsLoop03:
    phx
    phy
    jsr.w LocateEffectPage
    rep #$20
    lda.w #$0018
    sta.w $0D69
    sep #$20
    lda.b #$10
    sta.w $0D68
    ldy.w #$0000
ExpandMirroredPairsLoop1A:
    jsr.w DecodeEffectTile
    phy
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0040
    tay
    sep #$20
    jsr.w MirrorChunkyTile
    ply
    jsr.w DecodeEffectTile
    phy
    ldy.w $0D64
    jsr.w MirrorChunkyTile
    ply
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0080
    sta.w $0D64
    sep #$20
    dec.w $0D68
    bne ExpandMirroredPairsLoop1A
    ply
    plx
    rts
ExpandMirroredPairsEnd:
.ENDS

; Combine reversed pairs with nonzero palette bias 16.
.BANK 1 SLOT 0
.ORG $AB54
.SECTION "ExpandBiasedPairs" FORCE
ExpandBiasedPairs:
    lda.b #$10
    sta.w $0D78
    bra ExpandMirroredPairsLoop03
ExpandBiasedPairsEnd:
.ENDS

; Stream two sets of sixteen tiles to 0440 and 0040, filling each tile backward.
.BANK 1 SLOT 0
.ORG $AB5B
.SECTION "ExpandReversedHalves" FORCE
ExpandReversedHalves:
    phx
    phy
    jsr.w LocateEffectPage
    rep #$20
    lda.w #$0018
    sta.w $0D69
    lda.w #$0440
    sta.w $0D64
    sep #$20
    lda.b #$10
    sta.w $0D68
    ldy.w #$0000
ExpandReversedHalvesLoop1D:
    jsr.w DecodeEffectTile
    phy
    ldy.w $0D64
    jsr.w ReverseChunkyTile
    ply
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0040
    sta.w $0D64
    sep #$20
    dec.w $0D68
    bne ExpandReversedHalvesLoop1D
    rep #$20
    lda.w #$0040
    sta.w $0D64
    sep #$20
    lda.b #$10
    sta.w $0D68
ExpandReversedHalvesLoop4A:
    jsr.w DecodeEffectTile
    phy
    ldy.w $0D64
    jsr.w ReverseChunkyTile
    ply
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0040
    sta.w $0D64
    sep #$20
    dec.w $0D68
    bne ExpandReversedHalvesLoop4A
    ply
    plx
    rts
ExpandReversedHalvesEnd:
.ENDS

; With D=1000, read literals and zero/count runs until 16 or 24 bytes are ready.
.BANK 1 SLOT 0
.ORG $ABC6
.SECTION "DecodeEffectTile" FORCE
DecodeEffectTile:
    phd
    ldx.w #$1000
    phx
    pld
    ldx.w #$0000
DecodeEffectTileLoop09:
    lda [c1Source],y
    iny
    cmp.b #$00
    beq DecodeEffectTileAt1B
    sta.w wC1PlanarBytes,x
    inx
    cpx.w $0D69
    bne DecodeEffectTileLoop09
    pld
    rts
DecodeEffectTileAt1B:
    lda [c1Source],y
    iny
    sta.w $0D67
    lda.b #$00
DecodeEffectTileLoop23:
    sta.w wC1PlanarBytes,x
    inx
    dec.w $0D67
    bne DecodeEffectTileLoop23
    cpx.w $0D69
    bne DecodeEffectTileLoop09
    pld
    rts
DecodeEffectTileEnd:
.ENDS

; Collect three high bits into each pixel. Preserve transparent zero.
.BANK 1 SLOT 0
.ORG $ABF9
.SECTION "ExpandChunkyTile" FORCE
ExpandChunkyTile:
    phx
    ldx.w #$0000
ExpandChunkyTileLoop04:
    lda.b #$08
    sta.w $0D67
ExpandChunkyTileLoop09:
    lda.b #$00
    asl.w $0A10,x
    rol a
    asl.w $0A08,x
    rol a
    asl.w wC1PlanarBytes,x
    rol a
    cmp.b #$00
    beq ExpandChunkyTileAt1E
    ora.w $0D78
ExpandChunkyTileAt1E:
    sta.w wC1EffectBuffer,y
    iny
    dec.w $0D67
    bne ExpandChunkyTileLoop09
    inx
    cpx.w #$0008
    bne ExpandChunkyTileLoop04
    plx
    rts
ExpandChunkyTileEnd:
.ENDS

; Consume planes low bit first to reverse the horizontal axis.
.BANK 1 SLOT 0
.ORG $AC28
.SECTION "MirrorChunkyTile" FORCE
MirrorChunkyTile:
    phx
    ldx.w #$0000
MirrorChunkyTileLoop04:
    lda.b #$08
    sta.w $0D67
MirrorChunkyTileLoop09:
    lda.b #$00
    lsr.w $0A10,x
    rol a
    lsr.w $0A08,x
    rol a
    lsr.w wC1PlanarBytes,x
    rol a
    cmp.b #$00
    beq MirrorChunkyTileAt1E
    ora.w $0D78
MirrorChunkyTileAt1E:
    sta.w wC1EffectBuffer,y
    iny
    dec.w $0D67
    bne MirrorChunkyTileLoop09
    inx
    cpx.w #$0008
    bne MirrorChunkyTileLoop04
    plx
    rts
MirrorChunkyTileEnd:
.ENDS

; Combine low bits while filling the output in descending order.
.BANK 1 SLOT 0
.ORG $AC57
.SECTION "ReverseChunkyTile" FORCE
ReverseChunkyTile:
    phx
    ldx.w #$0000
ReverseChunkyTileLoop04:
    lda.b #$08
    sta.w $0D67
ReverseChunkyTileLoop09:
    dey
    lda.b #$00
    lsr.w $0A10,x
    rol a
    lsr.w $0A08,x
    rol a
    lsr.w wC1PlanarBytes,x
    rol a
    sta.w wC1EffectBuffer,y
    dec.w $0D67
    bne ReverseChunkyTileLoop09
    inx
    cpx.w #$0008
    bne ReverseChunkyTileLoop04
    plx
    rts
ReverseChunkyTileEnd:
.ENDS

; Interleave three planes and explicitly zero the fourth.
.BANK 1 SLOT 0
.ORG $AC7F
.SECTION "InterleaveThreePlanes" FORCE
InterleaveThreePlanes:
    phy
    ldy.w #$0000
    jsr.w CopyEffectPlane
    inx
    jsr.w CopyEffectPlane
    rep #$20
    txa
    clc
    adc.w #$000F
    tax
    sep #$20
    jsr.w CopyEffectPlane
    lda.b #$00
    sta.w $9601,x
    sta.w $9603,x
    sta.w $9605,x
    sta.w $9607,x
    sta.w $9609,x
    sta.w $960B,x
    sta.w $960D,x
    sta.w $960F,x
    ply
    rts
InterleaveThreePlanesEnd:
.ENDS

; Use eight alternating output byte pairs.
.BANK 1 SLOT 0
.ORG $ACB3
.SECTION "InterleaveTwoPlanes" FORCE
InterleaveTwoPlanes:
    phy
    ldy.w #$0000
    jsr.w CopyEffectPlane
    inx
    jsr.w CopyEffectPlane
    ply
    rts
InterleaveTwoPlanesEnd:
.ENDS

; Interleave two planes then zero the final sixteen bytes.
.BANK 1 SLOT 0
.ORG $ACC0
.SECTION "PadTwoPlaneTile" FORCE
PadTwoPlaneTile:
    phy
    ldy.w #$0000
    jsr.w CopyEffectPlane
    inx
    jsr.w CopyEffectPlane
    rep #$20
    txa
    clc
    adc.w #$000F
    tax
    sep #$20
    rep #$20
    lda.w #$0000
    sta.w wC1EffectBuffer,x
    sta.w $9602,x
    sta.w $9604,x
    sta.w $9606,x
    sta.w $9608,x
    sta.w $960A,x
    sta.w $960C,x
    sta.w $960E,x
    sep #$20
    ply
    rts
PadTwoPlaneTileEnd:
.ENDS

; Copy eight bytes at stride two and restore X.
.BANK 1 SLOT 0
.ORG $ACF6
.SECTION "CopyEffectPlane" FORCE
CopyEffectPlane:
    phx
    lda.b #$08
    sta.w $0D67
CopyEffectPlaneLoop06:
    lda.w wC1PlanarBytes,y
    sta.w wC1EffectBuffer,x
    iny
    inx
    inx
    dec.w $0D67
    bne CopyEffectPlaneLoop06
    plx
    rts
CopyEffectPlaneEnd:
.ENDS
