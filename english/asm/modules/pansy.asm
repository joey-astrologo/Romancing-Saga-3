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
.ORG $5000
; Grove already checked the ordinary FD party header, source length
; and origin. Restrict the extra reader to the two observed positions.
    cmp.w #$0128
    beq Souffle
    cmp.w #$0068
    bne Reject
    ldx.w #6
    bra Check
Souffle:
    ldx.w #0
    ; Match the native Souffle phase independently of Robin.
    nop
    nop
    nop
Check:
    lda.l $7ed51b
    cmp.w #$0b3c
    bne Reject
    lda.b $9e
    cmp.l $6d5100,x
    bne Reject
    sep #$20
    lda.b $80
    cmp.b #3
    beq Found
Reject:
    jml $d8913f
Found:
    phx
    inc.b $aa
    jsl $fff900
    ; Carry the native header result back through Grove's saved frame.
    php
    rep #$30
    .db $83,$08
    sep #$20
    pla
    .db $83,$09
    dec.b $aa
    inc.b $64
    rep #$30
    ; Native final index for a three-cell FD actor.
    lda.w #1
    .db $83,$03
    lda.b $aa
    .db $83,$05
    plx
    phb
    lda.l $6d5102,x
    pha
    lda.l $6d5104,x
    tax
    ldy.w #$8430
    lda.w #111
    .db $54,$7e,$6d
    ldy.w #$8630
    lda.w #111
    .db $54,$7e,$6d
    plx
Wait:
    dex
    bne Wait
    plb
    ply
    plx
    pla
    plp
    rtl
