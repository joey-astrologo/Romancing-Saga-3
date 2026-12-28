; 54:2111 branches here (via 54:2180) after excluding both Sinon limits.
; The pre-existing first-level WRAM reader already verified parent bank 53.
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
.ORG $2C00
    cmp.w #Limit
    bne Fallback
    lda.w $d51d
    cmp.w #NameEnd
    bne Fallback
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
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Copy:
    lda.l $532e00,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
Fallback:
    jml $54212a
; Preserve the existing non-Sinon no-op except at the post-victory
; speaker command. The original $4B handler increments the cursor and
; reads its argument, then advances normally. Keep the same dispatch.
.ORG $2D00
    cmp.b #$fc
    bne Stock
    rep #$20
    lda.b $78
    cmp.w #$3107
    bne Other
    lda.b $7b
    cmp.w #$31d8
    bne Other
    lda.w $d51b
    cmp.w #$0b40
    bne Other
    sep #$20
    lda.b $77
    bne Stock
    lda.b #$53
    sta.b $7a
    rep #$20
    lda.w #$2800
    sta.b $78
    lda.w #Limit
    sta.b $7b
    ldx.w #$0056
    sep #$20
    jml $c02095
Other:
    sep #$20
Stock:
    jml $c01c8c
