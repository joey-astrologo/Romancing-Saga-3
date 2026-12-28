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
.IFNDEF Weave
    .DEFINE Weave $8C40
    .DEFINE WeaveBank $D8
.ENDIF
.BANK 0 SLOT 0
.DEFINE menu_detail_digits_Call_5E0160_local $0160
.DEFINE anise_peck_Call_5EB3A3_local $B3A3
.DEFINE dahlia_fix_Call_5EB3C5_local $B3C5
.DEFINE anise_peck_Call_5EB400_local $B400
.DEFINE anise_peck_Call_5EB480_local $B480
.DEFINE anise_peck_Call_5EB580_local $B580
.DEFINE anise_peck_Call_5EB600_local $B600
.DEFINE anise_peck_Call_5EB710_local $B710
.DEFINE anise_peck_Call_5EB790_local $B790
.DEFINE dahlia_fix_Call_5ECC00_local $CC00
.DEFINE dahlia_fix_Call_5ECC80_local $CC80
.DEFINE dahlia_fix_Call_5ECD00_local $CD00
.DEFINE redbud_wave_Call_5ED100_local $D100
.DEFINE sage_actions_Call_5EDC00_local $DC00
.DEFINE sage_actions_Call_5EDC80_local $DC80
.DEFINE sage_actions_Call_5EDD00_local $DD00
.DEFINE sage_actions_Call_5EDD80_local $DD80
.DEFINE sage_actions_Call_5EDE00_local $DE00
.DEFINE sage_actions_Call_5EEA00_local $EA00
.DEFINE sage_actions_Call_5EEA20_local $EA20
.DEFINE fennel_knee_Call_5EF7E0_local $F7E0
.DEFINE fennel_knee_Call_5EF808_local $F808
.DEFINE menu_detail_digits_Call_5E0170 $5E0170
.DEFINE menu_detail_digits_Call_65D0A6 $65D0A6
.DEFINE dahlia_fix_Call_6D5400 $6D5400
.DEFINE anise_peck_Call_6DA770 $6DA770
.DEFINE menu_detail_digits_Call_C5639F $C5639F
.DEFINE menu_detail_digits_Call_C563DC $C563DC
.DEFINE menu_detail_digits_Call_C5CBA8 $C5CBA8
.DEFINE redbud_wave_Call_ED6168 $ED6168
.DEFINE anise_peck_Call_ED6201 $ED6201
.DEFINE redbud_wave_Call_FEAADA $FEAADA
.DEFINE anise_peck_Call_FFEE28 $FFEE28

; menu_detail_digits   $5E0000..$5E00B2
.ORG $0000
menu_detail_digits_5E0000:
    lda.w $3D41
    cmp.b #$12
    bne Path_5E000B
    jml.l menu_detail_digits_Call_C5639F
Path_5E000B:
    cmp.b #$14
    bne Path_5E0029
    jml.l menu_detail_digits_Call_5E0170
    nop
    nop
    cmp.b #$58
    bne Path_5E0029
    lda.b $0E
    cmp.b #$64
    bcs Path_5E0029
    lda.b $45
    cmp.b #$03
    bcc Path_5E0029
    cmp.b #$12
    bcc Path_5E002D
Path_5E0029:
    jml.l menu_detail_digits_Call_65D0A6
Path_5E002D:
    lda.b $0E
    pha
    phk
    pea.w $003A
    pea.w $2E7E
    jml.l menu_detail_digits_Call_C5CBA8
    pla
    php
    rep #$20
    phx
    phy
    phb
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$1000
    pha
    lda.b $45
    and.w #$00FF
    sec
    sbc.w #$0003
    asl a
    asl a
    clc
    adc.w #$235C
    sta.w $3FD6,y
    inc a
    inc a
    sta.w $3FD8,y
    inc a
    inc a
    sta.w $3FDA,y
    inc a
    inc a
    sta.w $3FDC,y
    lda.b $45
    and.w #$00FF
    sec
    sbc.w #$0003
    and.w #$0006
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$372C
    tay
    plx
    lda.w #$007F
    mvn $5E,$7E
    tya
    sec
    sbc.w #$372C
    sta.w $372A
    lda.b $45
    and.w #$00FF
    cmp.w #$000B
    lda.w #$1AE0
    bcc Path_5E00A8
    lda.w #$1BE0
