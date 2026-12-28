; Add guarded menu rows ahead of the existing Tomahawk handlers.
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
.ORG $2F00
Name:
    php
    phx
    ldx.w #0
    jsr Search
    bcs Match
    plx
    plp
    jmp $2ec0

.ORG $2F10
Help:
    php
    phx
    ldx.w #22
    jsr Search
    bcs Match
    plx
    plp
    jmp $2e80
Match:
    jmp $f96c

; Entries are a source pointer, cell count and shop table index. Each list
; ends with a zero pointer. On success X is the replacement table index.
Search:
    lda.b $77
    cmp.b #$fd
    bne Miss
Next:
    rep #$20
    lda.l $c52fa0,x
    beq Miss
    cmp.b $75
    beq CheckCount
    txa
    clc
    adc.w #5
    tax
    bra Next
CheckCount:
    sep #$20
    lda.l $c52fa2,x
    cmp.b $06
    bne Miss
    rep #$20
    lda.l $c52fa3,x
    tax
    sec
    rts
Miss:
    clc
    rts

.ORG $F000
Speech:
    php
    rep #$20
    pha
    lda.b $7e
    cmp.w #$0d0e
    bne Original
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Original
    lda.b $80
    cmp.b #7
    bne Original
    rep #$20
    lda.b $aa
    cmp.w #$286a
    beq Stage
    cmp.w #$28ec
    bne Original
Stage:
    pla
    plp
    jsl $feaada
    php
    rep #$20
    pha
    phx
    ldx.w #158
    lda.b $aa
    cmp.w #$286a
    bne Moon
Slash:
    lda.l $fff100,x
    sta.l $7e9cc0,x
    lda.l $fff1a0,x
    sta.l $7e9ec0,x
    dex
    dex
    bpl Slash
    bra Done
Moon:
    lda.l $fff240,x
    sta.l $7e9cc0,x
    lda.l $fff2e0,x
    sta.l $7e9ec0,x
    dex
    dex
    bpl Moon
Done:
    plx
    pla
    plp
    rtl
Original:
    rep #$20
    pla
    plp
    jml $ffee40
