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
.DEFINE Campanula_Call_ED6272_local $6272
.DEFINE campanula_palace_Call_5B65A0 $5B65A0
.DEFINE Campanula_Call_5BA3E8 $5BA3E8
.DEFINE campanula_palace_Call_5BDE00 $5BDE00
.DEFINE bluebell_battle_Call_5E62D0 $5E62D0
.DEFINE Campanula_Call_688210 $688210
.DEFINE Campanula_Call_68861C $68861C
.DEFINE Campanula_Call_68C28B $68C28B
.DEFINE Campanula_Call_6A903E $6A903E
.DEFINE Campanula_Call_6A9A00 $6A9A00
.DEFINE Campanula_Call_6AA540 $6AA540
.DEFINE Campanula_Call_6D8114 $6D8114
.DEFINE bluebell_battle_Call_E6ED55 $E6ED55
.DEFINE bluebell_battle_Call_E6EDA9 $E6EDA9
.DEFINE Campanula_Call_EA0EEB $EA0EEB
.DEFINE bluebell_battle_Call_ED5E7D $ED5E7D
.DEFINE bluebell_battle_Call_F99F15 $F99F15
.DEFINE bluebell_battle_Call_FA592F $FA592F
.DEFINE bluebell_battle_Call_FA5983 $FA5983
.DEFINE bluebell_battle_Call_FEAADA $FEAADA
.DEFINE campanula_palace_Call_FFE140 $FFE140
.DEFINE Campanula_Call_FFE146 $FFE146
.DEFINE Campanula_Call_FFE16E $FFE16E

; bluebell_battle   $ED6090..$ED6124
.ORG $6090
bluebell_battle_ED6090:
    cpx.w #$28B0
    beq Path_ED60AF
    cpx.w #$2861
    bcc Path_ED60A1
    nop
    bra Path_ED609D
Path_ED609D:
    jml.l bluebell_battle_Call_5E62D0
Path_ED60A1:
    cpx.w #$2860
    beq Path_ED60AB
    plp
    jml.l bluebell_battle_Call_FEAADA
Path_ED60AB:
    jml.l bluebell_battle_Call_ED5E7D
Path_ED60AF:
    cmp.b $AC
    bra Path_ED60B3
Path_ED60B3:
    rep #$30
    pha
    phx
    phy
    phb
    and.w #$00FF
    cmp.w #$00FD
    bne Path_ED611C
    lda.b $7E
    cmp.w #$0105
    bne Path_ED611C
    ldx.b $9E
    ldy.b $80
    lda.b $AA
    cpx.w #$1597
    bne Path_ED60E8
    cpy.w #$0002
    bne Path_ED611C
    cmp.w #$3846
    bne Path_ED60E1
    jml.l bluebell_battle_Call_FA592F
Path_ED60E1:
    cmp.w #$3616
    bne Path_ED611C
    bra 61 ; to $ED6125
Path_ED60E8:
    cpx.w #$15A6
    bne Path_ED6109
    cmp.w #$3828
    bne Path_ED60FB
    cpy.w #$0004
    bne Path_ED611C
    jml.l bluebell_battle_Call_FA5983
Path_ED60FB:
    cmp.w #$37A6
    bne Path_ED611C
    cpy.w #$0003
    bne Path_ED611C
    jml.l bluebell_battle_Call_E6ED55
Path_ED6109:
    cpx.w #$153D
    bne Path_ED611C
    cmp.w #$28B0
    bne Path_ED611C
    cpy.w #$0003
    bne Path_ED611C
    jml.l bluebell_battle_Call_E6EDA9
Path_ED611C:
    plb
    ply
    plx
    pla
    plp
    jml.l bluebell_battle_Call_F99F15

; Campanula   $ED62B0..$ED62EA
.ORG $62B0
Campanula_ED62B0:
    cmp.b #$4A
    beq Path_ED6315
    bcs Path_ED630E
    cmp.b #$3C
    beq Path_ED6329
    rep #$20
    bit.b $80
    lda.b $80
    cmp.w #$0007
    bne Path_ED62C9
    jml.l Campanula_Call_EA0EEB
Path_ED62C9:
    bcc Path_ED62D1
    nop
    nop
    jml.l Campanula_Call_5BA3E8
Path_ED62D1:
    lda.b $AA
    cmp.w #$2CD4
    bcs Path_ED6308
    nop
    nop
    nop
    nop
    cmp.w #$2C2A
    beq Campanula_ED62EF
    cmp.w #$2860
    bcs Path_ED62F3
    nop
    jml.l Campanula_Call_FFE146

; Campanula   $ED62EF..$ED633C
.ORG $62EF
Campanula_ED62EF:
    jml.l Campanula_Call_6D8114
Path_ED62F3:
    beq Path_ED62FE
    cmp.w #$2875
    bcc Path_ED6304
    jml.l Campanula_Call_FFE16E
Path_ED62FE:
    nop
    nop
    jml.l Campanula_Call_6A903E
Path_ED6304:
    jml.l Campanula_Call_6A9A00
Path_ED6308:
    nop
    nop
    jml.l Campanula_Call_6AA540
Path_ED630E:
    rep #$20
    bit.b $80
    jmp.w Campanula_Call_ED6272_local
Path_ED6315:
    rep #$20
    lda.l $7ED51B
    cmp.w #$0B4A
    bne Path_ED6339
    bit.b $80
    bra Path_ED6324
Path_ED6324:
    nop
    jml.l Campanula_Call_68861C
Path_ED6329:
    rep #$20
    lda.l $7ED51B
    cmp.w #$0B3C
    bne Path_ED6339
    nop
    jml.l Campanula_Call_688210
Path_ED6339:
    jml.l Campanula_Call_68C28B

; campanula_palace   $ED6B60..$ED6BE9
.ORG $6B60
campanula_palace_ED6B60:
    php
    rep #$20
    pha
    lda.b $80
    cmp.w #$0007
    bne -67 ; to $ED6B28
    sep #$20
    lda.b $AC
    cmp.b #$FD
    bne Path_ED6BD5
    rep #$20
    lda.b $AA
    cmp.w #$0308
    beq Path_ED6BA2
    cmp.w #$28CE
    bne Path_ED6BDD
    lda.b $7E
    cmp.w #$0604
    bne Path_ED6BD5
    phx
    ldx.w #$00DE
Path_ED6B8C:
    lda.l $D9FD00,x
    sta.l $7E8E30,x
    lda.l $D9FDE0,x
    sta.l $7E9030,x
    dex
    dex
    bpl Path_ED6B8C
    bra Path_ED6BD1
Path_ED6BA2:
    lda.b $7E
    cmp.w #$0404
    bne Path_ED6BD5
    inc.b $AA
    inc.b $AA
    sep #$20
    jsl.l campanula_palace_Call_FFE140
    rep #$20
    dec.b $AA
    dec.b $AA
    phx
    ldx.w #$00DE
Path_ED6BBD:
    lda.l $D9FB40,x
    sta.l $7E8A30,x
    lda.l $D9FC20,x
    sta.l $7E8C30,x
    dex
    dex
    bpl Path_ED6BBD
Path_ED6BD1:
    plx
    pla
    plp
    rtl
Path_ED6BD5:
    rep #$20
    pla
    plp
    jml.l campanula_palace_Call_FFE140
Path_ED6BDD:
    cmp.w #$2F72
    bne Path_ED6BE6
    jml.l campanula_palace_Call_5B65A0
Path_ED6BE6:
    jml.l campanula_palace_Call_5BDE00
