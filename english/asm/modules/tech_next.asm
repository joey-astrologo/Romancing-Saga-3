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
.ORG $0774
; Only intercept spear and bow text. Unrelated pointers still go to
; the Summit comparison. Placeholder ID 129 misses the table.
    cmp.w #$2c16
    bcc Original
    cmp.w #$2d7e
    bcc Names
    cmp.w #$685d
    bcc Original
    cmp.w #$6b01
    bcs Original
    ldx.w #280
    bra Scan
Original:
    cmp.w #$2946
    jmp $f490
Names:
    ldx.w #0
Scan:
    lda.b $75
    cmp.l $e26ecc,x
    beq Match
    txa
    clc
    adc.w #8
    tax
    cpx.w #672
    bcc Scan
Miss:
    jmp $f33d
Match:
    sep #$20
    lda.l $e26ece,x
    cmp.b $06
    bne Miss
    lda.b #$7e
    pha
    plb
    lda.l $e26ed1,x
    sta.b $7a
    rep #$20
    lda.l $e26ecf,x
    sta.b $78
    lda.l $e26ed2,x
    jmp $f363
