; Defense has a masked first and third row, like the acquisition list.
; Called in bank 6C in place of STZ $16 / LDA $1C. The return address
; above those of this routine and the label dispatcher selects the row.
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
.ORG $98a0
    stz.b $16
    lda 3,s
    cmp.w #$3a86
    bne Message
    ; Town lookup pushes the processor flags before calling the painter.
    lda 6,s
    cmp.w #$aefd
    beq First
    bra Done
Message:
    cmp.w #$3ac3
    bne Done
    lda 5,s
    cmp.w #$ae12
    beq First
    cmp.w #$aedc
    beq First
    cmp.w #$ae9f
    bne Done
    inc.b $16
    bra Done
First:
    dec.b $16
Done:
    lda.b $1c
    rts
