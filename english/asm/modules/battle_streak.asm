; Zweig, C2:D043. Reuse the event renderer in the same bank.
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
.ORG $a820
Fighter:
    php
    rep #$20
    pha
    lda.w #$0600
    bra Start
Score:
    php
    rep #$20
    pha
    lda.w #$0a00
Start:
    phx
    phy
    phb
    pei ($62)
    pei ($64)
    pei ($66)
    pei ($68)
    pei ($6e)
    sta.b $6e
    stz.b $68
    sep #$20
    lda.b #$7e
    pha
    plb
    rep #$20
    lda.b $6e
    cmp.w #$0600
    bne Result
    lda.b $aa
    cmp.w #$f300
    bne Roster
    lda.w $f300
    and.w #255
    cmp.w #$e6
    bcc Roster
    ldx.w #0
Typed:
    lda.w $f300,x
    and.w #255
    cmp.w #$50
    bne Character
    lda.b $68
    clc
    adc.w #4
    sta.b $68
    bra Advance
Character:
    phx
    tax
    lda.l $c52d00,x
    and.w #255
    plx
    jsr $bb0f
Advance:
    inx
    cpx.w #8
    bcc Typed
    bra Done
Roster:
    lda.w $2280
    and.w #255
    cmp.w #96
    bcc Found
    lda.w #52
Found:
    asl a
    tax
    lda.l $60a900,x
    bra Print
Result:
    lda.b $65
    and.w #255
    cmp.w #27
    beq All
    lda.w $1452
    and.w #255
    ; The native result has one decimal digit.
Digit:
    cmp.w #10
    bcc Count
    sbc.w #10
    bra Digit
All:
    lda.w #10
Count:
    asl a
    tax
    lda.l $60a9c0,x
Print:
    tax
Next:
    lda.l $600000,x
    and.w #255
    cmp.w #255
    beq Done
    jsr $bb0f
    inx
    bra Next
Done:
    pla
    sta.b $6e
    pla
    sta.b $68
    pla
    sta.b $66
    pla
    sta.b $64
    pla
    sta.b $62
    plb
    ply
    plx
    pla
    plp
    rtl
