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
.DEFINE clove_impale_Call_5EA000_local $A000
.DEFINE anise_peck_Call_5EA033_local $A033
.DEFINE anise_peck_Call_5EA074_local $A074
.DEFINE clove_impale_Call_5EAC60_local $AC60
.DEFINE dahlia_fix_Call_5EB030_local $B030
.DEFINE dahlia_fix_Call_5EB3C5_local $B3C5
.DEFINE clove_impale_Call_5ECB99_local $CB99
.DEFINE oregano_battle_Call_5EF7E0_local $F7E0
.DEFINE fennel_mastery_Call_5EF840_local $F840
.DEFINE ash_Call_5D4010 $5D4010
.DEFINE ash_Call_5D4080 $5D4080
.DEFINE ash_Call_5E6003 $5E6003
.DEFINE parsley_battle_Call_60EB60 $60EB60
.DEFINE dahlia_fix_Call_6D5405 $6D5405
.DEFINE marigold_robin_Call_6DB210 $6DB210
.DEFINE dahlia_fix_Call_6E1100 $6E1100
.DEFINE dahlia_fix_Call_6E1200 $6E1200
.DEFINE dahlia_fix_Call_6E1300 $6E1300
.DEFINE dahlia_fix_Call_6E3600 $6E3600
.DEFINE ash_Call_C2067C $C2067C
.DEFINE ash_Call_C2CC7C $C2CC7C
.DEFINE parsley_battle_Call_ED5EBD $ED5EBD
.DEFINE ash_Call_FEA414 $FEA414
.DEFINE clove_impale_Call_FEAADA $FEAADA
.DEFINE saffron_actions_Call_FEAADC $FEAADC
.DEFINE ash_Call_FEBD77 $FEBD77

; ash   $5E6000..$5E6041
.ORG $6000
ash_5E6000:
    pea.w $CBF4
    jsl.l ash_Call_5D4010
    sta.b $80
    ldx.w #$FC20
    stx.w $1919
    jsl.l ash_Call_FEBD77
    lda.b $1B
    ora.b #$08
    sta.b $1B
    lda.b #$19
    sta.w $191F
    lda.b #$04
    sta.b $7A
    lda.b #$01
    sta.b $7B
    lda.b #$02
    sta.b $7D
    ldx.b $AA
    phx
    lda.b $AC
    pha
    jsl.l ash_Call_FEA414
    pla
    sta.b $AC
    plx
    stx.b $AA
    jsl.l ash_Call_5D4080
    jml.l ash_Call_C2CC7C

; ash   $5E6100..$5E614B
.ORG $6100
ash_5E6100:
    ldx.w #$0280
    rep #$20
    lda $01,s
    cmp.w #$CC40
    beq Path_5E6114
    sep #$20
    lda.b #$08
    jml.l ash_Call_C2067C
Path_5E6114:
    pla
    sep #$20
    lda.b #$08
    sta.b $C0
    sta.b $4B
    stx.b $AA
    sep #$20
    lda.b $BF
    sta.l $004202
    lda.b $C0
    sta.l $004203
    nop
    nop
    nop
    nop
    rep #$20
    lda.l $004216
    sta.b $C4
    rep #$20
    lda.b $C4
    clc
    adc.b $AA
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    jml.l ash_Call_5E6003

; clove_impale   $5E6C10..$5E6C1D
.ORG $6C10
clove_impale_5E6C10:
    jmp.w clove_impale_Call_5EAC60_local
    jmp.w clove_impale_Call_5EA000_local
    jmp.w clove_impale_Call_5ECB99_local
    plp
    jml.l clove_impale_Call_FEAADA

; clove_actions   $5EB400..$5EB447
.ORG $B400
clove_actions_5EB400:
    ldy.w #$0171
Path_5EB403:
    dey
    bne Path_5EB403
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l clove_impale_Call_FEAADA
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
    ldx.w #$B820
    ldy.w #$A690
    lda.w #$007F
    mvn $5E,$7E
    ldy.w #$A890
    lda.w #$007F
    mvn $5E,$7E
    bra Path_5EB438
Path_5EB438:
    bra Path_5EB43A
Path_5EB43A:
    bra Path_5EB43C
