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
.DEFINE ArmyMatch_Call_6629E7_local $29E7
.DEFINE ArmyMatch_Call_662A34_local $2A34
.DEFINE ArmyMatch_Call_662AAB_local $2AAB
.DEFINE ArmyMatch_Call_662B25_local $2B25
.DEFINE ArmyMatch_Call_662C06_local $2C06
.DEFINE ArmyMatch_Call_5800E1 $5800E1
.DEFINE ArmyMatch_Call_580EAB $580EAB
.DEFINE ArmyMatch_Call_5820EC $5820EC
.DEFINE ArmyMatch_Call_5823DE $5823DE
.DEFINE ArmyMatch_Call_582419 $582419
.DEFINE ArmyMatch_Call_587625 $587625
.DEFINE ArmyMatch_Call_587662 $587662
.DEFINE ArmyMatch_Call_588002 $588002
.DEFINE ArmyMatch_Call_588043 $588043
.DEFINE ArmyMatch_Call_588083 $588083
.DEFINE ArmyMatch_Call_5888A9 $5888A9
.DEFINE ArmyMatch_Call_651100 $651100
.DEFINE ArmyMatch_Call_651112 $651112
.DEFINE ArmyMatch_Call_68B600 $68B600
.DEFINE ArmyMatch_Call_C30FAD $C30FAD

; ArmyMatch   $662960..$662A2A
.ORG $2960
ArmyMatch_662960:
    stz.b $1E
    stz.b $20
    stz.b $22
    stz.b $24
    stz.b $26
    stz.b $28
    stz.b $2A
    stz.b $2C
    stz.b $2E
    stz.b $30
    stz.b $32
    stz.b $34
    stz.b $36
    stz.b $38
    stz.b $3A
    stz.b $3C
    stz.b $3E
    stz.b $40
    stz.b $42
    stz.b $44
    stz.b $46
    stz.b $48
    stz.b $4A
    stz.b $4C
    stz.b $4E
    stz.b $50
    stz.b $52
    stz.b $54
    stz.b $56
    stz.b $58
    stz.b $5A
    stz.b $5C
    ldx.w #$0010
    lda.l $0003D7
    tay
    and.w #$FFFC
    cmp.w #$FD14
    bne Path_6629B3
    jmp.w ArmyMatch_Call_6629E7_local
Path_6629B3:
    tya
    cmp.w #$FDD7
    bne Path_6629BC
    jmp.w ArmyMatch_Call_662A34_local
Path_6629BC:
    cmp.w #$7EF3
    bne Path_6629C4
    jmp.w ArmyMatch_Call_662AAB_local
Path_6629C4:
    cmp.w #$7F00
    bne Path_6629DB
    lda.w $C95B
    and.w #$00FF
    tax
    lda.l $582B1C,x
    cmp.w $C95B
    beq ArmyMatch_662A30
    bra Path_662A15
Path_6629DB:
    cmp.w #$FAB2
    bne Path_6629E3
    jmp.w ArmyMatch_Call_662C06_local
Path_6629E3:
    jml.l ArmyMatch_Call_651100
    lda.w $C95B
    cmp.w #$D795
    beq Path_662A25
    cmp.w #$D7AE
    beq Path_662A28
    cmp.w #$CA4E
    bne Path_6629FD
    jml.l ArmyMatch_Call_5888A9
Path_6629FD:
    cmp.w #$C214
    bne Path_662A06
    jml.l ArmyMatch_Call_587625
Path_662A06:
    cmp.w #$C238
    beq Path_662A19
    cmp.w #$C30F
    beq Path_662A1D
    cmp.w #$C313
    beq Path_662A21
Path_662A15:
    jml.l ArmyMatch_Call_68B600
Path_662A19:
    jml.l ArmyMatch_Call_587662
Path_662A1D:
    jml.l ArmyMatch_Call_588002
Path_662A21:
    jml.l ArmyMatch_Call_588043
Path_662A25:
    jmp.w ArmyMatch_662B1D
Path_662A28:
    jmp.w ArmyMatch_Call_662B25_local

; ArmyMatch   $662A30..$662AA4
.ORG $2A30
ArmyMatch_662A30:
    jml.l ArmyMatch_Call_5820EC
    lda.l $0003D6
    asl a
    tax
    lda.l $655600,x
    beq Path_662AA1
    cmp.w #$0650
    beq Path_662A5C
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$0015
Path_662A52:
    dex
    bne Path_662A52
    nop
    nop
    nop
    jml.l ArmyMatch_Call_C30FAD
Path_662A5C:
    lda.l $00033C
    and.w #$00FF
    bne Path_662A83
    lda.w #$0670
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$0011
Path_662A75:
    dex
    bne Path_662A75
    bra Path_662A7A
Path_662A7A:
    bra Path_662A7C
Path_662A7C:
    bit.w #$0000
    jml.l ArmyMatch_Call_C30FAD
