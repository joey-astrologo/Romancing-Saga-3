; Independent title correction. C2:CC78 enters A8 XY16 D=$0900.
; Only the first chapter's single-enemy encounter can take the private draw.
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
.ORG $0000
    php
    rep #$20
    pha
    lda.b $AA
    cmp.w #$36E8
    bne Pass
    lda.l $7ED0A7
    cmp.w #$0380
    bne Pass
    lda.l $7E2000
    cmp.w #$80FC
    bne Pass
    lda.b $7E
    cmp.w #$0105
    bne Pass
    sep #$20
    lda.l $7E1306
    cmp.b #176
    bne Pass
    lda.b $AC
    cmp.b #$FD
    bne Pass
    lda.b $4B
    cmp.b #10
    bne Pass
    lda.b $80
    cmp.b #5
    bne Pass
    lda.b $1D
    and.b #9
    bne Pass
    rep #$20
    phx
    phy
    phb
    ldx.w #Art
    ldy.w #$8440
    lda.w #159
    .db $54,$7E,ArtBank
    ldy.w #$8640
    lda.w #159
    .db $54,$7E,ArtBank
    plb
    ply
    plx
    pla
    plp
    clc
    rtl
Pass:
    rep #$20
    pla
    plp
    jml $606280
