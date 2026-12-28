; Add the Page graphics immediately after the Equipment sign upload.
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
.ORG $dd90
Upload:
    php
    rep #$20
    pha
    phy
    phb
    ldx.w #$de00
    ldy.w #$2ba8
    lda.w #191
    .db $54,$7e,$65
    ldx.w #320
    stx.w $2b26
    ldx.w #128
    plb
    ply
    pla
    plp
    rtl

; Leave other readers of the shared bag list alone.
.ORG $ddb0
Map:
    lda.b $00
    bne Skip
    lda.b $1d
    cmp.b #$54
    bne Skip
    lda.w $3d41
    cmp.b #$14
    bne Skip
    ldx.w #$038c
    bra Save
Skip:
    ldx.w #$0032
Save:
    stx.b $0e
    rtl

.ORG $ddd0
Full:
    lda.b #1
    sta.b $06
    php
    rep #$20
    pha
    phx
    phy
    phb
    ldx.w #$dec0
    ldy.w #$2b28
    lda.w #63
    .db $54,$7e,$65
    plb
    ply
    plx
    pla
    plp
    rtl
