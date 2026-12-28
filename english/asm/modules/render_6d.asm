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
.DEFINE dogrose_Call_5EB3A0 $5EB3A0
.DEFINE verbena_speed_Call_5EDB6D $5EDB6D
.DEFINE daphne_Call_618D69 $618D69
.DEFINE daphne_Call_6A9B80 $6A9B80
.DEFINE daphne_Call_D8913F $D8913F
.DEFINE daphne_Call_EA4B54 $EA4B54
.DEFINE camp_rowan_Call_EF86BC $EF86BC
.DEFINE camp_rowan_Call_EF8C40 $EF8C40
.DEFINE camp_rowan_Call_FA5B41 $FA5B41
.DEFINE camp_rowan_Call_FA5B90 $FA5B90
.DEFINE camp_rowan_Call_FA5CAC $FA5CAC
.DEFINE dogrose_Call_FEAADA $FEAADA
.DEFINE daphne_Call_FEAAF5 $FEAAF5
.DEFINE daphne_Call_FFE146 $FFE146
.DEFINE daphne_Call_FFF900 $FFF900

; dogrose   $6D5740..$6D57BC
.ORG $5740
dogrose_6D5740:
    cpy.w #$1909
    bne Path_6D5763
    ldy.b $9E
    cpy.w #$15A6
    bne Path_6D5763
    rep #$20
    lda.l $7ED51B
    cmp.w #$0B44
    sep #$20
    bne Path_6D5763
    lda.b $4B
    cmp.b #$08
    bne Path_6D5763
    lda.b #$FD
    bra Path_6D5769
Path_6D5763:
    lda.b #$FD
    jml.l dogrose_Call_5EB3A0
Path_6D5769:
    ldy.w #$0190
Path_6D576C:
    dey
    bne Path_6D576C
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l dogrose_Call_FEAADA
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
    ldx.w #$5640
    ldy.w #$B470
    lda.w #$007F
    mvn $6D,$7E
    ldy.w #$B670
    lda.w #$007F
    mvn $6D,$7E
    bra Path_6D57A1
Path_6D57A1:
    bra Path_6D57A3
Path_6D57A3:
    bra Path_6D57A5
Path_6D57A5:
    bra Path_6D57A7
Path_6D57A7:
    bra Path_6D57A9
Path_6D57A9:
    bra Path_6D57AB
Path_6D57AB:
    bra Path_6D57AD
Path_6D57AD:
    bra Path_6D57AF
Path_6D57AF:
    bra Path_6D57B1
Path_6D57B1:
    ldx.w #$038C
Path_6D57B4:
    dex
    bne Path_6D57B4
    plb
    ply
    plx
    pla
    plp
    rtl

; daphne   $6D5800..$6D5861
.ORG $5800
daphne_6D5800:
    cmp.w #$0005
    bne Path_6D5837
    lda.b $4B
    and.w #$00FF
    cmp.w #$0008
    bne Path_6D5837
    lda.l $7ED51B
    cmp.w #$0B3B
    beq Path_6D581F
    cmp.w #$0B44
    bne Path_6D5837
    bra Path_6D5823
Path_6D581F:
    nop
    nop
    nop
    nop
Path_6D5823:
    lda.b $9E
    cmp.w #$153D
    beq Path_6D5831
    cmp.w #$154C
    bne Path_6D5837
    bra Path_6D5835
Path_6D5831:
    nop
    nop
    nop
    nop
Path_6D5835:
    bra Path_6D583B
Path_6D5837:
    jml.l daphne_Call_618D69
Path_6D583B:
    lda.w #$587F
    sta $04,s
    sep #$20
    lda.b #$6D
    sta $06,s
    inc.b $AA
    inc.b $72
    inc.b $72
    ldy.w #$012C
Path_6D584F:
    dey
    bne Path_6D584F
    rep #$20
    lda.w #$8450
    sta.b $66
    sta.b $74
    tax
    sep #$20
    jml.l daphne_Call_FEAAF5

