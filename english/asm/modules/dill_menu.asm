; Spell vendor. C5:4B0B, 4B2C and 4E82 have the original queue address
; and length ready. Expand monochrome masks to the original 2bpp pairs.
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
.ORG $8200
Schools:
    phx
    phy
    rep #$20
    ldx.w #0
    bra Common
Controls:
    phx
    phy
    rep #$20
    ldx.w #$0240
Common:
    ldy.w #0
    jsr Copy
    ply
    plx
    sep #$20
    rtl

; After C5:51B4, A holds the normalized school index. $0E is used
; for the starting tile, with three 16px cells for each English name.
Header:
    asl a
    asl a
    sta.b $0e
    asl a
    clc
    adc.b $0e
    adc.w #$003e
    rtl

; Replace all 30 warning cells. The former school from $49 (0..5)
; selects the matching second row. Both choice labels stay in place.
Warning:
    phx
    phy
    ldx.w #$0480
    ldy.w #0
    jsr Copy
    lda.b $49
    and.w #$000f
    xba
    clc
    adc.w #$0840
    tax
    ldy.w #$0340
Row:
    lda.l $658300,x
    and.w #$00ff
    sta.w $2b28,y
    inx
    iny
    iny
    cpy.w #$0540
    bne Row
    ply
    plx
    sep #$20
    rtl
Copy:
    lda.l $658300,x
    and.w #$00ff
    sta.w $2b28,y
    inx
    iny
    iny
    cpy.w $2b26
    bne Copy
    sty.b $06
    stz.b $12
    rts
