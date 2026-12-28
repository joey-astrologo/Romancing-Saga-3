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
.ORG $FF98
; Intercept only the two new name ranges and martial help. Any missing
; record, including ID 166, follows the native fallback.
    cmp.w #$2d88
    bcc Original
    cmp.w #$2e5a
    bcc Names
    cmp.w #$3058
    bcc Original
    cmp.w #$317a
    bcc Names
    cmp.w #$6b01
    bcc Original
    cmp.w #$6c99
    bcs Original
    ldx.w #392
    bra Scan
Original:
    cmp.w #$2c16
    jmp $0777
Names:
    ldx.w #0
Scan:
    lda.b $75
    cmp.l $fdd930,x
    beq Match
    txa
    clc
    adc.w #8
    tax
    cpx.w #624
    bcc Scan
Miss:
    jmp $f33d
Match:
    sep #$20
    lda.l $fdd932,x
    cmp.b $06
    bne Miss
    lda.b #$7e
    pha
    plb
    lda.l $fdd935,x
    sta.b $7a
    rep #$20
    lda.l $fdd933,x
    sta.b $78
    lda.l $fdd936,x
    jmp $f363
