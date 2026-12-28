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
.DEFINE buckthorn_arms_Call_6AE8D0_local $E8D0
.DEFINE buckthorn_arms_Call_6ECAA4 $6ECAA4
.DEFINE buckthorn_arms_Call_EA0EE9 $EA0EE9
.DEFINE buckthorn_arms_Call_ED6277 $ED6277
.DEFINE campanula_Call_FEAADA $FEAADA

; battle_cedar   $6A0EE0..$6A0EEA
.ORG $0EE0
battle_cedar_6A0EE0:
    php
    rep #$20
    pha
    lda.b $80
    cmp.w #$0007
    bne 106 ; to $6A0F55

; campanula   $6A9A00..$6A9A15
.ORG $9A00
campanula_6A9A00:
    cmp.w #$2874
    bne Path_6A9A08
    jmp.w campanula_6A9A20
Path_6A9A08:
    cmp.w #$286A
    bne Path_6A9A10
    jmp.w campanula_6A9AE0
Path_6A9A10:
    pla
    plp
    jml.l campanula_Call_FEAADA

; campanula   $6A9A20..$6A9AA2
.ORG $9A20
campanula_6A9A20:
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_6A9A4E
    lda.b $4B
    and.w #$00FF
    cmp.w #$000A
    bne Path_6A9A4E
    lda.b $2A
    and.w #$00FF
    cmp.w #$0002
    bne Path_6A9A4E
    lda.b $7E
    cmp.w #$0804
    bne Path_6A9A4E
    lda.b $80
    cmp.w #$0005
    bne Path_6A9A4E
    bra Path_6A9A54
Path_6A9A4E:
    pla
    plp
    jml.l campanula_Call_FEAADA
Path_6A9A54:
    phx
    bra Path_6A9A57
Path_6A9A57:
    bra Path_6A9A59
Path_6A9A59:
    bra Path_6A9A5B
Path_6A9A5B:
    bra Path_6A9A5D
Path_6A9A5D:
    ldx.w #$062F
Path_6A9A60:
    dex
    bne Path_6A9A60
    sep #$20
    inc.b $AA
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l campanula_Call_FEAADA
    dec.b $7E
    dec.b $7E
    inc.b $64
    dec.b $AA
    dec.b $AA
    rep #$30
    pha
    phy
    phb
    ldx.w #$9BC0
    ldy.w #$9230
    lda.w #$00AF
    mvn $6A,$7E
    ldx.w #$9C70
    ldy.w #$9430
    lda.w #$00AF
    mvn $6A,$7E
    plb
    ply
    pla
    plx
    sta $01,s
    pla
    plp
    ldx.b $AA
    rtl

; campanula   $6A9AE0..$6A9B56
.ORG $9AE0
campanula_6A9AE0:
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_6A9B0E
    lda.b $4B
    and.w #$00FF
    cmp.w #$000A
    bne Path_6A9B0E
    lda.b $2A
    and.w #$00FF
    cmp.w #$0003
    bne Path_6A9B0E
    lda.b $7E
    cmp.w #$0A04
    bne Path_6A9B0E
    lda.b $80
    cmp.w #$0005
    bne Path_6A9B0E
    bra Path_6A9B14
Path_6A9B0E:
    pla
    plp
    jml.l campanula_Call_FEAADA
Path_6A9B14:
    phx
    ldx.w #$0632
Path_6A9B18:
    dex
    bne Path_6A9B18
    sep #$20
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l campanula_Call_FEAADA
    dec.b $7E
    dec.b $7E
    inc.b $64
    dec.b $AA
    rep #$30
    pha
    phy
    phb
    ldx.w #$9D20
    ldy.w #$9630
    lda.w #$00AF
    mvn $6A,$7E
    ldx.w #$9DD0
    ldy.w #$9830
    lda.w #$00AF
    mvn $6A,$7E
    plb
    ply
    pla
    plx
    sta $01,s
    pla
    plp
    ldx.b $AA
    rtl

