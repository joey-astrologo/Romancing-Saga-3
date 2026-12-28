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
.DEFINE bluebell_battle_Call_6E3502_local $3502
.DEFINE haworthia_Call_6E55C0_local $55C0
.DEFINE brunnera_Call_5EB3C5 $5EB3C5
.DEFINE brunnera_Call_618D69 $618D69
.DEFINE buckthorn_arms_Call_6AC768 $6AC768
.DEFINE buckthorn_arms_Call_6AC76E $6AC76E
.DEFINE haworthia_Call_D9E57A $D9E57A
.DEFINE buckthorn_arms_Call_EA0EE9 $EA0EE9
.DEFINE brunnera_Call_EA4B54 $EA4B54
.DEFINE brunnera_Call_FEAADA $FEAADA
.DEFINE brunnera_Call_FEAAF5 $FEAAF5

; brunnera   $6E1100..$6E1187
.ORG $1100
brunnera_6E1100:
    rep #$20
    lda.b $9E
    cmp.w #$1597
    bne Path_6E1137
    lda.b $7E
    cmp.w #$1305
    bne Path_6E1137
    lda.b $80
    cmp.w #$0006
    bne Path_6E1137
    lda.b $4B
    and.w #$00FF
    cmp.w #$0008
    bne Path_6E1137
    lda.l $7ED51B
    cmp.w #$0B3B
    beq Path_6E1131
    cmp.w #$0B44
    bne Path_6E1137
    bra Path_6E1135
Path_6E1131:
    nop
    nop
    nop
    nop
Path_6E1135:
    bra Path_6E113F
Path_6E1137:
    sep #$20
    lda.b #$FD
    jml.l brunnera_Call_5EB3C5
Path_6E113F:
    sep #$20
    lda.b #$FD
    ldy.w #$0190
Path_6E1146:
    dey
    bne Path_6E1146
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l brunnera_Call_FEAADA
    php
    dex
    stx.b $AA
    dec.b $7E
    dec.b $7E
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$1800
    ldy.w #$A830
    lda.w #$009F
    mvn $6E,$7E
    ldx.w #$18A0
    ldy.w #$AA30
    lda.w #$009F
    mvn $6E,$7E
    ldx.w #$04CB
Path_6E117F:
    dex
    bne Path_6E117F
    plb
    ply
    plx
    pla
    plp
    rtl

; brunnera   $6E1200..$6E1280
.ORG $1200
brunnera_6E1200:
    rep #$20
    lda.b $9E
    cmp.w #$15A6
    bne Path_6E122C
    lda.b $7E
    cmp.w #$190B
    bne Path_6E122C
    lda.b $80
    cmp.w #$0003
    bne Path_6E122C
    lda.b $4B
    and.w #$00FF
    cmp.w #$0008
    bne Path_6E122C
    lda.l $7ED51B
    cmp.w #$057D
    bne Path_6E122C
    bra Path_6E1234
Path_6E122C:
    sep #$20
    lda.b #$FD
    jml.l brunnera_Call_5EB3C5
Path_6E1234:
    sep #$20
    lda.b #$FD
    ldy.w #$0190
Path_6E123B:
    dey
    bne Path_6E123B
    inx
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l brunnera_Call_FEAADA
    php
    dex
    dex
    stx.b $AA
    dec.b $7E
    dec.b $7E
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$1B40
    ldy.w #$B480
    lda.w #$005F
    mvn $6E,$7E
    ldx.w #$1BA0
    ldy.w #$B680
    lda.w #$005F
    mvn $6E,$7E
    bra Path_6E1275
Path_6E1275:
    ldx.w #$01B1
Path_6E1278:
    dex
    bne Path_6E1278
    plb
    ply
    plx
    pla
    plp
    rtl

; brunnera   $6E1300..$6E1378
.ORG $1300
brunnera_6E1300:
    lda.b $9E
    cmp.w #$1597
    bne Path_6E132E
    lda.b $80
    cmp.w #$0007
    bne Path_6E132E
    lda.b $4B
    and.w #$00FF
    cmp.w #$000A
    bne Path_6E132E
    lda.l $7ED51B
    cmp.w #$0B3B
    beq Path_6E1328
    cmp.w #$0B44
    bne Path_6E132E
    bra Path_6E132C
Path_6E1328:
    nop
    nop
    nop
    nop
Path_6E132C:
    bra Path_6E1334
