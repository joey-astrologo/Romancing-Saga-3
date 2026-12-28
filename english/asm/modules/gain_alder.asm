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
.ORG $fac3
; FF:FAC3. Add the label and column offsets modulo 256. Each table
; contributes a bias of 128, so their sum gives the local pen in pixels.
    lda.l $c0ff86,x
    sta.b $03
    xba
    and.w #$ff
    sta.b $01
    lda.w $097a
    and.w #$ff
    tax
    lda.l $efffeb,x
    clc
    adc.b $03
    and.w #$ff
    sta.b $03
    tya
    lsr a
    adc.b $03
    sta.b $03
    ldx.w #64
    lda.w #$ff00
Clear:
    sta.w $0000,y
    sta.w $0200,y
    iny
    iny
    dex
    bne Clear
    jml $efff86
.ORG $fc00
; C0:FF0D. Check source, width and actor bounds before changing DP.
    php
    rep #$20
    pha
    phx
    phy
    lda.b $aa
    cmp.w #$9a5e
    bne Native
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Native
    ; Equal source bank comparison has carry set.
    lda.b $7b
    sbc.b #7
    cmp.b #13
    bcs Native
    lda.b $7a
    sec
    sbc.b #10
    cmp.b #11
    bcs Native
    lda.b $3d
    cmp.b #11
    bcs Native
    xba
    lda.b #0
    xba
    asl a
    asl a
    tax
    lda.l $c0ff85,x
    cmp.b $80
    bne Native
    phx
    rep #$20
    lda.b $7a
    and.w #$fe
    tax
    lda.b $7a
    and.w #$ff00
    asl a
    adc.l $d7e5e3,x
    adc.w #$8200
    ; Keep the established Bow position in the solo window.
    cmp.w #$9d00
    bne Positioned
    sbc.w #16
Positioned:
    tay
    plx
    phb
    pea $7e7e
    plb
    plb
    phd
    tsc
    sec
    sbc.w #8
    tcs
    tcd
    jml $fffac3
Native:
    rep #$20
    ply
    plx
    pla
    plp
    jml $feaada
