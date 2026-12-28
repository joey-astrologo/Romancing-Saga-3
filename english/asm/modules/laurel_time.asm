; Native slot numbers. All wrappers use DBR=7E and X16.
.MEMORYMAP
    DEFAULTSLOT 0
    SLOTSIZE $10000
    SLOT 0 $0000
.ENDME
.ROMBANKMAP
    BANKSTOTAL 1
    BANKSIZE $10000
    BANKS 1
.ENDRO
.BANK 0 SLOT 0
.ORG $F000
Active:
    jsl $5e7500
    php
    rep #$30
    pha
    phx
    phy
    and.w #255
    cmp.w #6
    bne Original
    ldx.w #0
    lda.w #$00fe
    jsr Points
Original:
    jsr Atlas
    ply
    plx
    pla
    plp
    rtl

.ORG $F030
Load:
    php
    rep #$30
    pha
    phx
    phy
    jsr Atlas
    ply
    plx
    pla
    plp
    lda.b #3
    sta.b $06
    stz.b $07
    rtl

.ORG $F050
Hours:
    stz.b $0f
    jsr $fb80
    rtl
.ORG $F060
Minutes:
    stz.b $0f
    jsr $fb80
    php
    rep #$20
    lda.w $3fd6,y
    cmp.w #$2000
    bne Full
    lda.w $3fda,y
    sta.w $3fd6,y
    lda.w $3fdc,y
    sta.w $3fd8,y
    lda.w #$2000
    sta.w $3fda,y
    sta.w $3fdc,y
Full:
    plp
    rtl

.ORG $F090
Stored:
    phx
    phy
    lda.w $43e0
    cmp.w #1000
    bcs Legacy
    ldx.w #126
Check:
    lda.w $2ca8,x
    bne Legacy
    dex
    dex
    bpl Check
    phb
    lda.w $43e0
    .REPT 6
        asl a
    .ENDR
    tax
    ldy.w #$2ca8
    lda.w #63
    .db $54,$7e,$5f
    lda.w $43e2
    and.w #127
    .REPT 6
        asl a
    .ENDR
    ora.w #$8000
    tax
    lda.w #63
    .db $54,$7e,$5e
    plb
    lda.w #$2000
    sta.w $407c
    sta.w $407e
    sta.w $4080
    sta.w $4082
    ldx.w #$60
    lda.b $0e
    sec
    sbc.w #8
    jsr Points
Legacy:
    ply
    plx
    lda.b $0e
    sec
    sbc.w #$20
    rtl

; A16: first of four short cells. Use the existing party positions and
; the game's native label and palette. Leave vertical blank rows alone.
Points:
    ora.w #$2000
    sta.w $3fe5,x
    inc a
    inc a
    sta.w $3fe9,x
    inc a
    inc a
    pha
    lda.w $3ff5,x
    sta.w $3ff1,x
    and.w #$0c00
    ora.b 1,s
    sta.w $3ff5,x
    inc a
    inc a
    sta.w $3ff9,x
    pla
    lda.w #$2000
    sta.w $3fed,x
    sta.w $3ffd,x
    rts

; Stage the original ten-pixel masks ahead of the first visible slot map.
Atlas:
    phb
    ldx.w #$b6c0
    ldy.w #$372c
    lda.w #$04bf
    .db $54,$7e,$5d
    plb
    lda.w #$04c0
    sta.w $372a
    lda.w #$12a0
    sta.w $3728
    rts
