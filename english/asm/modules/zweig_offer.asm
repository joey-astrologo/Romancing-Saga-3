; A16 X16. Render one decimal digit from the buyer's live 16-bit offer.
; Y starts at 8, the variable-row reader's ordinary state outside a name.
; Advance the script only on the last digit. No work or save RAM allocation.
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
.ORG $f608
    lda.b $7a
    and.w #$ff
    cmp.w #$75
    bne Fallback
    lda.b $78
    cmp.w #$ef58
    bcc Fallback
    cmp.w #$f5f0
    bcc Correct
Fallback:
    lda.w #$007d
    jml $67a2a2
Correct:
    cpy.w #8
    bne Begin
    lda.w $ef01
    cmp.w #10000
    bcs Begin
    iny
    cmp.w #1000
    bcs Begin
    iny
    cmp.w #100
    bcs Begin
    iny
    cmp.w #10
    bcs Begin
    iny
Begin:
    lda.w $ef01
    cpy.w #12
    beq Count
    dec.b $78
Count:
    ldx.w #0
TenThousands:
    cmp.w #10000
    bcc Test1
    sbc.w #10000
    inx
    bra TenThousands
Test1:
    cpy.w #8
    beq Pick
    ldx.w #0
Thousands:
    cmp.w #1000
    bcc Test2
    sbc.w #1000
    inx
    bra Thousands
Test2:
    cpy.w #9
    beq Pick
    ldx.w #0
Hundreds:
    cmp.w #100
    bcc Test3
    sbc.w #100
    inx
    bra Hundreds
Test3:
    cpy.w #10
    beq Pick
    ldx.w #0
Tens:
    cmp.w #10
    bcc Pick
    sbc.w #10
    inx
    bra Tens
Pick:
    cpy.w #12
    beq Units
    iny
    bra Ready
Units:
    ldy.w #8
    tax
Ready:
    lda.l Digit,x
    and.w #$ff
    jml $67a2a2
Digit:
    .db 44,46,45,47,48,49,50,51,52,53
