; A16 still holds the event ID from 5D:C00F. Match it before using the
; existing 491 table. The adjacent byte of D524 is the low byte of D525.
; Comparing both words directly leaves the original hit cycle count intact.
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
.ORG $2530
    cmp.w #$0491
    bne Other
    lda.l $7ed524
    cmp.w #$1053
    bne Other
    lda.w $d525
    cmp.w #$a710
    bne Other
    ldx.w #0
    lda.w $d522
    cmp.l $6a2710
    beq Hit
    ldx.w #10
    cmp.l $6a271a
    beq Hit
Other:
    jml $6a3900
Hit:
    jsr $2612
    bcc Other
    jmp $2654
