; Bank 55. Keep the original text marker count and lookup returns.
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
.ORG 0
; The original unsigned comparison and branch have the same duration
; for all earlier events. The pen is already stored at $93.
Origin:
    cmp.w #$0852
    beq Request
    cmp.w #$0853
    bne Done
    lda.b $77
    and.w #$ff
    jml $45508f
Request:
    jsr IsCouncil
    bcc Done
    lda.w $d51d
    cmp.w #$061f
    beq Local
    cmp.w #$04f7
    beq Local
    cmp.w #$0bdd
    bne Done
    dec.b $93
Done:
    jml $4550b7

; Replace only the original prologue's JSL return. Preserve the
; interpreter's own JSR return and its normal unused-block path.
Local:
    lda.b $78
    cmp.b $7b
    bne Clone
    lda.w $d51d
    ora.w #$8000
    sta.w $d51d
Clone:
    pla
    sep #$20
    pla
    rep #$20
    ldx.w #62
    jml $55a26f
IsCouncil:
    lda.b $77
    and.w #$ff
    cmp.w #1
    bne Other
    lda.w $d51f
    and.w #$ff
    cmp.w #$42
    bne Other
    lda.w $d520
    cmp.w #$0d9a
    bne Other
    lda.w $d51b
    cmp.w #$0852
    beq Yes
Other:
    clc
    rts
Yes:
    sec
    rts

.ORG $0100
; For a partial final name block, OR in the first pixels of the suffix.
; The comma when present has already advanced the pen.
Tail:
    lda.b $93
    cmp.w #16
    bcs Resume
    jsr IsCouncil
    bcc Resume
    ldx.w #$1000
    lda.w $d51d
    and.w #$7fff
    cmp.w #$061f
    beq Join
    cmp.w #$04f7
    bne Resume
    ldx.w #$3000
Join:
    lda.b $93
    xba
    asl a
    sta.b $96
    txa
    clc
    adc.b $96
    tax
    ldy.w #0
Merge:
    lda.l $550000,x
    ora.w $d33f,y
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Merge
Resume:
    jml $fa5cac

.ORG $0200
; Only the two stretches of bank 42 Latin markers below follow names.
Suffix:
    lda.w $d51b
    cmp.w #$0852
    bne Miss
    lda.b $78
    cmp.w #$84fb
    bcc Miss
    cmp.w #$863b
    bcs Miss
    and.w #$7fff
    tax
    lda.l $550400,x
    and.w #255
    beq Miss
    lda.w $f000
    and.w #255
    cmp.w #6
    beq Custom
Miss:
    jml $41583b
Custom:
    stz.b $96
    ldy.w #0
Widths:
    lda.w $f300,y
    and.w #255
    cmp.w #$50
    beq Measured
    tax
    lda.l $c52d00,x
    and.w #255
    tax
    lda.l $fa5a80,x
    and.w #255
    clc
    adc.b $96
    sta.b $96
    iny
    cpy.w #8
    bne Widths
Measured:
    lda.b $78
    and.w #$7fff
    tax
    lda.b $96
    cpx.w #$0620
    bcs Escort
    clc
    adc.w #3
    and.w #15
    xba
    asl a
    clc
    adc.w #$3000
    bra Index
Escort:
    and.w #15
    xba
    asl a
    clc
    adc.w #$1000
Index:
    sta.b $96
    lda.l $550400,x
    and.w #255
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b $96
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
Advance:
    lda.b [$78]
    and.w #255
    cmp.w #128
    bcc End
    inc.b $78
    bra Advance
End:
    lda.b $78
    cmp.w #$8511
    beq Back
    cmp.w #$863b
    bne Flush
Back:
    and.w #$7fff
    sta.b $78
Flush:
    jml $fa5cac
