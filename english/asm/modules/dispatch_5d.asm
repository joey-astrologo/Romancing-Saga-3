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
.DEFINE Camp_Call_5D80EF_local $80EF
.DEFINE laurel_clock_Call_5DF0F5_local $F0F5
.DEFINE Camp_Call_41581F $41581F
.DEFINE Clock_Call_456310 $456310
.DEFINE Camp_Call_5D3000 $5D3000
.DEFINE Camp_Call_5D6000 $5D6000
.DEFINE Camp_Call_5D8080 $5D8080
.DEFINE Clock_Call_5DA240 $5DA240
.DEFINE Camp_Call_5DC000 $5DC000
.DEFINE chervil_julian_Call_5DCA41 $5DCA41
.DEFINE chervil_julian_Call_5DD000 $5DD000
.DEFINE Clock_Call_5DFCB0 $5DFCB0
.DEFINE Clock_Call_5DFCB3 $5DFCB3
.DEFINE Myules_Call_67A200 $67A200
.DEFINE lotan_Call_67A230 $67A230
.DEFINE chervil_julian_Call_6A2530 $6A2530
.DEFINE Camp_Call_6AC300 $6AC300
.DEFINE Clock_Call_C5CBA8 $C5CBA8
.DEFINE Camp_Call_FA5B10 $FA5B10
.DEFINE Camp_Call_FA5B90 $FA5B90
.DEFINE chervil_julian_Call_FA5CAC $FA5CAC

; Camp   $5D1000..$5D102E
.ORG $1000
Camp_5D1000:
    cmp.w #$9C00
    bcc Path_5D1034
    cmp.w #$AA00
    bcs Camp_5D1030
    cmp.w #$A281
    bne Path_5D100F
Path_5D100F:
    sec
    sbc.w #$9C00
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b $7A
    cmp.b #$53
    bne Path_5D1028
    lda.l $6AC000,x
    jml.l Camp_Call_41581F
Path_5D1028:
    plx
    sep #$20
    jml.l Camp_Call_FA5B10

; Camp   $5D1030..$5D1037
.ORG $1030
Camp_5D1030:
    jml.l Camp_Call_5D3000
Path_5D1034:
    jml.l Camp_Call_5D6000

; Myules   $5D3000..$5D302E
.ORG $3000
Myules_5D3000:
    cmp.w #$B360
    bcc Camp_5D3030
    cmp.l $5D3180
    bcs Path_5D302B
    sec
    sbc.w #$B360
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b $7A
    cmp.b #$53
    bne Path_5D3024
    lda.l $5D3210,x
    jml.l Camp_Call_41581F
Path_5D3024:
    plx
    sep #$20
    jml.l Camp_Call_FA5B10
Path_5D302B:
    jml.l Myules_Call_67A200

; Camp   $5D3030..$5D3033
.ORG $3030
Camp_5D3030:
    jml.l Camp_Call_6AC300

; Camp   $5D6000..$5D602D
.ORG $6000
Camp_5D6000:
    cmp.w #$8400
    bcc Path_5D6025
    cmp.l $5D602E
    bcs Path_5D602B
    sec
    sbc.w #$8400
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b $7A
    cmp.b #$53
    bne Path_5D6024
    lda.l $5DCC30,x
    jml.l Camp_Call_41581F
Path_5D6024:
    plx
Path_5D6025:
    sep #$20
    jml.l Camp_Call_FA5B10
Path_5D602B:
    jmp.w lotan_5D6258

; lotan   $5D6258..$5D6286
.ORG $6258
lotan_5D6258:
    sbc.w #$8400
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b $7A
    cmp.b #$53
    bne Path_5D6280
    lda.l $5DCC30,x
    pha
    rep #$20
    and.w #$00FF
    lda.b $78
    dec a
    and.w #$0007
    tax
    sep #$20
    pla
    jml.l lotan_Call_67A230
Path_5D6280:
    plx
    sep #$20
    jml.l Camp_Call_FA5B10

; Camp   $5D8000..$5D806C
.ORG $8000
Camp_5D8000:
    lda.w $D51D
    cmp.w #$5D9C
    bne Path_5D8026
    lda.w $D520
    cmp.w #$5E05
    bne Path_5D8026
    ldx.w #$0000
Path_5D8013:
    lda.b $7B
    cmp.l $5D8180,x
    beq Path_5D802A
