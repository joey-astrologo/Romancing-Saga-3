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

.ORG $de20
Gold:
    php
    rep #$20
    pha
    lda.b $aa
    cmp.w #$9aa4
    bne Original
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Original
    lda.b $1a
    beq Original
    cmp.b #6
    bcs Original
    clc
    adc.b #10
    cmp.b $80
    bne Original
    lda.b $1a
    asl a
    clc
    adc.b #5
    cmp.b $7e
    bne Original
    lda.b $7f
    cmp.b #4
    beq Digits
Original:
    rep #$20
    pla
    plp
    jml $feaada
; Keep the native amount formatter, preserving its input and side effects.
; Spend the remaining draw budget on the Bold digits.
Digits:
    rep #$20
    phx
    phy
    sep #$20
    lda.b $1e
    pha
    and.b #$ef
    sta.b $1e
    lda.b $4b
    pha
    ; Ending on a glyph boundary matters. Ten source bytes are eight
    ; complete glyphs and keep each of the five widths on its old frame.
    lda.b #10
    sta.b $4b
    jsl $feaada
    pla
    sta.b $4b
    pla
    sta.b $1e
    rep #$20
    phb
    pea $7e7e
    plb
    plb
    lda.b $1a
    and.w #$ff
    tax
    lda.l $efdeef,x
    and.w #$ff
    tay
    ldx.w #$8a40
    lda.w #$5500
Clear:
    sta.w $0000,x
    sta.w $0200,x
    inx
    inx
    eor.w #$ff00
    dey
    bne Clear
    jsl $fff761
    ; One 8px tile per digit, with one pixel shared at each boundary.
    lda.b $1a
    and.w #$ff
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$8a40
    tay
    ldx.w #$a660
    lda.w #159
    .db $54,$7e,$d6
    tya
    clc
    adc.w #$0160
    tay
    ldx.w #$ef5f
    lda.w #159
    .db $54,$7e,$fe
    plb
    jml $ef952d
.ORG $def0
; Number of 16-bit checker rows from $8A40 to the right border.
    .db 160,176,192,200,216
.ORG $df00
; FF:F761. March digits from the units place towards the left.
; Reserve eight scratch bytes on the stack as a private direct page.
    lda.b $1a
    and.w #$ff
    tax
    phd
    tsc
    sec
    sbc.w #8
    tcs
    tcd
    ; $01 = shift, $03 = number of digits left, $05 = rows, $07 = mask.
    stz.b $01
    stx.b $03
Next:
    dec.b $03
    lda.b $03
.IFNDEF RightAligned
    tax
.ENDIF
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$8a40
    tay
.IFDEF RightAligned
    ; $01 counts places from the units digit, which always lives at
    ; $7E:09D8. The original pointer has already been reused for text.
    lda.w #$09d8
    sec
    sbc.b $01
    tax
    sep #$20
    lda.w $0000,x
.ELSE
    sep #$20
    lda.l $7e09d7,x
.ENDIF
    rep #$20
    and.w #$ff
    tax
    lda.l $fff7e1,x
    and.w #$ff
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w #8
    sta.b $05
    jsl $fd6174
    tya
    clc
    adc.w #$1f0
    tay
    lda.w #8
    sta.b $05
    jsl $fd6174
    inc.b $01
    lda.b $03
    bne Next
    tsc
    clc
    adc.w #8
    tcs
    pld
    rtl
.ORG $df80
; The shared alphabet stores 0, 2, 1, then 3 through 9.
    .db 0,2,1,3,4,5,6,7,8,9
.ORG $dfa0
; FD:6174. Shift an outlined dialogue glyph across a pair of adjacent tiles.
Row:
    lda.l $eddb00,x
    sta.b $07
    lda.l $eddb02,x
    phx
    ldx.b $01
    beq Ready
Shift:
    lsr.b $07
    lsr a
    dex
    bne Shift
Ready:
    ; Merge the high byte into this tile and spill the low byte into
    ; the next tile. Plane 0 carries the union of ink and outline.
    ; Set plane 1 on the outline, then clear it under the new white ink.
    plx
    pha
    sep #$20
    lda.b $08
    ora.w $0000,y
    sta.w $0000,y
    lda.b $08
    ora.w $0001,y
    eor 2,s
    sta.w $0001,y
    lda.b $07
    ora.w $0010,y
    sta.w $0010,y
    lda.b $07
    ora.w $0011,y
    eor 1,s
    sta.w $0011,y
    rep #$20
    pla
    inx
    inx
    inx
    inx
    iny
    iny
    dec.b $05
    bne Row
    rtl
