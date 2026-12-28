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
.ORG $d300
; Unknown extended pointer. The caller saved P before checking X.
    cpx.w #$3738
    bne Original
    cmp.b #$fd
    bne Original
    rep #$30
    pha
    lda.b $7e
    cmp.w #$0105
    bne Reject
    lda.b $80
    cmp.w #8
    bne Reject
    lda.b $9e
    cmp.w #$1597
    beq Spider
    cmp.w #$15a6
    bne Reject
    bra Transfer
Spider:
    nop
    nop
    nop
    nop
Transfer:
    pla
    plp
    ldx.w #$eeee
    jmp $d360
.ORG $d350
Reject:
    pla
Original:
    jmp $a109
.ORG $d400
; Unmatched Bite. The original reader checked source, bank and origin.
    cpy.w #1
    bne Restore
    cmp.w #$15a6
    beq Bite
    cmp.w #$15b5
    bne Restore
    bra Draw
Bite:
    nop
    nop
    nop
    nop
Draw:
    jmp $d440
Restore:
    jml $ed5ebd
