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
.DEFINE jasmine_Call_687300_local $7300
.DEFINE oleander_cancel_Call_68C700_local $C700
.DEFINE ArmyFormation_Call_681000 $681000
.DEFINE ArmyFormation_Call_68BC00 $68BC00
.DEFINE ArmyFormation_Call_68D000 $68D000
.DEFINE ArmyFormation_Call_695400 $695400
.DEFINE ArmyFormation_Call_69A300 $69A300
.DEFINE ArmyBanner_Call_C30FAD $C30FAD
.DEFINE jasmine_Call_EA0EE0 $EA0EE0
.DEFINE jasmine_Call_EA0EE9 $EA0EE9
.DEFINE Counter_Call_ED62B0 $ED62B0
.DEFINE jasmine_Call_ED6B60 $ED6B60
.DEFINE Counter_Call_ED7180 $ED7180
.DEFINE Counter_Call_ED771C $ED771C
.DEFINE oleander_cancel_Call_FEAADA $FEAADA

; oleander_cancel   $687100..$6871B7
.ORG $7100
oleander_cancel_687100:
    cmp.w #$0B3C
    bne Path_68711F
    lda.b $AA
    and.w #$00FF
    tax
    lda.l $687000,x
    and.w #$00FF
    beq Path_68711F
    tax
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    beq Path_687126
Path_68711F:
    jmp.w oleander_cancel_Call_68C700_local
    jml.l oleander_cancel_Call_FEAADA
Path_687126:
    lda.b $AA
    cmp.l $686F00,x
    bne Path_68711F
    lda.b $9E
    cmp.l $686F02,x
    beq Path_68713E
Path_687136:
    txa
    clc
    adc.w #$0012
    tax
    bra Path_687126
Path_68713E:
    lda.b $7E
    cmp.l $686F04,x
    bne Path_687136
    lda.b $80
    cmp.l $686F06,x
    bne Path_68711F
    lda.b $4B
    and.w #$00FF
    cmp.l $686F0E,x
    bne Path_68711F
    phx
    lda.l $686F10,x
    tax
Path_68715F:
    dex
    bne Path_68715F
    plx
    phx
    sep #$20
    cpx.w #$0000
    bcs Path_68716D
    inc.b $AA
Path_68716D:
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l oleander_cancel_Call_FEAADA
    inc.b $64
    dec.b $AA
    dec.b $7E
    dec.b $7E
    rep #$30
    plx
    sta $03,s
    cpx.w #$0000
    bcs Path_68718F
    sep #$20
    dec.b $AA
    rep #$20
Path_68718F:
    phy
    phb
    lda.l $686F08,x
    pha
    lda.l $686F0A,x
    tay
    phy
    lda.l $686F0C,x
    tax
    lda $03,s
    mvn $68,$7E
    pla
    clc
    adc.w #$0200
    tay
    pla
    mvn $68,$7E
    plb
    ply
    plx
    pla
    plp
    ldx.b $AA
    rtl

; jasmine   $68742C..$6874BE
.ORG $742C
jasmine_68742C:
    plx
    pla
    plp
    jml.l jasmine_Call_EA0EE0
Path_687433:
    txa
    clc
    adc.w #$0012
    tax
    bra Path_68743C
    tax
Path_68743C:
    lda.b $AA
    cmp.l $687500,x
    bne jasmine_68742C
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne jasmine_68742C
    lda.b $9E
    cmp.l $687502,x
    bne Path_687433
    lda.b $7E
    cmp.l $687504,x
    bne Path_687433
    lda.b $80
    cmp.l $687506,x
    bne jasmine_68742C
    lda.b $4B
    and.w #$00FF
    cmp.l $68750E,x
    bne jasmine_68742C
    txa
    pha
    lda.l $687510,x
    tax
Path_687478:
    dex
    bne Path_687478
    sep #$20
    inc.b $AA
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l oleander_cancel_Call_FEAADA
    inc.b $64
    dec.b $AA
    dec.b $AA
    dec.b $7E
    dec.b $7E
    rep #$30
    plx
    phy
    phb
    lda.l $687508,x
    pha
    lda.l $68750A,x
    tay
    phy
    lda.l $68750C,x
    tax
    lda $03,s
    mvn $68,$7E
    pla
    clc
    adc.w #$0200
    tay
    pla
    mvn $68,$7E
    plb
    ply
    plx
    pla
    plp
    ldx.b $AA
    rtl

; oleander_cancel   $688210..$6882AE
.ORG $8210
oleander_cancel_688210:
    phx
    lda.b $AA
    and.w #$00FF
    tax
    lda.l $687000,x
    and.w #$00FF
    bne Path_68822F
