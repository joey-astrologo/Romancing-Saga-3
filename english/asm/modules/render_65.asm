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
.DEFINE army_banner_Call_581028 $581028
.DEFINE army_prefetch_Call_650519 $650519
.DEFINE army_prefetch_Call_65562C $65562C
.DEFINE army_banner_Call_C3084F $C3084F

; army_banner   $650519..$6505E2
.ORG $0519
army_banner_650519:
    lsr a
    bcc Path_650520
    jml.l army_banner_Call_581028
Path_650520:
    bra Path_650522
Path_650522:
    bra Path_650524
Path_650524:
    bra Path_650526
Path_650526:
    bra Path_650528
Path_650528:
    bra Path_65052A
Path_65052A:
    bra Path_65052C
Path_65052C:
    bra Path_65052E
Path_65052E:
    bra Path_650530
Path_650530:
    bra Path_650532
Path_650532:
    bra Path_650534
Path_650534:
    bra Path_650536
Path_650536:
    bra Path_650538
Path_650538:
    bra Path_650542
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
Path_650542:
    nop
    nop
    lda.l $650002,x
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
    lda.l $65000A,x
    clc
    adc.b $2C
    dec a
    dec a
    tay
    lda.l $65000A,x
    lsr a
    dec a
    clc
    adc.l $650002,x
    sta.w $0000,y
    clc
    adc.w #$0010
    sta.w $0040,y
    ply
    lda.l $650004,x
    sta.w $051C,y
    sta.w $052E,y
    clc
    adc.w #$0080
    sta.w $0525,y
    sta.w $0537,y
    lda.l $650006,x
    sta.w $0520,y
    sta.w $0532,y
    lda.l $650008,x
    sta.w $0529,y
    sta.w $053B,y
    lda.l $65000A,x
    sta.w $0511,y
    sta.w $051A,y
    lda.l $65000C,x
    sta.w $0535,y
    sta.w $053E,y
    lda.l $65000E,x
    sta.w $0523,y
    sta.w $052C,y
    sep #$20
    lda.b #$7C
    sta.w $0522,y
    sta.w $052B,y
    sta.w $0534,y
    sta.w $053D,y
    lda.l $00041E
    sta.b $DC
    lda.l $00041F
    sta.b $DE
    jml.l army_banner_Call_C3084F

; army_prefetch   $65562C..$6556E5
.ORG $562C
army_prefetch_65562C:
    lda.l $650002,x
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
    lda.l $65000A,x
    clc
    adc.b $2C
    dec a
    dec a
    dec a
    dec a
    tay
    lda.l $65000A,x
    lsr a
    dec a
    dec a
    clc
    adc.l $650002,x
    sta.w $0000,y
    inc a
    sta.w $0002,y
    clc
    adc.w #$0010
    sta.w $0042,y
    dec a
    sta.w $0040,y
    ply
    lda.l $650004,x
    sta.w $051C,y
    clc
    adc.w #$0080
    sta.w $0525,y
    lda.l $650010,x
    sta.w $052E,y
    clc
    adc.w #$0080
    sta.w $0537,y
    lda.l $650006,x
    sta.w $0520,y
    lda.l $650008,x
    sta.w $0529,y
    lda.l $650012,x
    sta.w $0532,y
    lda.l $650014,x
    sta.w $053B,y
    lda.l $65000A,x
    sta.w $0511,y
    sta.w $051A,y
    lda.l $65000C,x
    sta.w $0535,y
    sta.w $053E,y
    lda.l $65000E,x
    sta.w $0523,y
    sta.w $052C,y
    sep #$20
    lda.b #$7C
    sta.w $0522,y
    sta.w $052B,y
    sta.w $0534,y
    sta.w $053D,y
    lda.l $00041E
    sta.b $DC
    lda.l $00041F
    sta.b $DE
    jml.l army_banner_Call_C3084F

; army_prefetch   $65602F..$656042
.ORG $602F
army_prefetch_65602F:
    phy
    rep #$20
    txa
    tay
    lda.l $000407
    tax
    bmi Path_65603F
    jml.l army_prefetch_Call_650519
Path_65603F:
    jml.l army_prefetch_Call_65562C
