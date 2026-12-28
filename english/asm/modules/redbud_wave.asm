; Yarmouth Warbat skill titles. P is already on the stack.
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
.IFDEF WAVE
.ORG $a900
    cpx.w #$379c
.ELSE
.ORG $a810
    cpx.w #$32f6
.ENDIF
    bne Native
    cmp.b #$fd
    bne Native
    rep #$30
    pha
    lda.b $9e
    cmp.w #$1597
    bne Reject
    lda.b $7e
    cmp.w #$0105
    bne Reject
    lda.b $80
.IFDEF WAVE
    cmp.w #3
.ELSE
    cmp.w #2
.ENDIF
    bne Reject
    lda.l $7ed51b
    cmp.w #$0b3c
    bne Reject
    lda.b $4b
    and.w #255
    cmp.w #10
    beq Active
Reject:
    pla
Native:
    plp
    jml $feaada
Active:
    pla
    plp
    ldx.w #$eeee
Lead:
    dex
    bne Lead
    ; Skip precisely one two-byte glyph and leave cursor scratch to the native reader.
    inc.b $aa
    inc.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    php
    inc.b $64
    dec.b $aa
    dec.b $aa
    dec.b $7e
    dec.b $7e
    ldx.b $aa
    rep #$30
    pha
    phx
    phy
    phb
.IFDEF WAVE
    ldx.w #$ac00
    ldy.w #$8430
    lda.w #207
    .db $54,$7e,$6d
    ldy.w #$8630
    lda.w #207
    .db $54,$7e,$6d
.ELSE
    ldx.w #$aa10
    ldy.w #$8430
    lda.w #175
    .db $54,$7e,$6d
    ldy.w #$8630
    lda.w #175
    .db $54,$7e,$6d
.ENDIF
    ldx.w #$2f60
.IFDEF WAVE
    ldy.w #$82a0
.ELSE
    ldy.w #$8280
.ENDIF
    lda.w #95
    .db $54,$7e,$ef
    ldx.w #$4820
.IFDEF WAVE
    ldy.w #$88a0
.ELSE
    ldy.w #$8880
.ENDIF
    lda.w #95
    .db $54,$7e,$ef
    ; Preserve the native CPU phase after the text and border transfers.
    .REPT 8
        nop
    .ENDR
.IFNDEF WAVE
    nop
    nop
.ENDIF
    ldx.w #$dddd
Wait:
    dex
    bne Wait
    plb
    ply
    plx
    pla
    plp
    rtl
