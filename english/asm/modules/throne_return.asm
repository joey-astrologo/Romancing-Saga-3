; Enter the original fallback for WRAM names outside bank 53.
; The full name in D56D must still match the live game lookup.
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
.ORG $6000
    lda.w $d51f
    cmp.b #$55
    bne Native
    rep #$20
    jsr Lookup
    bcc Miss
    lda.b $7b
    cmp.l $556204,x
    bne Miss
    lda.w $d56d
    cmp.l $556206,x
    bne Miss
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $556208,x
    bne Miss
    lda.b $78
    cmp.b $7b
    bcc Index
    bne Miss
    cpx.w #48
    bne Index
    inc.w $d51d
    inc.w $d51d
Index:
    sec
    sbc.w #$d56e
    bcc Miss
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $556202,x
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
    jml $fa5cac
Miss:
    sep #$20
Native:
    jml $fa5b90

.ORG $6080
Lookup:
    lda.w $d51b
    cmp.w #$0b59
    bne Bad
    lda.w $d520
    cmp.w #Limit
    bne Bad
    ldx.w #0
Next:
    lda.w $d51d
    cmp.l $556200,x
    beq Found
    txa
    clc
    adc.w #12
    tax
    cpx.w #Bytes
    bcc Next
Bad:
    clc
    rts
Found:
    sec
    rts

; Keyboard fallback. The player has already been identified by the
; English keyboard reader. Skip the default name's last period fragment.
.ORG $6100
    lda.b $77
    and.w #$ff
    cmp.w #1
    bne Other
    lda.w $d51f
    and.w #$ff
    cmp.w #$55
    bne Other
    jsr Lookup
    bcc Other
    lda.l $55620a,x
    cmp.w #$10
    bne Punct
    lda.b $78
    cmp.b $7b
    bne Period
    cpx.w #60
    beq Tail
    cmp.w #$d56e
    beq Period
    inc.w $d51d
    inc.w $d51d
Tail:
    inc.w $d51d
    inc.w $d51d
    inc.w $d51d
Period:
    lda.w #$10
Punct:
    jml $c6a287
Other:
    jml $ef87c0

; The first 16 pixels of "and" have been emitted. Complete the d in
; the first name mask and use the exact six-pixel pen inside that cell.
.ORG $6180
    lda.w $d51f
    and.w #$ff
    cmp.w #$55
    bne Done
    lda.b $77
    and.w #$ff
    cmp.w #1
    bne Done
    jsr Lookup
    bcc Done
    cpx.w #60
    beq Final
    cpx.w #48
    bne Done
    lda.b $93
    clc
    adc.w #6
    sta.b $93
    lda.b $78
    cmp.w #$d56e
    bne Done
    ldx.w #62
Fill:
    lda.l $556740,x
    sta.w $d33f,x
    dex
    dex
    bpl Fill
Done:
    rtl
Final:
    lda.w #$fff6
    sta.b $93
    rtl
