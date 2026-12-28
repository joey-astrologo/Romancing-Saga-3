; The linker splits this file on $100 boundaries. Every cross-fragment
; transfer is a long jump. All shorter branches remain within a fragment.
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

; C2:CFAA. Check the stock overflow label and the one- through four-digit
; geometry. The ordinary payment path and digit formatter remain untouched.
.IFNDEF WalletCode
    .DEFINE WalletCode $EA1FEF
    .DEFINE StripBank $ea
    .DEFINE WalletStrip $2250
    .DEFINE WalletLower $FFD6
.ENDIF
.ORG 0
    lda.b $ac
    cmp.b #$fd
    bne Native
    lda.b $1a
    beq Native
    cmp.b #5
    bcs Native
    clc
    adc.b #11
    cmp.b $80
    bne Native
    lda.b $1a
    asl a
    clc
    adc.b #5
    cmp.b $7e
    bne Native
    lda.b $7f
    cmp.b #4
    bne Native
    rep #$20
    lda.b $aa
    cmp.w #$9ab0
    sep #$20
    bne Native
    lda.b $1e
    pha
    and.b #$ef
    sta.b $1e
    lda.b $4b
    pha
    jml.l WalletCode
Native:
    jml $feaada

; Clear the native amount and temporary first line to the right border.
.ORG $100
    rep #$20
    pha
    phx
    phy
    phb
    lda.b $1a
    and.w #$ff
    tax
    lda.l $efdef0,x
    and.w #$ff
    tay
    ldx.w #$8a40
    lda.w #$5500
Clear:
    sta.w $0000,x
    sta.w $0200,x
    inx
    inx
    eor.w #$ff00
    dey
    bne Clear
    jsl $fff761
    lda.b $1a
    and.w #$ff
    asl a
    asl a
    asl a
    asl a
    dec a
    pha
    ldx.w #$8a40
    ldy.w #$8ac0
    .db $54,$7e,$7e
    jml $e3ffc1

; Move the other half of the amount, then reuse the 'You receive' tiles.
.ORG $200
    pla
    ldx.w #$8c40
    ldy.w #$8cc0
    .db $54,$7e,$7e
    phy
    ldy.w #$8a40
    ldx.w #$f95c
    lda.w #127
    .db $54,$7e,$e3
    ldy.w #$8c40
    ldx.w #$f85b
    lda.w #127
    .db $54,$7e,$ef
    ply
    phy
    sep #$20
    lda.b $1a
    cmp.b #1
    bne Plural
    lda.w $09d8
    cmp.b #1
    beq Singular
Plural:
    jml $f99fc2
Singular:
    jml $ee3751
.ORG $300
    rep #$20
    ldx.w #$ef5f
    lda.w #63
    .db $54,$7e,$fe
    ldx.w #$d15f
    lda.w #31
    .db $54,$7e,$d8
    pla
    sec
    sbc.w #512
    tay
    ldx.w #$a660
    lda.w #63
    .db $54,$7e,$d6
    ldx.w #$b8df
    lda.w #31
    .db $54,$7e,$d6
    plb
    ply
    plx
    pla
    plp
    rtl
.ORG $400
    rep #$20
    ldx.w #$ef5f
    lda.w #63
    .db $54,$7e,$fe
    ldx.w #$7cdb
    lda.w #31
    .db $54,$7e,$fd
    pla
    sec
    sbc.w #512
    tay
    ldx.w #$a660
    lda.w #63
    .db $54,$7e,$d6
    ldx.w #$ffdb
    lda.w #31
    .db $54,$7e,$e4
    plb
    ply
    plx
    pla
    plp
    rtl

; C2:CFBD. The first native glyph can touch the left border on row two.
.ORG $500
    jsl $feaada
    php
    rep #$20
    pha
    lda.b $aa
    cmp.w #$9abd
    bne Bail
    lda.b $7e
    cmp.w #$0604
    bne Bail
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Bail
    rep #$20
    phx
    phy
    phb
    ldy.w #$9030
    jml $fce02a
Bail:
    rep #$20
    pla
    plp
    rtl

; Upper and lower strips.
.ORG $600
    ldx.w #$f94c
    lda.w #15
    .db $54,$7e,$e3
    ldy.w #$8e40
    ldx.w #$07d0
    lda.w #38
    .db $54,$7e,$eb
    ldx.w #$53d4
    lda.w #38
    .db $54,$7e,$ea
    ldx.w #$ee95
    lda.w #38
    .db $54,$7e,$ff
    ldx.w #$c9d7
    lda.w #39
    .db $54,$7e,$e8
    jml $f9d7d0
.ORG $700
    ldx.w #$fbd8
    lda.w #39
    .db $54,$7e,$ff
    ldx.w #$f5db
    lda.w #36
    .db $54,$7e,$d7
    ldx.w #$f3d8
    lda.w #35
    .db $54,$7e,$ff
    ldx.w #$e17e
    lda.w #33
    .db $54,$7e,$d9
    jml $e6b6cd
.ORG $800
    ldx.w #WalletStrip
    lda.w #31
    .db $54,$7e,StripBank
    ldy.w #$9040
    ldx.w #$ced4
    lda.w #40
    .db $54,$7e,$d8
    ldx.w #$9598
    lda.w #40
    .db $54,$7e,$fe
    ldx.w #WalletLower
    lda.w #40
    .db $54,$7e,$f7
    jml $fe675c
.ORG $900
    ldx.w #$37e2
    lda.w #39
    .db $54,$7e,$ee
    ldx.w #$e3ba
    lda.w #37
    .db $54,$7e,$e6
    ldx.w #$60db
    lda.w #36
    .db $54,$7e,$e2
    ldx.w #$90de
    lda.w #33
    .db $54,$7e,$c6
    jml $ebf4ce
.ORG $a00
    ldx.w #$c7bf
    lda.w #32
    .db $54,$7e,$ed
    ldx.w #$abe1
    lda.w #30
    .db $54,$7e,$e6
    ldy.w #$8e30
    ldx.w #$f94c
    lda.w #15
    .db $54,$7e,$e3
    plb
    ply
    plx
    pla
    plp
    rtl

.ORG $b00
    lda.b #14
    sec
    sbc.b $1a
    sta.b $4b
    jsl $feaada
    lda.b $1a
    cmp.b #4
    bne Restore
    ldy.w #1
Restore:
    pla
    sta.b $4b
    pla
    sta.b $1e
    lda.b $ac
    php
    jml $fe3e07
