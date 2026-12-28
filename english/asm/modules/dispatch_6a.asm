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
.DEFINE Camp_Call_6A2612_local $2612
.DEFINE Camp_Call_6A2654_local $2654
.DEFINE Camp_Call_67E080 $67E080
.DEFINE Camp_Call_6A3380 $6A3380
.DEFINE Jump_Call_D9E540 $D9E540
.DEFINE mint_commands_Call_FEAADA $FEAADA
.DEFINE mint_commands_Call_FFE146 $FFE146

; Jump   $6A0FC1..$6A0FC8
.ORG $0FC1
Jump_6A0FC1:
    rep #$20
    pla
    plp
    jml.l Jump_Call_D9E540

; Camp   $6A2590..$6A25C4
.ORG $2590
Camp_6A2590:
    cmp.w #$0491
    bne Path_6A25BC
    lda.w $D520
    cmp.l $6A2702
    bne Camp_6A25D0
    phx
    phy
    ldx.w #$0014
    lda.w $D51D
    cmp.l $6A2724
    beq Path_6A25B5
    ldx.w #$001E
    cmp.l $6A272E
    bne Path_6A25BA
Path_6A25B5:
    jsr.w Camp_Call_6A2612_local
    bcs Path_6A25C0
Path_6A25BA:
    ply
    plx
Path_6A25BC:
    jml.l Camp_Call_67E080
Path_6A25C0:
    pla
    pla
    jmp.w Camp_Call_6A2654_local

; Camp   $6A25D0..$6A25D3
.ORG $25D0
Camp_6A25D0:
    jml.l Camp_Call_6A3380

; mint_commands   $6AA644..$6AA6EC
.ORG $A644
mint_commands_6AA644:
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_6AA676
    lda.b $4B
    and.w #$00FF
    cmp.l $6A0000,x
    bne Path_6AA676
    lda.b $80
    cmp.l $6A0002,x
    bne Path_6AA676
    lda.b $7E
    cmp.l $6A0004,x
    bne Path_6AA676
    lda.b $2A
    and.w #$00FF
    cmp.l $6A0006,x
    bne Path_6AA676
    bra Path_6AA67D
Path_6AA676:
    plx
    lda.b $AA
    jml.l mint_commands_Call_FFE146
Path_6AA67D:
    phx
    lda.l $6A000E,x
    tax
Path_6AA683:
    dex
    bne Path_6AA683
    plx
    phx
    sep #$20
    inc.b $AA
    lda.l $6A0000,x
    cmp.b #$08
    beq Path_6AA699
    cpx.w #$9870
    bcc Path_6AA69B
Path_6AA699:
    inc.b $AA
Path_6AA69B:
    inc.b $7E
    inc.b $7E
    jsl.l mint_commands_Call_FEAADA
    dec.b $7E
    dec.b $7E
    inc.b $64
    dec.b $AA
    plx
    cpx.w #$9800
    beq Path_6AA6B6
    cpx.w #$9870
    bcc Path_6AA6B8
Path_6AA6B6:
    dec.b $AA
Path_6AA6B8:
    rep #$30
    pha
    phy
    phb
    lda.l $6A0008,x
    pha
    lda.l $6A000A,x
    tay
    phy
    lda.l $6A000C,x
    tax
    lda $03,s
    mvn $6A,$7E
    pla
    clc
    adc.w #$0200
    tay
    pla
    mvn $6A,$7E
    plb
    ply
    pla
    ldx.w #$0103
Path_6AA6E2:
    dex
    bne Path_6AA6E2
    plx
    sta $01,s
    pla
    plp
    ldx.b $AA
    rtl
