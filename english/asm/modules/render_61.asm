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
.DEFINE coriander_battle_clock_Call_61D830 $61D830
.DEFINE coriander_growth_guard_Call_61E509 $61E509
.DEFINE coriander_growth_guard_Call_C0FF0D $C0FF0D
.DEFINE rosemary_battle_Call_C20707 $C20707
.DEFINE rosemary_battle_Call_C2CCD6 $C2CCD6
.DEFINE rosemary_battle_Call_C2CDA2 $C2CDA2
.DEFINE coriander_growth_guard_Call_D8DB70 $D8DB70
.DEFINE rosemary_battle_guard_Call_D8DE70 $D8DE70
.DEFINE rosemary_battle_Call_FEA414 $FEA414
.DEFINE rosemary_battle_Call_FEAADA $FEAADA
.DEFINE sorrel_targets_Call_FEAAF1 $FEAAF1
.DEFINE rosemary_battle_Call_FEB585 $FEB585
.DEFINE rosemary_battle_Call_FEB911 $FEB911
.DEFINE rosemary_battle_Call_FEB9E5 $FEB9E5

; sorrel_targets   $618304..$618322
.ORG $8304
sorrel_targets_618304:
    nop
    nop
    bra Path_618308
Path_618308:
    bra Path_61830A
Path_61830A:
    bra Path_61830C
Path_61830C:
    bra Path_61830E
Path_61830E:
    bra Path_618310
Path_618310:
    bra Path_618312
Path_618312:
    bra Path_618314
Path_618314:
    bra Path_618316
Path_618316:
    bra Path_618318
Path_618318:
    bra Path_61831A
Path_61831A:
    clc
    lda.b $66
    sep #$20
    jml.l sorrel_targets_Call_FEAAF1

; sorrel_targets   $618344..$618369
.ORG $8344
sorrel_targets_618344:
    nop
    bra Path_618347
Path_618347:
    bra Path_618349
Path_618349:
    bra Path_61834B
Path_61834B:
    bra Path_61834D
Path_61834D:
    bra Path_61834F
Path_61834F:
    bra Path_618351
Path_618351:
    bra Path_618353
Path_618353:
    bra Path_618355
Path_618355:
    bra Path_618357
Path_618357:
    bra Path_618359
Path_618359:
    bra Path_61835B
Path_61835B:
    bra Path_61835D
Path_61835D:
    bra Path_61835F
Path_61835F:
    bra Path_618361
Path_618361:
    clc
    lda.b $66
    sep #$20
    jml.l sorrel_targets_Call_FEAAF1

; sorrel_targets   $618385..$6183A0
.ORG $8385
sorrel_targets_618385:
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    bra Path_618390
Path_618390:
    bra Path_618392
Path_618392:
    bra Path_618394
Path_618394:
    bra Path_618396
Path_618396:
    bra Path_618398
Path_618398:
    clc
    lda.b $66
    sep #$20
    jml.l sorrel_targets_Call_FEAAF1

; sorrel_targets   $6183C4..$6183DD
.ORG $83C4
sorrel_targets_6183C4:
    nop
    nop
    nop
    bra Path_6183C9
Path_6183C9:
    bra Path_6183CB
Path_6183CB:
    bra Path_6183CD
Path_6183CD:
    bra Path_6183CF
Path_6183CF:
    bra Path_6183D1
Path_6183D1:
    bra Path_6183D3
Path_6183D3:
    bra Path_6183D5
Path_6183D5:
    clc
    lda.b $66
    sep #$20
    jml.l sorrel_targets_Call_FEAAF1

; sorrel_targets   $618404..$618426
.ORG $8404
sorrel_targets_618404:
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    bra Path_61840E
Path_61840E:
    bra Path_618410
Path_618410:
    bra Path_618412
Path_618412:
    bra Path_618414
Path_618414:
    bra Path_618416
Path_618416:
    bra Path_618418
Path_618418:
    bra Path_61841A
Path_61841A:
    bra Path_61841C
Path_61841C:
    bra Path_61841E
Path_61841E:
    clc
    lda.b $66
    sep #$20
    jml.l sorrel_targets_Call_FEAAF1

; sorrel_targets   $618444..$618471
.ORG $8444
sorrel_targets_618444:
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    bra Path_61844F
Path_61844F:
    bra Path_618451
Path_618451:
    bra Path_618453
