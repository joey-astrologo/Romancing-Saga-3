; Keep the original command and action calls. Replace their two staging rows
; only for a confirmed source record in its measured unexpanded panel.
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
.ORG 0
Command:
    jsl $d9e394
    php
    rep #$30
    pha
    lda.b $7e
    cmp.w #$0404
    bne Return
    lda.b $2a
    and.w #255
    bne Return
    phy
    ldy.w #$8a30
    bra Check

.ORG $20
Action:
    jsl $fa5e20
    php
    rep #$30
    pha
    lda.b $7e
    cmp.w #$0105
    bne Return
    phy
    ldy.w #$8430
Check:
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Restore
    lda.b $4b
    and.w #255
    cmp.w #8
    bne Restore
    lda.b $aa
    cmp.w #$0280
    beq Balm
    cmp.w #$0298
    beq Panacea
    cmp.w #$02a0
    beq Depetrifier
Restore:
    ply
Return:
    pla
    plp
    rtl
Balm:
    lda.b $80
    cmp.w #2
    bne Restore
    phx
    ldx.w #$0200
    lda.w #79
    bra Copy
Panacea:
    lda.b $80
    cmp.w #3
    bne Restore
    phx
    ldx.w #$02a0
    lda.w #111
    bra Copy
Depetrifier:
    lda.b $80
    cmp.w #4
    bne Restore
    phx
    ldx.w #$0380
    lda.w #143
Copy:
    phb
    pha
    phy
    .db $54,$7e,$5d
    pla
    clc
    adc.w #$0200
    tay
    pla
    .db $54,$7e,$5d
    plb
    plx
    bra Restore