; daphne   $6D5880..$6D58BD
.ORG $5880
daphne_6D5880:
    php
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$8710
    ldy.w #$8430
    lda.w #$00AF
    mvn $6D,$7E
    ldx.w #$87C0
    ldy.w #$8630
    lda.w #$00AF
    mvn $6D,$7E
    bra Path_6D58A3
Path_6D58A3:
    bra Path_6D58A5
Path_6D58A5:
    bra Path_6D58A7
Path_6D58A7:
    bra Path_6D58A9
Path_6D58A9:
    bra Path_6D58AB
Path_6D58AB:
    bra Path_6D58AD
Path_6D58AD:
    bra Path_6D58AF
Path_6D58AF:
    ldx.w #$04FA
Path_6D58B2:
    dex
    bne Path_6D58B2
    plb
    ply
    plx
    pla
    plp
    jml.l daphne_Call_EA4B54

; daphne   $6D5900..$6D5963
.ORG $5900
daphne_6D5900:
    cmp.w #$0002
    bne Path_6D5937
    lda.b $4B
    and.w #$00FF
    cmp.w #$0008
    bne Path_6D5937
    lda.l $7ED51B
    cmp.w #$0B44
    beq Path_6D591F
    cmp.w #$057D
    bne Path_6D5937
    bra Path_6D5923
Path_6D591F:
    nop
    nop
    nop
    nop
Path_6D5923:
    lda.b $9E
    cmp.w #$153D
    beq Path_6D5931
    cmp.w #$154C
    bne Path_6D5937
    bra Path_6D5935
Path_6D5931:
    nop
    nop
    nop
    nop
Path_6D5935:
    bra Path_6D593B
Path_6D5937:
    jml.l daphne_Call_618D69
Path_6D593B:
    lda.w #$597F
    sta $04,s
    sep #$20
    lda.b #$6D
    sta $06,s
    inc.b $AA
    inc.b $AA
    inc.b $72
    inc.b $72
    ldy.w #$0190
Path_6D5951:
    dey
    bne Path_6D5951
    rep #$20
    lda.w #$8450
    sta.b $66
    sta.b $74
    tax
    sep #$20
    jml.l daphne_Call_FEAAF5

; daphne   $6D5980..$6D59CA
.ORG $5980
daphne_6D5980:
    php
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$8880
    ldy.w #$8430
    lda.w #$007F
    mvn $6D,$7E
    ldx.w #$8900
    ldy.w #$8630
    lda.w #$007F
    mvn $6D,$7E
    ldx.w #$8980
    ldy.w #$8280
    lda.w #$002F
    mvn $6D,$7E
    ldx.w #$89B0
    ldy.w #$8880
    lda.w #$002F
    mvn $6D,$7E
    nop
    nop
    nop
    ldx.w #$049D
Path_6D59BF:
    dex
    bne Path_6D59BF
    plb
    ply
    plx
    pla
    plp
    jml.l daphne_Call_EA4B54

; daphne   $6D5A00..$6D5A8B
.ORG $5A00
daphne_6D5A00:
    cmp.w #$0080
    bne -21 ; to $6D59F0
    lda.b $9E
    cmp.w #$154C
    bne Path_6D5A88
    lda.b $80
    cmp.w #$0004
    bne Path_6D5A88
    lda.l $7ED51B
    cmp.w #$0B3B
    beq Path_6D5A28
    cmp.w #$0B44
    beq Path_6D5A2A
    cmp.w #$057D
    bne Path_6D5A88
    bra Path_6D5A2E
Path_6D5A28:
    xba
    xba
Path_6D5A2A:
    nop
    nop
    nop
    nop