Path_5E00A8:
    jsr.w menu_detail_digits_Call_5E0160_local
    plb
    ply
    plx
    plp
    jml.l menu_detail_digits_Call_C563DC

; redbud_wave   $5EA000..$5EA080
.ORG $A000
redbud_wave_5EA000:
    cpx.w #$3350
    bne Path_5EA07D
    cmp.b #$FD
    beq Path_5EA00E
    plp
    jml.l redbud_wave_Call_FEAADA
Path_5EA00E:
    rep #$30
    pha
    lda.b $9E
    cmp.w #$1597
    bne Path_5EA06C
    lda.b $7E
    cmp.w #$0105
    bne Path_5EA074
    lda.b $80
    cmp.w #$0004
    bne Path_5EA074
    pla
    plp
    nop
    nop
    ldx.w #$068A
    ldx.w #$068A
    ldx.w #$0687
Path_5EA033:
    dex
    bne Path_5EA033
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l redbud_wave_Call_FEAADA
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
    ldx.w #$A200
    ldy.w #$8430
    lda.w #$008F
    mvn $5E,$7E
    ldy.w #$8630
    lda.w #$008F
    mvn $5E,$7E
    plb
    ply
    plx
    pla
    plp
    rtl
Path_5EA06C:
    cmp.w #$15A6
    beq Path_5EA07A
    jmp.w Path_5EA074
Path_5EA074:
    pla
    plp
    jml.l redbud_wave_Call_FEAADA
Path_5EA07A:
    jmp.w redbud_wave_Call_5ED100_local
Path_5EA07D:
    jml.l redbud_wave_Call_ED6168

; dahlia_fix   $5EB030..$5EB0A3
.ORG $B030
dahlia_fix_5EB030:
    cpx.w #$0B78
    bne Path_5EB048
    cpy.w #$1307
    bne Path_5EB048
    ldy.b $80
    cpy.w #$0003
    bne Path_5EB048
    ldy.b $9E
    cpy.w #$1597
    beq Path_5EB04C
Path_5EB048:
    jmp.w dahlia_fix_Call_5EB3C5_local
    nop
Path_5EB04C:
    ldy.w #$02F8
Path_5EB04F:
    dey
    bne Path_5EB04F
    inx
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l redbud_wave_Call_FEAADA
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
    ldx.w #$B100
    ldy.w #$A840
    lda.w #$008F
    mvn $5E,$7E
    ldy.w #$AA40
    lda.w #$008F
    mvn $5E,$7E
    ldy.w #$A6A0
    lda.w #$002F
    mvn $5E,$7E
    ldy.w #$ACA0
    lda.w #$002F
    mvn $5E,$7E
    nop
    nop
    ldx.w #$0308
Path_5EB09B:
    dex
    bne Path_5EB09B
    plb
    ply
    plx
    pla
    plp
    rtl

; anise_peck   $5EB300..$5EB3BE
.ORG $B300
anise_peck_5EB300:
    cmp.b #$FD
    bne Path_5EB318
    cpx.w #$1080
    beq Path_5EB320
    cpx.w #$0C80
    beq Path_5EB35E
    cpx.w #$0F00
    beq Path_5EB388
    cpx.w #$1200
    beq Path_5EB385
Path_5EB318:
    jmp.w dahlia_fix_5ECB00
Path_5EB31B:
    jml.l anise_peck_Call_ED6201
    nop
Path_5EB320:
    ldy.b $80
    cpy.w #$0007
    bne Path_5EB31B
    ldy.b $7E
    cpy.w #$1104
    beq Path_5EB354
    cpy.w #$0A09
    beq Path_5EB34A
    cpy.w #$1909
    bne Path_5EB31B
    ldy.b $9E
    cpy.w #$1597
    bne Path_5EB342
    jmp.w anise_peck_Call_5EB580_local
Path_5EB342:
    cpy.w #$15A6
    bne Path_5EB31B
    jmp.w anise_peck_Call_5EB710_local
