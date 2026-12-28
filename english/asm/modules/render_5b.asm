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
.DEFINE magnolia_center_Call_5B59C2_local $59C2
.DEFINE hawthorn_Call_5BA380_local $A380
.DEFINE magnolia_center_Call_C2CC37 $C2CC37
.DEFINE magnolia_center_Call_FEAADA $FEAADA
.DEFINE hawthorn_Call_FFE144 $FFE144

; hawthorn   $5BA3E8..$5BA3FE
.ORG $A3E8
hawthorn_5BA3E8:
    lda.b $9E
    cmp.w #$1579
    beq Path_5BA3F5
    nop
    nop
    jml.l hawthorn_Call_FFE144
Path_5BA3F5:
    lda.b $80
    bra Path_5BA3F9
Path_5BA3F9:
    cmp.w #$0008
    jmp.w hawthorn_Call_5BA380_local

; magnolia_center   $5BF6C8..$5BF788
.ORG $F6C8
magnolia_center_5BF6C8:
    lda $06,s
    cmp.w #$E57F
    bne Path_5BF6E7
    lda $08,s
    cmp.w #$1DD9
    bne Path_5BF6E7
    lda $0A,s
    cmp.w #$C2CC
    bne Path_5BF6E7
    lda.w #$E9D9
    sta $08,s
    lda.w #$5BF6
    sta $0A,s
Path_5BF6E7:
    jmp.w magnolia_center_Call_5B59C2_local
    lda.b #$28
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    lda.b $7E
    clc
    adc.b $82
    sta.b $7E
    jsl.l magnolia_center_Call_FEAADA
    php
    rep #$20
    pha
    lda.w #$FF00
    sta.l $7EA9B6
    sta.l $7EABB8
    lda.w #$C33C
    sta.l $7EA9B8
    lda.w #$9F60
    sta.l $7EA9BA
    sta.l $7EA9BC
    lda.w #$8F70
    sta.l $7EA9BE
    lda.w #$E31C
    sta.l $7EABB0
    lda.w #$F30C
    sta.l $7EABB2
    lda.w #$8778
    sta.l $7EABB6
    lda.w #$BF40
    sta.l $7EA9C6
    sta.l $7EA9C8
    sta.l $7EA9CA
    sta.l $7EA9CC
    sta.l $7EA9CE
    sta.l $7EABC0
    sta.l $7EABC2
    sta.l $7EABC6
    sta.l $7EABC8
    pla
    plp
    jml.l magnolia_center_Call_C2CC37

; magnolia_center   $5BF9D8..$5BFA89
.ORG $F9D8
magnolia_center_5BF9D8:
    lda $06,s
    cmp.w #$E57F
    bne Path_5BF9F7
    lda $08,s
    cmp.w #$1DD9
    bne Path_5BF9F7
    lda $0A,s
    cmp.w #$C2CC
    bne Path_5BF9F7
    lda.w #$F9D9
    sta $08,s
    lda.w #$5BF9
    sta $0A,s
Path_5BF9F7:
    jmp.w magnolia_center_Call_5B59C2_local
    lda.b #$28
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    lda.b $7E
    clc
    adc.b $82
    sta.b $7E
    jsl.l magnolia_center_Call_FEAADA
    php
    rep #$20
    pha
    lda.w #$FF00
    sta.l $7EA996
    sta.l $7EA998
    sta.l $7EA99A
    sta.l $7EA99C
    sta.l $7EA99E
    sta.l $7EAB90
    sta.l $7EAB92
    sta.l $7EAB96
    sta.l $7EAB98
    lda.w #$F708
    sta.l $7EA986
    sta.l $7EA988
    sta.l $7EAB80
    sta.l $7EAB82
    sta.l $7EAB86
    sta.l $7EAB88
    lda.w #$7788
    sta.l $7EA98A
    sta.l $7EA98C
    sta.l $7EA98E
    pla
    plp
    jml.l magnolia_center_Call_C2CC37

; magnolia_center   $5BFB60..$5BFC14
.ORG $FB60
magnolia_center_5BFB60:
    lda $06,s
    cmp.w #$E57F
    bne Path_5BFB7F
    lda $08,s
    cmp.w #$1DD9
    bne Path_5BFB7F
    lda $0A,s
    cmp.w #$C2CC
    bne Path_5BFB7F
    lda.w #$81D9
    sta $08,s
    lda.w #$5BFB
    sta $0A,s
Path_5BFB7F:
    jmp.w magnolia_center_Call_5B59C2_local
    lda.b #$28
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    lda.b $7E
    clc
    adc.b $82
    sta.b $7E
    jsl.l magnolia_center_Call_FEAADA
    php
    rep #$20
    pha
    lda.w #$FF00
    sta.l $7EA996
    sta.l $7EA998
    sta.l $7EA99A
    sta.l $7EA99C
    sta.l $7EA99E
    sta.l $7EAB90
    sta.l $7EAB92
    sta.l $7EAB96
    sta.l $7EAB98
    lda.w #$FB04
    sta.l $7EA986
    sta.l $7EA98C
    sta.l $7EA98E
    sta.l $7EAB80
    sta.l $7EAB82
    sta.l $7EAB86
    sta.l $7EAB88
    lda.w #$BB44
    sta.l $7EA988
    lda.w #$3BC4
    sta.l $7EA98A
    pla
    plp
    jml.l magnolia_center_Call_C2CC37

; magnolia_center   $5BFCE8..$5BFD9C
.ORG $FCE8
magnolia_center_5BFCE8:
    lda $06,s
    cmp.w #$E57F
    bne Path_5BFD07
    lda $08,s
    cmp.w #$1DD9
    bne Path_5BFD07
    lda $0A,s
    cmp.w #$C2CC
    bne Path_5BFD07
    lda.w #$09D9
    sta $08,s
    lda.w #$5BFD
    sta $0A,s
Path_5BFD07:
    jmp.w magnolia_center_Call_5B59C2_local
    lda.b #$28
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    lda.b $7E
    clc
    adc.b $82
    sta.b $7E
    jsl.l magnolia_center_Call_FEAADA
    php
    rep #$20
    pha
    lda.w #$FF00
    sta.l $7EA9B6
    sta.l $7EA9B8
    sta.l $7EA9BA
    sta.l $7EA9BC
    sta.l $7EA9BE
    sta.l $7EABB0
    sta.l $7EABB2
    sta.l $7EABB6
    sta.l $7EABB8
    lda.w #$FE01
    sta.l $7EA996
    sta.l $7EAB98
    lda.w #$1EE1
    sta.l $7EA998
    lda.w #$4EB1
    sta.l $7EA99A
    sta.l $7EA99C
    sta.l $7EA99E
    sta.l $7EAB90
    sta.l $7EAB92
    sta.l $7EAB96
    pla
    plp
    jml.l magnolia_center_Call_C2CC37