Path_5D801B:
    txa
    clc
    adc.w #$000C
    tax
    cpx.w #$0060
    bcc Path_5D8013
Path_5D8026:
    jml.l Camp_Call_5DC000
Path_5D802A:
    lda.w $D56D
    cmp.l $5D8184,x
    bne Path_5D801B
    ldy.b $7B
    dey
    dey
    lda.w $0000,y
    cmp.l $5D818A,x
    bne Path_5D801B
    lda.b $7B
    cmp.w #$D571
    bcc Path_5D8050
    lda.w $D56F
    cmp.l $5D8186,x
    bne Path_5D801B
Path_5D8050:
    lda.b $78
    cmp.b $7B
    beq Path_5D8058
    bcs Path_5D8026
Path_5D8058:
    sec
    sbc.w #$D56E
    bcc Path_5D8026
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $5D8182,x
    tax
    jmp.w Camp_Call_5D80EF_local

; Camp   $5D8074..$5D8077
.ORG $8074
Camp_5D8074:
    jml.l Camp_Call_5D8080

; Camp   $5D8080..$5D8089
.ORG $8080
Camp_5D8080:
    lda.b $77
    cmp.b #$02
    beq 16 ; to $5D8096
    jml.l Camp_Call_FA5B90

; Timing   $5D80C9..$5D80CB
.ORG $80C9
Timing_5D80C9:
    nop
    nop
    nop

; chervil_julian   $5DC000..$5DC0B4
.ORG $C000
chervil_julian_5DC000:
    ldy.w #$0000
    nop
    bra Path_5DC020
Path_5DC006:
    jml.l chervil_julian_Call_6A2530
Path_5DC00A:
    nop
    jml.l chervil_julian_Call_5DCA41
    lda.l $7ED51B
    cmp.w #$04DD
    beq Path_5DC00A
    bit.w #$FB6C
    beq Path_5DC006
    ldy.w #$0005
Path_5DC020:
    ldx.w #$0000
Path_5DC023:
    lda.w $D51D,y
    cmp.l $5DC100,x
    beq Path_5DC046
    txa
    clc
    adc.w #$000E
    tax
    cpx.w #$0054
    bcc Path_5DC023
Path_5DC037:
    cpy.w #$0000
    beq Path_5DC042
    sep #$20
    jml.l Camp_Call_FA5B90
Path_5DC042:
    jml.l chervil_julian_Call_5DD000
Path_5DC046:
    lda.w $D520,y
    cmp.l $5DC102,x
    bne Path_5DC037
    lda.w $D51F,y
    and.w #$00FF
    cmp.w #$0053
    bne Path_5DC037
    lda.b $7B
    cmp.l $5DC104,x
    bne Path_5DC037
    lda.w $D56D
    cmp.l $5DC106,x
    bne Path_5DC037
    lda.w $D56E
    cmp.l $5DC108,x
    bne Path_5DC037
    lda.b $7B
    cmp.w #$D570
    beq Path_5DC084
    lda.w $D570
    cmp.l $5DC10A,x
    bne Path_5DC037
Path_5DC084:
    lda.b $78
    cmp.b $7B
    beq Path_5DC08C
    bcs Path_5DC037
Path_5DC08C:
    sec
    sbc.w #$D56E
    bcc Path_5DC037
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $5DC10C,x
    tax
    ldy.w #$0000
Path_5DC0A1:
    lda.l $5D0000,x
    sta.w $D33F,y
    inx
    inx
    iny
    iny
    cpy.w #$0040
    bne Path_5DC0A1
    jml.l chervil_julian_Call_FA5CAC

; laurel_clock   $5DF090..$5DF144
.ORG $F090
laurel_clock_5DF090:
    phx
    phy
    lda.w $43E0
    cmp.w #$03E8
    bcs Path_5DF0EC
    ldx.w #$007E
Path_5DF09D:
    lda.w $2CA8,x
    bne Path_5DF0EC
    dex
    dex
    bpl Path_5DF09D
    phb
    lda.w $43E0
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #$2CA8
    lda.w #$003F
    mvn $5F,$7E
    lda.w $43E2
    and.w #$007F
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.w #$8000
    tax
    lda.w #$003F
    mvn $5E,$7E
    plb
    lda.w #$2000
    sta.w $407C
    sta.w $407E
    sta.w $4080
    sta.w $4082
    ldx.w #$0060
    lda.b $0E
    sec
    sbc.w #$0008
    jsr.w laurel_clock_Call_5DF0F5_local