Path_618453:
    bra Path_618455
Path_618455:
    bra Path_618457
Path_618457:
    bra Path_618459
Path_618459:
    bra Path_61845B
Path_61845B:
    bra Path_61845D
Path_61845D:
    bra Path_61845F
Path_61845F:
    bra Path_618461
Path_618461:
    bra Path_618463
Path_618463:
    bra Path_618465
Path_618465:
    bra Path_618467
Path_618467:
    bra Path_618469
Path_618469:
    clc
    lda.b $66
    sep #$20
    jml.l sorrel_targets_Call_FEAAF1

; sorrel_targets   $618484..$6184D8
.ORG $8484
sorrel_targets_618484:
    ldx.b $C4
    stx.b $C6
    lda.b $1D
    bit.b #$01
    beq Path_61849F
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    bra Path_618497
Path_618497:
    ldx.b $74
    stx.b $66
    jml.l sorrel_targets_Call_FEAAF1
Path_61849F:
    rep #$20
    lda.b $72
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b $66
    lda.b $72
    and.w #$FF00
    asl a
    clc
    adc.b $66
    adc.w #$8200
    sta.b $66
    nop
    nop
    bra Path_6184BE
Path_6184BE:
    bra Path_6184C0
Path_6184C0:
    bra Path_6184C2
Path_6184C2:
    bra Path_6184C4
Path_6184C4:
    bra Path_6184C6
Path_6184C6:
    bra Path_6184C8
Path_6184C8:
    bra Path_6184CA
Path_6184CA:
    bra Path_6184CC
Path_6184CC:
    bra Path_6184CE
Path_6184CE:
    bra Path_6184D0
Path_6184D0:
    clc
    lda.b $66
    sep #$20
    jml.l sorrel_targets_Call_FEAAF1

; rosemary_battle   $61C200..$61C2AE
.ORG $C200
rosemary_battle_61C200:
    lda.b $7A
    cmp.b #$0F
    beq Path_61C20A
    jml.l rosemary_battle_Call_C20707
Path_61C20A:
    pla
    pla
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b #$10
    trb.b $1E
    lda.b $4B
    pha
    lda.b #$04
    sta.b $4B
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l rosemary_battle_Call_FEAADA
    pla
    sta.b $4B
    lda.b #$10
    tsb.b $1E
    lda.b $AC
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
    lda.b $7B
    and.w #$00FF
    xba
    asl a
    clc
    adc.w #$82C0
    tay
    ldx.w #$C800
    lda.w #$00CF
    mvn $61,$7E
    tya
    clc
    adc.w #$0130
    tay
    lda.w #$00CF
    mvn $61,$7E
    lda.b $7B
    bit.w #$0010
    beq Path_61C28C
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldx.w #$0047
    bra Path_61C2A1
Path_61C28C:
    bra Path_61C28E
Path_61C28E:
    bra Path_61C290
Path_61C290:
    bra Path_61C292
Path_61C292:
    bra Path_61C294
Path_61C294:
    bra Path_61C296
Path_61C296:
    bra Path_61C298
Path_61C298:
    bra Path_61C29A
Path_61C29A:
    bra Path_61C29C
Path_61C29C:
    bra Path_61C29E
Path_61C29E:
    ldx.w #$0044
Path_61C2A1:
    dex
    bne Path_61C2A1
    plb
    ply
    plx
    pla
    ldx.b $AA
    plp
    jml.l rosemary_battle_Call_C2CDA2

; rosemary_battle   $61D680..$61D72D
.ORG $D680
rosemary_battle_61D680:
    pea.w $0C33
    lda.b #$16
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $1E
    ora.b #$10
    sta.b $1E
    jsl.l rosemary_battle_Call_FEB585
    sta.b $80
    ldx.b $AA
    phx
    lda.b $AC
    pha
    jsl.l rosemary_battle_Call_FEB911
    jsl.l rosemary_battle_Call_FEB9E5
    lda.b #$04
    sta.b $7A
    lda.b #$04
    sta.b $7B
    lda.b #$02
    sta.b $7D
    jsl.l rosemary_battle_Call_FEA414
    pla
    sta.b $AC
    plx
    stx.b $AA
    lda.b #$10
    trb.b $1E
    lda.b $4B
    pha
    lda.b #$09
    sta.b $4B
    inc.b $AA
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l rosemary_battle_Call_FEAADA
    pla
    sta.b $4B
    lda.b #$10
    tsb.b $1E
    lda.b $AC
    php
    inc.b $64
    dec.b $AA
    dec.b $AA
    dec.b $7E
    dec.b $7E
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$DB00
    ldy.w #$8A30
    lda.w #$010F
    mvn $61,$7E
    ldx.w #$DC10
    ldy.w #$8C30
    lda.w #$010F
    mvn $61,$7E
    nop
    nop
    nop
    nop
    ldx.w #$0591