Path_6E132E:
    pla
    plp
    jml.l brunnera_Call_FEAADA
Path_6E1334:
    pla
    plp
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l brunnera_Call_FEAADA
    php
    inc.b $64
    dec.b $AA
    dec.b $7E
    dec.b $7E
    ldx.b $AA
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$64E0
    ldy.w #$8430
    lda.w #$00DF
    mvn $5E,$7E
    ldx.w #$65C0
    ldy.w #$8630
    lda.w #$00DF
    mvn $5E,$7E
    bra Path_6E136B
Path_6E136B:
    bra Path_6E136D
Path_6E136D:
    ldx.w #$05A0
Path_6E1370:
    dex
    bne Path_6E1370
    plb
    ply
    plx
    pla
    plp
    rtl

; brunnera   $6E14A0..$6E1564
.ORG $14A0
brunnera_6E14A0:
    cmp.w #$0004
    bne Path_6E14B1
    lda.b $4B
    and.w #$00FF
    cmp.w #$0008
    bne Path_6E14B1
    bra Path_6E14B5
Path_6E14B1:
    jml.l brunnera_Call_618D69
Path_6E14B5:
    lda.l $7ED51B
    cmp.w #$0B44
    beq Path_6E14CC
    cmp.w #$0B3E
    beq Path_6E14D1
    cmp.w #$057D
    beq Path_6E14D6
    jml.l brunnera_Call_618D69
Path_6E14CC:
    cmp.w #$0000
    beq Path_6E14D1
Path_6E14D1:
    cmp.w #$0000
    beq Path_6E14D6
Path_6E14D6:
    lda.b $9E
    cmp.w #$153D
    beq Path_6E14F5
    cmp.w #$154C
    beq Path_6E1509
    cmp.w #$155B
    beq Path_6E1518
    cmp.w #$156A
    beq Path_6E1525
    cmp.w #$1579
    beq Path_6E152D
    jml.l brunnera_Call_618D69
Path_6E14F5:
    nop
    nop
    bra Path_6E14F9
Path_6E14F9:
    bra Path_6E14FB
Path_6E14FB:
    bra Path_6E14FD
Path_6E14FD:
    bra Path_6E14FF
Path_6E14FF:
    bra Path_6E1501
Path_6E1501:
    bra Path_6E1503
Path_6E1503:
    bra Path_6E1505
Path_6E1505:
    bra Path_6E1507
Path_6E1507:
    bra Path_6E153E
Path_6E1509:
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    bra Path_6E1512
Path_6E1512:
    bra Path_6E1514
Path_6E1514:
    bra Path_6E1516
Path_6E1516:
    bra Path_6E153E
Path_6E1518:
    nop
    bra Path_6E151B
Path_6E151B:
    bra Path_6E151D
Path_6E151D:
    bra Path_6E151F
Path_6E151F:
    bra Path_6E1521
Path_6E1521:
    bra Path_6E1523
Path_6E1523:
    bra Path_6E153E
Path_6E1525:
    nop
    nop
    nop
    nop
    nop
    nop
    bra Path_6E153E
Path_6E152D:
    bra Path_6E152F
Path_6E152F:
    bra Path_6E1531
Path_6E1531:
    bra Path_6E153E
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
Path_6E153E:
    lda.w #$157F
    sta $04,s
    sep #$20
    lda.b #$6E
    sta $06,s
    inc.b $AA
    inc.b $72
    inc.b $72
    ldy.w #$0190
Path_6E1552:
    dey
    bne Path_6E1552
    rep #$20
    lda.w #$8450
    sta.b $66
    sta.b $74
    tax
    sep #$20
    jml.l brunnera_Call_FEAAF5

; brunnera   $6E1580..$6E15B0
.ORG $1580
brunnera_6E1580:
    php
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$1C00
    ldy.w #$8430
    lda.w #$008F
    mvn $6E,$7E
    ldx.w #$1C90
    ldy.w #$8630
    lda.w #$008F
    mvn $6E,$7E
    nop
    ldx.w #$04F4
Path_6E15A5:
    dex
    bne Path_6E15A5
    plb
    ply
    plx
    pla
    plp
    jml.l brunnera_Call_EA4B54