Path_6D5A2E:
    sep #$20
    phx
    inc.b $AA
    jsl.l daphne_Call_FFF900
    php
    rep #$30
    sta $08,s
    sep #$20
    pla
    sta $09,s
    dec.b $AA
    inc.b $64
    rep #$30
    lda.w #$000F
    sta $03,s
    lda.b $AA
    sta $05,s
    plx
    phb
    ldx.w #$8A00
    ldy.w #$8430
    lda.w #$008F
    mvn $6D,$7E
    ldx.w #$8A90
    ldy.w #$8630
    lda.w #$008F
    mvn $6D,$7E
    bra Path_6D5A6C
Path_6D5A6C:
    bra Path_6D5A6E
Path_6D5A6E:
    bra Path_6D5A70
Path_6D5A70:
    bra Path_6D5A72
Path_6D5A72:
    bra Path_6D5A74
Path_6D5A74:
    bra Path_6D5A76
Path_6D5A76:
    bra Path_6D5A78
Path_6D5A78:
    bra Path_6D5A7A
Path_6D5A7A:
    bra Path_6D5A7C
Path_6D5A7C:
    ldx.w #$02B8
Path_6D5A7F:
    dex
    bne Path_6D5A7F
    plb
    ply
    plx
    pla
    plp
    rtl
Path_6D5A88:
    jml.l daphne_Call_D8913F

; daphne   $6D8114..$6D81B1
.ORG $8114
daphne_6D8114:
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_6D8164
    lda.b $4B
    and.w #$00FF
    cmp.w #$000A
    bne Path_6D8164
    lda.b $2A
    and.w #$00FF
    cmp.w #$0001
    bne Path_6D8164
    lda.b $9E
    cmp.w #$154C
    bne Path_6D8164
    lda.b $7E
    cmp.w #$0604
    bne Path_6D8164
    lda.b $80
    cmp.w #$0006
    bne Path_6D8164
    lda.l $7ED51B
    cmp.w #$0B3B
    beq Path_6D815C
    cmp.w #$0B44
    beq Path_6D815E
    cmp.w #$057D
    bne Path_6D8164
    bra Path_6D8162
Path_6D815C:
    xba
    xba
Path_6D815E:
    nop
    nop
    nop
    nop
Path_6D8162:
    bra Path_6D816A
Path_6D8164:
    lda.b $AA
    jml.l daphne_Call_FFE146
Path_6D816A:
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldx.w #$0658
Path_6D8174:
    dex
    bne Path_6D8174
    sep #$20
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l dogrose_Call_FEAADA
    dec.b $7E
    dec.b $7E
    inc.b $64
    dec.b $AA
    rep #$30
    pha
    phy
    phb
    ldx.w #$8B40
    ldy.w #$8E30
    lda.w #$009F
    mvn $6D,$7E
    ldx.w #$8BE0
    ldy.w #$9030
    lda.w #$009F
    mvn $6D,$7E
    plb
    ply
    pla
    sta $01,s
    pla
    plp
    ldx.b $AA
    rtl

; daphne   $6D8212..$6D82BC
.ORG $8212
daphne_6D8212:
    plx
    lda.b $AA
    cmp.w #$2C2A
    beq Aim_6D8220
    jml.l daphne_Call_6A9B80
    ; Unused top two bytes of Calendula's old JML $FEAADA.
    .DW $FEAA
Aim_6D8220:
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_6D8270
    lda.b $4B
    and.w #$00FF
    cmp.w #$000A
    bne Path_6D8270
    lda.b $2A
    and.w #$00FF
    cmp.w #$0001
    bne Path_6D8270
    lda.b $9E
    cmp.w #$154C
    bne Path_6D8270
    lda.b $7E
    cmp.w #$0604
    bne Path_6D8270
    lda.b $80
    cmp.w #$0006
    bne Path_6D8270
    lda.l $7ED51B
    cmp.w #$0B3B
    beq Path_6D8268
    cmp.w #$0B44
    beq Path_6D826A
    cmp.w #$057D
    bne Path_6D8270
    bra Path_6D826E
Path_6D8268:
    xba
    xba
Path_6D826A:
    nop
    nop
    nop
    nop
Path_6D826E:
    bra Path_6D8276
