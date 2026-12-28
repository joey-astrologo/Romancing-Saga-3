; English rendering and dispatch routines, grouped by original program bank.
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
.DEFINE oregano_battle_Call_5E6216 $5E6216
.DEFINE parsley_battle_Call_5EDB6D $5EDB6D
.DEFINE oregano_battle_Call_5EF840 $5EF840
.DEFINE oregano_battle_Call_FEAADA $FEAADA

; oregano_battle   $60D200..$60D232
.ORG $D200
oregano_battle_60D200:
    rep #$30
    pha
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_60D227
    lda.b $7E
    cmp.w #$0105
    bne Path_60D227
    lda.b $80
    cmp.w #$0005
    bne Path_60D227
    lda.b $9E
    cmp.w #$1579
    beq Path_60D22D
    cmp.w #$156A
    beq Path_60D230
Path_60D227:
    pla
    plp
    jml.l oregano_battle_Call_5E6216
Path_60D22D:
    jmp.w oregano_battle_60D280
Path_60D230:
    jmp.w oregano_battle_60D380

; oregano_battle   $60D280..$60D2C0
.ORG $D280
oregano_battle_60D280:
    pla
    plp
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l oregano_battle_Call_FEAADA
    php
    inc.b $64
    dec.b $AA
    dec.b $7E
    dec.b $7E
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$66A0
    ldy.w #$8430
    lda.w #$00AF
    mvn $5E,$7E
    ldx.w #$6750
    ldy.w #$8630
    lda.w #$00AF
    mvn $5E,$7E
    ldx.w #$033C
Path_60D2B6:
    dex
    bne Path_60D2B6
    plb
    ply
    plx
    pla
    ldx.b $AA
    plp
    rtl

; oregano_battle   $60D380..$60D3CA
.ORG $D380
oregano_battle_60D380:
    pla
    plp
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l oregano_battle_Call_FEAADA
    php
    inc.b $64
    dec.b $AA
    dec.b $7E
    dec.b $7E
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$66A0
    ldy.w #$8430
    lda.w #$00AF
    mvn $5E,$7E
    ldx.w #$6750
    ldy.w #$8630
    lda.w #$00AF
    mvn $5E,$7E
    bra Path_60D3B5
Path_60D3B5:
    bra Path_60D3B7
Path_60D3B7:
    bra Path_60D3B9
Path_60D3B9:
    bra Path_60D3BB
Path_60D3BB:
    bra Path_60D3BD
Path_60D3BD:
    ldx.w #$0599
Path_60D3C0:
    dex
    bne Path_60D3C0
    plb
    ply
    plx
    pla
    ldx.b $AA
    plp
    rtl

; oregano_battle   $60D608..$60D64D
.ORG $D608
oregano_battle_60D608:
    rep #$20
    phy
    phb
    ldx.w #$EFF0
    ldy.w #$8A30
    lda.w #$00CF
    mvn $5E,$7E
    ldx.w #$D400
    ldy.w #$8E30
    lda.w #$00DF
    mvn $60,$7E
    ldx.w #$F120
    ldy.w #$8C30
    lda.w #$00CF
    mvn $5E,$7E
    ldx.w #$D4E0
    ldy.w #$9030
    lda.w #$00DF
    mvn $60,$7E
    nop
    nop
    nop
    nop
    nop
    nop
    ldx.w #$0BF8
Path_60D645:
    dex
    bne Path_60D645
    plb
    ply
    jml.l oregano_battle_Call_5EF840

; parsley_battle   $60EA00..$60EA62
.ORG $EA00
parsley_battle_60EA00:
    cmp.w #$154C
    bne Path_60EA0C
    lda.b $80
    cmp.w #$0005
    beq Path_60EA10
Path_60EA0C:
    jml.l parsley_battle_Call_5EDB6D
Path_60EA10:
    pla
    plp
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l oregano_battle_Call_FEAADA
    php
    inc.b $64
    dec.b $AA
    dec.b $7E
    dec.b $7E
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$E200
    ldy.w #$8430
    lda.w #$00AF
    mvn $5E,$7E
    ldx.w #$E2B0
    ldy.w #$8630
    lda.w #$00AF
    mvn $5E,$7E
    bra Path_60EA45
Path_60EA45:
    bra Path_60EA47
Path_60EA47:
    bra Path_60EA49
Path_60EA49:
    bra Path_60EA4B
Path_60EA4B:
    bra Path_60EA4D
Path_60EA4D:
    bra Path_60EA4F
Path_60EA4F:
    bra Path_60EA51
Path_60EA51:
    bra Path_60EA53
Path_60EA53:
    bra Path_60EA55
Path_60EA55:
    ldx.w #$0346
Path_60EA58:
    dex
    bne Path_60EA58
    plb
    ply
    plx
    pla
    ldx.b $AA
    plp
    rtl

; parsley_battle   $60EB60..$60EBBB
.ORG $EB60
parsley_battle_60EB60:
    plb
    ply
    plx
    pla
    plp
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l oregano_battle_Call_FEAADA
    php
    inc.b $64
    dec.b $AA
    dec.b $7E
    dec.b $7E
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$FFC0
    ldy.w #$8440
    lda.w #$003F
    mvn $DD,$7E
    ldx.w #$EDD0
    lda.w #$002F
    mvn $D8,$7E
    ldx.w #$FFC0
    ldy.w #$8640
    lda.w #$003F
    mvn $E0,$7E
    ldx.w #$4750
    lda.w #$002F
    mvn $EF,$7E
    bra Path_60EBAA
Path_60EBAA:
    bra Path_60EBAC
Path_60EBAC:
    bra Path_60EBAE
Path_60EBAE:
    ldx.w #$025E
Path_60EBB1:
    dex
    bne Path_60EBB1
    plb
    ply
    plx
    pla
    ldx.b $AA
    plp
    rtl