Path_5EB43C:
    ldx.w #$016F
Path_5EB43F:
    dex
    bne Path_5EB43F
    plb
    ply
    plx
    pla
    plp
    rtl

; clove_actions   $5EB480..$5EB4D1
.ORG $B480
clove_actions_5EB480:
    ldy.w #$028B
Path_5EB483:
    dey
    bne Path_5EB483
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l clove_impale_Call_FEAADA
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
    ldx.w #$B920
    ldy.w #$B470
    lda.w #$007F
    mvn $5E,$7E
    ldy.w #$B670
    lda.w #$007F
    mvn $5E,$7E
    bra Path_5EB4B8
Path_5EB4B8:
    bra Path_5EB4BA
Path_5EB4BA:
    bra Path_5EB4BC
Path_5EB4BC:
    bra Path_5EB4BE
Path_5EB4BE:
    bra Path_5EB4C0
Path_5EB4C0:
    bra Path_5EB4C2
Path_5EB4C2:
    bra Path_5EB4C4
Path_5EB4C4:
    bra Path_5EB4C6
Path_5EB4C6:
    ldx.w #$0286
Path_5EB4C9:
    dex
    bne Path_5EB4C9
    plb
    ply
    plx
    pla
    plp
    rtl

; clove_actions   $5EB580..$5EB5C5
.ORG $B580
clove_actions_5EB580:
    ldy.w #$0246
Path_5EB583:
    dey
    bne Path_5EB583
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l clove_impale_Call_FEAADA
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
    ldx.w #$BBA0
    ldy.w #$B470
    lda.w #$00AF
    mvn $5E,$7E
    ldy.w #$B670
    lda.w #$00AF
    mvn $5E,$7E
    bra Path_5EB5B8
Path_5EB5B8:
    bra Path_5EB5BA
Path_5EB5BA:
    ldx.w #$0244
Path_5EB5BD:
    dex
    bne Path_5EB5BD
    plb
    ply
    plx
    pla
    plp
    rtl

; clove_actions   $5EB600..$5EB651
.ORG $B600
clove_actions_5EB600:
    ldy.w #$035A
Path_5EB603:
    dey
    bne Path_5EB603
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l clove_impale_Call_FEAADA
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
    ldx.w #$BD00
    ldy.w #$A430
    lda.w #$007F
    mvn $5E,$7E
    ldy.w #$A630
    lda.w #$007F
    mvn $5E,$7E
    bra Path_5EB638
Path_5EB638:
    bra Path_5EB63A
Path_5EB63A:
    bra Path_5EB63C
Path_5EB63C:
    bra Path_5EB63E
Path_5EB63E:
    bra Path_5EB640
Path_5EB640:
    bra Path_5EB642
Path_5EB642:
    bra Path_5EB644
Path_5EB644:
    bra Path_5EB646
Path_5EB646:
    ldx.w #$0357
Path_5EB649:
    dex
    bne Path_5EB649
    plb
    ply
    plx
    pla
    plp
    rtl

; clove_actions   $5EB710..$5EB756
.ORG $B710
clove_actions_5EB710:
    ldy.w #$0245
Path_5EB713:
    dey
    bne Path_5EB713
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l clove_impale_Call_FEAADA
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
    ldx.w #$BBA0
    ldy.w #$B470
    lda.w #$00AF
    mvn $5E,$7E
    ldy.w #$B670
    lda.w #$00AF
    mvn $5E,$7E
    nop
    nop
    nop
    nop
    nop
    ldx.w #$0243
Path_5EB74E:
    dex
    bne Path_5EB74E
    plb
    ply
    plx
    pla
    plp
    rtl

; clove_actions   $5EB790..$5EB7D4
.ORG $B790
clove_actions_5EB790:
    ldy.w #$0246
Path_5EB793:
    dey
    bne Path_5EB793
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l clove_impale_Call_FEAADA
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
    ldx.w #$BBA0
    ldy.w #$9670
    lda.w #$00AF
    mvn $5E,$7E
    ldy.w #$9870
    lda.w #$00AF
    mvn $5E,$7E
    nop
    nop
    nop
    ldx.w #$0245
Path_5EB7CC:
    dex
    bne Path_5EB7CC
    plb
    ply
    plx
    pla
    plp
    rtl

