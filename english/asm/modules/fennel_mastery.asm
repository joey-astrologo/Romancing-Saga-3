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

.ORG $ee00
; C2:D146 is the final line of a skill or ward message.
; Require the ordinary technique template, position and matching width.
    php
    rep #$20
    pha
    lda.b $aa
    cmp.w #$9add
    bne Original
    lda.b $7e
    cmp.w #$0604
    bne Original
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Original
    lda.b $1e
    cmp.b #$10
    bne Original
    lda.b $4b
    cmp.b #10
    bne Original
    lda.b $65
    cmp.b #$1d
    bne Original
    lda.b $42
    cmp.b #94
    beq Light
    cmp.b #130
    beq Shadow
    cmp.b #40
    bne Original
    rep #$20
    lda.b $80
    cmp.w #7
    bne Original
    lda.w #$ef7f
    jmp $f7e0
Shadow:
    rep #$20
    lda.b $80
    cmp.w #7
    bne Original
    lda.w #$ee7f
    jmp $f7e0
Light:
    rep #$20
    lda.b $80
    cmp.w #10
    bne Original
    lda.w #$eeff
    jmp $f7e0
Original:
    rep #$20
    pla
    plp
    jml $feaada

.ORG $f7e0
; The procedure will replace both lines. Leave the final five glyphs
; to the native writer, at their native positions, to keep the same
; trailing glyph cache, render cursor, return registers and counters.
    sta 4,s
    pla
    plp
    lda.b #$5e
    sta 3,s
    lda.b #$e1
    sta.b $aa
    lda.b #8
    sta.b $7e
    lda.b $1e
    and.b #$ef
    sta.b $1e
    lda.b #7
    sta.b $4b
    jml $feaada
.ORG $f840
    sep #$20
    lda.b #10
    sta.b $4b
    lda.b #$dd
    sta.b $aa
    lda.b #4
    sta.b $7e
    lda.b $1e
    ora.b #$10
    sta.b $1e
    lda.b #7
    sta.b $64
    rep #$20
    lda.w #$8ffd
    ldx.w #$9add
    sep #$20
    jml $c2d14a
