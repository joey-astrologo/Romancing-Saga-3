; The old spell name range ends at FD:3008. The next four ten-byte
; records are Leonid's equipped skills. Enter with the spell reader's
; saved P, X, Y and DB, and the FD source address in A16.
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
.ORG $a100
    cmp.w #$6c99
    bcc Lower
    jml $ebf31d
Lower:
    cmp.w #$3008
    beq Draw
    cmp.w #$3012
    beq Draw
    cmp.w #$301c
    beq Draw
    cmp.w #$3026
    beq Draw
Miss:
    jml $ebf33d
Draw:
    lda.b $06
    and.w #$00ff
    cmp.w #10
    bne Miss
    sec
    lda.b $75
    sbc.w #$3008
    .REPT 6
        asl a
    .ENDR
    clc
    adc.w #$a200
    tax
    lda.b $0a
    clc
    adc.w #$2b28
    tay
    lda.w #639
    .db $54,$7e,$65
    lda.b $0a
    clc
    adc.w #640
    sta.b $06
    stz.b $12
    plb
    ply
    plx
    plp
    sec
    rtl