; brunnera   $6E1600..$6E1689
.ORG $1600
brunnera_6E1600:
    rep #$30
    pha
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_6E1637
    lda.b $7E
    cmp.w #$0105
    bne Path_6E1637
    lda.b $9E
    cmp.w #$15A6
    bne Path_6E1637
    lda.b $80
    cmp.w #$0008
    bne Path_6E1637
    lda.b $4B
    and.w #$00FF
    cmp.w #$000A
    bne Path_6E1637
    lda.l $7ED51B
    cmp.w #$057D
    bne Path_6E1637
    bra Path_6E163D
Path_6E1637:
    pla
    plp
    jml.l brunnera_Call_FEAADA
Path_6E163D:
    pla
    plp
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l brunnera_Call_FEAADA
    php
    inc.b $64
    dec.b $AA
    dec.b $7E
    dec.b $7E
    ldx.b $AA
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$1940
    ldy.w #$8440
    lda.w #$00EF
    mvn $6E,$7E
    ldx.w #$1A30
    ldy.w #$8640
    lda.w #$00EF
    mvn $6E,$7E
    bra Path_6E1674
Path_6E1674:
    bra Path_6E1676
Path_6E1676:
    bra Path_6E1678
Path_6E1678:
    bra Path_6E167A
Path_6E167A:
    bra Path_6E167C
Path_6E167C:
    bra Path_6E167E
Path_6E167E:
    ldx.w #$056A
Path_6E1681:
    dex
    bne Path_6E1681
    plb
    ply
    plx
    pla
    plp
    rtl

; bluebell_battle   $6E36A0..$6E36C3
.ORG $36A0
bluebell_battle_6E36A0:
    rep #$30
    pha
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_6E36BE
    lda.b $7E
    cmp.w #$0105
    bne Path_6E36BE
    lda.b $9E
    cmp.w #$153D
    bne Path_6E36BE
    jmp.w bluebell_battle_Call_6E3502_local
Path_6E36BE:
    pla
    plp
    jml.l brunnera_Call_FEAADA

; bluebell_battle   $6E3700..$6E372D
.ORG $3700
bluebell_battle_6E3700:
    phx
    phy
    phb
    ldx.w #$4100
    ldy.w #$8430
    lda.w #$007F
    mvn $6E,$7E
    ldx.w #$4180
    ldy.w #$8630
    lda.w #$007F
    mvn $6E,$7E
    bra Path_6E371D
Path_6E371D:
    bra Path_6E371F
Path_6E371F:
    ldx.w #$1A6B
Path_6E3722:
    dex
    bne Path_6E3722
    plb
    ply
    ldy.w #$000F
    plx
    pla
    plp
    rtl

; bluebell_battle   $6E3780..$6E37B9
.ORG $3780
bluebell_battle_6E3780:
    phx
    phy
    phb
    ldx.w #$4202
    ldy.w #$8430
    lda.w #$005F
    mvn $6E,$7E
    ldx.w #$4262
    ldy.w #$8630
    lda.w #$005F
    mvn $6E,$7E
    bra Path_6E379D
Path_6E379D:
    bra Path_6E379F
Path_6E379F:
    bra Path_6E37A1
Path_6E37A1:
    bra Path_6E37A3
Path_6E37A3:
    bra Path_6E37A5
Path_6E37A5:
    bra Path_6E37A7
Path_6E37A7:
    bra Path_6E37A9
Path_6E37A9:
    bra Path_6E37AB
Path_6E37AB:
    ldx.w #$1644
Path_6E37AE:
    dex
    bne Path_6E37AE
    plb
    ply
    ldy.w #$0001
    plx
    pla
    plp
    rtl

; bluebell_battle   $6E3802..$6E387F
.ORG $3802
bluebell_battle_6E3802:
    pla
    plp
    bra Path_6E3806
Path_6E3806:
    bra Path_6E3808
Path_6E3808:
    bra Path_6E380A
Path_6E380A:
    bra Path_6E380C
Path_6E380C:
    bra Path_6E380E
Path_6E380E:
    bra Path_6E3810
Path_6E3810:
    ldx.w #$029C
Path_6E3813:
    dex
    bne Path_6E3813
    inc.b $AA
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l brunnera_Call_FEAADA
    php
    inc.b $64
    dec.b $AA
    dec.b $AA
    dec.b $7E
    dec.b $7E
    ldx.b $AA
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$AA10
    ldy.w #$8430
    lda.w #$00AF
    mvn $6D,$7E
    ldy.w #$8630
    lda.w #$00AF
    mvn $6D,$7E
    ldx.w #$2F60
    ldy.w #$8280
    lda.w #$005F
    mvn $EF,$7E
    ldx.w #$4820
    ldy.w #$8880
    lda.w #$005F
    mvn $EF,$7E
    bra Path_6E3864
