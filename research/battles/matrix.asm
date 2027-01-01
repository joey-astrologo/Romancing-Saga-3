; Disposable test cartridge only. Run the actual learned-bit readers and
; writers, then all 256 enemy rows through the linked interception gate.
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
.ORG $1800
Matrix:
    ldy.w #0
Learn:
    stz.w $F52A
    stz.w $F52B
    tyx
    lda.l $540000+Variants,x
    sta.b $42
    jsl.l $C2A9DB
    ldx.w #0
Lookup:
    phx
    lda.l $540000+Variants,x
    sta.b $42
    jsl.l $C2A9DF
    beq Locked
    lda.b #$01
    bra Learned
Locked:
    lda.b #$00
Learned:
    plx
    inx
    cpx.w #5
    bne Lookup
    iny
    cpy.w #5
    bne Learn

    ldx.w #$1597
    stx.b $9E
    ldx.w #$1681
    stx.b $A0
    lda.b #$80
    sta.w $1597
    stz.w $159C
    lda.b #$04
    sta.b $20
    lda.b #$8B
    sta.w $158D
    lda.b #$51
    sta.w $1590
    lda.b #$FE
    sta.b $B2
    ldx.w #$1D00
    stx.b $B0
    stz.w $159F
Row:
    lda.b #$FF
    sta.w $1596
    stz.w $1682
    jsl.l $541210
Observed:
    rep #$20
    lda.b $B0
    clc
    adc.w #16
    sta.b $B0
    sep #$20
    inc.w $159F
    bne Row
    ; Negative controls using Shadow Bolt.
    ldx.w #$29D0
    stx.b $B0
    lda.b #$CD
    sta.w $159F
    lda.b #$80
    sta.w $159C
    jsr Reject
    stz.w $159C
    stz.w $1597
    jsr Reject
    lda.b #$80
    sta.w $1597
    lda.b #$05
    sta.b $20
    jsr Reject
    lda.b #$04
    sta.b $20
    inc.b $B2
    jsr Reject
    dec.b $B2
    dec.w $1590
    jsr Reject
    inc.w $1590
    stz.w $158D
    jsr Reject
    stz.b $20
    ; No input beyond this point. Yield to the first menu.
    ldx.w #$14ED
    stx.b $A2
    rtl
Reject:
    lda.b #$FF
    sta.w $1596
    stz.w $1682
    jsl.l $541210
Negative:
    rts
Variants:
    .db $23,$45,$4B,$29,$47
