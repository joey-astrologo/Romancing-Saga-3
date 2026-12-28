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
.ORG $8272
; At C2:44DB X has just been restored into $AA. The accumulator
; contains the bank saved by C2:44D0. ED:6070 already performed PHX, PHA.
    lda.b $1d
    and.b #$fb
    sta.b $1d
    ldx.b $7e
    stx.b $72
    and.b #$09
    beq Grid
    jml $618484
Grid:
; Fold the normal FE:C22F calculation into our selector. The original
; restores two copies of C4 into C6 and C4, in that order.
    ldx.b $c4
    stx.b $c6
    rep #$20
    lda.b $72
    cmp.w #$0105
    beq Upper
    and.w #$ff00
    asl a
    sta.b $66
    lda.b $72
    and.w #$00fe
    tax
    lda.l $d7e5e3,x
    clc
    adc.b $66
    adc.w #$8200
    sta.b $66
    jmp $8404
Upper:
    ldx.w #$8430
    stx.b $66
    lda.b $ac
    and.w #255
    cmp.w #253
    bne Bank
    ldx.b $aa
    lda.b $80
    cpx.w #$1178
    beq Bird
    cpx.w #$1080
    beq Spider
    cpx.w #$1100
    beq Diver
    jmp $8304
Bird:
    cmp.w #7
    bne WrongBird
    jmp $8504
Spider:
    cmp.w #6
    bne WrongSpider
    jmp $8604
Diver:
    cmp.w #6
    bne WrongDiver
    jmp $8704
WrongBird:
    jmp $8344
WrongSpider:
    jmp $8385
WrongDiver:
    jmp $83c4
Bank:
    jmp $8444
