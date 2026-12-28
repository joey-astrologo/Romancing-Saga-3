; FF:ECDB on X < 0B80, A = FD and Y = origin. Lobo enters the original reader.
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
.ORG $b030
    cpx.w #$0b78
    bne Native
    cpy.w #$1307
    bne Native
    ldy.b $80
    cpy.w #3
    bne Native
    ldy.b $9e
    cpy.w #$1597
    beq Draw
Native:
    jml $ffecc0
Draw:
    ; Keep the next transfer away from the interrupted glyph draw.
    ldy.w #760
Lead:
    dey
    bne Lead
    inx
    inx
    stx.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    php
    dex
    dex
    stx.b $aa
    dec.b $7e
    dec.b $7e
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$b100
    ldy.w #$a840
.IFDEF WIDE
    lda.w #143
.ELSE
    lda.w #127
.ENDIF
    .db $54,$7e,$5e
    ldy.w #$aa40
.IFDEF WIDE
    lda.w #143
.ELSE
    lda.w #127
.ENDIF
    .db $54,$7e,$5e
    ldy.w #$a6a0
.IFDEF WIDE
    lda.w #47
.ELSE
    lda.w #31
.ENDIF
    .db $54,$7e,$5e
    ldy.w #$aca0
.IFDEF WIDE
    lda.w #47
.ELSE
    lda.w #31
.ENDIF
    .db $54,$7e,$5e
.IFDEF WIDE
    nop
    nop
    nop
    nop
    nop
    nop
    ldx.w #772
.ELSE
    nop
    nop
    ldx.w #866
.ENDIF
Wait:
    dex
    bne Wait
    plb
    ply
    plx
    pla
    plp
    rtl
