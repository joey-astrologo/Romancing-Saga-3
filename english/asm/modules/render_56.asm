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
.DEFINE army_strategy_Call_56125E $56125E
.DEFINE army_calls_Call_561396 $561396
.DEFINE army_calls_Call_5613DC $5613DC
.DEFINE army_calls_Call_56141C $56141C
.DEFINE army_calls_Call_56145A $56145A
.DEFINE army_calls_Call_56149A $56149A
.DEFINE army_calls_Call_5614DC $5614DC
.DEFINE army_calls_Call_562498 $562498
.DEFINE army_calls_Call_562580 $562580
.DEFINE army_calls_Call_562694 $562694
.DEFINE army_calls_Call_5626DA $5626DA
.DEFINE army_strategy_Call_587A5B $587A5B
.DEFINE army_calls_Call_587C61 $587C61
.DEFINE army_calls_Call_650519 $650519
.DEFINE army_calls_Call_65562C $65562C
.DEFINE army_calls_Call_C3084F $C3084F
.DEFINE army_strategy_Call_C30FAD $C30FAD
.DEFINE army_strategy_Call_C311CA $C311CA

; army_calls   $5602FA..$560307
.ORG $02FA
army_calls_5602FA:
    tya
    bit.w #$4000
    beq Path_560304
    jml.l army_calls_Call_561396
Path_560304:
    jml.l army_calls_Call_5613DC

; army_strategy   $56125E..$5612F6
.ORG $125E
army_strategy_56125E:
    lda.l $559A9A,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0222
Path_56128C:
    dex
    bne Path_56128C
    ldx.w #$0002
Path_561292:
    dex
    bne Path_561292
    bra Path_561297
Path_561297:
    bra Path_561299
Path_561299:
    bra Path_56129B
Path_56129B:
    bit.w #$0000
    sep #$20
    jml.l army_strategy_Call_C311CA
    cmp.w #$C6ED
    bcc Path_5612D2
    cmp.w #$C7C6
    bcc Path_5612CE
    lda.w $0085
    asl a
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    bit.w #$0000
    bit.w #$0000
    bra Path_5612C9
Path_5612C9:
    nop
    jml.l army_strategy_Call_C30FAD
Path_5612CE:
    jml.l army_strategy_Call_56125E
Path_5612D2:
    jml.l army_strategy_Call_587A5B
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    nop
    jml.l army_strategy_Call_C30FAD

; army_calls   $56132C..$561394
.ORG $132C
army_calls_56132C:
    txa
    sec
    sbc.w #$A580
    cmp.w #$0499
    bcs Path_561370
    lda.w $C95B
    cmp.w #$C935
    beq Path_561368
    cmp.w #$D4B4
    beq Path_56136C
    jml.l army_calls_Call_587C61
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    ldx.w #$0003
Path_561359:
    dex
    bne Path_561359
    bra Path_56135E
Path_56135E:
    bit.w #$0000
    bit.w #$0000
    jml.l army_strategy_Call_C30FAD
Path_561368:
    jml.l army_calls_Call_562694
Path_56136C:
    jml.l army_calls_Call_5626DA
Path_561370:
    lda.w $0085
    asl a
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    ldx.w #$0006
Path_561386:
    dex
    bne Path_561386
    nop
    nop
    bit.w #$0000
    bit.w #$0000
    jml.l army_strategy_Call_C30FAD

; army_calls   $561396..$56141A
.ORG $1396
army_calls_561396:
    lda.l $5642AC,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0222
Path_5613C4:
    dex
    bne Path_5613C4
    ldx.w #$0002
Path_5613CA:
    dex
    bne Path_5613CA
    bra Path_5613CF
Path_5613CF:
    bra Path_5613D1
Path_5613D1:
    bra Path_5613D3
Path_5613D3:
    bit.w #$0000
    sep #$20
    jml.l army_strategy_Call_C311CA
    lda.l $5642AC,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0223
Path_56140A:
    dex
    bne Path_56140A
    ldx.w #$0004
Path_561410:
    dex
    bne Path_561410
    nop
    nop
    sep #$20
    jml.l army_strategy_Call_C311CA

; army_calls   $56141C..$56151C
.ORG $141C
army_calls_56141C:
    lda.l $5642AC,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0221
Path_56144A:
    dex
    bne Path_56144A
    ldx.w #$0004
Path_561450:
    dex
    bne Path_561450
    nop
    sep #$20
    jml.l army_strategy_Call_C311CA
    lda.l $5642AC,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0222
Path_561488:
    dex
    bne Path_561488
    ldx.w #$0004
Path_56148E:
    dex
    bne Path_56148E
    bit.w #$0000
    sep #$20
    jml.l army_strategy_Call_C311CA
    lda.l $5663E4,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0220
Path_5614C8:
    dex
    bne Path_5614C8
    ldx.w #$0003
Path_5614CE:
    dex
    bne Path_5614CE
    bra Path_5614D3
Path_5614D3:
    bit.w #$0000
    sep #$20
    jml.l army_strategy_Call_C311CA
    lda.l $5663E4,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0221
Path_56150A:
    dex
    bne Path_56150A
    ldx.w #$0003
