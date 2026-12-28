; The rescue calls B59 as a subroutine. Its name return is the second
; saved cursor. Only reached when the B63 event check misses.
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
.ORG $5ef0
    cmp.w #$0b59
    bne Miss
    lda.b $77
    and.w #255
    cmp.w #2
    bne Miss
    lda.w $d524
    ; Bank and low byte of the exclusive limit.
    cmp.w #$6f55
    bne Miss
    lda.w $d525
    cmp.w #$5b6f
    bne Miss
    ldx.w #0
Next:
    lda.w $d522
    cmp.l $556200,x
    beq Match
    txa
    clc
    adc.w #12
    tax
    cpx.w #60
    bcc Next
Miss:
    clc
    rts
Match:
    ; Keep the two name-end loads absolute. Their timing preserves the
    ; power-on controller replay through Myules and Pidona.
    lda.w $007b
    cmp.l $556204,x
    bne Miss
    lda.w $d56d
    cmp.l $556206,x
    bne Miss
    jmp Last
.ORG $6150
Last:
    ldy.w $007b
    dey
    dey
    lda.w $0000,y
    cmp.l $556208,x
    bne Reject
    lda.b $78
    cmp.b $7b
    bcc Draw
    bne Reject
    cpx.w #48
    bne Draw
    ; Only Sarah's last character skips a keyboard-only continuation.
    inc.w $d522
    inc.w $d522
Draw:
    pla
    lda.b $78
    jmp $603f
Reject:
    clc
    rts
