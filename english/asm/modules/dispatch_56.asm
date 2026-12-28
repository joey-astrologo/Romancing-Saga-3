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
.DEFINE ArmyDispatch_Call_5602FA $5602FA
.DEFINE ArmyDispatch_Call_5612A4 $5612A4
.DEFINE ArmyDispatch_Call_56132C $56132C
.DEFINE ArmyDispatch_Call_56151E $56151E
.DEFINE ArmyDispatch_Call_562610 $562610
.DEFINE ArmyDispatch_Call_562654 $562654
.DEFINE ArmyDispatch_Call_56561E $56561E
.DEFINE ArmyDispatch_Call_565748 $565748
.DEFINE ArmyDispatch_Call_567470 $567470
.DEFINE ArmyDispatch_Call_580C2F $580C2F
.DEFINE ArmyDispatch_Call_68BC00 $68BC00
.DEFINE ArmyDispatch_Call_68D00D $68D00D
.DEFINE ArmyDispatch_Call_695400 $695400
.DEFINE ArmyDispatch_Call_C30FAD $C30FAD

; ArmyDispatch   $56151E..$56158B
.ORG $151E
ArmyDispatch_56151E:
    lda.l $0003D6
    sbc.w #$55FF
    asl a
    tax
    lda.l $681700,x
    bne Path_56153E
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    jml.l ArmyDispatch_Call_695400
Path_56153E:
    tay
    lda.w $C95B
    cmp.w #$C2D1
    beq ArmyDispatch_5615A2
    cmp.w #$C2E6
    beq Path_5615A6
    cmp.w #$D7F9
    beq Path_5615AA
    cmp.w #$C6ED
    bcc Path_56155D
    cmp.w #$C7C6
    bcc Path_561588
    bra Path_561561
Path_56155D:
    nop
    nop
    nop
    nop
Path_561561:
    tya
    bit.w #$4000
    beq Path_561575
    sty.b $0C
    lda.w #$6800
    sta.b $08
    stz.b $07
    nop
    jml.l ArmyDispatch_Call_C30FAD
Path_561575:
    sty.b $0C
    lda.w #$6800
    sta.b $08
    stz.b $07
    bit.w #$0000
    bra Path_561583
Path_561583:
    nop
    jml.l ArmyDispatch_Call_C30FAD
Path_561588:
    jml.l ArmyDispatch_Call_567470

; ArmyBanner   $56158D..$5615A1
.ORG $158D
ArmyBanner_56158D:
    adc.w #$0885
    stz.b $07
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    jml.l ArmyDispatch_Call_C30FAD

; ArmyDispatch   $5615A2..$561606
.ORG $15A2
ArmyDispatch_5615A2:
    jml.l ArmyDispatch_Call_5602FA
Path_5615A6:
    jml.l ArmyDispatch_Call_56561E
Path_5615AA:
    jml.l ArmyDispatch_Call_565748
    adc.w #$006F
    cmp.w #$0007
    bcs Path_561603
    cmp.w #$0004
    bcs Path_5615FA
    lda.l $0003D6
    asl a
    tax
    lda.l $682D00,x
    beq Path_5615F6
    tay
    lda.l $0003ED
    bit.w #$0001
    beq Path_5615DD
    bit.w #$0000
    bra Path_5615D6
Path_5615D6:
    nop
    nop
    nop
    jml.l ArmyDispatch_Call_68D00D
Path_5615DD:
    lda.w $C95B
    cmp.w #$C935
    beq Path_5615EE
    cmp.w #$D4B4
    beq Path_5615F2
    jml.l ArmyDispatch_Call_5612A4
Path_5615EE:
    jml.l ArmyDispatch_Call_562610
Path_5615F2:
    jml.l ArmyDispatch_Call_562654
Path_5615F6:
    jml.l ArmyDispatch_Call_56132C
Path_5615FA:
    cmp.w #$0007
    bcs Path_5615FF
Path_5615FF:
    jml.l ArmyDispatch_Call_56151E
Path_561603:
    jml.l ArmyDispatch_Call_580C2F

; ArmyDispatch   $561609..$561610
.ORG $1609
ArmyDispatch_561609:
    nop
    nop
    nop
    nop
    jml.l ArmyDispatch_Call_68BC00