Path_61D720:
    dex
    bne Path_61D720
    plb
    ply
    plx
    pla
    ldx.b $AA
    plp
    jml.l rosemary_battle_Call_C2CCD6

; rosemary_battle_guard   $61D830..$61D8BC
.ORG $D830
rosemary_battle_guard_61D830:
    php
    pha
    lda.b $46
    cmp.b #$29
    beq Path_61D83E
Path_61D838:
    pla
    plp
    jml.l rosemary_battle_guard_Call_D8DE70
Path_61D83E:
    lda.b $65
    cmp.b #$13
    bne Path_61D838
    pla
    plp
    lda.b #$10
    trb.b $1E
    lda.b $4B
    pha
    lda.b #$05
    sta.b $4B
    inc.b $AA
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l rosemary_battle_Call_FEAADA
    pla
    sta.b $4B
    lda.b #$10
    tsb.b $1E
    lda.b $AC
    php
    inc.b $64
    dec.b $AA
    dec.b $AA
    dec.b $7E
    dec.b $7E
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$DE40
    ldy.w #$8A30
    lda.w #$00AF
    mvn $61,$7E
    ldx.w #$DEF0
    ldy.w #$8C30
    lda.w #$00AF
    mvn $61,$7E
    ldx.w #$DFA0
    ldy.w #$8E30
    lda.w #$00AF
    mvn $61,$7E
    ldx.w #$E050
    ldy.w #$9030
    lda.w #$00AF
    mvn $61,$7E
    bra Path_61D8A9
Path_61D8A9:
    bra Path_61D8AB
Path_61D8AB:
    bra Path_61D8AD
Path_61D8AD:
    bra Path_61D8AF
Path_61D8AF:
    ldx.w #$0480
Path_61D8B2:
    dex
    bne Path_61D8B2
    plb
    ply
    plx
    pla
    ldx.b $AA
    plp
    rtl

; coriander_battle_clock   $61E230..$61E25F
.ORG $E230
coriander_battle_clock_61E230:
    tax
    lda.l $FD9800,x
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $46
    cmp.b #$29
    beq Path_61E253
    clc
    nop
    nop
    lda.b $1E
    ora.b #$10
    sta.b $1E
    jml.l rosemary_battle_guard_Call_D8DE70
Path_61E253:
    clc
    sep #$20
    lda.b $1E
    ora.b #$10
    sta.b $1E
    jml.l coriander_battle_clock_Call_61D830

; coriander_growth_guard   $61E2E8..$61E3B0
.ORG $E2E8
coriander_growth_guard_61E2E8:
    lda.b $3D
    eor.b #$03
    beq Path_61E325
    eor.b #$01
    bne Path_61E30E
    rep #$20
    lda.b $7A
    eor.w #$150C
    beq Path_61E30A
    bra Path_61E2FD
Path_61E2FD:
    lda.w #$9A5E
    sta.b $AA
    sep #$20
    lda.b $1E
    jml.l coriander_growth_guard_Call_C0FF0D
Path_61E30A:
    jml.l coriander_growth_guard_Call_61E509
Path_61E30E:
    bra Path_61E310
Path_61E310:
    bra Path_61E312
Path_61E312:
    bra Path_61E314
Path_61E314:
    bra Path_61E316
Path_61E316:
    rep #$20
    lda.w #$9A5E
    sta.b $AA
    sep #$20
    lda.b $1E
    jml.l coriander_growth_guard_Call_C0FF0D
Path_61E325:
    rep #$20
    lda.b $7A
    eor.w #$0510
    beq Path_61E341
    bit.w #$0000
    bit.w #$0000
    lda.w #$9A5E
    sta.b $AA
    sep #$20
    lda.b $1E
    jml.l coriander_growth_guard_Call_C0FF0D