Path_5DF0EC:
    ply
    plx
    lda.b $0E
    sec
    sbc.w #$0020
    rtl
    ora.w #$2000
    sta.w $3FE5,x
    inc a
    inc a
    sta.w $3FE9,x
    inc a
    inc a
    pha
    lda.w $3FF5,x
    sta.w $3FF1,x
    and.w #$0C00
    ora $01,s
    sta.w $3FF5,x
    inc a
    inc a
    sta.w $3FF9,x
    pla
    lda.w #$2000
    sta.w $3FED,x
    sta.w $3FFD,x
    rts
    phb
    ldx.w #$F160
    ldy.w #$372C
    lda.w #$003F
    mvn $5D,$7E
    ldx.w #$B6C0
    lda.w #$04BF
    mvn $5D,$7E
    plb
    lda.w #$0500
    sta.w $372A
    lda.w #$1280
    sta.w $3728
    rts

; Clock   $5DFC00..$5DFC25
.ORG $FC00
Clock_5DFC00:
    sep #$20
    pha
    lda.w $3D7F
    cmp.b #$03
    beq Path_5DFC0E
    cmp.b #$04
    bne Path_5DFC21
Path_5DFC0E:
    lda.w $3728
    cmp.b #$FF
    bne Path_5DFC21
    ldx.w #$02C0
    stx.w $372A
    ldx.w #$3BB0
    stx.w $3728
Path_5DFC21:
    pla
    ldx.w #$25D0
    rtl

; Clock   $5DFC30..$5DFC9E
.ORG $FC30
Clock_5DFC30:
    stz.b $0F
    phk
    pea.w $FC3C
    pea.w $2E7E
    jml.l Clock_Call_C5CBA8
    php
    rep #$20
    pha
    phx
    lda.w $3D7F
    and.w #$00FF
    cmp.w #$0003
    beq Path_5DFC52
    cmp.w #$0004
    bne Path_5DFC8E
Path_5DFC52:
    lda.b $42
    and.w #$00FF
    tax
    lda.l $5DFE00,x
    and.w #$00FF
    beq Path_5DFC8E
    lda.w $3FD6,y
    cmp.w #$2000
    beq Path_5DFC74
    lda.w #$2362
    sta.w $3FD6,y
    inc a
    inc a
    sta.w $3FD8,y
Path_5DFC74:
    lda.w $3FDA,y
    cmp.w #$2012
    bcs Path_5DFC82
    clc
    adc.w #$0364
    bra Path_5DFC86
Path_5DFC82:
    clc
    adc.w #$03D6
Path_5DFC86:
    sta.w $3FDA,y
    inc a
    inc a
    sta.w $3FDC,y
Path_5DFC8E:
    plx
    pla
    plp
    rtl
Path_5DFC92:
    cmp.w #$06C0
    beq Path_5DFC9B
    jml.l Clock_Call_5DFCB3
Path_5DFC9B:
    jml.l Clock_Call_5DA240

; Clock   $5DFCB0..$5DFD40
.ORG $FCB0
Clock_5DFCB0:
    lda.w $372A
    cmp.w #$0340
    jml.l Clock_Call_456310
    lda.w $372A
    cmp.w #$02C0
    bne Path_5DFC92
    lda.w $3D7F
    and.w #$00FF
    cmp.w #$0003
    beq Path_5DFCD9
    cmp.w #$0004
    beq Path_5DFCD9
    jml.l Clock_Call_5DFCB0
    nop
    nop
    nop
Path_5DFCD9:
    lda.w #$1801
    sta.l $004300
    lda.w #$3B10
    sta.l $002116
    lda.w #$B6C0
    sta.l $004302
    lda.w #$0040
    sta.l $004305
    sep #$20
    lda.b #$5D
    sta.l $004304
    lda.b #$01
    sta.l $00420B
    rep #$20
    lda.w #$B900
    sta.l $004302
    lda.w #$0100
    sta.l $004305
    sep #$20
    lda.b #$01
    sta.l $00420B
    rep #$20
    lda.w #$3F40
    sta.l $002116
    lda.w #$0180
    sta.l $004305
    sep #$20
    lda.b #$01
    sta.l $00420B
    rep #$20
    lda.w $2B26
    sep #$20
    lda.b #$FF
    sta.w $3728
    sec
    rtl