Path_561510:
    dex
    bne Path_561510
    nop
    nop
    nop
    nop
    sep #$20
    jml.l army_strategy_Call_C311CA

; army_calls   $562498..$562692
.ORG $2498
army_calls_562498:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    lda.l $557E02,x
    sta.w $0000,y
    inc a
    sta.w $0002,y
    clc
    adc.w #$0010
    sta.w $0042,y
    dec a
    sta.w $0040,y
    tya
    sta.b $2C
    lda.l $557E0A,x
    clc
    adc.b $2C
    dec a
    dec a
    tay
    lda.l $557E0A,x
    lsr a
    dec a
    clc
    adc.l $557E02,x
    sta.w $0000,y
    clc
    adc.w #$0010
    sta.w $0040,y
    ply
    lda.l $557E04,x
    sta.w $051C,y
    sta.w $052E,y
    clc
    adc.w #$0080
    sta.w $0525,y
    sta.w $0537,y
    lda.l $557E06,x
    sta.w $0520,y
    sta.w $0532,y
    lda.l $557E08,x
    sta.w $0529,y
    sta.w $053B,y
    lda.l $557E0A,x
    sta.w $0511,y
    sta.w $051A,y
    lda.l $557E0C,x
    sta.w $0535,y
    sta.w $053E,y
    lda.l $557E0E,x
    sta.w $0523,y
    sta.w $052C,y
    sep #$20
    lda.b #$51
    sta.w $0522,y
    sta.w $052B,y
    sta.w $0534,y
    sta.w $053D,y
    lda.l $00041E
    sta.b $DC
    lda.l $00041F
    sta.b $DE
    jml.l army_calls_Call_C3084F
    phy
    rep #$20
    txa
    tay
    lda.l $000407
    tax
    cmp.w #$8200
    bcc Path_562575
    jml.l army_calls_Call_562498
Path_562575:
    txa
    bmi Path_56257C
    jml.l army_calls_Call_650519
Path_56257C:
    jml.l army_calls_Call_65562C
    eor.w #$FFFF
    asl a
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $650000,x
    sta.l $0003DC
    lda.l $650001,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0225
Path_5625AE:
    dex
    bne Path_5625AE
    ldx.w #$0002
Path_5625B4:
    dex
    bne Path_5625B4
    bra Path_5625B9
Path_5625B9:
    bra Path_5625BB
Path_5625BB:
    bra Path_5625BD
Path_5625BD:
    bit.w #$0000
    sep #$20
    jml.l army_strategy_Call_C311CA
    cmp.w #$BF00
    bcc Path_5625CF
    jml.l army_calls_Call_562580
Path_5625CF:
    eor.w #$FFFF
    asl a
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0227
Path_5625FD:
    dex
    bne Path_5625FD
    ldx.w #$0003
Path_562603:
    dex
    bne Path_562603
    bra Path_562608
Path_562608:
    bra Path_56260A
Path_56260A:
    sep #$20
    jml.l army_strategy_Call_C311CA
    lda.l $55B7F8,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0226
Path_56263E:
    dex
    bne Path_56263E
    ldx.w #$0003
Path_562644:
    dex
    bne Path_562644
    nop
    bit.w #$0000
    bit.w #$0000
    sep #$20
    jml.l army_strategy_Call_C311CA
    lda.l $559A9A,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0225
Path_562682:
    dex
    bne Path_562682
    ldx.w #$0004
Path_562688:
    dex
    bne Path_562688
    bra Path_56268D
Path_56268D:
    sep #$20
    jml.l army_strategy_Call_C311CA

; army_calls   $562694..$5626D8
.ORG $2694
army_calls_562694:
    lda.l $55B7F8,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0226
Path_5626C2:
    dex
    bne Path_5626C2
    ldx.w #$0002
Path_5626C8:
    dex
    bne Path_5626C8
    nop
    nop
    bit.w #$0000
    bit.w #$0000
    sep #$20
    jml.l army_strategy_Call_C311CA

; army_calls   $5626DA..$562716
.ORG $26DA
army_calls_5626DA:
    lda.l $559A9A,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0225
Path_562708:
    dex
    bne Path_562708
    ldx.w #$0004
Path_56270E:
    dex
    bne Path_56270E
    sep #$20
    jml.l army_strategy_Call_C311CA

; army_calls   $56561E..$56562B
.ORG $561E
army_calls_56561E:
    tya
    bit.w #$4000
    beq Path_565628
    jml.l army_calls_Call_56141C
Path_565628:
    jml.l army_calls_Call_56145A

; army_calls   $565748..$565755
.ORG $5748
army_calls_565748:
    tya
    bit.w #$4000
    beq Path_565752
    jml.l army_calls_Call_56149A
Path_565752:
    jml.l army_calls_Call_5614DC

; army_strategy   $567470..$5674B3
.ORG $7470
army_strategy_567470:
    lda.l $560ED6,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0221
Path_56749E:
    dex
    bne Path_56749E
    ldx.w #$0003
Path_5674A4:
    dex
    bne Path_5674A4
    bra Path_5674A9
Path_5674A9:
    bra Path_5674AB
Path_5674AB:
    bit.w #$0000
    sep #$20
    jml.l army_strategy_Call_C311CA
