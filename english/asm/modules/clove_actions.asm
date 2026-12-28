; Additional lower enemy panels. Enter at FF:ECC0 after Lobo, the
; established Faye slots and Caldawing have had first refusal.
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
.ORG $b300
    cmp.b #$fd
    bne Native
    cpx.w #$1080
    beq Spider
    cpx.w #$0c80
    beq Goblin
    cpx.w #$0f00
    beq Wrapper
    cpx.w #$1200
    beq Fairy
Native:
    jmp $b3c0
    .dsb 5,$ea
Spider:
    ldy.b $80
    cpy.w #7
    bne Native
    ldy.b $7e
    cpy.w #$1104
    beq Woods
    cpy.w #$0a09
    beq Street
    cpy.w #$1909
    bne Native
    ldy.b $9e
    cpy.w #$1597
    bne Second
    jmp $b580
Second:
    cpy.w #$15a6
    bne Native
    jmp $b710
Street:
    ldy.b $9e
    cpy.w #$15b5
    bne Native
    jmp $b790
Woods:
    ldy.b $9e
    cpy.w #$1597
    bne Native
    jmp $b500
Goblin:
    ldy.b $80
    cpy.w #5
    bne Native
    ldy.b $7e
    cpy.w #$120b
    beq First
    cpy.w #$1909
    bne Native
    ldy.b $9e
    cpy.w #$15a6
    bne Native
    jmp $b480
First:
    ldy.b $9e
    cpy.w #$1597
    bne Native
    jmp $b400
Fairy:
    jmp Faye
Wrapper:
    ldy.b $80
    cpy.w #5
    bne Fallback
    ldy.b $7e
    cpy.w #$1105
    bne Fallback
    ldy.b $9e
    cpy.w #$1597
    bne Fallback
    jmp $b600
Fallback:
    jmp Native
Faye:
    ldy.b $80
    cpy.w #4
    bne Fallback
    ldy.b $7e
    cpy.w #$0e0b
    bne Fallback
    ldy.b $9e
    cpy.w #$15a6
    bne Fallback
    jmp $b680

; Compensate the unmodified 0B78 reader's interrupt phase on Nutmeg.
.ORG $b3c0
    nop
    nop
    nop
    nop
    nop
    phx
    pha
    lda.b $1d
    jml $ffecc4
