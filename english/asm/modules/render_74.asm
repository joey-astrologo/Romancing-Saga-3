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
.DEFINE cosmos_Call_6B0B24 $6B0B24
.DEFINE cosmos_Call_FA5B10 $FA5B10

; cosmos   $746EA0..$746ED1
.ORG $6EA0
cosmos_746EA0:
    cmp.b #$75
    bne larkspur_pool_746EE0
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_746ECC
    lda.b $78
    dec a
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    cpx.w #$1000
    bcs Path_746EC4
    lda.l $74AC50,x
    jml.l cosmos_Call_6B0B24
Path_746EC4:
    lda.l $719D10,x
    jml.l cosmos_Call_6B0B24
Path_746ECC:
    sep #$20
    jml.l cosmos_Call_FA5B10

; larkspur_pool   $746EE0..$746F25
.ORG $6EE0
larkspur_pool_746EE0:
    cmp.b #$73
    bne minstrel_746F30
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_746ECC
    lda.b $78
    dec a
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    cpx.w #$1000
    bcs Path_746F11
    cpx.w #$0800
    bcs Path_746F09
    lda.l $720D80,x
    jml.l cosmos_Call_6B0B24
Path_746F09:
    lda.l $7234E0,x
    jml.l cosmos_Call_6B0B24
Path_746F11:
    cpx.w #$1800
    bcs Path_746F1E
    lda.l $72BAD0,x
    jml.l cosmos_Call_6B0B24
Path_746F1E:
    lda.l $72CFA0,x
    jml.l cosmos_Call_6B0B24

; minstrel   $746F30..$747005
.ORG $6F30
minstrel_746F30:
    cmp.b #$61
    bne Path_746F5A
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_746F54
    lda.b $78
    dec a
    cmp.w #$5800
    bcs Path_746F54
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $4C4D40,x
    jml.l cosmos_Call_6B0B24
Path_746F54:
    sep #$20
    jml.l cosmos_Call_FA5B10
Path_746F5A:
    cmp.b #$67
    bne Path_746F84
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_746F7E
    lda.b $78
    dec a
    cmp.w #$4400
    bcs Path_746F7E
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $4CB380,x
    jml.l cosmos_Call_6B0B24
Path_746F7E:
    sep #$20
    jml.l cosmos_Call_FA5B10
Path_746F84:
    cmp.b #$6D
    bne Path_746FAE
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_746FA8
    lda.b $78
    dec a
    cmp.w #$3D40
    bcs Path_746FA8
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $4CD3B0,x
    jml.l cosmos_Call_6B0B24
Path_746FA8:
    sep #$20
    jml.l cosmos_Call_FA5B10
Path_746FAE:
    cmp.b #$71
    bne Path_746FD8
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_746FD2
    lda.b $78
    dec a
    cmp.w #$C000
    bcc Path_746FD2
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $729010,x
    jml.l cosmos_Call_6B0B24
Path_746FD2:
    sep #$20
    jml.l cosmos_Call_FA5B10
Path_746FD8:
    cmp.b #$7D
    bne Path_747002
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_746FFC
    lda.b $78
    dec a
    cmp.w #$5900
    bcs Path_746FFC
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $4C66A0,x
    jml.l cosmos_Call_6B0B24
Path_746FFC:
    sep #$20
    jml.l cosmos_Call_FA5B10
Path_747002:
    jml.l cosmos_Call_FA5B10

; campaign   $747010..$74716B
.ORG $7010
campaign_747010:
    cmp.b #$80
    bcc Path_747018
    jml.l cosmos_Call_FA5B10
Path_747018:
    cmp.b #$46
    bne Path_747042
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_74703C
    lda.b $78
    dec a
    cmp.w #$B000
    bcc Path_74703C
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $7ABD50,x
    jml.l cosmos_Call_6B0B24
Path_74703C:
    sep #$20
    jml.l cosmos_Call_FA5B10
Path_747042:
    cmp.b #$48
    bne Path_74706C
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_747066
    lda.b $78
    dec a
    cmp.w #$9800
    bcc Path_747066
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $626920,x
    jml.l cosmos_Call_6B0B24
Path_747066:
    sep #$20
    jml.l cosmos_Call_FA5B10
Path_74706C:
    cmp.b #$4A
    bne Path_747096
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_747090
    lda.b $78
    dec a
    cmp.w #$A800
    bcc Path_747090
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $6E7A10,x
    jml.l cosmos_Call_6B0B24
Path_747090:
    sep #$20
    jml.l cosmos_Call_FA5B10
Path_747096:
    cmp.b #$56
    bne Path_7470C0
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_7470BA
    lda.b $78
    dec a
    cmp.w #$C000
    bcc Path_7470BA
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $747448,x
    jml.l cosmos_Call_6B0B24
Path_7470BA:
    sep #$20
    jml.l cosmos_Call_FA5B10
Path_7470C0:
    cmp.b #$62
    bne Path_7470EA
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_7470E4
    lda.b $78
    dec a
    cmp.w #$4E00
    bcs Path_7470E4
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $7AE210,x
    jml.l cosmos_Call_6B0B24
Path_7470E4:
    sep #$20
    jml.l cosmos_Call_FA5B10
Path_7470EA:
    cmp.b #$6C
    bne Path_747114
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_74710E
    lda.b $78
    dec a
    cmp.w #$C000
    bcc Path_74710E
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $745C00,x
    jml.l cosmos_Call_6B0B24
Path_74710E:
    sep #$20
    jml.l cosmos_Call_FA5B10
Path_747114:
    cmp.b #$74
    bne Path_74713E
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_747138
    lda.b $78
    dec a
    cmp.w #$3C00
    bcs Path_747138
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $7294C0,x
    jml.l cosmos_Call_6B0B24
Path_747138:
    sep #$20
    jml.l cosmos_Call_FA5B10
Path_74713E:
    cmp.b #$7A
    bne Path_747168
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_747162
    lda.b $78
    dec a
    cmp.w #$4800
    bcs Path_747162
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $7AA620,x
    jml.l cosmos_Call_6B0B24
Path_747162:
    sep #$20
    jml.l cosmos_Call_FA5B10
Path_747168:
    jml.l cosmos_Call_FA5B10