Path_5EB34A:
    ldy.b $9E
    cpy.w #$15B5
    bne Path_5EB31B
    jmp.w anise_peck_Call_5EB790_local
Path_5EB354:
    ldy.b $9E
    cpy.w #$1597
    bne Path_5EB31B
    jmp.w clove_actions_5EB500
Path_5EB35E:
    ldy.b $80
    cpy.w #$0005
    bne Path_5EB31B
    ldy.b $7E
    cpy.w #$120B
    beq Path_5EB37B
    cpy.w #$1909
    bne Path_5EB31B
    ldy.b $9E
    cpy.w #$15A6
    bne Path_5EB31B
    jmp.w anise_peck_Call_5EB480_local
Path_5EB37B:
    ldy.b $9E
    cpy.w #$1597
    bne Path_5EB31B
    jmp.w anise_peck_Call_5EB400_local
Path_5EB385:
    jmp.w anise_peck_Call_5EB3A3_local
Path_5EB388:
    ldy.b $80
    cpy.w #$0005
    bne Path_5EB3A0
    ldy.b $7E
    cpy.w #$1105
    bne Path_5EB3BB
    ldy.b $9E
    cpy.w #$1597
    bne Path_5EB3A0
    jmp.w anise_peck_Call_5EB600_local
Path_5EB3A0:
    jmp.w Path_5EB318
    ldy.b $80
    cpy.w #$0004
    bne Path_5EB3A0
    ldy.b $7E
    cpy.w #$0E0B
    bne Path_5EB3A0
    ldy.b $9E
    cpy.w #$15A6
    bne Path_5EB3A0
    jmp.w clove_actions_5EB680
Path_5EB3BB:
    jml.l anise_peck_Call_6DA770

; clove_actions   $5EB500..$5EB541
.ORG $B500
clove_actions_5EB500:
    ldy.w #$02FF
Path_5EB503:
    dey
    bne Path_5EB503
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l redbud_wave_Call_FEAADA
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
    ldx.w #$BA20
    ldy.w #$A430
    lda.w #$00BF
    mvn $5E,$7E
    ldy.w #$A630
    lda.w #$00BF
    mvn $5E,$7E
    ldx.w #$0300
Path_5EB539:
    dex
    bne Path_5EB539
    plb
    ply
    plx
    pla
    plp
    rtl

; clove_actions   $5EB680..$5EB6C5
.ORG $B680
clove_actions_5EB680:
    ldy.w #$019D
Path_5EB683:
    dey
    bne Path_5EB683
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l redbud_wave_Call_FEAADA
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
    ldx.w #$BE00
    ldy.w #$9E90
    lda.w #$005F
    mvn $5E,$7E
    ldy.w #$A090
    lda.w #$005F
    mvn $5E,$7E
    nop
    nop
    nop
    nop
    ldx.w #$019D
Path_5EB6BD:
    dex
    bne Path_5EB6BD
    plb
    ply
    plx
    pla
    plp
    rtl

; dahlia_fix   $5ECB00..$5ECB6A
.ORG $CB00
dahlia_fix_5ECB00:
    cpx.w #$0B78
    beq 107 ; to $5ECB70
    bra Path_5ECB0A
Path_5ECB07:
    jmp.w dahlia_fix_Call_5EB3C5_local
Path_5ECB0A:
    cmp.b #$FD
    bne Path_5ECB07
    cpx.w #$0E00
    beq 105 ; to $5ECB7C
    cpx.w #$1180
    beq 125 ; to $5ECB95
    cpx.w #$1100
    beq Path_5ECB4F
    bra 97 ; to $5ECB80
    ldy.b $80
    cpy.w #$0007
    bne Path_5ECB07
    ldy.b $7E
    cpy.w #$0E09
    bne Path_5ECB07
    ldy.b $9E
    cpy.w #$15A6
    bne Path_5ECB07
    jmp.w dahlia_fix_Call_5ECC00_local
    ldy.b $80
    cpy.w #$0005
    bne Path_5ECB07
    ldy.b $7E
    cpy.w #$1105
    bne Path_5ECB07
    ldy.b $9E
    cpy.w #$1597
    bne Path_5ECB07
    jmp.w dahlia_fix_Call_5ECC80_local
