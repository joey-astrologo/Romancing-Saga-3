; Setup graphics in 1 bpp. Keep the menu's own DMA queues and tilemap routines.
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
.ORG $e182
Title:
    phx
    phy
    lda.b $75
    pha
    sec
    sbc.w #$1c80
    tax
    lda.l $fd9e00,x
    sta.b $75
    lda.l $fd9e02,x
    sta.b $12
    ldx.w #0
    ldy.w #0
CopyTitle:
    lda.b [$75],y
    and.w #255
    sta.w $2b28,x
    inx
    inx
    iny
    cpy.b $12
    bcc CopyTitle
    lda.w #0
PadTitle:
    sta.w $2b28,x
    inx
    inx
    cpx.w #$0200
    bcc PadTitle
    pla
    sta.b $75
    lda.w $f000
    and.w #255
    xba
    lsr a
    tax
    ldy.w #$0200
CopyName:
    lda.l $fffc00,x
    and.w #255
    sta.w $2b28,y
    iny
    iny
    inx
    cpy.w #$0300
    bcc CopyName
    sty.b $06
    ply
    plx
    sep #$20
    rtl
.ORG $e200
Name:
    phx
    phy
    rep #$20
    lda.w $f000
    and.w #255
    asl a
    asl a
    asl a
    tax
    ldy.w #0
CompareName:
    lda.w $f300,y
    cmp.l $fd1480,x
    bne Custom
    inx
    inx
    iny
    iny
    cpy.w #8
    bcc CompareName
    ldy.w #$03ce
    sep #$20
    lda.b #4
    bra SetName
Custom:
    ldy.w #$03de
    sep #$20
    lda.w $3d89
SetName:
    sta.b $0c
    sty.b $0e
    ply
    plx
    rtl
.ORG $e250
StarPrompt:
    phx
    phy
    ldx.w #0
    ldy.w #0
StarHeading:
    lda.l $fddba0,x
    and.w #255
    sta.w $2b28,y
    iny
    iny
    inx
    cpx.w #704
    bcc StarHeading
    sty.b $06
    ply
    plx
    sep #$20
    rtl
.ORG $e280
WeaponPrompt:
    phx
    phy
    ldx.w #0
    ldy.w #0
WeaponHeading:
    lda.l $fdde60,x
    and.w #255
    sta.w $2b28,y
    iny
    iny
    inx
    cpx.w #320
    bcc WeaponHeading
    sty.b $06
    ply
    plx
    sep #$20
    rtl
.ORG $e2b0
Star:
    phx
    phy
    txa
    asl a
    tax
    lda.l $e6e3e0,x
    tax
    ldy.b $0a
    lda.w #448
    bra StarStart
.ORG $e2d0
Selected:
    phx
    phy
    lda.w $3d85
    and.w #255
    asl a
    tax
    lda.l $e6e3e0,x
    tax
    ldy.w #0
    stz.b $0a
    lda.w #192
StarStart:
    clc
    adc.b $0a
    sta.b $12
StarRow:
    lda.l $f999e8,x
    and.w #255
    sta.w $2b28,y
    iny
    iny
    inx
    cpy.b $12
    bcc StarRow
    sty.b $06
    ply
    plx
    sep #$20
    rtl
.ORG $e320
Weapon:
    phx
    phy
    txa
    xba
    lsr a
    tax
    ldy.b $0a
    tya
    clc
    adc.w #256
    sta.b $12
WeaponRow:
    lda.l $e6e888,x
    and.w #255
    sta.w $2b28,y
    iny
    iny
    inx
    cpy.b $12
    bcc WeaponRow
    sty.b $06
    lda.w $f300
    and.w #255
    cmp.w #$e6
    bcc Default
    lda.w #8
    bra Timing
Default:
    lda.w $f000
    and.w #255
Timing:
    tax
    lda.l $e6e3f0,x
    and.w #255
    tax
Wait:
    dex
    bne Wait
    ply
    plx
    sep #$20
    rtl