; dahlia_fix   $5ECB70..$5ECB9C
.ORG $CB70
dahlia_fix_5ECB70:
    cmp.b #$FD
    bne Path_5ECB79
    ldy.b $7E
    jmp.w dahlia_fix_Call_5EB030_local
Path_5ECB79:
    jmp.w dahlia_fix_Call_5EB3C5_local
    jml.l dahlia_fix_Call_6E1100
    cpx.w #$0B08
    bne Path_5ECB89
    jml.l dahlia_fix_Call_6D5405
Path_5ECB89:
    cpx.w #$0B10
    beq Path_5ECB91
    jmp.w dahlia_fix_Call_5EB3C5_local
Path_5ECB91:
    jml.l dahlia_fix_Call_6E3600
    jml.l dahlia_fix_Call_6E1200
    jml.l dahlia_fix_Call_6E1300

; anise_peck   $5ECC00..$5ECC53
.ORG $CC00
anise_peck_5ECC00:
    ldy.w #$0244
Path_5ECC03:
    dey
    bne Path_5ECC03
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l clove_impale_Call_FEAADA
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
    ldx.w #$BBA0
    ldy.w #$9E70
    lda.w #$00AF
    mvn $5E,$7E
    ldy.w #$A070
    lda.w #$00AF
    mvn $5E,$7E
    bra Path_5ECC38
Path_5ECC38:
    bra Path_5ECC3A
Path_5ECC3A:
    bra Path_5ECC3C
Path_5ECC3C:
    bra Path_5ECC3E
Path_5ECC3E:
    bra Path_5ECC40
Path_5ECC40:
    bra Path_5ECC42
Path_5ECC42:
    bra Path_5ECC44
Path_5ECC44:
    bra Path_5ECC46
Path_5ECC46:
    bra Path_5ECC48
Path_5ECC48:
    ldx.w #$0239
Path_5ECC4B:
    dex
    bne Path_5ECC4B
    plb
    ply
    plx
    pla
    plp
    rtl

; anise_peck   $5ECC80..$5ECCCB
.ORG $CC80
anise_peck_5ECC80:
    ldy.w #$035A
Path_5ECC83:
    dey
    bne Path_5ECC83
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l clove_impale_Call_FEAADA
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
    ldx.w #$CE00
    ldy.w #$A430
    lda.w #$007F
    mvn $5E,$7E
    ldy.w #$A630
    lda.w #$007F
    mvn $5E,$7E
    bra Path_5ECCB8
Path_5ECCB8:
    bra Path_5ECCBA
Path_5ECCBA:
    bra Path_5ECCBC
Path_5ECCBC:
    bra Path_5ECCBE
Path_5ECCBE:
    bra Path_5ECCC0
Path_5ECCC0:
    ldx.w #$034F
Path_5ECCC3:
    dex
    bne Path_5ECCC3
    plb
    ply
    plx
    pla
    plp
    rtl

; anise_peck   $5ECD00..$5ECD53
.ORG $CD00
anise_peck_5ECD00:
    ldy.w #$0245
Path_5ECD03:
    dey
    bne Path_5ECD03
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l clove_impale_Call_FEAADA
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
    ldx.w #$CF00
    ldy.w #$B470
    lda.w #$00AF
    mvn $5E,$7E
    ldy.w #$B670
    lda.w #$00AF
    mvn $5E,$7E
    bra Path_5ECD38
Path_5ECD38:
    bra Path_5ECD3A
Path_5ECD3A:
    bra Path_5ECD3C
Path_5ECD3C:
    bra Path_5ECD3E
Path_5ECD3E:
    bra Path_5ECD40
Path_5ECD40:
    bra Path_5ECD42
Path_5ECD42:
    bra Path_5ECD44
Path_5ECD44:
    bra Path_5ECD46
Path_5ECD46:
    bra Path_5ECD48
Path_5ECD48:
    ldx.w #$0239
Path_5ECD4B:
    dex
    bne Path_5ECD4B
    plb
    ply
    plx
    pla
    plp
    rtl