Path_662A83:
    lda.w #$0650
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$0011
Path_662A93:
    dex
    bne Path_662A93
    nop
    bit.w #$0000
    bit.w #$0000
    jml.l ArmyMatch_Call_C30FAD
Path_662AA1:
    jml.l ArmyMatch_Call_651112

; ArmyMatch   $662AA7..$662AC2
.ORG $2AA7
ArmyMatch_662AA7:
    jml.l ArmyMatch_Call_68B600
    lda.w $C95B
    and.w #$00FF
    asl a
    tax
    lda.l $587821,x
    cmp.w $C95B
    beq ArmyMatch_662AD4
    beq Path_662ABE
Path_662ABE:
    nop
    jml.l ArmyMatch_Call_68B600

; ArmyBanner   $662AC3..$662AD3
.ORG $2AC3
ArmyBanner_662AC3:
    jml.l ArmyMatch_Call_68B600
    bit.w #$0000
    bit.w #$0000
    nop
    bra ArmyMatch_662AD4
    bra Path_662AD2
Path_662AD2:
    bra ArmyMatch_662AD4

; ArmyMatch   $662AD4..$662B0B
.ORG $2AD4
ArmyMatch_662AD4:
    lda.l $7EF2FF
    cmp.w #$E600
    bcs ArmyMatch_662B0D
    jml.l ArmyMatch_Call_580EAB
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.l $0003D6
    sec
    sbc.w #$F301
    asl a
    tax
    lda.l $665E00,x
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$0009
Path_662B03:
    dex
    bne Path_662B03
    nop
    nop
    jml.l ArmyMatch_Call_C30FAD

; ArmyMatch   $662B0D..$662B10
.ORG $2B0D
ArmyMatch_662B0D:
    jml.l ArmyMatch_Call_5800E1

; ArmyMatch   $662B13..$662B16
.ORG $2B13
ArmyMatch_662B13:
    jml.l ArmyMatch_Call_582419

; ArmyMatch   $662B1D..$662B3B
.ORG $2B1D
ArmyMatch_662B1D:
    bit.w #$0000
    bra Path_662B22
Path_662B22:
    nop
    bra Path_662B28
    nop
    nop
    nop
Path_662B28:
    lda.l $0003D6
    asl a
    tax
    lda.l $6634FE,x
    bne Path_662B38
    jml.l ArmyMatch_Call_68B600
Path_662B38:
    jml.l ArmyMatch_Call_5823DE

; ArmyMatch   $662B41..$662C11
.ORG $2B41
ArmyMatch_662B41:
    lda.l $0003D6
    cmp.w #$009B
    bcc Path_662B9C
    beq Path_662B74
    lda.w $0085
    and.w #$00FF
    asl a
    tax
    lda.l $663950,x
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$0005
Path_662B65:
    dex
    bne Path_662B65
    nop
    nop
    bit.w #$0000
    bit.w #$0000
    jml.l ArmyMatch_Call_C30FAD
Path_662B74:
    lda.w $0085
    and.w #$00FF
    asl a
    tax
    lda.l $663930,x
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$0005
Path_662B8D:
    dex
    bne Path_662B8D
    bra Path_662B92
Path_662B92:
    bit.w #$0000
    bit.w #$0000
    jml.l ArmyMatch_Call_C30FAD
Path_662B9C:
    cmp.w #$009A
    beq Path_662BC1
    lda.w #$0630
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$0007
Path_662BB1:
    dex
    bne Path_662BB1
    bra Path_662BB6
Path_662BB6:
    bra Path_662BB8
Path_662BB8:
    bra Path_662BBA
Path_662BBA:
    bit.w #$0000
    jml.l ArmyMatch_Call_C30FAD
Path_662BC1:
    lda.l $00033C
    and.w #$00FF
    beq Path_662BE8
    lda.w #$0630
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$0005
Path_662BDA:
    dex
    bne Path_662BDA
    bra Path_662BDF
Path_662BDF:
    bra Path_662BE1
Path_662BE1:
    bit.w #$0000
    jml.l ArmyMatch_Call_C30FAD
Path_662BE8:
    lda.w #$0660
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$0005
Path_662BF8:
    dex
    bne Path_662BF8
    nop
    bit.w #$0000
    bit.w #$0000
    jml.l ArmyMatch_Call_C30FAD
    lda.l $0003D6
    sbc.w #$B228
    cmp.w #$0007
    bcc 14 ; to $662C20

; ArmyMatch   $662C12..$662C17
.ORG $2C12
ArmyMatch_662C12:
    bra Path_662C14
Path_662C14:
    jml.l ArmyMatch_Call_68B600

; ArmyMatch   $662C25..$662C47
.ORG $2C25
ArmyMatch_662C25:
    jml.l ArmyMatch_Call_588083
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$2D00
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$000E
Path_662C41:
    dex
    bne Path_662C41
    jml.l ArmyMatch_Call_C30FAD
