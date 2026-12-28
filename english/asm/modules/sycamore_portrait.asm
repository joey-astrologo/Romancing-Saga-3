; C04 confirmation only. Keep the name, numerical calculations, color rules
; and prompt packet sizes. The last two blank question cells hold HP and LP.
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
.ORG $3100
Names:
    php
    phx
    phb
    rep #$20
    ldx.w #$3300
    ldy.w #$3fde
    lda.w #34
    .db $54,$7e,$5c
    plb
    ldy.w #$4887
    sty.b $06
    ldy.w #35
    sty.b $10
    sty.b $0a
    ldy.w $f014
    sty.b $0e
    ldy.w $f018
    sty.b $12
    sep #$20
    phk
    pea.w Mapped-1
    pea.w $2e7e
    jml $c5d07a
Mapped:
    rep #$20
    lda.w #$227c
    sta.w $4008
    inc a
    inc a
    sta.w $400c
    lda.w #$2000
    sta.w $4010
    sta.w $4020
    lda.w $4018
    sta.w $4014
    and.w #$fc00
    ora.w #$0280
    sta.w $4018
    inc a
    inc a
    sta.w $401c
    lda.w #0
    ldx.w #76
NamesWait:
    dex
    bne NamesWait
    plx
    plp
    rtl

.ORG $3180
Graphics:
    php
    phx
    phy
    phb
    rep #$20
    ldx.w #$3400
    ldy.w #$2b28
    lda.w #1087
    .db $54,$7e,$5c
    lda.w $f014
    .REPT 6
        asl a
    .ENDR
    tax
    ldy.w #$2d68
    lda.w #63
    .db $54,$7e,$5f
    lda.w $f018
    and.w #127
    .REPT 6
        asl a
    .ENDR
    ora.w #$8000
    tax
    lda.w #63
    .db $54,$7e,$5e
    nop
    lda.w #0
    ldx.w #345
GraphicsWait:
    dex
    bne GraphicsWait
    lda.w #$0440
    sta.b $06
    plb
    ply
    plx
    plp
    rtl

.ORG $3200
Heading:
    php
    phx
    phb
    rep #$20
    ldx.w #$3340
    ldy.w #$3fde
    lda.w #52
    .db $54,$7e,$5c
    plb
    ldy.w #$0258
    lda.w #$0288
    sta.b $0e
    sta.b $38
    lda.w #$0033
    sta.b $10
    lda.w #4
    sta.b $06
    nop
    nop
    lda.w #0
    ldx.w #127
HeadingWait:
    dex
    bne HeadingWait
    plx
    plp
    rtl
