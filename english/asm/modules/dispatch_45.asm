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
.DEFINE camp_literal_Call_451000 $451000
.DEFINE camp_literal_Call_EF86BC $EF86BC
.DEFINE camp_literal_Call_EF8C40 $EF8C40
.DEFINE camp_literal_Call_FA5B90 $FA5B90
.DEFINE camp_literal_Call_FA5CAC $FA5CAC

; camp_literal   $450000..$4500C7
.ORG $0000
camp_literal_450000:
    lda.w $D524
    cmp.b #$43
    beq Path_45001D
    cmp.b #$EF
    beq Path_450011
    cmp.b #$FC
    jml.l camp_literal_Call_451000
Path_450011:
    rep #$20
    lda.w $D51B
    cmp.w #$0854
    bcs Path_450039
    bra Path_450091
Path_45001D:
    rep #$20
    lda.w $D51B
    cmp.w #$0853
    bne Path_450091
    lda.w $D525
    cmp.w #$34D0
    bne Path_450091
    jsl.l camp_literal_Call_EF8C40
    beq Path_450049
    bra Path_450091
    nop
    nop
Path_450039:
    jml.l camp_literal_Call_EF86BC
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
Path_450049:
    lda.b $7B
    cmp.w #$D570
    bne Path_450091
    lda.w $D56D
    cmp.w #$97A4
    bne Path_450091
    lda.w $D56E
    cmp.w #$8797
    bne Path_450091
    lda.b $78
    sec
    sbc.w #$D56E
    cmp.w #$0003
    bcs Path_450091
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
    beq Path_450097
Path_45007D:
    lda.l $450100,x
    sta.w $D33F,y
    inx
    inx
    iny
    iny
    cpy.w #$0040
    bne Path_45007D
    jml.l camp_literal_Call_FA5CAC
Path_450091:
    sep #$20
    jml.l camp_literal_Call_FA5B90
Path_450097:
    lda.l $E1A940,x
    sta.w $D33F,y
    inx
    inx
    iny
    iny
    cpy.w #$0040
    bne Path_450097
    cpx.w #$00C0
    bne Path_4500C4
    lda.w #$80C0
    sta.w $D371
    sta.w $D373
    sta.w $D375
    lda.w #$0080
    sta.w $D377
    stz.w $D379
    stz.w $D37B
Path_4500C4:
    jml.l camp_literal_Call_FA5CAC