Path_5ECB4F:
    ldy.b $80
    cpy.w #$0007
    bne Path_5ECB07
    ldy.b $7E
    cpy.w #$1909
    bne Path_5ECB07
    ldy.b $9E
    cpy.w #$15A6
    bne Path_5ECB07
    jmp.w dahlia_fix_Call_5ECD00_local
    jml.l dahlia_fix_Call_6D5400

; anise_peck   $5ED180..$5ED1DC
.ORG $D180
anise_peck_5ED180:
    ldy.b $7E
    cpy.w #$1107
    bne Path_5ED195
    ldy.b $80
    cpy.w #$0003
    bne Path_5ED195
    ldy.b $9E
    cpy.w #$1597
    beq Path_5ED199
Path_5ED195:
    jml.l anise_peck_Call_FFEE28
Path_5ED199:
    inx
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l redbud_wave_Call_FEAADA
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
    ldx.w #$D200
    ldy.w #$A450
    lda.w #$004F
    mvn $5E,$7E
    ldy.w #$A650
    lda.w #$004F
    mvn $5E,$7E
    nop
    nop
    nop
    nop
    nop
    nop
    ldx.w #$0746
Path_5ED1D4:
    dex
    bne Path_5ED1D4
    plb
    ply
    plx
    pla
    plp
    rtl

; saffron_actions   $5ED440..$5ED47F
.ORG $D440
saffron_actions_5ED440:
    ldx.w #$6CB0
    ldy.w #$8440
    lda.w #$004F
    mvn $D9,$7E
    ldx.w #$FAB0
    ldy.w #$8640
    lda.w #$004F
    mvn $E3,$7E
    ldx.w #$2F90
    ldy.w #$8260
    lda.w #$002F
    mvn $EF,$7E
    ldx.w #$4850
    ldy.w #$8860
    lda.w #$002F
    mvn $EF,$7E
    nop
    nop
    nop
    ldx.w #$0714
Path_5ED476:
    dex
    bne Path_5ED476
    plb
    ply
    dey
    plx
    pla
    plp
    rtl

; basil_actions   $5ED820..$5ED892
.ORG $D820
basil_actions_5ED820:
    ldx.w #$E540
    ldy.w #$8440
    lda.w #$003F
    mvn $E6,$7E
    ldx.w #$4FC0
    lda.w #$003F
    mvn $EA,$7E
    ldx.w #$FFD0
    lda.w #$002F
    mvn $D0,$7E
    ldx.w #$7B40
    ldy.w #$8640
    lda.w #$003F
    mvn $EA,$7E
    ldx.w #Weave
    lda.w #$003F
    mvn WeaveBank,$7E
    ldx.w #$71D0
    lda.w #$002F
    mvn $E2,$7E
    ldx.w #$2F70
    ldy.w #$82A0
    lda.w #$004F
    mvn $EF,$7E
    ldx.w #$4830
    ldy.w #$88A0
    lda.w #$004F
    mvn $EF,$7E
    bra Path_5ED876
Path_5ED876:
    bra Path_5ED878
Path_5ED878:
    bra Path_5ED87A
Path_5ED87A:
    bra Path_5ED87C
Path_5ED87C:
    bra Path_5ED87E
Path_5ED87E:
    bra Path_5ED880
Path_5ED880:
    bra Path_5ED882
Path_5ED882:
    bra Path_5ED884
Path_5ED884:
    ldx.w #$149F
Path_5ED887:
    dex
    bne Path_5ED887
    plb
    ply
    ldy.w #$0001
    plx
    pla
    plp
    rtl

; basil_actions   $5ED8A0..$5ED904
.ORG $D8A0
basil_actions_5ED8A0:
    ldx.w #$E540
    ldy.w #$8440
    lda.w #$003F
    mvn $E6,$7E
    ldx.w #$4FC0
    lda.w #$003F
    mvn $EA,$7E
    ldx.w #$FFD0
    lda.w #$002F
    mvn $D0,$7E
    ldx.w #$7B40
    ldy.w #$8640
    lda.w #$003F
    mvn $EA,$7E
    ldx.w #Weave
    lda.w #$003F
    mvn WeaveBank,$7E
    ldx.w #$71D0
    lda.w #$002F
    mvn $E2,$7E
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
    ldx.w #$14A1