; anise_peck   $5ED100..$5ED124
.ORG $D100
anise_peck_5ED100:
    lda.b $7E
    cmp.w #$0105
    bne Path_5ED10E
    lda.b $80
    cmp.w #$0004
    beq Path_5ED111
Path_5ED10E:
    jmp.w anise_peck_Call_5EA074_local
Path_5ED111:
    pla
    plp
    bra Path_5ED115
Path_5ED115:
    bra Path_5ED117
Path_5ED117:
    bra Path_5ED119
Path_5ED119:
    bra Path_5ED11B
Path_5ED11B:
    bra Path_5ED11D
Path_5ED11D:
    bra Path_5ED11F
Path_5ED11F:
    ldx.w #$068D
    jmp.w anise_peck_Call_5EA033_local

; saffron_actions   $5ED350..$5ED358
.ORG $D350
saffron_actions_5ED350:
    pla
    plp
    nop
    bit.b #$00
    jml.l saffron_actions_Call_FEAADC

; parsley_battle   $5ED920..$5ED939
.ORG $D920
parsley_battle_5ED920:
    cpy.w #$0004
    bne Path_5ED92D
    cmp.w #$155B
    bne Path_5ED931
    jmp.w basil_actions_5ED940
Path_5ED92D:
    jml.l parsley_battle_Call_ED5EBD
Path_5ED931:
    cmp.w #$154C
    bne Path_5ED92D
    jml.l parsley_battle_Call_60EB60

; basil_actions   $5ED940..$5ED98A
.ORG $D940
basil_actions_5ED940:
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
    bra Path_5ED96C
Path_5ED96C:
    bra Path_5ED96E
Path_5ED96E:
    bra Path_5ED970
Path_5ED970:
    bra Path_5ED972
Path_5ED972:
    bra Path_5ED974
Path_5ED974:
    bra Path_5ED976
Path_5ED976:
    bra Path_5ED978
Path_5ED978:
    bra Path_5ED97A
Path_5ED97A:
    bra Path_5ED97C
Path_5ED97C:
    ldx.w #$1AB0
Path_5ED97F:
    dex
    bne Path_5ED97F
    plb
    ply
    ldy.w #$000F
    plx
    pla
    plp
    rtl

; basil_actions   $5ED9C0..$5ED9EA
.ORG $D9C0
basil_actions_5ED9C0:
    ldx.w #$DA80
    ldy.w #$8470
    lda.w #$003F
    mvn $5E,$7E
    ldx.w #$DAC0
    ldy.w #$8670
    lda.w #$003F
    mvn $5E,$7E
    nop
    nop
    nop
    nop
    ldx.w #$237F
Path_5ED9DF:
    dex
    bne Path_5ED9DF
    plb
    ply
    ldy.w #$000F
    plx
    pla
    plp
    rtl

; thyme_aligned   $5EDC00..$5EDC49
.ORG $DC00
thyme_aligned_5EDC00:
    phx
    phy
    phb
    ldx.w #$E000
    ldy.w #$8440
    lda.w #$00AF
    mvn $5E,$7E
    ldx.w #$E0B0
    ldy.w #$8640
    lda.w #$00AF
    mvn $5E,$7E
    ldx.w #$2F70
    ldy.w #$82A0
    lda.w #$004F
    mvn $EF,$7E
    ldx.w #$4830
    ldy.w #$88A0
    lda.w #$004F
    mvn $EF,$7E
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldx.w #$147D
Path_5EDC3E:
    dex
    bne Path_5EDC3E
    plb
    ply
    ldy.w #$0001
    plx
    pla
    plp
    rtl

; thyme_aligned   $5EDC80..$5EDCAB
.ORG $DC80
thyme_aligned_5EDC80:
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
    nop
    nop
    ldx.w #$2228
Path_5EDCA0:
    dex
    bne Path_5EDCA0
    plb
    ply
    ldy.w #$000F
    plx
    pla
    plp
    rtl

; thyme_aligned   $5EDD00..$5EDD2B
.ORG $DD00
thyme_aligned_5EDD00:
    phx
    phy
    phb
    ldx.w #$E400
    ldy.w #$8430
    lda.w #$00AF
    mvn $5E,$7E
    ldx.w #$E4B0
    ldy.w #$8630
    lda.w #$00AF
    mvn $5E,$7E
    bra Path_5EDD1D
