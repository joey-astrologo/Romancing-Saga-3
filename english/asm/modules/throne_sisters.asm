; Called only after the B59 bank, limit and name-table checks.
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
.ORG $6d00
; A matched default name never needs the short keyboard continuation.
    cpx.w #48
    beq Skip
    cpx.w #108
    bcc Resume
Skip:
    jml $556039
Resume:
    jml $55603f

.ORG $6d20
; Only the final byte can advance the caller. One- and two-letter
; names may need a further cell for the last glyph or punctuation.
    cpx.w #108
    bcs New
    lda.l $55620a,x
    jml $55611e
New:
    lda.b $78
    cmp.b $7b
    bne Punct
    lda.l $556e96,x
    bmi End
    lda.b $7b
    cmp.w #$d570
    bcc Punct
End:
    lda.l $556e94,x
    sta.w $d51d
Punct:
    lda.l $55620a,x
    jml $c6a287

.ORG $6d60
; "Miss " and "Lady " occupy one whole and one partial cell.
; The second call continues from the preceding one or two input cells.
    cpx.w #108
    bcs Pen
    jml $556a00
Pen:
    lda.l $556e96,x
    bpl Place
    and.w #$7fff
    sec
    sbc.w #16
    ldy.b $7b
    cpy.w #$d56f
    bne Store
    sec
    sbc.w #16
Store:
    clc
    adc.b $93
    sta.b $93
    rtl
Place:
    clc
    adc.b $93
    sta.b $93
    lda.b $78
    cmp.w #$d56e
    bne Done
    lda.l $556e98,x
    tax
    ldy.w #0
Copy:
    lda.l $550000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
Done:
    rtl
