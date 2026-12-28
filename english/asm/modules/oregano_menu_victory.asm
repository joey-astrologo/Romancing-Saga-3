; Private trial for mass-combat victory 43. Bank $69, DBR=$7F, glyph reader DP=$0400.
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
.ORG $a100
; Called only during the name expansion inside battle 43.
    lda.w $c95b
    cmp.w #$c6c9
    bne Stock
    lda.w $c959
    and.w #$ff
    cmp.w #$fd
    bne Stock
    lda.l $00034a
    and.w #$ff
    cmp.w #32
    bne Other
    bit.w #0
    bit.w #0
    bra Leader
Other:
    cmp.w #42
    bne Stock
    bit.w #0
Leader:
    lda.b $00
    lda.l $7ef300
    cmp.w #$a99b
    bne Stock
    lda.l $7ef302
    cmp.w #$d9e5
    bne Stock
    lda.l $7ef304
    cmp.w #$5050
    bne Stock
    cmp.l $7ef306
    bne Stock
    lda.w #$a500
    sta.w $c95b
    sep #$20
    lda.b #$69
    sta.w $c959
    rep #$20
    sec
    rts
Stock:
    clc
    rts

.ORG $a200
; Only token $38 of the English alternate message. The original six
; blocks in this notice advance by 14 pixels.
    lda.w $c95b
    cmp.w #$a525
    beq Notice
    lda.w $0085
    asl a
    tax
    lda.l $68a800,x
    tay
    sty.b $0c
    lda.w #$ec00
    sta.b $08
    stz.b $07
    ldx.w #2
Loop:
    dex
    bne Loop
    jml $c30fad
Notice:
    lda.l $0003d6
    asl a
    tax
    lda.l $690a00,x
    jmp Place

.ORG $a300
; A16 is bank / high byte minus $FD52. Native 658-clock branch.
    cmp.w #$6c53
    beq Script
    cmp.w #$81a1
    bne Fallback
Name:
    lda.w $c95b
    cmp.w #$a500
    beq Active
    ; Coarse gate for the standard leader and the two orders.
    lda.l $7ef300
    eor.l $00034a
    and.w #$00f5
    cmp.w #$00b1
    beq Enter
    lda.w $0085
    asl a
    tax
    lda.l $68a800,x
    tay
    sty.b $0c
    lda.w #$ec00
    sta.b $08
    stz.b $07
    bit.w #0
    jml $c30fad
Fallback:
    lda.w $0085
    asl a
    tax
    lda.l $68a800,x
    tay
    sty.b $0c
    lda.w #$ec00
    sta.b $08
    stz.b $07
    ldx.w #5
Next:
    dex
    bne Next
    bit.w #0
    bra P2
P2:
    nop
    jml $c30fad
Enter:
    jsr $a100
    bcc Fallback
Active:
    lda.l $0003d6
    and.w #$ff
    asl a
    asl a
    asl a
    asl a
    adc.w #$a8f0
    bra Place
Script:
    lda.l $0003d6
    and.w #$ff
    asl a
    tax
    lda.l $69a700,x
    beq Restore
    ldx.w #3
Compensate:
    dex
    bne Compensate
    bit.w #0
Q1:
    nop
Q2:
Place:
    tay
    sty.b $0c
    lda.w #$6900
    sta.b $08
    stz.b $07
    jml $c30fad

Restore:
    ldy.w #$ad10
    lda.w #$c6fc
    sta.l $0003d6
    lda.w #$fdc6
    sta.l $0003d7
    sty.b $0c
    lda.w #$6900
    sta.b $08
    stz.b $07
    jml $c30fad
