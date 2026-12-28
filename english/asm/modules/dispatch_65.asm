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
.DEFINE ArmyDispatch_Call_5615AE $5615AE
.DEFINE ArmyDispatch_Call_5625C6 $5625C6
.DEFINE ArmyDispatch_Call_5822CA $5822CA
.DEFINE ArmyDispatch_Call_583519 $583519
.DEFINE ArmyDispatch_Call_587C00 $587C00
.DEFINE ArmyDispatch_Call_C30FAD $C30FAD

; ArmyDispatch   $651100..$65110C
.ORG $1100
ArmyDispatch_651100:
    sec
    sbc.w #$FDC2
    cmp.w #$0018
    bcc ArmyDispatch_651110
    jml.l ArmyDispatch_Call_5615AE

; ArmyDispatch   $651110..$6511C5
.ORG $1110
ArmyDispatch_651110:
    bra Path_651119
    lda.w #$0015
    nop
    nop
    nop
    nop
Path_651119:
    asl a
    tax
    lda.w #$6500
    sta.b $08
    lda.l $651200,x
    sta.b $07
    lda.l $0003D6
    and.w #$00FF
    asl a
    tay
    lda [$07],y
    bne Path_651150
    lda.w $0085
    asl a
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    ldx.w #$0009
Path_651149:
    dex
    bne Path_651149
    jml.l ArmyDispatch_Call_C30FAD
Path_651150:
    cmp.w #$B000
    bcs Path_6511BE
    cmp.w #$0100
    bcs Path_651188
    sta.b $07
    lda.l $7EF2FF
    cmp.w #$E600
    bcs Path_651184
    bcs Path_651167
Path_651167:
    lda.l $7EF000
    and.w #$00FF
    asl a
    adc.b $07
    tax
    lda.l $58340D,x
    tay
    sty.b $0C
    lda.w #$5400
    sta.b $08
    stz.b $07
    jml.l ArmyDispatch_Call_C30FAD
Path_651184:
    jml.l ArmyDispatch_Call_587C00
Path_651188:
    cmp.w #$1B00
    bcc Path_651196
    cmp.w #$3900
    bcs Path_65119B
    jml.l ArmyDispatch_Call_583519
Path_651196:
    cmp.w #$0130
    bcc Path_6511C2
Path_65119B:
    tay
    and.w #$000F
    clc
    adc.l $0003DE
    sta.l $0003DE
    tya
    and.w #$FFF0
    tay
    sty.b $0C
    lda.w #$7100
    sta.b $08
    stz.b $07
    bit.w #$0000
    nop
    jml.l ArmyDispatch_Call_C30FAD
Path_6511BE:
    jml.l ArmyDispatch_Call_5625C6
Path_6511C2:
    jml.l ArmyDispatch_Call_5822CA
