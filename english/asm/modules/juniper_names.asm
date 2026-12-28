; Trial hook at the final English keyboard fallback in bank 45.
; $78 is one past the current name byte. Punctuation can be drawn in
; more than one block. Only the *last* input byte may change the caller.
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
.ORG $5000
    lda.b $77
    and.w #$00ff
    cmp.w #1
    bne Other
    lda.w $d51b
    cmp.w #$0852
    bne Other
    lda.w $d51f
    and.w #$00ff
    cmp.w #$0042
    bne Other
    lda.w $d520
    cmp.w #$0d9a
    bne Other
    lda.w $d51d
    cmp.w #$0005
    beq Comma
    cmp.w #$04f7
    beq Comma
    cmp.w #$0bdd
    beq Request
    ldx.w #$0186
    cmp.w #$0150
    beq Alternate
    ldx.w #$07af
    cmp.w #$0798
    beq Alternate
Other:
    jml $ef87c0
Request:
    lda.b $78
    cmp.b $7b
    bne Period
    inc.w $d51d
Period:
    lda.w #$0010
    jml $c6a287
Alternate:
    lda.b $78
    cmp.b $7b
    bne Comma
    stx.w $d51d
Comma:
    lda.w #$001c
    jml $c6a287

; Original pen origin is at the second 16-pixel cell following Guard.
; The last visible d pixel is column 30. A start at 35 gives 5 blank px.
.ORG $5080
    sta.b $93
    lda.w $d51b
    cmp.w #$0853
    bne Done
    lda.b $77
    and.w #$00ff
    cmp.w #2
    bne Done
    lda.w $d524
    and.w #$00ff
    cmp.w #$0042
    bne Done
    lda.w $d525
    cmp.w #$34d0
    bne Done
    lda.w $d522
    cmp.w #$3105
    bne Done
    lda.b $93
    clc
    adc.w #3
    sta.b $93
Done:
    ldx.w #62
    .ifdef Align
    ; Keep the observed clock and map transition on the Luna replay.
    nop
    nop
    nop
    .endif
    rtl
