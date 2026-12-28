; Shop money, built from the game's own decimal tile packets.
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
; $C5:2E7F is an RTL. Keep the formatter and its calling convention.
.MACRO Format
    phk
    pea.w \1-1
    pea.w $2e7e
    jml $c5cba8
.ENDM
.MACRO ReadDigit
    lda.w $3fde-\1,y
    and.w #$00ff
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
.ENDM
.MACRO Paint
    .REPT 16 INDEX row
        lda.l $5c4000+\1*$600+row*2,x
        .IF \3 == 1
            ora.w $372c+\2+(row&8)*2+row*2
        .ENDIF
        sta.w $372c+\2+(row&8)*2+row*2
        lda.l $5c4020+\1*$600+row*2,x
        sta.w $372c+\4+(row&8)*2+row*2
    .ENDR
.ENDM
.MACRO Tile
    lda.w #$2000+\2
    sta.w $3fde-\1,y
    inc a
    inc a
    sta.w $3fe0-\1,y
.ENDM
.MACRO Blank
    lda.w #$2000
    sta.w $3fde-\1,y
    sta.w $3fe0-\1,y
.ENDM

.ORG 0
    Format Wallet
Wallet:
    php
    rep #$20
    pha
    phx
    phy
    lda.b $0a
    cmp.w #$5000
    bne Map
    ldx.w #0
    jsr Six
    lda.w #256
    sta.w $372a
    lda.w #$3a00
    sta.w $3728
Map:
    Blank 20
    Tile 16 $340
    Tile 12 $344
    Tile 8 $348
    Tile 4 $34c
    ply
    plx
    pla
    plp
    lda.b $0b
    rtl

.ORG $100
    Format Quote
Quote:
    php
    rep #$20
    pha
    phx
    phy
    tya
    sec
    sbc.w #11
    tay
    ldx.b $48
    bne High
    jsr Six
    Blank 20
    bra Money
High:
; The stock shop overlaps the high pair with the first low cell.
    ReadDigit 8
    phx
    ReadDigit 4
    Blank 8
    Blank 4
    tya
    sec
    sbc.w #11
    tay
    txa
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w $3fde-20,y
    plx
    jsr Six
    Blank 20
Money:
    Tile 16 $350
    Tile 12 $354
    Tile 8 $358
    Tile 4 $35c
    ply
    phy
    jsr Quantity
    Tile 8 $360
    Tile 4 $364
    lda.w #384
    sta.w $372a
    lda.w #$3a80
    sta.w $3728
    ply
    plx
    pla
    plp
    phk
    pea.w Waited-1
    pea.w $2e7e
    jml $c5f955
Waited:
    rtl

.ORG $200
Six:
    Paint 0 0 0 16
    ReadDigit 20
    Paint 1 16 1 64
    ReadDigit 16
    Paint 2 64 1 80
    ReadDigit 12
    Paint 3 80 1 128
    ReadDigit 8
    Paint 4 144 0 192
    ReadDigit 4
    Paint 5 192 1 208
    rts
Quantity:
    .REPT 8 INDEX row
        stz.w $382c+2*row
        stz.w $384c+2*row
    .ENDR
    ReadDigit 8
    Paint 4 272 0 320
    ReadDigit 4
    Paint 5 320 1 336
    rts

; Price lists. The buy panel flushes five rows per half and the sell
; panel flushes four. Keep the two panels resident in different tiles.
.ORG $1000
    sta.b $0c
    Format Buy
Buy:
    php
    rep #$20
    pha
    phx
    phy
    phb
    lda.b $49
    and.w #255
    asl a
    tax
    lda.l $5c6800,x
    pha
    lda.b $48
    and.w #255
    sec
    sbc.w #3
    bra Price
.ORG $1040
    sta.b $06
    Format Sell
Sell:
    php
    rep #$20
    pha
    phx
    phy
    phb
    lda.w $4f05,x
    and.w #255
    asl a
    tax
    lda.l $5c6a00,x
    pha
    lda.b $45
    and.w #255
    clc
    adc.w #17
Price:
    tax
    pla
    beq Skip
    pha
    Blank 16
    lda.l $5c6c00,x
    sta.w $3fde-12,y
    inc a
    inc a
    sta.w $3fde-10,y
    inc a
    inc a
    sta.w $3fde-8,y
    inc a
    inc a
    sta.w $3fde-6,y
    inc a
    inc a
    sta.w $3fde-4,y
    inc a
    inc a
    sta.w $3fde-2,y
; The first pass has up to 65 map cells to upload. Move the buy
; graphics to the lighter second pass over the same catalog.
    cpx.w #20
    bcc SkipSource
Upload:
    lda.l $5c6c40,x
    tay
    lda.l $5c6c80,x
    pha
    lda.l $5c6cc0,x
    pha
    lda.b $05,s
    tax
    lda.w #191
    .db $54,$7e,$5c
    pla
    sta.w $372a
    pla
    sta.w $3728
SkipSource:
    pla
Skip:
    plb
    ply
    plx
    pla
    plp
    rtl

; Stock count, equipped count and remaining count after selling.
.ORG $1100
    stz.b $0a
    Format Stock
Stock:
    php
    rep #$20
    pha
    phx
    jsr Pair
    Tile 8 $2a0
    Tile 4 $2a4
    lda.w #$3500
    bra Send
.ORG $1140
    stz.b $0f
    Format Equipped
Equipped:
    php
    rep #$20
    pha
    phx
    jsr Pair
    Tile 8 $2a8
    Tile 4 $2ac
    lda.w #$3540
Send:
    ldx.w #128
    stx.w $372a
    sta.w $3728
    plx
    pla
    plp
    rtl
.ORG $1180
    sty.b $10
    Format Sold
Sold:
    php
    rep #$20
    pha
    phx
    jsr Pair
    Tile 8 $2a0
    Tile 4 $2a4
; The purchase total uses the secondary queue on this same frame.
    ldx.w #126
Move:
    lda.w $372c,x
    sta.w $2b28,x
    dex
    dex
    bpl Move
    lda.w #128
    sta.w $2b26
    lda.w #$3500
    sta.w $2b24
    plx
    pla
    plp
    rtl
Pair:
    .REPT 8 INDEX row
        stz.w $372c+2*row
        stz.w $374c+2*row
    .ENDR
    ReadDigit 8
    Paint 4 16 0 64
    ReadDigit 4
    Paint 5 64 1 80
    rts

.ORG $1500
    lda.b $0b
    cmp.b #$58
    beq Done
    php
    rep #$20
    pha
    phx
    phy
    phb
    lda.b $49
    and.w #255
    asl a
    tax
    lda.l $5c6800,x
    beq NoPrice
    pha
    lda.b $48
    and.w #255
    sec
    sbc.w #3
    tax
    jmp Upload
NoPrice:
    jmp Skip
Done:
    rtl
