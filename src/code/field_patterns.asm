; Four 8 by 8 maps starting at CB9F use consecutive group IDs.
.BANK 0 SLOT 0
.ORG $5002
.SECTION "BuildScenePatterns" FORCE
BuildScenePatterns:
    phy
    rep #$20
    lda.w #$CB9F
    sta.b $90
    sep #$20
    lda.w wSceneScrollGroups
    jsr.w ExpandScenePattern
    rep #$20
    lda.w #$CC1F
    sta.b $90
    sep #$20
    lda.w $D997
    jsr.w ExpandScenePattern
    rep #$20
    lda.w #$CC9F
    sta.b $90
    sep #$20
    lda.w $D998
    jsr.w ExpandScenePattern
    rep #$20
    lda.w #$CD1F
    sta.b $90
    sep #$20
    lda.w $D999
    jsr.w ExpandScenePattern
    ply
    rts
BuildScenePatternsEnd:
.ENDS

; Decode tile word and nibble coordinates from three-byte
; records. Ignore out-of-range cells, then tile across the
; buffer using D994 and D995 as masks.
.BANK 0 SLOT 0
.ORG $5041
.SECTION "ExpandScenePattern" FORCE
ExpandScenePattern:
    phy
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.w $2000,x
    tax
    sep #$20
    lda.w $2400,x
    inc a
    sta.b $8D
    inx
ExpandScenePatternLoop15:
    lda.w $2402,x
    sta.b $8E
    and.b #$0F
    sta.b $8F
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    lsr.b $8E
    cmp.b #$08
    bcs ExpandScenePatternAt48
    lda.b $8E
    cmp.b #$08
    bcs ExpandScenePatternAt48
    lda.b $8F
    asl a
    asl a
    asl a
    ora.b $8E
    asl a
    rep #$20
    and.w #$00FF
    tay
    lda.w $2400,x
    ora.w #$2000
    sta ($90),y
    sep #$20
ExpandScenePatternAt48:
    inx
    inx
    inx
    dec.b $8D
    bne ExpandScenePatternLoop15
    stz.b $8D
    stz.b $8E
    ldy.w #$0000
ExpandScenePatternLoop56:
    lda.b $8D
    and.w wSceneScrollMaskX
    sta.b $8F
    lda.b $8E
    and.w wSceneScrollMaskY
    asl a
    asl a
    asl a
    clc
    adc.b $8F
    asl a
    rep #$20
    and.w #$00FF
    phy
    tay
    lda ($90),y
    ply
    sta ($90),y
    sep #$20
    iny
    iny
    lda.b $8D
    inc a
    sta.b $8D
    cmp.b #$08
    bne ExpandScenePatternLoop56
    stz.b $8D
    lda.b $8E
    inc a
    sta.b $8E
    cmp.b #$08
    bne ExpandScenePatternLoop56
    ply
    rts
ExpandScenePatternEnd:
.ENDS

; If enabled and the first sampled byte is below three,
; select a pair at FF:2A98 and negate its second word.
.BANK 0 SLOT 0
.ORG $50D0
.SECTION "RandomizeFieldScroll" FORCE
RandomizeFieldScroll:
    lda.w $D977
    and.b #$10
    beq RandomizeFieldScrollAt39
    lda.b #$FF
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    cmp.b #$03
    bcs RandomizeFieldScrollAt39
    lda.b #$02
    sta.b dpRangeHigh
    stz.b dpRangeLow
    jsr.w RandomRange
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l LayerScrollPairs,x
    sta.w wScrollFinalX
    lda.l LayerScrollPairs+2,x
    eor.w #$FFFF
    inc a
    sta.w $D98A
    sep #$20
RandomizeFieldScrollAt39:
    rts
RandomizeFieldScrollEnd:
.ENDS

; Raise the level unless already at eight.
.BANK 0 SLOT 0
.ORG $510A
.SECTION "IncreaseSceneScroll" FORCE
IncreaseSceneScroll:
    lda.w wSceneScrollLevel
    inc a
    cmp.b #$09
    beq ApplySceneScrollAt25
    sta.w wSceneScrollLevel
IncreaseSceneScrollEnd:
.ENDS

; Load the indexed pair. Style bit 04 selects the sign of
; the second word. A holds the level on entry.
.BANK 0 SLOT 0
.ORG $5115
.SECTION "ApplySceneScroll" FORCE
ApplySceneScroll:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l SceneSpeedPairs,x
    sta.w wScrollSecondaryX
    lda.w wCameraStyle
    bit.w #$0004
    bne ApplySceneScrollAt26
    lda.l SceneSpeedPairs+2,x
    eor.w #$FFFF
    inc a
    sta.w $D982
    sep #$20
    rts
ApplySceneScrollAt25:
    rts
ApplySceneScrollAt26:
    lda.l SceneSpeedPairs+2,x
    sta.w $D982
    sep #$20
    rts
ApplySceneScrollEnd:
.ENDS

; Stop at zero and use the same table and direction mask.
.BANK 0 SLOT 0
.ORG $5145
.SECTION "DecreaseSceneScroll" FORCE
DecreaseSceneScroll:
    lda.w wSceneScrollLevel
    dec a
    cmp.b #$FF
    beq DecreaseSceneScrollAt30
    sta.w wSceneScrollLevel
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l SceneSpeedPairs,x
    sta.w wScrollSecondaryX
    lda.w wCameraStyle
    bit.w #$0004
    bne DecreaseSceneScrollAt31
    lda.l SceneSpeedPairs+2,x
    eor.w #$FFFF
    inc a
    sta.w $D982
    sep #$20
    rts
DecreaseSceneScrollAt30:
    rts
DecreaseSceneScrollAt31:
    lda.l SceneSpeedPairs+2,x
    sta.w $D982
    sep #$20
    rts
DecreaseSceneScrollEnd:
.ENDS