Path_6D8270:
    pla
    plp
    jml.l dogrose_Call_FEAADA
Path_6D8276:
    nop
    nop
    nop
    nop
    nop
    nop
    ldx.w #$0650
Path_6D827F:
    dex
    bne Path_6D827F
    sep #$20
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l dogrose_Call_FEAADA
    dec.b $7E
    dec.b $7E
    inc.b $64
    dec.b $AA
    rep #$30
    pha
    phy
    phb
    ldx.w #$8B40
    ldy.w #$8E30
    lda.w #$009F
    mvn $6D,$7E
    ldx.w #$8BE0
    ldy.w #$9030
    lda.w #$009F
    mvn $6D,$7E
    plb
    ply
    pla
    sta $01,s
    pla
    plp
    ldx.b $AA
    rtl

; dogrose   $6DA600..$6DA6A6
.ORG $A600
dogrose_6DA600:
    cmp.w #$0004
    bne Path_6DA633
    lda.l $7ED51B
    cmp.w #$0B44
    bne Path_6DA633
    lda.b $4B
    and.w #$00FF
    cmp.w #$0008
    bne Path_6DA633
    lda.b $9E
    cmp.w #$153D
    beq Path_6DA637
    cmp.w #$154C
    beq Path_6DA64B
    cmp.w #$155B
    beq Path_6DA65A
    cmp.w #$156A
    beq Path_6DA667
    cmp.w #$1579
    beq Path_6DA66F
Path_6DA633:
    jml.l daphne_Call_618D69
Path_6DA637:
    nop
    nop
    bra Path_6DA63B
Path_6DA63B:
    bra Path_6DA63D
Path_6DA63D:
    bra Path_6DA63F
Path_6DA63F:
    bra Path_6DA641
Path_6DA641:
    bra Path_6DA643
Path_6DA643:
    bra Path_6DA645
Path_6DA645:
    bra Path_6DA647
Path_6DA647:
    bra Path_6DA649
Path_6DA649:
    bra Path_6DA680
Path_6DA64B:
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    bra Path_6DA654
Path_6DA654:
    bra Path_6DA656
Path_6DA656:
    bra Path_6DA658
Path_6DA658:
    bra Path_6DA680
Path_6DA65A:
    nop
    bra Path_6DA65D
Path_6DA65D:
    bra Path_6DA65F
Path_6DA65F:
    bra Path_6DA661
Path_6DA661:
    bra Path_6DA663
Path_6DA663:
    bra Path_6DA665
Path_6DA665:
    bra Path_6DA680
Path_6DA667:
    nop
    nop
    nop
    nop
    nop
    nop
    bra Path_6DA680
Path_6DA66F:
    bra Path_6DA671
Path_6DA671:
    bra Path_6DA673
Path_6DA673:
    bra Path_6DA680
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
Path_6DA680:
    lda.w #$A6AF
    sta $04,s
    sep #$20
    lda.b #$6D
    sta $06,s
    inc.b $AA
    inc.b $72
    inc.b $72
    ldy.w #$0352
Path_6DA694:
    dey
    bne Path_6DA694
    rep #$20
    lda.w #$8450
    sta.b $66
    sta.b $74
    tax
    sep #$20
    jml.l daphne_Call_FEAAF5

; dogrose   $6DA6B0..$6DA6E0
.ORG $A6B0
dogrose_6DA6B0:
    php
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$A302
    ldy.w #$8430
    lda.w #$008F
    mvn $6D,$7E
    ldx.w #$A392
    ldy.w #$8630
    lda.w #$008F
    mvn $6D,$7E
    nop
    ldx.w #$033A
Path_6DA6D5:
    dex
    bne Path_6DA6D5
    plb
    ply
    plx
    pla
    plp
    jml.l daphne_Call_EA4B54

; dogrose   $6DA6F0..$6DA769
.ORG $A6F0
dogrose_6DA6F0:
    cmp.b #$FD
    bne Path_6DA72B
    rep #$30
    pha
    lda.b $9E
    cmp.w #$1597
    beq Path_6DA705
    cmp.w #$15A6
    bne Path_6DA72A
    bra Path_6DA709
