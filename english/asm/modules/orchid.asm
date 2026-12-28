; Extra spell-out cases after Dill's Demilune and Lightspeed tests.
; Entry uses the saved status and accumulator at EA:0F80.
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
.ORG $dea0
    cmp.w #$286a
    beq Validate
    cmp.w #$2b8a
    bne Miss
Validate:
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Miss
    lda 4,s
    cmp.w #$cc1d
    bne Miss
    lda 5,s
    cmp.w #$c2cc
    bne Miss
    lda.b $aa
    cmp.w #$286a
    beq Slash
    lda.b $9e
    cmp.w #$155b
    bne Miss
    lda.b $7e
    cmp.w #$130f
    bne Miss
    lda.b $80
    cmp.w #10
    bne Miss
    jsr $f99e
    jmp $df10
Slash:
    lda.b $9e
    cmp.w #$154c
    bne Miss
    lda.b $7e
    cmp.w #$0712
    bne Miss
    lda.b $80
    cmp.w #7
    bne Miss
    jsr $f99e
    jmp $df80
Miss:
    jmp $f958
