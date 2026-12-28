; The original eight guarded destinations leave from the primary bank
; before this tail. Preserve the 70 clocks for the unmodified 0B78 case.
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
.ORG $cb00
    cpx.w #$0b78
    beq Native
    bra Next
Native:
    jmp $b3c5
Next:
    cmp.b #$fd
    bne Native
    cpx.w #$1080
    beq Spider
    cpx.w #$0c80
    beq Goblin
    cpx.w #$1100
    beq Diver
    bra Native
Spider:
    ldy.b $80
    cpy.w #7
    bne Native
    ldy.b $7e
    cpy.w #$0e09
    bne Native
    ldy.b $9e
    cpy.w #$15a6
    bne Native
    jmp $cc00
Goblin:
    ldy.b $80
    cpy.w #5
    bne Native
    ldy.b $7e
    cpy.w #$1105
    bne Native
    ldy.b $9e
    cpy.w #$1597
    bne Native
    jmp $cc80
Diver:
    ldy.b $80
    cpy.w #7
    bne Native
    ldy.b $7e
    cpy.w #$1909
    bne Native
    ldy.b $9e
    cpy.w #$15a6
    bne Native
    jmp $cd00
