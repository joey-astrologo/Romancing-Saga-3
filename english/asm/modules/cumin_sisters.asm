; The shared Julian announcement has returned to the player's question.
; Check the restored limit, then the address and raw substitution bytes.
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
.ORG $3640
    lda.w $d520
    cmp.l $6a36c0
    beq Sarah
    cmp.l $6a36c2
    bne Old
    phx
    phy
    lda.w $d51d
    ldx.w #$0fd4
    cmp.l $6a36e4
    beq Match
    bra Miss
Sarah:
    phx
    phy
    lda.w $d51d
    ldx.w #$0fc0
    cmp.l $6a36d0
    beq Match
    ldx.w #$0fca
    cmp.l $6a36da
    bne Miss
Match:
    jsr $2612
    bcc Miss
    pla
    pla
    jmp $2654
Miss:
    ply
    plx
Old:
    jml $67e080