Path_688220:
    plx
    pla
    plp
    jml.l jasmine_Call_EA0EE0
Path_688227:
    txa
    clc
    adc.w #$0012
    tax
    bra Path_688230
Path_68822F:
    tax
Path_688230:
    lda.b $AA
    cmp.l $688300,x
    bne Path_688220
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_688220
    lda.b $9E
    cmp.l $688302,x
    bne Path_688227
    lda.b $7E
    cmp.l $688304,x
    bne Path_688227
    lda.b $80
    cmp.l $688306,x
    bne Path_688220
    lda.b $4B
    and.w #$00FF
    cmp.l $68830E,x
    bne Path_688220
    txa
    pha
    lda.l $688310,x
    tax
Path_68826C:
    dex
    bne Path_68826C
    sep #$20
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l oleander_cancel_Call_FEAADA
    inc.b $64
    dec.b $AA
    dec.b $7E
    dec.b $7E
    rep #$30
    plx
    phy
    phb
    lda.l $688308,x
    pha
    lda.l $68830A,x
    tay
    phy
    lda.l $68830C,x
    tax
    lda $03,s
    mvn $68,$7E
    pla
    clc
    adc.w #$0200
    tay
    pla
    mvn $68,$7E
    plb
    ply
    plx
    pla
    plp
    ldx.b $AA
    rtl

; jasmine   $6885FD..$6886BA
.ORG $85FD
jasmine_6885FD:
    jmp.w jasmine_Call_687300_local
    rep #$20
    lda.l $7ED51B
    cmp.w #$0B4A
    beq Path_688614
    lda.b $80
    cmp.w #$0007
    jml.l jasmine_Call_EA0EE9
Path_688614:
    nop
    nop
    nop
    nop
    nop
    nop
    bra Path_68861C
Path_68861C:
    phx
    lda.b $AA
    and.w #$00FF
    asl a
    tax
    lda.l $688000,x
    bmi jasmine_6885FD
    bne Path_68863B
Path_68862C:
    plx
    pla
    plp
    jml.l jasmine_Call_ED6B60
Path_688633:
    txa
    clc
    adc.w #$0012
    tax
    bra Path_68863C
Path_68863B:
    tax
Path_68863C:
    lda.b $AA
    cmp.l $689900,x
    bne Path_68862C
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_68862C
    lda.b $9E
    cmp.l $689902,x
    bne Path_688633
    lda.b $7E
    cmp.l $689904,x
    bne Path_688633
    lda.b $80
    cmp.l $689906,x
    bne Path_68862C
    lda.b $4B
    and.w #$00FF
    cmp.l $68990E,x
    bne Path_68862C
    txa
    pha
    lda.l $689910,x
    tax
Path_688678:
    dex
    bne Path_688678
    sep #$20
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l oleander_cancel_Call_FEAADA
    inc.b $64
    dec.b $AA
    dec.b $7E
    dec.b $7E
    rep #$30
    plx
    phy
    phb
    lda.l $689908,x
    pha
    lda.l $68990A,x
    tay
    phy
    lda.l $68990C,x
    tax
    lda $03,s
    mvn $68,$7E
    pla
    clc
    adc.w #$0200
    tay
    pla
    mvn $68,$7E
    plb
    ply
    plx
    pla
    plp
    ldx.b $AA
    rtl

; ArmyFormation   $68B600..$68B61C
.ORG $B600
ArmyFormation_68B600:
    lda.l $0003D7
    sec
    sbc.w #$FD52
    cmp.w #$0004
    bcs Path_68B659
    lda.l $0003D6
    asl a
    tax
    lda.l $682D00,x
    beq ArmyFormation_68B633
    jml.l ArmyFormation_Call_68D000

; ArmyBanner   $68B61F..$68B632
.ORG $B61F
ArmyBanner_68B61F:
    sta.b $08
    stz.b $07
    ldx.w #$000A
Path_68B626:
    dex
    bne Path_68B626
    bit.w #$0000
    bit.w #$0000
    jml.l ArmyBanner_Call_C30FAD

; ArmyFormation   $68B633..$68B676
.ORG $B633
ArmyFormation_68B633:
    lda.w $0085
    asl a
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    ldx.w #$0007
Path_68B649:
    dex
    bne Path_68B649
    bra Path_68B64E
Path_68B64E:
    bra Path_68B650
Path_68B650:
    bra Path_68B652
Path_68B652:
    bit.w #$0000
    jml.l ArmyBanner_Call_C30FAD
Path_68B659:
    jml.l ArmyFormation_Call_68BC00
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    ldx.w #$000D
Path_68B66F:
    dex
    bne Path_68B66F
    nop
    jml.l ArmyBanner_Call_C30FAD