Path_5EDD1D:
    ldx.w #$2225
Path_5EDD20:
    dex
    bne Path_5EDD20
    plb
    ply
    ldy.w #$000F
    plx
    pla
    plp
    rtl

; thyme_aligned   $5EDD80..$5EDDCB
.ORG $DD80
thyme_aligned_5EDD80:
    phx
    phy
    phb
    ldx.w #$E600
    ldy.w #$8440
    lda.w #$00AF
    mvn $5E,$7E
    ldx.w #$E6B0
    ldy.w #$8640
    lda.w #$00AF
    mvn $5E,$7E
    ldx.w #$2F70
    ldy.w #$82A0
    lda.w #$004F
    mvn $EF,$7E
    ldx.w #$4830
    ldy.w #$88A0
    lda.w #$004F
    mvn $EF,$7E
    bra Path_5EDDB5
Path_5EDDB5:
    bra Path_5EDDB7
Path_5EDDB7:
    bra Path_5EDDB9
Path_5EDDB9:
    bra Path_5EDDBB
Path_5EDDBB:
    bra Path_5EDDBD
Path_5EDDBD:
    ldx.w #$18EC
Path_5EDDC0:
    dex
    bne Path_5EDDC0
    plb
    ply
    ldy.w #$000F
    plx
    pla
    plp
    rtl

; thyme_aligned   $5EDE00..$5EDE2F
.ORG $DE00
thyme_aligned_5EDE00:
    phx
    phy
    phb
    ldx.w #$E800
    ldy.w #$8430
    lda.w #$00EF
    mvn $5E,$7E
    ldx.w #$E8F0
    ldy.w #$8630
    lda.w #$00EF
    mvn $5E,$7E
    bra Path_5EDE1D
Path_5EDE1D:
    bra Path_5EDE1F
Path_5EDE1F:
    bra Path_5EDE21
Path_5EDE21:
    ldx.w #$3068
Path_5EDE24:
    dex
    bne Path_5EDE24
    plb
    ply
    ldy.w #$0001
    plx
    pla
    plp
    rtl

; marigold_robin   $5EDE7B..$5EDE8E
.ORG $DE7B
marigold_robin_5EDE7B:
    cmp.w #$287E
    beq 127 ; to $5EDEFF
    lda.l $7ED51B
    cmp.w #$0B3C
    bne 8 ; to $5EDE91
    lda.b $AA
    jml.l marigold_robin_Call_6DB210

; orchid   $5EDF10..$5EDF38
.ORG $DF10
orchid_5EDF10:
    phx
    phy
    phb
    ldx.w #$9D00
    ldy.w #$A8C0
    lda.w #$00FF
    mvn $68,$7E
    ldx.w #$9E00
    ldy.w #$AAC0
    lda.w #$00FF
    mvn $68,$7E
    nop
    nop
    ldx.w #$1D7E
Path_5EDF30:
    dex
    bne Path_5EDF30
    plb
    ply
    plx
    pla
    plp
    rtl

; orchid   $5EDF80..$5EDFA7
.ORG $DF80
orchid_5EDF80:
    phx
    phy
    phb
    ldx.w #$A000
    ldy.w #$9100
    lda.w #$009F
    mvn $68,$7E
    ldx.w #$A0A0
    ldy.w #$9300
    lda.w #$009F
    mvn $68,$7E
    nop
    ldx.w #$10DD
Path_5EDF9F:
    dex
    bne Path_5EDF9F
    plb
    ply
    plx
    pla
    plp
    rtl

; sage_actions   $5EEB00..$5EEB53
.ORG $EB00
sage_actions_5EEB00:
    phx
    phy
    phb
    ldx.w #$E000
    ldy.w #$8440
    lda.w #$00AF
    mvn $5E,$7E
    ldx.w #$E0B0
    ldy.w #$8640
    lda.w #$00AF
    mvn $5E,$7E
    ldx.w #$2F70
    ldy.w #$82A0
    lda.w #$004F
    mvn $EF,$7E
    ldx.w #$4830
    ldy.w #$88A0
    lda.w #$004F
    mvn $EF,$7E
    bra Path_5EEB35
