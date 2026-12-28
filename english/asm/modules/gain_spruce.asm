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
.ORG $6880
; The shorter temporary suffix leaves time for the translated party bubble.
    lda.b $7b
    cmp.b #13
    beq Full
    cmp.b #7
    bcc Full
    cmp.b #20
    bcs Full
    lda.b $7a
    cmp.b #12
    bcc Full
    cmp.b #21
    bcs Full
    lda.b $1e
    and.b #$10
    beq Full
    trb.b $1e
    lda.b $4b
    pha
    lda.b #4
    ; Subtract one glyph on MP to allow the extra patch to the first letter.
    sec
    sbc.b $3d
    sta.b $4b
    jsl $feaada
    pla
    sta.b $4b
    lda.b #$10
    tsb.b $1e
    jml $fda890
Full:
    jml $fda88c
.ORG $a88c
; FD:A88C. Use the original stat gain prefix and suffix calls.
    jsl $feaada
    php
    rep #$20
    pha
    lda.b $aa
    cmp.w #$9a5e
    bne Done
    lda.b $80
    cmp.w #8
    beq Bank
    cmp.w #9
    bne Done
    lda.b $3d
    and.w #$ff
    cmp.w #2
    bcs Done
Bank:
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Done
    lda.b $7b
    cmp.b #7
    bcc Done
    cmp.b #20
    bcs Done
    lda.b $7a
    cmp.b #12
    bcc Done
    cmp.b #21
    bcs Done
    rep #$20
    phx
    phy
    phb
    pea $7e7e
    plb
    plb
    jml $d8db74
Done:
    rep #$20
    pla
    plp
    rtl

.ORG $db70
; D8:DB70. WP and MP enter here.
    jml $e36880
; Native tile lookup from FE:C22F, using the start of the name.
    lda.b $7a
    and.w #$fe
    tax
    lda.b $7b
    and.w #$ff
    xba
    asl a
    clc
    adc.l $d7e5e3,x
    adc.w #$8200
    tay
    phy
    lda.b $80
    cmp.w #8
    beq Health
    ldx.w #0
    pea $00f0
    bra Energy
Health:
    ldx.w #16
    pea $00e0
Energy:
    lda.l $ef5f00,x
    sta.w $0000,y
    lda.l $ef5c0a,x
    sta.w $0200,y
    iny
    iny
    inx
    inx
    txa
    cmp 1,s
    bne Energy
    pla
    ply
    ldx.w #0
    cmp.w #224
    beq Initial
    lda.b $3d
    and.w #$ff
    beq Exit
Magic:
    lda.l $ef2862,x
    sta.w $0020,y
    lda.l $ef2882,x
    sta.w $0220,y
    iny
    iny
    inx
    inx
    cpx.w #32
    bne Magic
    bra Exit
Initial:
    lda.l $efdfc0,x
    sta.w $0010,y
    lda.l $efdfe0,x
    sta.w $0210,y
    iny
    iny
    inx
    inx
    cpx.w #32
    bne Initial
Exit:
    plb
    ply
    plx
    pla
    plp
    rtl
