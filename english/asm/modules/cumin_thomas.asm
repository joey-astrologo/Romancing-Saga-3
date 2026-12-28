; 491 has returned. A contains the depth-one caller's limit.
; The original Julian/Khalid path has already been handled.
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
.ORG $3380
    cmp.l $6a33d0
    bne Old
    phx
    phy
    lda.w $d51d
    ldx.w #$0cd0
    cmp.l $6a33e0
    beq Match
    ldx.w #$0cda
    cmp.l $6a33ea
    bne Miss
Match:
    ; Same name bytes, end pointer and block bounds as 48C.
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
