; Only the field menu has installed the extra HP map. Header slots 6..7
; are padded by the Atlas expander on every refresh.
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
.ORG $0000
; E3:F83E. Called in place of the final sex draw on initial panel entry.
    jsl $fd9cb0
    lda.l $7ef016,x
    jml $ea4bbb
; E3:F84A. The field switch returns to C5:2E75. The shared creation
; renderer returns to E3:FA3B and retains its original numeric writer.
    lda 5,s
    cmp.w #$c52e
    beq Field
    jmp $f8ec
Field:
    lda.b $0e
    jsl $ea4bbb
    ; Queue the three HP cell pairs backwards so the sentinel is
    ; replaced last. Subsequent fields use the game's numeric writer.
    phx
    ldx.w #16
    stx.b $10
    dec.b $10
Packet:
    lda.l $e3f870,x
    sta.w $3fde,x
    dex
    dex
    bpl Packet
    plx
    rts
.ORG $0032
    .DB $d3,$48,$03,$24,$22,$26,$22,$18,$22,$1a,$22,$1c,$22,$1e,$22,$ff,$00,$00
.ORG $0044
; EA:4BBB. A16 HP. The expander has already cleared the full 128 bytes.
    phx
    phy
    cmp.w #1000
    bcc Range
    lda.w #999
Range:
    ldx.w #0
    cmp.w #100
    bcc Hundreds
    inx
    inx
    inx
LoopH:
    sbc.w #100
    inx
    inx
    inx
    cmp.w #100
    bcs LoopH
Hundreds:
    pha
    lda.l $cce9bc,x
    sta.b $38
    lda.l $cce9bd,x
    sta.b $39
    pla
    cpx.w #0
    beq Below
    ldx.w #3
Below:
    jml $e296be
.ORG $0089
; E2:96BE
    cmp.w #10
    bcc Tens
    ldx.w #3
LoopT:
    sbc.w #10
    inx
    inx
    inx
    cmp.w #10
    bcs LoopT
Tens:
; $38..$40 are transient scratch. Preserve the final word.
    pha
    lda.l $cce9bc,x
    sta.b $3b
    lda.l $cce9bd,x
    sta.b $3c
    pla
    sta.b $3e
    ldy.b $40
    phy
    asl a
    clc
    adc.b $3e
    tax
    lda.l $cce9bf,x
    sta.b $3e
    lda.l $cce9c0,x
    sta.b $3f
    ldx.w #6
    ldy.w #0
    sep #$20
    jml $f9afb9
.ORG $00cd
; F9:AFB9. Four 8-pixel columns, pitch ten. Only the first plane is inked.
Row:
    lda.b [$38],y
    sta.w $2ca8,x
    lda.b [$3b],y
    lsr a
    lsr a
    sta.w $2cb8,x
    lda.b [$3b],y
    .REPT 6
        asl a
    .ENDR
    sta.w $2ce8,x
    lda.b [$3e],y
    .REPT 4
        lsr a
    .ENDR
    ora.w $2ce8,x
    sta.w $2ce8,x
    lda.b [$3e],y
    .REPT 4
        asl a
    .ENDR
    sta.w $2cf8,x
    inx
    inx
    iny
    cpy.w #5
    bne Next
    ldx.w #32
Next:
    cpy.w #10
    bne Row
    rep #$20
    pla
    sta.b $40
    ply
    plx
    rtl
