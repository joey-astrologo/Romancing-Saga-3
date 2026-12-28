; First-depth, ED:852 only. The Japanese lookup fills the normal WRAM buffer.
; The cursor points past the decoded glyph, including any lead byte.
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
.ORG $c580
    cmp.b #$ed
    beq Camp
    jml $fa5b90
Camp:
    rep #$20
    lda.w $d51b
    cmp.w #$0852
    bne Fallback
    lda.w $d520
    cmp.w #$6a92
    bne Fallback
    lda.w $d51d
    cmp.w #BrotherAddr
    beq Brother
    cmp.w #GodwinAddr
    beq Godwin
    cmp.w #BaronAddr
    beq Baron
Fallback:
    sep #$20
    lda.w $d51f
    jml $ed9a00
Brother:
    lda.b $7b
    cmp.w #$d571
    bne Fallback
    lda.w $d56d
    cmp.w #$2155
    bne Fallback
    lda.w $d56f
    cmp.w #$ed29
    bne Fallback
    lda.b $78
    cmp.w #$d56e
    beq First
    sec
    sbc.w #$d56f
    beq Fallback
    cmp.w #3
    bcs Fallback
    bra Copy
First:
    lda.w #0
    bra Copy
Godwin:
    lda.b $7b
    cmp.w #$d572
    bne Fallback
    lda.w $d56d
    cmp.w #$d9cf
    bne Fallback
    lda.w $d56f
    cmp.w #$b084
    bne Fallback
    lda.w $d570
    cmp.w #$aeb0
    bne Fallback
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #5
    bcs Fallback
    clc
    adc.w #3
    bra Copy
Baron:
    ; The title masks are in the second allocation. From ED:9E00,
    ; indices 162 and 163 address ED:C680 and ED:C6C0 respectively.
    lda.b $7b
    cmp.w #$d571
    bne Invalid
    lda.w $d56d
    cmp.w #$1621
    bne Invalid
    lda.w $d56f
    cmp.w #$6621
    bne Invalid
    lda.b $78
    cmp.w #$d56f
    beq BaronFirst
    cmp.w #$d571
    bne Invalid
    lda.w #163
    bra Copy
BaronFirst:
    lda.w #162
    bra Copy
Invalid:
    jmp Fallback
Copy:
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Next:
    lda.l $ed9e00,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Next
    jml $fa5cac
