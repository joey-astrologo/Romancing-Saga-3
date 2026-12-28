; Prepare calls Header with A16. Slots 0..7 hold the title and 8..9 the
; sex value. X is the actor offset, $75 the selected native string.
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
.ORG $9cb0
Header:
    phx
    phy
    lda.b $75
    pha
    cmp.w #$fa08
    bcc Title
    cmp.w #$fa14
    bcs Native
    sec
    sbc.w #$fa08
    clc
    adc.w #280
    tax
    lda.w #$0280
    bra Ready
Title:
    sec
    sbc.w #$1c80
    cmp.w #280
    bcs Native
    tax
    lda.w #$0200
Ready:
    sta.b $14
    lda.l $fd9e00,x
    beq Native
    sta.b $75
    lda.l $fd9e02,x
    sta.b $12
    ldx.b $0a
    jsr Fill
    pla
    sta.b $75
    ply
    plx
    sec
    rtl
Native:
    pla
    ply
    plx
    clc
    rtl
Fill:
    ldy.w #0
Copy:
    lda.b [$75],y
    and.w #$00ff
    sta.w $2b28,x
    inx
    inx
    iny
    dec.b $12
    bne Copy
    bra Check
Pad:
    stz.w $2b28,x
    inx
    inx
Check:
    cpx.b $14
    bcc Pad
    stx.b $06
    rts
.ORG $9d40
; Enter from the party menu only. A holds the selected slot.
Prepare:
    rep #$20
    and.w #255
    xba
    lsr a
    tax
    lda.l $7ef002,x
    and.w #$00ff
    cmp.w #28
    bcc Known
    sep #$20
    clc
    rtl
Known:
    asl a
    sta.b $38
    asl a
    asl a
    clc
    adc.b $38
    clc
    adc.w #$1c80
    sta.b $75
    sep #$20
    lda.b #$fd
    sta.b $77
    rep #$20
    stz.b $0a
    jsl $fd9cb0
    lda.l $7ef003,x
    and.w #$00c0
    cmp.w #$0080
    beq Male
    cmp.w #$0040
    beq Female
    lda.w #$fa10
    bra Set
Male:
    lda.w #$fa08
    bra Set
Female:
    lda.w #$fa0c
Set:
    sta.b $75
    lda.w #$0200
    sta.b $0a
    jsl $fd9cb0
    ldx.w #$0280
    lda.w #$0c00
    sta.b $14
    lda.w #$04c0
    sta.b $12
    lda.w #$7290
    sta.b $75
    jsr Fill
    lda.w #$7750
    sta.b $75
    lda.w #$4800
    sta.b $0a
    lda.w #$ffff
    sta.b $0e
    stz.b $10
    sep #$20
    sec
    rtl
