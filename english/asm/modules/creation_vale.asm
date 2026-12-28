; High-resolution opening roster. A16, source pointer at $75. Native
; menu reads the two 8-cell rows from $2b28 and $2d28 as before.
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
.ORG $fa03
Name:
    phx
    phy
    lda.b $47
    and.w #255
    xba
    lsr a
    tax
    ldy.w #0
CopyName:
    lda.l $fffc00,x
    and.w #255
    sta.w $2b28,y
    iny
    iny
    inx
    cpy.w #$0100
    bne CopyName
    lda.w #0
PadName:
    sta.w $2b28,y
    iny
    iny
    cpy.w #$0200
    bcc PadName
    sty.b $06
    ply
    plx
    rtl
.ORG $fa40
Title:
    sta.b $0a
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
    ldx.w #$0200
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
PadTitle:
    stz.w $2b28,x
    inx
    inx
    cpx.w #$0400
    bcc PadTitle
    stx.b $06
    ; Match the original input timing on both roster pages.
    lda.w $3d83
    and.w #1
    asl a
    tax
    lda.l $fffb00,x
    tax
Wait:
    dex
    bne Wait
    pla
    sta.b $75
    ply
    plx
    rtl
