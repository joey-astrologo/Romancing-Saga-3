; Keep both name lookups. Count has two double-byte glyphs, Leonid has five.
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
.IFNDEF LastCell
    .DEFINE LastCell $EF822F
    .DEFINE CellOffset $5022
.ENDIF
.ORG $c700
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
    cmp.w #CountAddr
    beq Count
    cmp.w #LeonidAddr
    beq Leonid
    cmp.w #Actor
    bne Fallback
    ; Share the greeting's default-name punctuation and edited-name path.
    jml $e1587b
Fallback:
    sep #$20
    lda.w $d51f
    jml $ed9b80
Count:
    lda.b $7b
    cmp.w #$d571
    bne Fallback
    lda.w $d56d
    cmp.w #$1823
    bne Fallback
    lda.w $d56f
    cmp.w #$6621
    bne Fallback
    lda.b $78
    cmp.w #$d56f
    beq First
    cmp.w #$d571
    bne Fallback
    lda.w #1
    bra Copy
First:
    lda.w #0
    bra Copy
Leonid:
    lda.b $7b
    cmp.w #$d572
    bne Fallback
    lda.w $d56d
    cmp.w #$86ab
    bne Fallback
    lda.w $d56f
    cmp.w #$e597
    bne Fallback
    lda.w $d570
    cmp.w #$d9e5
    bne Fallback
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #5
    bcs Fallback
    clc
    adc.w #2
Copy:
    ; Blocks 0–5 are at EF:D251 and block 6 at LastCell.
    ldx.w #0
    cmp.w #6
    beq Last
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #CellOffset
    tax
Last:
    ldy.w #0
Next:
    lda.l LastCell,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Next
    jml $fa5cac