Path_6E3864:
    bra Path_6E3866
Path_6E3866:
    bra Path_6E3868
Path_6E3868:
    bra Path_6E386A
Path_6E386A:
    bra Path_6E386C
Path_6E386C:
    bra Path_6E386E
Path_6E386E:
    bra Path_6E3870
Path_6E3870:
    bra Path_6E3872
Path_6E3872:
    bra Path_6E3874
Path_6E3874:
    ldx.w #$0271
Path_6E3877:
    dex
    bne Path_6E3877
    plb
    ply
    plx
    pla
    plp
    rtl

; bluebell_battle   $6E3900..$6E3962
.ORG $3900
bluebell_battle_6E3900:
    pla
    plp
    nop
    ldx.w #$029A
Path_6E3906:
    dex
    bne Path_6E3906
    inc.b $AA
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l brunnera_Call_FEAADA
    php
    inc.b $64
    dec.b $AA
    dec.b $AA
    dec.b $7E
    dec.b $7E
    ldx.b $AA
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$4300
    ldy.w #$8430
    lda.w #$00AF
    mvn $6E,$7E
    ldy.w #$8630
    lda.w #$00AF
    mvn $6E,$7E
    ldx.w #$2F60
    ldy.w #$8280
    lda.w #$005F
    mvn $EF,$7E
    ldx.w #$4820
    ldy.w #$8880
    lda.w #$005F
    mvn $EF,$7E
    nop
    nop
    ldx.w #$027A
Path_6E395A:
    dex
    bne Path_6E395A
    plb
    ply
    plx
    pla
    plp
    rtl

; bluebell_battle   $6E3A00..$6E3A4B
.ORG $3A00
bluebell_battle_6E3A00:
    nop
    nop
    nop
    nop
    nop
    nop
    ldy.w #$033F
Path_6E3A09:
    dey
    bne Path_6E3A09
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l brunnera_Call_FEAADA
    php
    dex
    stx.b $AA
    dec.b $7E
    dec.b $7E
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$4500
    ldy.w #$B470
    lda.w #$009F
    mvn $6E,$7E
    ldx.w #$45A0
    ldy.w #$B670
    lda.w #$009F
    mvn $6E,$7E
    nop
    ldx.w #$0172
Path_6E3A43:
    dex
    bne Path_6E3A43
    plb
    ply
    plx
    pla
    plp
    rtl

; bluebell_battle   $6E3B00..$6E3B4E
.ORG $3B00
bluebell_battle_6E3B00:
    nop
    ldy.w #$05F7
Path_6E3B04:
    dey
    bne Path_6E3B04
    inx
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l brunnera_Call_FEAADA
    php
    dex
    dex
    stx.b $AA
    dec.b $7E
    dec.b $7E
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$4640
    ldy.w #$A440
    lda.w #$005F
    mvn $6E,$7E
    ldx.w #$46A0
    ldy.w #$A640
    lda.w #$005F
    mvn $6E,$7E
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldx.w #$0117
Path_6E3B46:
    dex
    bne Path_6E3B46
    plb
    ply
    plx
    pla
    plp
    rtl

; bluebell_battle   $6E3C00..$6E3C58
.ORG $3C00
bluebell_battle_6E3C00:
    nop
    nop
    ldy.w #$0115
Path_6E3C05:
    dey
    bne Path_6E3C05
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l brunnera_Call_FEAADA
    php
    dex
    stx.b $AA
    dec.b $7E
    dec.b $7E
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$3CC0
    ldy.w #$A680
    lda.w #$009F
    mvn $6E,$7E
    ldx.w #$3D60
    ldy.w #$A880
    lda.w #$009F
    mvn $6E,$7E
    bra Path_6E3C3D
Path_6E3C3D:
    bra Path_6E3C3F
Path_6E3C3F:
    bra Path_6E3C41
Path_6E3C41:
    bra Path_6E3C43
Path_6E3C43:
    bra Path_6E3C45
Path_6E3C45:
    bra Path_6E3C47
Path_6E3C47:
    bra Path_6E3C49
Path_6E3C49:
    bra Path_6E3C4B
Path_6E3C4B:
    bra Path_6E3C4D
Path_6E3C4D:
    ldx.w #$0162