Path_6DA705:
    nop
    nop
    nop
    nop
Path_6DA709:
    lda.b $7E
    cmp.w #$0105
    bne Path_6DA72A
    lda.b $80
    cmp.w #$0002
    bne Path_6DA72A
    lda.l $7ED51B
    cmp.w #$0B44
    bne Path_6DA72A
    lda.b $4B
    and.w #$00FF
    cmp.w #$000A
    beq Path_6DA730
Path_6DA72A:
    pla
Path_6DA72B:
    plp
    jml.l dogrose_Call_FEAADA
Path_6DA730:
    phx
    phy
    phb
    ldx.w #$A440
    ldy.w #$8430
    lda.w #$004F
    mvn $6D,$7E
    ldx.w #$A490
    ldy.w #$8630
    lda.w #$004F
    mvn $6D,$7E
    bra Path_6DA74D
Path_6DA74D:
    bra Path_6DA74F
Path_6DA74F:
    bra Path_6DA751
Path_6DA751:
    bra Path_6DA753
Path_6DA753:
    bra Path_6DA755
Path_6DA755:
    bra Path_6DA757
Path_6DA757:
    bra Path_6DA759
Path_6DA759:
    bra Path_6DA75B
Path_6DA75B:
    ldx.w #$0FCE
Path_6DA75E:
    dex
    bne Path_6DA75E
    plb
    ply
    ldy.w #$000F
    plx
    pla
    plp
    rtl

; dogrose   $6DA770..$6DA7DB
.ORG $A770
dogrose_6DA770:
    cpy.w #$120B
    bne 105 ; to $6DA7DE
    ldy.b $9E
    cpy.w #$1597
    bne Path_6DA793
    rep #$20
    lda.l $7ED51B
    cmp.w #$0B44
    sep #$20
    bne Path_6DA793
    lda.b $4B
    cmp.b #$08
    bne Path_6DA793
    lda.b #$FD
    bra Path_6DA799
Path_6DA793:
    lda.b #$FD
    jml.l dogrose_Call_5EB3A0
Path_6DA799:
    ldy.w #$0190
Path_6DA79C:
    dey
    bne Path_6DA79C
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l dogrose_Call_FEAADA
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
    ldx.w #$A4E2
    ldy.w #$A690
    lda.w #$007F
    mvn $6D,$7E
    ldy.w #$A890
    lda.w #$007F
    mvn $6D,$7E
    nop
    ldx.w #$015E
Path_6DA7D3:
    dex
    bne Path_6DA7D3
    plb
    ply
    plx
    pla
    plp
    rtl

; verbena_speed   $6DAE00..$6DAE4A
.ORG $AE00
verbena_speed_6DAE00:
    cmp.w #$0009
    bne Path_6DAE18
    lda.l $7ED51B
    cmp.w #$0B3C
    bne Path_6DAE18
    lda.b $4B
    and.w #$00FF
    cmp.w #$000A
    beq Path_6DAE1C
Path_6DAE18:
    jml.l verbena_speed_Call_5EDB6D
Path_6DAE1C:
    phx
    phy
    phb
    ldx.w #$AF00
    ldy.w #$8430
    lda.w #$011F
    mvn $6D,$7E
    ldx.w #$B020
    ldy.w #$8630
    lda.w #$011F
    mvn $6D,$7E
    nop
    nop
    nop
    nop
    nop
    ldx.w #$3CAC
Path_6DAE3F:
    dex
    bne Path_6DAE3F
    plb
    ply
    ldy.w #$000F
    plx
    pla
    plp
    rtl

; marigold_robin   $6DB300..$6DB327
.ORG $B300
marigold_robin_6DB300:
    phx
    phy
    phb
    ldx.w #$B400
    ldy.w #$A8F0
    lda.w #$00AF
    mvn $6D,$7E
    ldx.w #$B4B0
    ldy.w #$AAF0
    lda.w #$00AF
    mvn $6D,$7E
    nop
    ldx.w #$10A3