Path_5ED8F9:
    dex
    bne Path_5ED8F9
    plb
    ply
    ldy.w #$0001
    plx
    pla
    plp
    rtl

; sage_actions   $5EDB00..$5EDB78
.ORG $DB00
sage_actions_5EDB00:
    php
    rep #$30
    pha
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_5EDB6D
    lda.b $7E
    cmp.w #$0105
    bne Path_5EDB6D
    lda.b $9E
    cpx.w #$2B62
    beq Path_5EDB4F
    cpx.w #$2CE8
    beq Path_5EDB5E
    cmp.w #$155B
    bne Path_5EDB73
    lda.b $80
    cpx.w #$2874
    beq Path_5EDB3F
    cpx.w #$286A
    beq Path_5EDB47
    cpx.w #$2950
    bne Path_5EDB76
    cmp.w #$0004
    bne Path_5EDB6D
    jmp.w sage_actions_Call_5EDD80_local
Path_5EDB3F:
    cmp.w #$0003
    bne Path_5EDB6D
    jmp.w sage_actions_Call_5EDC00_local
Path_5EDB47:
    cmp.w #$0005
    bne Path_5EDB6D
    jmp.w sage_actions_Call_5EDC80_local
Path_5EDB4F:
    cmp.w #$154C
    bne Path_5EDB6D
    lda.b $80
    cmp.w #$0005
    bne Path_5EDB6D
    jmp.w sage_actions_Call_5EDD00_local
Path_5EDB5E:
    cmp.w #$153D
    bne Path_5EDB6D
    lda.b $80
    cmp.w #$0007
    bne Path_5EDB6D
    jmp.w sage_actions_Call_5EDE00_local
Path_5EDB6D:
    pla
    plp
    jml.l redbud_wave_Call_FEAADA
Path_5EDB73:
    jmp.w sage_actions_Call_5EEA00_local
Path_5EDB76:
    jmp.w sage_actions_Call_5EEA20_local

; fennel_knee   $5EEE00..$5EEE7E
.ORG $EE00
fennel_knee_5EEE00:
    php
    rep #$20
    pha
    lda.b $AA
    cmp.w #$9ADD
    bne Path_5EEE67
    lda.b $7E
    cmp.w #$0604
    bne Path_5EEE67
    sep #$20
    lda.b $AC
    cmp.b #$FD
    bne Path_5EEE67
    lda.b $1E
    cmp.b #$10
    bne Path_5EEE67
    lda.b $4B
    cmp.b #$0A
    bne Path_5EEE67
    lda.b $65
    cmp.b #$1D
    bne Path_5EEE67
    lda.b $42
    cmp.b #$5E
    beq Path_5EEE58
    cmp.b #$82
    beq Path_5EEE49
    cmp.b #$28
    bne Path_5EEE6F
    rep #$20
    lda.b $80
    cmp.w #$0007
    bne Path_5EEE67
    lda.w #$EF7F
    jmp.w fennel_knee_Call_5EF7E0_local
Path_5EEE49:
    rep #$20
    lda.b $80
    cmp.w #$0007
    bne Path_5EEE67
    lda.w #$EE7F
    jmp.w fennel_knee_Call_5EF7E0_local
Path_5EEE58:
    rep #$20
    lda.b $80
    cmp.w #$000A
    bne Path_5EEE67
    lda.w #$EEFF
    jmp.w fennel_knee_Call_5EF7E0_local
Path_5EEE67:
    rep #$20
    pla
    plp
    jml.l redbud_wave_Call_FEAADA
Path_5EEE6F:
    cmp.b #$10
    bne 85 ; to $5EEEC8
    rep #$20
    lda.b $80
    cmp.w #$0007
    bne Path_5EEE67
    jmp.w fennel_knee_Call_5EF808_local
