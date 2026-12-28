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
.DEFINE bluebell_battle_Call_6DA852_local $A852
.DEFINE bluebell_battle_Call_6DA8B4_local $A8B4
.DEFINE bluebell_battle_Call_5EB3C5 $5EB3C5
.DEFINE Ogre_Call_618D69 $618D69
.DEFINE bluebell_battle_Call_6E3580 $6E3580
.DEFINE bluebell_battle_Call_6E3600 $6E3600
.DEFINE Ogre_Call_EA4B54 $EA4B54
.DEFINE bluebell_battle_Call_FEAADA $FEAADA
.DEFINE Ogre_Call_FEAAF5 $FEAAF5

; bluebell_battle   $6D5400..$6D547A
.ORG $5400
bluebell_battle_6D5400:
    cpx.w #$0B08
    bne Path_6D542D
    ldy.b $80
    cpy.w #$0006
    bne Path_6D542D
    ldy.b $7E
    cpy.w #$1105
    bne Path_6D5477
    ldy.b $9E
    cpy.w #$1597
    bne Path_6D542D
    rep #$20
    lda.l $7ED51B
    cmp.w #$0B3C
    sep #$20
    bne Path_6D542B
    lda.b #$FD
    bra Path_6D5431
Path_6D542B:
    lda.b #$FD
Path_6D542D:
    jml.l bluebell_battle_Call_5EB3C5
Path_6D5431:
    ldy.w #$035A
Path_6D5434:
    dey
    bne Path_6D5434
    inx
    stx.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l bluebell_battle_Call_FEAADA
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
    ldx.w #$5500
    ldy.w #$A430
    lda.w #$009F
    mvn $6D,$7E
    ldy.w #$A630
    lda.w #$009F
    mvn $6D,$7E
    bra Path_6D5469
Path_6D5469:
    bra Path_6D546B
Path_6D546B:
    ldx.w #$02FF
Path_6D546E:
    dex
    bne Path_6D546E
    plb
    ply
    plx
    pla
    plp
    rtl
Path_6D5477:
    jml.l bluebell_battle_Call_6E3600

; Ogre   $6DA000..$6DA066
.ORG $A000
Ogre_6DA000:
    cmp.w #$0005
    bne Path_6DA029
    lda.l $7ED51B
    cmp.w #$0B3C
    bne Path_6DA029
    lda.b $4B
    and.w #$00FF
    cmp.w #$0008
    bne Path_6DA029
    lda.b $9E
    cmp.w #$153D
    beq Path_6DA02D
    cmp.w #$154C
    beq Path_6DA035
    cmp.w #$155B
    beq Path_6DA03F
Path_6DA029:
    jml.l Ogre_Call_618D69
Path_6DA02D:
    nop
    nop
    bra Path_6DA031
Path_6DA031:
    bra Path_6DA033
Path_6DA033:
    bra Path_6DA040
Path_6DA035:
    bit.b $80
    bra Path_6DA040
    nop
    nop
    nop
    nop
    nop
    nop
Path_6DA03F:
    nop
Path_6DA040:
    lda.w #$A06F
    sta $04,s
    sep #$20
    lda.b #$6D
    sta $06,s
    inc.b $AA
    inc.b $72
    inc.b $72
    ldy.w #$0362
Path_6DA054:
    dey
    bne Path_6DA054
    rep #$20
    lda.w #$8450
    sta.b $66
    sta.b $74
    tax
    sep #$20
    jml.l Ogre_Call_FEAAF5

; Ogre   $6DA070..$6DA0A1
.ORG $A070
Ogre_6DA070:
    php
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$A100
    ldy.w #$8430
    lda.w #$00AF
    mvn $6D,$7E
    ldx.w #$A1B0
    ldy.w #$8630
    lda.w #$00AF
    mvn $6D,$7E
    nop
    nop
    ldx.w #$02CB
Path_6DA096:
    dex
    bne Path_6DA096
    plb
    ply
    plx
    pla
    plp
    jml.l Ogre_Call_EA4B54

; bluebell_battle   $6DA810..$6DA8C4
.ORG $A810
bluebell_battle_6DA810:
    cpx.w #$32F6
    bne Path_6DA845
    cmp.b #$FD
    bne Path_6DA845
    rep #$30
    pha
    lda.b $9E
    cmp.w #$1597
    bne Path_6DA844
    lda.b $7E
    cmp.w #$0105
    bne Path_6DA844
    lda.b $80
    cmp.w #$0002
    bne Path_6DA844
    lda.l $7ED51B
    cmp.w #$0B3C
    bne Path_6DA844
    lda.b $4B
    and.w #$00FF
    cmp.w #$000A
    beq Path_6DA84A
Path_6DA844:
    pla
Path_6DA845:
    plp
    jml.l bluebell_battle_Call_6E3580
Path_6DA84A:
    pla
    plp
    jmp.w bluebell_battle_Call_6DA8B4_local
Path_6DA84F:
    dex
    bne Path_6DA84F
    inc.b $AA
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l bluebell_battle_Call_FEAADA
    php
    inc.b $64
    dec.b $AA
    dec.b $AA
    dec.b $7E
    dec.b $7E
    ldx.b $AA
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$AA10
    ldy.w #$8430
    lda.w #$00AF
    mvn $6D,$7E
    ldy.w #$8630
    lda.w #$00AF
    mvn $6D,$7E
    ldx.w #$2F60
    ldy.w #$8280
    lda.w #$005F
    mvn $EF,$7E
    ldx.w #$4820
    ldy.w #$8880
    lda.w #$005F
    mvn $EF,$7E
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
    ldx.w #$025F
Path_6DA8AB:
    dex
    bne Path_6DA8AB
    plb
    ply
    plx
    pla
    plp
    rtl
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldx.w #$02B2
Path_6DA8BF:
    dex
    bne Path_6DA8BF
    jmp.w bluebell_battle_Call_6DA852_local