Path_6DB31F:
    dex
    bne Path_6DB31F
    plb
    ply
    plx
    pla
    plp
    rtl

; sundew_robin   $6DB340..$6DB368
.ORG $B340
sundew_robin_6DB340:
    phx
    phy
    phb
    ldx.w #$B680
    ldy.w #$A8C0
    lda.w #$011F
    mvn $6D,$7E
    ldx.w #$B7A0
    ldy.w #$AAC0
    lda.w #$011F
    mvn $6D,$7E
    bra Path_6DB35D
Path_6DB35D:
    ldx.w #$220E
Path_6DB360:
    dex
    bne Path_6DB360
    plb
    ply
    plx
    pla
    plp
    rtl

; marigold_robin   $6DB380..$6DB3B2
.ORG $B380
marigold_robin_6DB380:
    phx
    phy
    phb
    ldx.w #$B910
    ldy.w #$A8A0
    lda.w #$013F
    mvn $6D,$7E
    ldx.w #$BA50
    ldy.w #$AAA0
    lda.w #$013F
    mvn $6D,$7E
    bra Path_6DB39D
Path_6DB39D:
    bra Path_6DB39F
Path_6DB39F:
    bra Path_6DB3A1
Path_6DB3A1:
    bra Path_6DB3A3
Path_6DB3A3:
    bra Path_6DB3A5
Path_6DB3A5:
    bra Path_6DB3A7
Path_6DB3A7:
    ldx.w #$26A1
Path_6DB3AA:
    dex
    bne Path_6DB3AA
    plb
    ply
    plx
    pla
    plp
    rtl

; camp_rowan   $6DCE80..$6DCF3C
.ORG $CE80
camp_rowan_6DCE80:
    lda.w $D524
    cmp.b #$EF
    beq Path_6DCE8D
    cmp.b #$FC
    jml.l camp_rowan_Call_FA5B41
Path_6DCE8D:
    rep #$20
    lda.w $D51B
    cmp.w #$0854
    bcs Path_6DCEAE
    cmp.w #$0853
    bne Path_6DCF06
    lda.w $D525
    cmp.w #$7724
    bne Path_6DCF06
    jsl.l camp_rowan_Call_EF8C40
    beq Path_6DCEBE
    bra Path_6DCF06
    nop
    nop
Path_6DCEAE:
    jml.l camp_rowan_Call_EF86BC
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
    nop
Path_6DCEBE:
    lda.b $7B
    cmp.w #$D570
    bne Path_6DCF06
    lda.w $D56D
    cmp.w #$97A4
    bne Path_6DCF06
    lda.w $D56E
    cmp.w #$8797
    bne Path_6DCF06
    lda.b $78
    sec
    sbc.w #$D56E
    cmp.w #$0003
    bcs Path_6DCF06
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #$0000
    lda.w $D51B
    cmp.w #$0854
    beq Path_6DCF0C
Path_6DCEF2:
    lda.l $EDCF40,x
    sta.w $D33F,y
    inx
    inx
    iny
    iny
    cpy.w #$0040
    bne Path_6DCEF2
    jml.l camp_rowan_Call_FA5CAC
Path_6DCF06:
    sep #$20
    jml.l camp_rowan_Call_FA5B90
Path_6DCF0C:
    lda.l $E1A940,x
    sta.w $D33F,y
    inx
    inx
    iny
    iny
    cpy.w #$0040
    bne Path_6DCF0C
    cpx.w #$00C0
    bne Path_6DCF39
    lda.w #$80C0
    sta.w $D371
    sta.w $D373
    sta.w $D375
    lda.w #$0080
    sta.w $D377
    stz.w $D379
    stz.w $D37B
Path_6DCF39:
    jml.l camp_rowan_Call_FA5CAC