Path_6E3C50:
    dex
    bne Path_6E3C50
    plb
    ply
    plx
    pla
    plp
    rtl

; haworthia   $6E5440..$6E54CD
.ORG $5440
haworthia_6E5440:
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_6E54C8
    lda $04,s
    cmp.w #$CC1D
    bne Path_6E54C8
    lda $05,s
    cmp.w #$C2CC
    bne Path_6E54C8
    lda.b $4B
    and.w #$00FF
    cmp.w #$000A
    bne Path_6E54C8
    lda.l $7ED51B
    cmp.w #$0B3B
    beq Path_6E5477
    cmp.w #$0B44
    beq Path_6E5479
    cmp.w #$057D
    bne Path_6E54C8
    bra Path_6E547D
Path_6E5477:
    xba
    xba
Path_6E5479:
    nop
    nop
    nop
    nop
Path_6E547D:
    lda.b $AA
    cmp.w #$2CE8
    beq Path_6E54A6
    lda.b $AA
    cmp.w #$2C2A
    bne Path_6E54C8
    lda.b $9E
    cmp.w #$154C
    bne Path_6E54C8
    lda.b $7E
    cmp.w #$1112
    bne Path_6E54C8
    lda.b $80
    cmp.w #$0007
    bne Path_6E54C8
    jsr.w haworthia_Call_6E55C0_local
    jmp.w haworthia_6E5560
Path_6E54A6:
    lda.b $AA
    cmp.w #$2CE8
    bne Path_6E54C8
    lda.b $9E
    cmp.w #$153D
    bne Path_6E54C8
    lda.b $7E
    cmp.w #$0910
    bne Path_6E54C8
    lda.b $80
    cmp.w #$0009
    bne Path_6E54C8
    jsr.w haworthia_Call_6E55C0_local
    jmp.w haworthia_6E5500
Path_6E54C8:
    lda.b $AA
    jml.l haworthia_Call_D9E57A

; haworthia   $6E5500..$6E5526
.ORG $5500
haworthia_6E5500:
    phx
    phy
    phb
    ldx.w #$BE10
    ldy.w #$94E0
    lda.w #$00DF
    mvn $6D,$7E
    ldx.w #$BEF0
    ldy.w #$96E0
    lda.w #$00DF
    mvn $6D,$7E
    ldx.w #$18E0
Path_6E551E:
    dex
    bne Path_6E551E
    plb
    ply
    plx
    pla
    plp
    rtl

; haworthia   $6E5560..$6E5592
.ORG $5560
haworthia_6E5560:
    phx
    phy
    phb
    ldx.w #$BFD0
    ldy.w #$A4F0
    lda.w #$00AF
    mvn $6D,$7E
    ldx.w #$C080
    ldy.w #$A6F0
    lda.w #$00AF
    mvn $6D,$7E
    bra Path_6E557D
Path_6E557D:
    bra Path_6E557F
Path_6E557F:
    bra Path_6E5581
Path_6E5581:
    bra Path_6E5583
Path_6E5583:
    bra Path_6E5585
Path_6E5585:
    bra Path_6E5587
Path_6E5587:
    ldx.w #$10A0
Path_6E558A:
    dex
    bne Path_6E558A
    plb
    ply
    plx
    pla
    plp
    rtl

; buckthorn_arms   $6ECAA4..$6ECAC1
.ORG $CAA4
buckthorn_arms_6ECAA4:
    lda.b $65
    and.w #$00FF
    cmp.w #$0002
    bne Path_6ECAB9
    lda.b $1E
    bit.w #$0010
    beq Path_6ECAB9
    jml.l buckthorn_arms_Call_6AC768
Path_6ECAB9:
    lda.b $80
    cmp.w #$0007
    jml.l buckthorn_arms_Call_EA0EE9

; buckthorn_arms   $6ECAD8..$6ECB05
.ORG $CAD8
buckthorn_arms_6ECAD8:
    lda.b $65
    and.w #$00FF
    cmp.w #$0002
    bne Path_6ECAFF
    lda.b $1E
    bit.w #$0010
    beq Path_6ECAFF
    lda.b $4B
    and.w #$00FD
    cmp.w #$0008
    bne Path_6ECAFF
    cmp.w #$0008
    bne Path_6ECAFF
    ldx.w #$06E9
    jml.l buckthorn_arms_Call_6AC76E
Path_6ECAFF:
    plx
    pla
    plp
    jml.l brunnera_Call_FEAADA
