; The live figure hook supersedes C4:3BB7. Reuse only that routine.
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
.ORG $3bb7
Player:
    ; Funding menu index at C4:5995. Entry 6 is Provide Funds.
    ldx.w #$88a0
    lda.b $3a
    and.w #255
    cmp.w #6
    bne Receive
    ldx.w #$88c0
Receive:
    jsr Prefix
    ldx.w #$aaaa
    bra Money
.ORG $3bd0
Rival:
    ldx.w #$88e0
    jsr Prefix
    ldx.w #$aa4f
Money:
    lda.w #8
    jsr $3c34
    lda.w #69
    jmp $3aa8
Prefix:
    jml $6c20c0
.ORG $3bf0
Day:
    pha
    lda.w #63
    jsr $3aa8
    pla
    ldx.w #0
    txy
    jmp $3d47
.ORG $3c00
Quantity:
    pha
    lda.b $bf
    clc
    adc.w #4
    sta.b $bf
    pla
    jmp $3d47
