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
.DEFINE dogrose_Call_6D5740_local $5740
.DEFINE daphne_Call_6D5A00_local $5A00
.DEFINE rowan_alder_Call_6D5C39_local $5C39
.DEFINE daphne_Call_D8913F $D8913F
.DEFINE rowan_alder_Call_EDCEBE $EDCEBE
.DEFINE camp_advance_Call_FA5B10 $FA5B10
.DEFINE rowan_alder_Call_FA5B90 $FA5B90
.DEFINE camp_advance_Call_FA5C1C $FA5C1C
.DEFINE rowan_alder_Call_FA5CAC $FA5CAC

; daphne   $6D507A..$6D507C
.ORG $507A
daphne_6D507A:
    jmp.w daphne_Call_6D5A00_local

; daphne   $6D59F0..$6D59F3
.ORG $59F0
daphne_6D59F0:
    jml.l daphne_Call_D8913F

; rowan_alder   $6D5C05..$6D5C7C
.ORG $5C05
rowan_alder_6D5C05:
    jml.l rowan_alder_Call_EDCEBE
    cmp.w #$88AC
    bne Path_6D5C33
    lda.b $7B
    cmp.w #$D571
    bne Path_6D5C33
    lda.w $D56D
    cmp.w #$A9A6
    bne Path_6D5C33
    lda.w $D56F
    cmp.w #$AE82
    bne Path_6D5C33
    lda.b $78
    sec
    sbc.w #$D56E
    cmp.w #$0004
    bcs Path_6D5C33
    jmp.w rowan_alder_Call_6D5C39_local
Path_6D5C33:
    sep #$20
    jml.l rowan_alder_Call_FA5B90
    cmp.w #$0003
    beq Path_6D5C68
    ldx.w #$5CB7
    cmp.w #$0000
    beq Path_6D5C51
    ldx.w #$5CF7
    cmp.w #$0001
    beq Path_6D5C51
    ldx.w #$5D37
Path_6D5C51:
    ldy.w #$0000
Path_6D5C54:
    lda.l $ED0000,x
    sta.w $D33F,y
    inx
    inx
    iny
    iny
    cpy.w #$0040
    bne Path_6D5C54
    jml.l rowan_alder_Call_FA5CAC
Path_6D5C68:
    ldx.w #$003E
Path_6D5C6B:
    stz.w $D33F,x
    dex
    dex
    bpl Path_6D5C6B
    jml.l rowan_alder_Call_FA5CAC
    bcs 52 ; to $6D5CAC
    lda.b $77
    and.w #$00FF

; dogrose   $6DA7DE..$6DA7E0
.ORG $A7DE
dogrose_6DA7DE:
    jmp.w dogrose_Call_6D5740_local

; camp_advance   $6DFE06..$6DFE6B
.ORG $FE06
camp_advance_6DFE06:
    cmp.b #$ED
    beq Path_6DFE19
    cmp.b #$EF
    beq Path_6DFE20
Path_6DFE0E:
    jml.l camp_advance_Call_FA5B10
    rep #$20
    lda.w #$0000
    bra Path_6DFE25
Path_6DFE19:
    rep #$20
    lda.w #$0400
    bra Path_6DFE25
Path_6DFE20:
    rep #$20
    lda.w #$0800
Path_6DFE25:
    phx
    pha
    lda.b $78
    dec a
    cmp.w #$6000
    bcc 69 ; to $6DFE74
    cmp.w #$8000
    bcs 64 ; to $6DFE74
    and.w #$1FFF
    lsr a
    lsr a
    lsr a
    clc
    adc $01,s
    tax
    pla
    lda.b $8D
    cmp.w #$0010
    bcs Path_6DFE67
    sep #$20
    lda.l $EDF000,x
    pha
    rep #$20
    lda.b $78
    dec a
    and.w #$0007
    tax
    sep #$20
    pla
    and.l $EDFE6C,x
    beq Path_6DFE69
    plx
    rep #$20
    jml.l camp_advance_Call_FA5C1C
    pla
Path_6DFE67:
    sep #$20
Path_6DFE69:
    plx
    bra Path_6DFE0E
