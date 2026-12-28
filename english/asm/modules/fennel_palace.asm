; Bank 53 on the upper miss after Sinon's end. A16 is the script byte
; address and $8D is the block marker minus $50. Reject unmarked bytes.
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
.ORG $a200
    cmp.w #$b900
    bcc Miss
    cmp.l $67a500
    bcs Miss
    sec
    sbc.w #$b900
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b $7a
    cmp.b #$53
    bne Pop
    lda.l $67a600,x
    rep #$20
    and.w #$00ff
    pha
    lda.b $78
    dec a
    and.w #7
    tax
    pla
    sep #$20
    and.l $edfe6c,x
    beq Pop
    plx
    lda.b [$78]
    cmp.b #$ff
    beq Variable
    rep #$20
    jml $fa5c1c
Pop:
    plx
Miss:
    sep #$20
    jml $fa5b10

; The selected 4F 5C path reads the edited player name between a static
; prefix and suffix. Each output block sees the same complete row template.
; $FE is the name and the first sub-$80 byte starts the next command.
Variable:
    rep #$20
    inc.b $78
    lda.b $8d
    asl a
    asl a
    asl a
    asl a
    eor.w #$ffff
    inc a
    sta.b $93
    ldx.w #62
Clear:
    stz.w $d33f,x
    dex
    dex
    bpl Clear
    ldy.w #8
Next:
    cpy.w #8
    bcs Script
    lda.w $f300,y
    and.w #$00ff
    cmp.w #$50
    beq EndName
    iny
    tax
    lda.l $c52d00,x
    and.w #$00ff
    bra Letter
EndName:
    ldy.w #8
Script:
    lda.b [$78]
    and.w #$00ff
    cmp.w #$80
    bcs Take
    jml $fa5cac
Take:
    inc.b $78
    cmp.w #$fe
    bne Glyph
    ldy.w #0
    bra Next
Glyph:
    and.w #$7f
Letter:
    tax
    lda.l $fa5a80,x
    and.w #$00ff
    sta.b $96
    clc
    adc.b $93
    bmi Skip
    lda.b $93
    bmi Ink
    cmp.w #16
    bcc Ink
    jmp Advance
Skip:
    sta.b $93
    bra Next
Ink:
    phy
    txa
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Row:
    lda.l $edd000,x
    sta.b $8d
    lda.l $edd002,x
    phx
    ldx.b $93
    bmi Left
    beq Placed
Right:
    lsr a
    lsr.b $8d
    dex
    bne Right
    bra Placed
Left:
    asl a
    asl.b $8d
    inx
    bne Left
Placed:
    plx
    sta.b $90
    sep #$20
    lda.b $8e
    ora.w $d33f,y
    sta.w $d33f,y
    lda.b $91
    ora.w $d340,y
    sta.w $d340,y
    lda.b $8d
    ora.w $d35f,y
    sta.w $d35f,y
    lda.b $90
    ora.w $d360,y
    sta.w $d360,y
    rep #$20
    inx
    inx
    inx
    inx
    iny
    iny
    cpy.w #32
    bne Row
    ply
Advance:
    lda.b $93
    clc
    adc.b $96
    sta.b $93
    jmp Next

; Native 4A names. The first-depth expansion and caller must both agree.
.ORG $a380
    lda.w $d51b
    cmp.w #$0842
    bne Old
    lda.w $d520
    cmp.l $67a500
    bne Old
    ldx.w #0
Find:
    lda.w $d51d
    cmp.l $67a510,x
    beq Found
    txa
    clc
    adc.w #10
    tax
    cmp.l $67a502
    bcc Find
Old:
    jml $54212a
Found:
    lda.b $7b
    cmp.l $67a514,x
    bne Old
    lda.w $d56d
    cmp.l $67a516,x
    bne Old
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $67a518,x
    bne Old
    lda.b $78
    cmp.b $7b
    beq Draw
    bcs Old
Draw:
    sec
    sbc.w #$d56e
    bcc Old
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $67a512,x
    tax
    ldy.w #0
Copy:
    lda.l $670000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