; campanula_palace   $6A9B60..$6A9B6C
.ORG $9B60
campanula_palace_6A9B60:
    bne Path_6A9BA9
    lda.l $7ED51B
    cmp.w #$0B4A
    beq Path_6A9BA9
    bra Path_6A9BA4

; campanula_order   $6A9B80..$6A9BAE
.ORG $9B80
campanula_order_6A9B80:
    cmp.w #$286A
    bne Path_6A9B98
    lda.l $7ED51B
    and.w #$00FF
    cmp.w #$003C
    beq Path_6A9BA9
    cmp.w #$004A
    bcs Path_6A9BA9
    bra Path_6A9BA4
Path_6A9B98:
    lda.l $7ED51B
    and.w #$00FF
    cmp.w #$004A
    bcs campanula_palace_6A9B60
Path_6A9BA4:
    lda.b $AA
    jmp.w campanula_6A9A00
Path_6A9BA9:
    pla
    plp
    jml.l campanula_Call_FEAADA

; buckthorn_arms   $6AC728..$6AC766
.ORG $C728
buckthorn_arms_6AC728:
    lda.l $7ED51B
    cmp.w #$04A1
    bne Path_6AC75E
    lda.b $AA
    cmp.w #$9A0D
    bne Path_6AC75E
    lda.b $7E
    cmp.w #$0404
    bne Path_6AC75E
    lda.b $80
    cmp.w #$0004
    bne Path_6AC75E
    lda.b $4B
    and.w #$00FF
    cmp.w #$000A
    bne Path_6AC75E
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_6AC75E
    jml.l buckthorn_arms_Call_6ECAA4
Path_6AC75E:
    lda.b $80
    cmp.w #$0007
    jml.l buckthorn_arms_Call_EA0EE9

; buckthorn_arms   $6AC768..$6AC7B9
.ORG $C768
buckthorn_arms_6AC768:
    nop
    nop
    phx
    ldx.w #$0708
Path_6AC76E:
    dex
    bne Path_6AC76E
    sep #$20
    lda.b #$07
    sta.b $65
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l campanula_Call_FEAADA
    dec.b $7E
    dec.b $7E
    inc.b $64
    dec.b $AA
    lda.b #$02
    sta.b $65
    bit.b $8A
    nop
    lda.b $AC
    rep #$30
    pha
    phy
    phb
    ldx.w #$0800
    ldy.w #$8A30
    lda.w #$006F
    mvn $EA,$7E
    ldx.w #$0870
    ldy.w #$8C30
    lda.w #$006F
    mvn $EA,$7E
    plb
    ply
    pla
    plx
    sta $01,s
    pla
    plp
    ldx.b $AA
    rtl

; buckthorn_arms   $6AE888..$6AE912
.ORG $E888
buckthorn_arms_6AE888:
    lda.l $7ED51B
    cmp.w #$04A1
    bne Path_6AE8C7
    lda.b $AA
    cmp.w #$2DA6
    bne Path_6AE8C7
    lda.b $7E
    cmp.w #$0604
    bne Path_6AE8C7
    lda.b $80
    cmp.w #$0004
    bne Path_6AE8C7
    lda.b $4B
    and.w #$00FF
    cmp.w #$000A
    bne Path_6AE8C7
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_6AE8C7
    lda.b $2A
    and.w #$00FF
    cmp.w #$0001
    bne Path_6AE8C7
    jmp.w buckthorn_arms_Call_6AE8D0_local
Path_6AE8C7:
    lda.b $80
    cmp.w #$0007
    jml.l buckthorn_arms_Call_ED6277
    phx
    ldx.w #$06BD
Path_6AE8D4:
    dex
    bne Path_6AE8D4
    sep #$20
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l campanula_Call_FEAADA
    dec.b $7E
    dec.b $7E
    inc.b $64
    dec.b $AA
    rep #$30
    pha
    phy
    phb
    ldx.w #$3D40
    ldy.w #$8E30
    lda.w #$007F
    mvn $6D,$7E
    ldx.w #$4E82
    ldy.w #$9030
    lda.w #$007F
    mvn $6D,$7E
    plb
    ply
    pla
    plx
    sta $01,s
    pla
    plp
    ldx.b $AA
    rtl
