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
.DEFINE Ogre_Call_618304_local $8304
.DEFINE Ogre_Call_6D5800 $6D5800
.DEFINE Ogre_Call_6D5900 $6D5900
.DEFINE Ogre_Call_6DA000 $6DA000
.DEFINE Ogre_Call_6DA600 $6DA600
.DEFINE Ogre_Call_6E14A0 $6E14A0
.DEFINE Ogre_Call_EA4B54 $EA4B54
.DEFINE Ogre_Call_FEAAF1 $FEAAF1
.DEFINE Ogre_Call_FEAAF5 $FEAAF5

; Ogre   $618504..$61852A
.ORG $8504
Ogre_618504:
    lda.w #$8533
    sta $04,s
    sep #$20
    lda.b #$61
    sta $06,s
    inc.b $AA
    inc.b $72
    inc.b $72
    ldy.w #$018F
Path_618518:
    dey
    bne Path_618518
    rep #$20
    lda.w #$8450
    sta.b $66
    sta.b $74
    tax
    sep #$20
    jml.l Ogre_Call_FEAAF5

; Ogre   $618534..$618568
.ORG $8534
Ogre_618534:
    php
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$8780
    ldy.w #$8430
    lda.w #$00DF
    mvn $61,$7E
    ldx.w #$8860
    ldy.w #$8630
    lda.w #$00DF
    mvn $61,$7E
    nop
    nop
    nop
    nop
    nop
    ldx.w #$0424
Path_61855D:
    dex
    bne Path_61855D
    plb
    ply
    plx
    pla
    plp
    jml.l Ogre_Call_EA4B54

; Ogre   $618604..$61862A
.ORG $8604
Ogre_618604:
    lda.w #$8633
    sta $04,s
    sep #$20
    lda.b #$61
    sta $06,s
    inc.b $AA
    inc.b $72
    inc.b $72
    ldy.w #$03CC
Path_618618:
    dey
    bne Path_618618
    rep #$20
    lda.w #$8450
    sta.b $66
    sta.b $74
    tax
    sep #$20
    jml.l Ogre_Call_FEAAF5

; Ogre   $618634..$61866A
.ORG $8634
Ogre_618634:
    php
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$89C0
    ldy.w #$8430
    lda.w #$00BF
    mvn $61,$7E
    ldx.w #$8A80
    ldy.w #$8630
    lda.w #$00BF
    mvn $61,$7E
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldx.w #$0243
Path_61865F:
    dex
    bne Path_61865F
    plb
    ply
    plx
    pla
    plp
    jml.l Ogre_Call_EA4B54

; Ogre   $618704..$61872A
.ORG $8704
Ogre_618704:
    lda.w #$8733
    sta $04,s
    sep #$20
    lda.b #$61
    sta $06,s
    inc.b $AA
    inc.b $72
    inc.b $72
    ldy.w #$03CC
Path_618718:
    dey
    bne Path_618718
    rep #$20
    lda.w #$8450
    sta.b $66
    sta.b $74
    tax
    sep #$20
    jml.l Ogre_Call_FEAAF5

; Ogre   $618734..$618763
.ORG $8734
Ogre_618734:
    php
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$8BC0
    ldy.w #$8430
    lda.w #$00BF
    mvn $61,$7E
    ldx.w #$8C80
    ldy.w #$8630
    lda.w #$00BF
    mvn $61,$7E
    ldx.w #$0246
Path_618758:
    dex
    bne Path_618758
    plb
    ply
    plx
    pla
    plp
    jml.l Ogre_Call_EA4B54

; Ogre   $618D50..$618D87
.ORG $8D50
Ogre_618D50:
    cpx.w #$0B78
    beq Ogre_618D8A
    cpx.w #$1000
    bcc Path_618D72
    cpx.w #$1180
    beq Path_618DC7
    nop
    nop
    nop
    nop
    nop
    nop
    bra Path_618D67
Path_618D67:
    bra Path_618D69
Path_618D69:
    clc
Path_618D6A:
    lda.b $66
    sep #$20
    jml.l Ogre_Call_FEAAF1
Path_618D72:
    cpx.w #$0B08
    beq Path_618DBB
    cpx.w #$0F00
    beq Path_618DBF
    cpx.w #$0E00
    beq Path_618DC3
    cpx.w #$0C80
    beq Path_618DCB
    bra Path_618D6A

; Ogre   $618D8A..$618DCE
.ORG $8D8A
Ogre_618D8A:
    cmp.w #$0002
    beq Path_618D92
    jmp.w Ogre_Call_618304_local
Path_618D92:
    lda.w #$8DCF
    sta $04,s
    sep #$20
    lda.b #$61
    sta $06,s
    inc.b $AA
    inc.b $AA
    inc.b $72
    inc.b $72
    ldy.w #$0190
Path_618DA8:
    dey
    bne Path_618DA8
    rep #$20
    lda.w #$8450
    sta.b $66
    sta.b $74
    tax
    sep #$20
    jml.l Ogre_Call_FEAAF5
Path_618DBB:
    jml.l Ogre_Call_6DA000
Path_618DBF:
    jml.l Ogre_Call_6DA600
Path_618DC3:
    jml.l Ogre_Call_6D5800
Path_618DC7:
    jml.l Ogre_Call_6D5900
Path_618DCB:
    jml.l Ogre_Call_6E14A0

; Ogre   $618DD0..$618E19
.ORG $8DD0
Ogre_618DD0:
    php
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$8E80
    ldy.w #$8430
    lda.w #$008F
    mvn $61,$7E
    ldx.w #$8F10
    ldy.w #$8630
    lda.w #$008F
    mvn $61,$7E
    ldx.w #$8FA0
    ldy.w #$8280
    lda.w #$003F
    mvn $61,$7E
    ldx.w #$8FE0
    ldy.w #$8880
    lda.w #$003F
    mvn $61,$7E
    bra Path_618E0B
Path_618E0B:
    ldx.w #$0450
Path_618E0E:
    dex
    bne Path_618E0E
    plb
    ply
    plx
    pla
    plp
    jml.l Ogre_Call_EA4B54
