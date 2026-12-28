; C2:384B and C2:CC41. Increase only the measured result. Retain $64
; and the original name bytes for the native draw path.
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
.ORG $0800
CommandMeasure:
    jsl $d9faa2
    pha
    lda.b $2a
    bne Unchanged
    bra Match
.ORG $0810
ActionMeasure:
    jsl $feb585
    pha
Match:
    lda.b $ac
    cmp.b #$fd
    bne Unchanged
    lda.b $4b
    cmp.b #8
    bne Unchanged
    rep #$20
    lda.b $aa
    cmp.w #$0288
    beq Widen
    cmp.w #$0290
    beq Widen
    sep #$20
Unchanged:
    pla
    rtl
Widen:
    sep #$20
    pla
    cmp.b #4
    bne Done
    lda.b #5
Done:
    rtl

.ORG $0840
Command:
    jsl $5d0000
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
    bra Common
.ORG $0860
Action:
    jsl $5d0020
    php
    rep #$30
    pha
    lda.b $7e
    cmp.w #$0105
    bne Return
    phy
    ldy.w #$8430
Common:
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Restore
    lda.b $4b
    and.w #255
    cmp.w #8
    bne Restore
    lda.b $80
    cmp.w #5
    bne Restore
    lda.b $aa
    cmp.w #$0288
    beq Quality
    cmp.w #$0290
    beq Supreme
Restore:
    ply
Return:
    pla
    plp
    rtl
Quality:
    phx
    ldx.w #$0900
    bra Blit
Supreme:
    phx
    ldx.w #$0a60
Blit:
    phb
    phy
    lda.w #175
    .db $54,$7e,$5d
    pla
    clc
    adc.w #$0200
    tay
    lda.w #175
    .db $54,$7e,$5d
    plb
    plx
    bra Restore
