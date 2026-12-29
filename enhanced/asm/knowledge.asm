; Gameplay knowledge is read from the validated compact body. None of the
; surrounding deployment, party, story or company state comes from the donor.
CarryKnowledge:
    ldy.w #58+$117             ; F320..F321, five-member sets 0..10
    lda [Ptr],y
    ora.w $f320
    sta.w $f320
    iny
    lda [Ptr],y
    and.b #$e0
    ora.w $f321
    sta.w $f321
    ldy.w #58+$2ad             ; F52A, FE:3F4B maps to flags 0..39
    ldx.w #0
CarryCombination:
    lda [Ptr],y
    ora.w $f52a,x
    sta.w $f52a,x
    iny
    inx
    cpx.w #5
    bne CarryCombination
    ldy.w #58+$25a             ; F4D7, event 91E reads 218, 930 increments
    lda [Ptr],y
    and.b #$f0
    ora.w $f4d7
    sta.w $f4d7
    ldy.w #58+$783             ; FADE, EF:D7C9 has 48 selectable orders
    ldx.w #0
CarryOrders:
    lda [Ptr],y
    ora.w $fade,x
    sta.w $fade,x
    iny
    inx
    cpx.w #6
    bne CarryOrders
    rep #$20
    ldy.w #58+$78f             ; FAEA, all sixteen army formations
    lda [Ptr],y
    ora.w $faea
    sta.w $faea
    sep #$20
    ; Start from the game's request-1 company defaults. EF:0000 (ordinary
    ; pre-introduction state) differs in its holdings and group bits.
    ldx.w #127
TradeDefaults:
    lda.l $ef2fc0,x
    sta.w $fa49,x
    dex
    bpl TradeDefaults
    lda.b #1
    sta.w $f54e
    ldy.w #58+$730
    ldx.w #0
CarryCash:
    lda [Ptr],y
    sta.w $fa8b,x
    iny
    inx
    cpx.w #6
    bne CarryCash
    ldy.w #58+$742             ; FA9D, low bit first, remove Fullbright
    lda [Ptr],y
    sta.w $fa9d
    iny
    lda [Ptr],y
    and.b #$fd
    sta.w $fa9e
    iny
    lda [Ptr],y
    and.b #3
    sta.w $fa9f
    rts

; C4:BBE4. The introduction runs even if a save was made before meeting
; Fullbright. Retain only cash and tactics in a carry run. No SRAM read.
; Return the MVN register state, DBR and flags, including A=FFFF.
TradeStart:
    php
    lda.w Restart
    and.w #$00ff
    cmp.w #2
    bne NormalVenture
    lda.w $fa8b
    pha
    lda.w $fa8d
    pha
    lda.w $fa8f
    pha
    lda.w $fa9d
    pha
    lda.w $fa9e
    pha
    jsr.w ResetVenture
    pla
    sta.w $fa9e
    pla
    sta.w $fa9d
    pla
    sta.w $fa8f
    pla
    sta.w $fa8d
    pla
    sta.w $fa8b
    lda.w #$ffff
    plp
    rtl
NormalVenture:
    jsr.w ResetVenture
    plp
    rtl
ResetVenture:
    lda.w #$007f
    ldx.w #$2fc0
    ldy.w #$fa49
    mvn $ef,$7e
    rts

; The original last nibble range shares bytes, two IDs to a byte. Keep
; F0..FE's upper bits within the same journal page. FF is always empty.
SaveWide:
    ldx.w #14
SaveWideNext:
    lda.w $f45a,x
    and.b #$f0
    sta.w Buffer+1088,x
    dex
    bpl SaveWideNext
    rts

; Called after unpacking, before the new last-slot cursor is published.
LoadWide:
    phd
    phx
    phy
    ldx.w #DP
    phx
    pld
    jsr.w PointToProfiles
    ldx.w #0
    ldy.w #$f24
LoadWideNext:
    lda [Member],y
    ora.w $f45a,x
    sta.w $f45a,x
    iny
    inx
    cpx.w #15
    bne LoadWideNext
    ply
    plx
    pld
    lda.b $07
    sta.w Last
    rtl

; Check the low nibble in the body against the separately stored upper
; bits. When building the tail the body has already been read back.
CheckWide:
    ldy.w #$f24
    ldx.w #$01e5+58
CheckWideNext:
    lda [Ptr],y
    bit.b #$0f
    bne BadWide
    sta.b Cap
    phy
    txy
    lda.b Ptr+2
    cmp.b #$7e
    bne CheckWideMedia
    lda [Target],y
    bra InspectNibble
CheckWideMedia:
    lda [Ptr],y
InspectNibble:
    ply
    sta.b Item
    tya
    and.b #1
    beq CheckLow
    inx
    lsr.b Item
    lsr.b Item
    lsr.b Item
    lsr.b Item
CheckLow:
    lda.b Item
    and.b #15
    ora.b Cap
    cmp.b #100
    bcs BadWide
    iny
    cpy.w #$f33
    bne CheckWideNext
    sec
    rts
BadWide:
    clc
    rts
