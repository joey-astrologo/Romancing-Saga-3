; Upper target only. Index the parallel 8-byte descriptors with FD's
; original pointer. Other banks and existing panels use the old reader.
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
.ORG $1e00
Measure:
    jsl $feb585
    phx
    pha
    lda.b $ac
    cmp.b #$fd
    bne Old
    ldx.b $aa
    cpx.w #$0a80
    bcc Old
    cpx.w #$1480
    bcs Old
    txa
    and.b #7
    bne Old
    lda.l $760980,x
    beq Old
    pla
    lda.l $760980,x
    plx
    rtl
Old:
    pla
    plx
    rtl

.ORG $1e40
Draw:
    php
    pha
    phy
    cmp.b #$fd
    bne Native
    cpx.w #$0a80
    bcc Native
    cpx.w #$1480
    bcs Native
    txa
    and.b #7
    bne Native
    lda.b $1d
    and.b #9
    bne Native
    ldy.b $7e
    cpy.w #$0105
    bne Native
    lda.l $760980,x
    beq Native
    cmp.b $80
    bne Native
    rep #$30
    pha
    phb
    phx
    lda.l $760984,x
    pha
    lda.l $760986,x
    and.w #255
    pha
    pha
    lda.l $760982,x
    tax
    pla
    ldy.w #$8440
    .db $54,$7e,$7b
    pla
    plx
    ldy.w #$8640
    .db $54,$7e,$7b
    plx
    plb
    pla
    sep #$20
    ply
    pla
    plp
    clc
    rtl
Native:
    ply
    pla
    plp
    jml $ea4d80

; C2:C972. Use the native monster-relative placement with a length
; chosen for the lower 14-pixel grid. Keep the original width for the
; previously fitted Faye and palace Ogre panels until the origin is known.
.ORG $1f00
LowerMeasure:
    jsl $feb585
    phx
    pha
    lda.b $ac
    cmp.b #$fd
    bne Keep
    ldx.b $aa
    cpx.w #$0a80
    bcc Keep
    cpx.w #$1480
    bcs Keep
    txa
    and.b #7
    bne Keep
    cpx.w #$0b78
    beq Keep
    cpx.w #$1200
    beq Keep
    lda.l $760981,x
    beq Keep
    pla
    lda.l $760981,x
    dec a
    plx
    rtl
Keep:
    pla
    plx
    rtl

; Clamp the right edge before drawing the native frame. Restore the
; wider cell count on other occurrences of the Ogre and the fairy.
.ORG $1f60
LowerFrame:
    php
    pha
    phx
    cmp.b #$fd
    bne Frame
    cpx.w #$0a80
    bcc Frame
    cpx.w #$1480
    bcs Frame
    txa
    and.b #7
    bne Frame
    lda.l $760981,x
    beq Frame
    cpx.w #$0b78
    bne CheckFaye
    ldx.b $7a
    cpx.w #$1307
    bne OtherOrigin
    ldx.b $9e
    cpx.w #$1597
    beq Frame
    bra OtherOrigin
CheckFaye:
    cpx.w #$1200
    bne Limit
    ldx.b $7a
    cpx.w #$190b
    bne OtherOrigin
    ldx.b $9e
    cpx.w #$15a6
    beq Frame
OtherOrigin:
    ldx.b $aa
    lda.l $760981,x
    sta.b $80
    jsl $fec1ff
Limit:
    lda.b $7a
    lsr a
    clc
    adc.b $80
    cmp.b #19
    bcc Frame
    lda.b #18
    sec
    sbc.b $80
    asl a
    sta.b $7a
Frame:
    plx
    pla
    plp
    jml $fea4d0

.ORG $2000
LowerDraw:
    php
    pha
    phy
    cmp.b #$fd
    bne Other
    cpx.w #$0a80
    bcc Other
    cpx.w #$1480
    bcs Other
    txa
    and.b #7
    bne Other
    lda.l $760981,x
    beq Other
    cmp.b $80
    bne Other
    lda.b $7f
    cmp.b #26
    bcs Other
    lda.b $7e
    cmp.b #2
    bcc Other
    cmp.b #34
    bcs Other
    cpx.w #$0b80
    bne Compute
    ldy.b $7e
    cpy.w #$120c
    bne Compute
    ldy.b $9e
    cpy.w #$1597
    beq Other
    bra Compute
Other:
    ply
    pla
    plp
    jml $fffb04
Compute:
    rep #$30
    pha
    phb
    phx
    ; The interior starts at 14*floor(column/2)-6 pixels.
    lda.b $7e
    and.w #$00fe
    pha
    asl a
    asl a
    asl a
    sec
    sbc.b 1,s
    ply
    pha
    lda.l $760987,x
    and.w #$00ff
    clc
    adc.b 1,s
    ply
    and.w #$00f8
    asl a
    pha
    lda.b $7e
    and.w #$ff00
    asl a
    clc
    adc.b 1,s
    ply
    clc
    adc.w #$8200
    tay
    lda.l $760984,x
    pha
    lda.l $760986,x
    and.w #255
    pha
    pha
    lda.l $760982,x
    tax
    pla
    .db $54,$7e,$7b
    pla
    plx
    pha
    tya
    sec
    sbc.b 1,s
    clc
    adc.w #511
    tay
    pla
    .db $54,$7e,$7b
    plx
    plb
    pla
    sep #$20
    ply
    pla
    plp
    clc
    rtl
