; Same eight-byte comparison for party, file and confirmation names.
; X is eight bytes past the matched actor. Use the roster's 1bpp masks.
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
.ORG $3b40
    txa
    dec a
    and.w #$38
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.b $0a
    lda.b $0a
    clc
    adc.w #248
    sta.b $12
Copy:
    lda.l $fffc00,x
    and.w #255
    sta.w $2b28,y
    inx
    iny
    iny
    cpy.b $12
    bcc Copy
    tya
    clc
    adc.w #264
    sta.b $06
    lda.w #0
Pad:
    sta.w $2b28,y
    iny
    iny
    sta.w $2b28,y
    iny
    iny
    sta.w $2b28,y
    iny
    iny
    sta.w $2b28,y
    iny
    iny
    cpy.b $06
    bcc Pad
    bit.b $06
    bit.b $06
    nop
    ldx.w #49
Delay:
    dex
    bne Delay
    rtl

; The save-file palette queue at $3DDE uses $FF as the empty marker.
; Construct its count, colors and terminator before publishing byte zero.
; Only the zero-offset call at C5:CEF0 uses this version of C5:E15D.
.ORG $3ba0
SlotPalette:
    stz.b $0f
    php
    ldx.w #$8000
    stx.b $7e
    lda.b #$ec
    sta.b $80
    rep #$20
    lda.b $06
    and.w #255
    asl a
    asl a
    tax
    lda.l $f9a003,x
    and.w #255
    xba
    lsr a
    lsr a
    lsr a
    tay
    sep #$20
    ldx.w #1
    lda.b #16
    sta.w $3dde,x
    inx
Colors:
    lda.b [$7e],y
    sta.w $3dde,x
    inx
    iny
    lda.b [$7e],y
    sta.w $3dde,x
    inx
    iny
    cpx.w #34
    bne Colors
    lda.b #$ff
    sta.w $3dde,x
    lda.b $0a
    sta.w $3dde
    lda.b #$ff
    plp
    rtl