Path_61E341:
    lda.w #$9A5E
    sta.b $AA
    sep #$20
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b #$10
    trb.b $1E
    lda.b $4B
    pha
    lda.b #$04
    sta.b $4B
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l rosemary_battle_Call_FEAADA
    pla
    sta.b $4B
    lda.b #$10
    tsb.b $1E
    lda.b $AC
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
    ldx.w #$E600
    ldy.w #$8CE0
    lda.w #$00BF
    mvn $61,$7E
    ldx.w #$E6C0
    ldy.w #$8EE0
    lda.w #$00BF
    mvn $61,$7E
    bra Path_61E395
Path_61E395:
    bra Path_61E397
Path_61E397:
    bra Path_61E399
Path_61E399:
    bra Path_61E39B
Path_61E39B:
    bra Path_61E39D
Path_61E39D:
    bra Path_61E39F
Path_61E39F:
    bra Path_61E3A1
Path_61E3A1:
    bra Path_61E3A3
Path_61E3A3:
    ldx.w #$007E
Path_61E3A6:
    dex
    bne Path_61E3A6
    plb
    ply
    plx
    pla
    ldx.b $AA
    plp
    rtl

; coriander_growth_guard   $61E3E2..$61E48C
.ORG $E3E2
coriander_growth_guard_61E3E2:
    lda.b $3D
    bne Path_61E403
    rep #$20
    lda.b $7A
    eor.w #$150E
    beq Path_61E401
    nop
    nop
    nop
    nop
    nop
    lda.w #$9A5E
    sta.b $AA
    sep #$20
    lda.b $1E
    jml.l coriander_growth_guard_Call_D8DB70
Path_61E401:
    bra Path_61E420
Path_61E403:
    nop
    nop
    nop
    nop
    bit.b #$00
    bit.b #$00
    bit.b #$00
    bit.b #$00
    bit.b #$00
    rep #$20
    lda.w #$9A5E
    sta.b $AA
    sep #$20
    lda.b $1E
    jml.l coriander_growth_guard_Call_D8DB70
Path_61E420:
    bra Path_61E422
Path_61E422:
    bra Path_61E424
Path_61E424:
    nop
    lda.w #$9A5E
    sta.b $AA
    sep #$20
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b #$10
    trb.b $1E
    lda.b $4B
    pha
    lda.b #$04
    sta.b $4B
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l rosemary_battle_Call_FEAADA
    pla
    sta.b $4B
    lda.b #$10
    tsb.b $1E
    lda.b $AC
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
    ldx.w #$E800
    ldy.w #$ACC0
    lda.w #$00EF
    mvn $61,$7E
    ldx.w #$E8F0
    ldy.w #$AEC0
    lda.w #$00EF
    mvn $61,$7E
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldx.w #$0298
Path_61E482:
    dex
    bne Path_61E482
    plb
    ply
    plx
    pla
    ldx.b $AA
    plp
    rtl

; coriander_growth_guard   $61E509..$61E593
.ORG $E509
coriander_growth_guard_61E509:
    lda.w #$9A5E
    sta.b $AA
    sep #$20
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b #$10
    trb.b $1E
    lda.b $4B
    pha
    lda.b #$03
    sta.b $4B
    inc.b $AA
    inc.b $AA
    inc.b $7E
    inc.b $7E
    inc.b $7E
    inc.b $7E
    jsl.l rosemary_battle_Call_FEAADA
    pla
    sta.b $4B
    lda.b #$10
    tsb.b $1E
    lda.b $AC
    php
    inc.b $64
    inc.b $64
    dec.b $AA
    dec.b $AA
    dec.b $7E
    dec.b $7E
    dec.b $7E
    dec.b $7E
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$AA90
    ldy.w #$AA50
    lda.w #$004F
    mvn $7E,$7E
    ldx.w #$B090
    ldy.w #$B050
    lda.w #$004F
    mvn $7E,$7E
    ldx.w #$EA00
    ldy.w #$AC50
    lda.w #$015F
    mvn $61,$7E
    ldx.w #$EB60
    ldy.w #$AE50
    lda.w #$015F
    mvn $61,$7E
    nop
    nop
    nop
    nop
    nop
    ldx.w #$0551
Path_61E589:
    dex
    bne Path_61E589
    plb
    ply
    plx
    pla
    ldx.b $AA
    plp
    rtl
