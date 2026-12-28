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
; FD:2F36 in the existing width lookup, after the high pointer guard.
.ORG $f360
    lda.w $14e2
    cmp.w #$c0bf
    bne Native
    lda.b $9e
    cmp.w #$1579
    bne Native
    lda.b $b8
    cmp.w #$2480
    bne Native
    lda.w $1672
    cmp.w #$1b15
    bne Native
    lda.b $7e
    cmp.w #$0105
    bne Native
    lda.b $aa
    sep #$20
    pla
    lda.b #5
    rtl
Native:
    lda.b $aa
    jmp $da9a

; Sarah's first row uses the same strip and command destination as Thomas.
.ORG $f3a0
    cmp.w #$156a
    bne Fall
    lda.b $b8
    cmp.w #$2400
    bne Fall
    lda.b $80
    cmp.w #4
    bne Fall
    lda.w $1672
    cmp.w #$1b15
    bne Fall
    jmp $5017
Fall:
    jmp $5030

; Sarah's announcement is twelve tile rows above Thomas's.
.ORG $f3d0
    cmp.w #$0715
    bne Old
    lda.b $9e
    cmp.w #$156a
    bne Old
    lda.b $b8
    cmp.w #$2400
    bne Old
    lda.b $80
    cmp.w #6
    bne Old
    lda.w $1672
    cmp.w #$1b15
    bne Old
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Old
    rep #$20
    pla
    plp
    jsl $feaada
    php
    rep #$20
    pha
    phx
    ldx.w #126
Squall:
    lda.l $5b5200,x
    sta.l $7e9120,x
    lda.l $5b5280,x
    sta.l $7e9320,x
    dex
    dex
    bpl Squall
    dec.b $7e
    dec.b $7e
    jmp $59c2
Old:
    jmp $50d4
; Water of Life only in a five-cell second row.
.ORG $f430
    cmp.w #$0604
    bne Original
    lda.b $80
    cmp.w #5
    bne Original
    lda.b $b8
    cmp.w #$2480
    bne Original
    lda.w $1672
    cmp.w #$1b15
    bne Original
    lda.w $14e2
    cmp.w #$c0bf
    bne Original
    phx
    ldx.w #174
Water:
    lda.l $5b5440,x
    sta.l $7e8e30,x
    lda.l $5b54f0,x
    sta.l $7e9030,x
    dex
    dex
    bpl Water
    plx
Original:
    jmp $5000
.ORG $f480
    ; 5B:DE42 can also be reached from a failed 8-bit bank check.
    rep #$20
    lda.b $aa
    cmp.w #$2f40
    bne Other
    lda.b $80
    cmp.w #5
    bne Other
    lda.b $7e
    cmp.w #$0604
    bne Other
    lda.b $9e
    cmp.w #$1579
    bne Other
    lda.w $1672
    cmp.w #$1b15
    bne Other
    lda.b $b8
    cmp.w #$2480
    bne Other
    lda.w $14e2
    cmp.w #$c0bf
    bne Other
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Other
    lda.b $4b
    cmp.b #10
    bne Other
    rep #$20
    lda.w #$2f45
    sta.b $aa
    pla
    plp
    jsl $ffe140
    php
    rep #$20
    pha
    lda.w #$2f40
    sta.b $aa
    tax
    pla
    sep #$20
    inc.b $64
    inc.b $64
    inc.b $64
    plp
    rtl
Other:
    jml $ea0f55
.ORG $f500
    nop
    nop
    jml $ffe146