Path_5EEB35:
    bra Path_5EEB37
Path_5EEB37:
    bra Path_5EEB39
Path_5EEB39:
    bra Path_5EEB3B
Path_5EEB3B:
    bra Path_5EEB3D
Path_5EEB3D:
    bra Path_5EEB3F
Path_5EEB3F:
    bra Path_5EEB41
Path_5EEB41:
    bra Path_5EEB43
Path_5EEB43:
    bra Path_5EEB45
Path_5EEB45:
    ldx.w #$1491
Path_5EEB48:
    dex
    bne Path_5EEB48
    plb
    ply
    ldy.w #$0001
    plx
    pla
    plp
    rtl

; sage_actions   $5EEB80..$5EEBAB
.ORG $EB80
sage_actions_5EEB80:
    phx
    phy
    phb
    ldx.w #$EC00
    ldy.w #$8430
    lda.w #$00FF
    mvn $5E,$7E
    ldx.w #$ED00
    ldy.w #$8630
    lda.w #$00FF
    mvn $5E,$7E
    nop
    nop
    ldx.w #$34C1
Path_5EEBA0:
    dex
    bne Path_5EEBA0
    plb
    ply
    ldy.w #$000F
    plx
    pla
    plp
    rtl

; fennel_mastery   $5EEE80..$5EEEC6
.ORG $EE80
fennel_mastery_5EEE80:
    rep #$20
    phy
    phb
    ldx.w #$EFF0
    ldy.w #$8A30
    lda.w #$00CF
    mvn $5E,$7E
    ldx.w #$F250
    ldy.w #$8E30
    lda.w #$00DF
    mvn $5E,$7E
    ldx.w #$F120
    ldy.w #$8C30
    lda.w #$00CF
    mvn $5E,$7E
    ldx.w #$F330
    ldy.w #$9030
    lda.w #$00DF
    mvn $5E,$7E
    bra Path_5EEEB6
Path_5EEEB6:
    bra Path_5EEEB8
Path_5EEEB8:
    bra Path_5EEEBA
Path_5EEEBA:
    bra Path_5EEEBC
Path_5EEEBC:
    ldx.w #$0BE5
Path_5EEEBF:
    dex
    bne Path_5EEEBF
    plb
    ply
    jmp.w fennel_mastery_Call_5EF840_local

; oregano_battle   $5EEEC8..$5EEEDA
.ORG $EEC8
oregano_battle_5EEEC8:
    cmp.b #$83
    bne -101 ; to $5EEE67
    rep #$20
    lda.b $80
    cmp.w #$0007
    bne -110 ; to $5EEE67
    lda.w #$F80F
    jmp.w oregano_battle_Call_5EF7E0_local

; fennel_mastery   $5EEF00..$5EEF3E
.ORG $EF00
fennel_mastery_5EEF00:
    rep #$20
    phy
    phb
    ldx.w #$EFF0
    ldy.w #$8A30
    lda.w #$012F
    mvn $5E,$7E
    ldx.w #$F410
    ldy.w #$8E30
    lda.w #$00DF
    mvn $5E,$7E
    ldx.w #$F120
    ldy.w #$8C30
    lda.w #$012F
    mvn $5E,$7E
    ldx.w #$F4F0
    ldy.w #$9030
    lda.w #$00DF
    mvn $5E,$7E
    ldx.w #$0AD3
Path_5EEF37:
    dex
    bne Path_5EEF37
    plb
    ply
    jmp.w fennel_mastery_Call_5EF840_local

; fennel_mastery   $5EEF80..$5EEFCA
.ORG $EF80
fennel_mastery_5EEF80:
    rep #$20
    phy
    phb
    ldx.w #$EFF0
    ldy.w #$8A30
    lda.w #$00CF
    mvn $5E,$7E
    ldx.w #$F620
    ldy.w #$8E30
    lda.w #$00DF
    mvn $5E,$7E
    ldx.w #$F120
    ldy.w #$8C30
    lda.w #$00CF
    mvn $5E,$7E
    ldx.w #$F700
    ldy.w #$9030
    lda.w #$00DF
    mvn $5E,$7E
    bra Path_5EEFB6
Path_5EEFB6:
    bra Path_5EEFB8