; ArmyFormation   $68BC00..$68BC6C
.ORG $BC00
ArmyFormation_68BC00:
    cmp.w #$0076
    bne Path_68BC51
    lda.l $0003D6
    and.w #$00FF
    asl a
    tax
    lda.l $68BD00,x
    beq Path_68BC31
    tay
    sty.b $0C
    lda.w #$6800
    sta.b $08
    stz.b $07
    ldx.w #$0006
Path_68BC21:
    dex
    bne Path_68BC21
    bra Path_68BC26
Path_68BC26:
    bra Path_68BC28
Path_68BC28:
    bra Path_68BC2A
Path_68BC2A:
    bit.w #$0000
    jml.l ArmyBanner_Call_C30FAD
Path_68BC31:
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
Path_68BC47:
    dex
    bne Path_68BC47
    bit.w #$0000
    jml.l ArmyBanner_Call_C30FAD
Path_68BC51:
    cmp.w #$0007
    bcs Path_68BC9B
    lda.l $0003D6
    sbc.w #$55FF
    asl a
    tax
    lda.l $681700,x
    bne Path_68BC69
    jml.l ArmyFormation_Call_695400
Path_68BC69:
    jml.l ArmyFormation_Call_681000

; ArmyBanner   $68BC6F..$68BC80
.ORG $BC6F
ArmyBanner_68BC6F:
    sta.b $08
    stz.b $07
    ldx.w #$0006
Path_68BC76:
    dex
    bne Path_68BC76
    nop
    bit.w #$0000
    jml.l ArmyBanner_Call_C30FAD

; ArmyFormation   $68BC81..$68BCBF
.ORG $BC81
ArmyFormation_68BC81:
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    ldx.w #$0005
Path_68BC93:
    dex
    bne Path_68BC93
    nop
    jml.l ArmyBanner_Call_C30FAD
Path_68BC9B:
    jml.l ArmyFormation_Call_69A300
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    ldx.w #$0008
Path_68BCB1:
    dex
    bne Path_68BCB1
    bra Path_68BCB6
Path_68BCB6:
    bit.w #$0000
    bit.w #$0000
    jml.l ArmyBanner_Call_C30FAD

; Counter   $68C200..$68C27A
.ORG $C200
Counter_68C200:
    php
    rep #$20
    pha
    sep #$20
    lda.b $2A
    bne Counter_68C27B
    lda.b $AC
    cmp.b #$FD
    bne Path_68C277
    lda.b $4B
    cmp.b #$08
    bne Path_68C277
    rep #$20
    lda.b $7E
    cmp.w #$0404
    bne 117 ; to $68C294
    lda.b $AA
    cmp.w #$02A8
    beq Path_68C255
    cmp.w #$02B8
    bne 105 ; to $68C294
    lda.b $80
    cmp.w #$0007
    bne 98 ; to $68C294
    sep #$20
    lda.b #$02
    sta.b $4B
    rep #$20
    pla
    plp
    jsl.l jasmine_Call_EA0EE0
    php
    pha
    lda.b #$08
    sta.b $4B
    phx
    ldx.w #$035C
Path_68C24A:
    dex
    bne Path_68C24A
    plx
    lda.b #$04
    sta.b $64
    pla
    plp
    rtl
Path_68C255:
    lda.b $80
    cmp.w #$0005
    bne 56 ; to $68C294
    sep #$20
    lda.b #$02
    sta.b $4B
    rep #$20
    pla
    plp
    jsl.l jasmine_Call_EA0EE0
    php
    pha
    lda.b #$08
    sta.b $4B
    lda.b #$03
    sta.b $64
    pla
    plp
    rtl
Path_68C277:
    jml.l Counter_Call_ED7180

; Counter   $68C27B..$68C289
.ORG $C27B
Counter_68C27B:
    cmp.b #$03
    beq Path_68C282
    jmp.w Counter_68C2D8
Path_68C282:
    lda.l $7ED51B
    jml.l Counter_Call_ED62B0

; Counter   $68C2CB..$68C2D7
.ORG $C2CB
Counter_68C2CB:
    lda.l $7ED51C
    cmp.b #$0B
    rep #$20
    bne -74 ; to $68C28B
    jmp.w oleander_cancel_688210

; Counter   $68C2D8..$68C2F0
.ORG $C2D8
Counter_68C2D8:
    jml.l Counter_Call_ED771C
    cmp.b #$4A
    beq -52 ; to $68C2AC
    bcs 30 ; to $68C300
    cmp.b #$3C
    beq Counter_68C2CB
    rep #$20
    lda.b $80
    cmp.w #$0007
    jml.l jasmine_Call_EA0EE9
