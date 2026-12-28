; Diagnostic layout only. The phase overlay replaces the fallback and compositor. A/X/Y 16-bit. DBR $7F, DP $0400.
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
.ORG $be00
    lda.w $c95b
    cmp.w #$a580
    bne First
    jmp Draw
First:
    cmp.w #$c6c9
    bne Original
    lda.w $c959
    and.w #$ff
    cmp.w #$fd
    bne Original
    lda.l $00034a
    and.w #$ff
    cmp.w #32
    beq Ready
    cmp.w #42
    bne Original
Ready:
    lda.l $7ef300
    and.w #$ff
    cmp.w #$e6
    bcc Original
    ldx.w #7
    sep #$20
Check:
    lda.l $7ef300,x
    cmp.b #$e6
    bcs Valid
    cmp.b #$50
    bcc Bad
    cmp.b #$6b
    bcs Bad
Valid:
    dex
    bpl Check
    lda.b #$69
    sta.w $c959
    rep #$20
    lda.w #$a580
    sta.w $c95b
    bra Draw
Bad:
    rep #$20
Original:
    lda.w $0085
    jmp $a325
Draw:
.IFDEF Fixed
    lda.w $0085
    clc
    adc.w #$50
    asl a
    tax
    lda.l $69bc00,x
    jmp $a38d
.ELSE
    lda.l $0003db
    and.w #$ff
    asl a
    sta.b $10
    asl a
    asl a
    asl a
    eor.w #$ffff
    sec
    adc.b $10
    clc
    adc.w #2
    sta.b $10
    ldx.w #0
Next:
    lda.b $10
    cmp.w #14
    bmi Letter
    jmp Done
Letter:
.IFDEF Suffix
    cpx.w #8
    bcc Input
    bne Word
Gap:
    lda.b $10
    clc
    adc.w #4
    sta.b $10
    ldx.w #9
    bra Next
Word:
    lda.l $69a477,x
    and.w #$ff
    bra Paint
.ENDIF
Input:
    lda.l $7ef300,x
    and.w #$ff
    cmp.w #$50
.IFDEF Suffix
    beq Gap
.ELSE
    beq Done
.ENDIF
Paint:
    stx.b $12
    asl a
    tax
    lda.l $69bc00,x
    sta.b $14
    lda.l $69ba60,x
    and.w #$ff
    clc
    adc.b $10
    sta.b $16
    lda.b $10
    cmp.w #$fff9
    bmi Skip
    and.w #7
    asl a
    asl a
    sta.b $18
    asl a
    asl a
    asl a
    sec
    sbc.b $18
    clc
    adc.b $14
    tax
    lda.b $10
    bmi Left
    cmp.w #8
    bcs Right
    jsr $c000
    bra Skip
Left:
    jsr $c100
    bra Skip
Right:
    jsr $c200
Skip:
    ldx.b $12
    lda.b $16
    sta.b $10
    inx
.IFDEF Suffix
    cpx.w #17
    bcs Done
    jmp Next
.ELSE
    cpx.w #8
    bcc Next
.ENDIF
Done:
    jmp $c300
.ENDIF
