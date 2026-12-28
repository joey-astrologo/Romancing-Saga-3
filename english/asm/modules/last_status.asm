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
.ORG $d400
; A16, X/Y16, DB 7E. Extend the treasure reader's terminal miss.
; Limit FD to the actual template bytes, including the script end check.
    lda.b $7a
    and.w #$ff
    cmp.w #$62
    bne Reject
    ldx.w #144
Scan:
    lda.b $7b
    cmp.l $49d600,x
    beq Bounds
    txa
    sec
    sbc.w #8
    tax
    bpl Scan
Reject:
    lda.w #$007d
    jml $67a2a2
Bounds:
    lda.b $78
    cmp.l $49d602,x
    bcc Reject
    cmp.l $49d604,x
    bcc Inside
    bne Reject
Inside:
    cpx.w #112
    bcc Number
    lda.l $49d606,x
    tax
    lda.w $f000,x
    and.w #$ff
    cmp.w #42
    bcs Finished
    asl a
    tax
    lda.l $49d700,x
    pha
    tya
    clc
    adc.b $01,s
    tax
    pla
    lda.l $490000,x
    and.w #$ff
    cmp.w #$ff
    beq Finished
    iny
    dec.b $78
    jml $67a2a2
Finished:
    jml $67a282
Number:
    ; B1E fills a word. Its thirteen siblings only refresh the low byte.
    lda.w $ef00
    cpx.w #0
    beq Value
    and.w #$ff
Value:
    cpy.w #8
    bne Ready
    pha
    cmp.w #10000
    bcs Pad
    iny
    cmp.w #1000
    bcs Pad
    iny
    cmp.w #100
    bcs Pad
    iny
    cmp.w #10
    bcs Pad
    iny
Pad:
    lda.b $93
    clc
    adc.l $49d606,x
    sta.b $93
    tya
    sec
    sbc.w #8
    asl a
    tax
    lda.b $93
    sec
    sbc.l $49d500,x
    sta.b $93
    pla
Ready:
    ; Continue with the existing decimal routine just after its EF01 load.
    jml $75f648
.ORG $d500
    .dw 35,28,21,14,7