Path_5EEFB8:
    bra Path_5EEFBA
Path_5EEFBA:
    bra Path_5EEFBC
Path_5EEFBC:
    bra Path_5EEFBE
Path_5EEFBE:
    bra Path_5EEFC0
Path_5EEFC0:
    ldx.w #$0BE3
Path_5EEFC3:
    dex
    bne Path_5EEFC3
    plb
    ply
    jmp.w fennel_mastery_Call_5EF840_local

; fennel_knee   $5EF870..$5EF8B6
.ORG $F870
fennel_knee_5EF870:
    rep #$20
    phy
    phb
    ldx.w #$EFF0
    ldy.w #$8A30
    lda.w #$00CF
    mvn $5E,$7E
    ldx.w #$D008
    ldy.w #$8E30
    lda.w #$00DF
    mvn $60,$7E
    ldx.w #$F120
    ldy.w #$8C30
    lda.w #$00CF
    mvn $5E,$7E
    ldx.w #$D0E8
    ldy.w #$9030
    lda.w #$00DF
    mvn $60,$7E
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldx.w #$0BE4
Path_5EF8AF:
    dex
    bne Path_5EF8AF
    plb
    ply
    jmp.w fennel_mastery_Call_5EF840_local

; dill_actions   $5EFA00..$5EFA29
.ORG $FA00
dill_actions_5EFA00:
    phx
    phy
    phb
    ldx.w #$FB20
    ldy.w #$9520
    lda.w #$007F
    mvn $5E,$7E
    ldx.w #$FBA0
    ldy.w #$9720
    lda.w #$007F
    mvn $5E,$7E
    nop
    nop
    nop
    ldx.w #$208D
Path_5EFA21:
    dex
    bne Path_5EFA21
    plb
    ply
    plx
    pla
    plp
    rtl

; dill_actions   $5EFA60..$5EFA86
.ORG $FA60
dill_actions_5EFA60:
    phx
    phy
    phb
    ldx.w #$FC40
    ldy.w #$A920
    lda.w #$009F
    mvn $5E,$7E
    ldx.w #$FCE0
    ldy.w #$AB20
    lda.w #$009F
    mvn $5E,$7E
    ldx.w #$2C7D
Path_5EFA7E:
    dex
    bne Path_5EFA7E
    plb
    ply
    plx
    pla
    plp
    rtl

; dill_actions   $5EFAC0..$5EFB1B
.ORG $FAC0
dill_actions_5EFAC0:
    phx
    phy
    phb
    ldx.w #$FD80
    ldy.w #$9100
    lda.w #$008F
    mvn $5E,$7E
    ldx.w #$FE10
    ldy.w #$9300
    lda.w #$008F
    mvn $5E,$7E
    lda.w #$FE0A
    sta.l $7E91D6
    sta.l $7E91D8
    sta.l $7E91DA
    sta.l $7E91DC
    sta.l $7E91DE
    sta.l $7E93D0
    sta.l $7E93D2
    sta.l $7E93D6
    sta.l $7E93D8
    bra Path_5EFB04
Path_5EFB04:
    bra Path_5EFB06
Path_5EFB06:
    bra Path_5EFB08
Path_5EFB08:
    bra Path_5EFB0A
Path_5EFB0A:
    bra Path_5EFB0C
Path_5EFB0C:
    bra Path_5EFB0E
Path_5EFB0E:
    bra Path_5EFB10
Path_5EFB10:
    ldx.w #$3868
Path_5EFB13:
    dex
    bne Path_5EFB13
    plb
    ply
    plx
    pla
    plp
    rtl

; dill_actions   $5EFEA0..$5EFEC8
.ORG $FEA0
dill_actions_5EFEA0:
    phx
    phy
    phb
    ldx.w #$FB20
    ldy.w #$9D20
    lda.w #$007F
    mvn $5E,$7E
    ldx.w #$FBA0
    ldy.w #$9F20
    lda.w #$007F
    mvn $5E,$7E
    bra Path_5EFEBD
Path_5EFEBD:
    ldx.w #$208E
Path_5EFEC0:
    dex
    bne Path_5EFEC0
    plb
    ply
    plx
    pla
    plp
    rtl
