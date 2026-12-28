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
.DEFINE ArmyDispatch_Call_580081 $580081
.DEFINE ArmyDispatch_Call_5810EB $5810EB
.DEFINE ArmyDispatch_Call_582419 $582419
.DEFINE ArmyBanner_Call_582F29 $582F29
.DEFINE ArmyBanner_Call_587527 $587527
.DEFINE ArmyDispatch_Call_587C10 $587C10
.DEFINE ArmyDispatch_Call_661834 $661834
.DEFINE ArmyDispatch_Call_68B600 $68B600
.DEFINE ArmyBanner_Call_C3084F $C3084F
.DEFINE ArmyDispatch_Call_C311CA $C311CA

; ArmyBanner   $581028..$58102B
.ORG $1028
ArmyBanner_581028:
    jml.l ArmyBanner_Call_582F29

; ArmyBanner   $58102E..$5810F8
.ORG $102E
ArmyBanner_58102E:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.l $580002,x
    sta.w $0000,y
    inc a
    sta.w $0002,y
    clc
    adc.w #$0010
    sta.w $0042,y
    dec a
    sta.w $0040,y
    tya
    sta.b $2C
    lda.l $58000A,x
    clc
    adc.b $2C
    dec a
    dec a
    tay
    lda.l $58000A,x
    lsr a
    dec a
    clc
    adc.l $580002,x
    sta.w $0000,y
    clc
    adc.w #$0010
    sta.w $0040,y
    ply
    lda.l $580004,x
    sta.w $051C,y
    sta.w $052E,y
    clc
    adc.w #$0080
    sta.w $0525,y
    sta.w $0537,y
    lda.l $580006,x
    sta.w $0520,y
    sta.w $0532,y
    lda.l $580008,x
    sta.w $0529,y
    sta.w $053B,y
    lda.l $58000A,x
    sta.w $0511,y
    sta.w $051A,y
    lda.l $58000C,x
    sta.w $0535,y
    sta.w $053E,y
    lda.l $58000E,x
    sta.w $0523,y
    sta.w $052C,y
    sep #$20
    lda.b #$54
    sta.w $0522,y
    sta.w $052B,y
    sta.w $0534,y
    sta.w $053D,y
    lda.l $00041E
    sta.b $DC
    lda.l $00041F
    sta.b $DE
    jml.l ArmyBanner_Call_C3084F
    ldx.w #$0011
Path_5810EE:
    dex
    bne Path_5810EE
    nop
    bit.w #$0000
    jml.l ArmyBanner_Call_587527

; ArmyDispatch   $582419..$58244C
.ORG $2419
ArmyDispatch_582419:
    phb
    pea.w $6B6B
    plb
    plb
    lda.l $0003DB
    and.w #$00FF
    asl a
    tax
    lda.l $7FC95B
    cmp.w #$C417
    bne Path_58243C
    lda.w $2FFA,x
    clc
    adc.w #$00C4
    bra Path_58243A
Path_58243A:
    bra Path_582447
Path_58243C:
    lda.w $3000,x
    bit.w #$0000
    bit.w #$0000
    nop
    nop
Path_582447:
    sta.b $07
    jml.l ArmyDispatch_Call_661834

; ArmyDispatch   $5834A1..$5834A9
.ORG $34A1
ArmyDispatch_5834A1:
    cmp.w #$CA4E
    beq Path_5834B1
    jml.l ArmyDispatch_Call_580081

; ArmyDispatch   $5834AD..$5834FB
.ORG $34AD
ArmyDispatch_5834AD:
    jml.l ArmyDispatch_Call_68B600
Path_5834B1:
    lda.l $0003D6
    asl a
    tax
    lda.l $57D507,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $580000,x
    sta.l $0003DC
    lda.l $580001,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0234
Path_5834E5:
    dex
    bne Path_5834E5
    ldx.w #$0002
Path_5834EB:
    dex
    bne Path_5834EB
    nop
    nop
    bit.w #$0000
    bit.w #$0000
    sep #$20
    jml.l ArmyDispatch_Call_C311CA

; ArmyDispatch   $583519..$58354A
.ORG $3519
ArmyDispatch_583519:
    cmp.w #$3700
    bcs Path_58355F
    asl a
    inc a
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $580000,x
    sta.l $0003DC
    lda.l $580001,x
    sta.l $0003DE
    rep #$20
    jml.l ArmyDispatch_Call_587C10

; ArmyDispatch   $58354D..$5835B5
.ORG $354D
ArmyDispatch_58354D:
    ldx.w #$0003
Path_583550:
    dex
    bne Path_583550
    bit.w #$0000
    bit.w #$0000
    sep #$20
    jml.l ArmyDispatch_Call_C311CA
Path_58355F:
    sbc.w #$3700
    asl a
    asl a
    asl a
    asl a
    sta.b $07
    lda.l $0003DB
    and.w #$0007
    asl a
    ora.b $07
    tax
    lda.l $580CAB,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $580000,x
    sta.l $0003DC
    lda.l $580001,x
    sta.l $0003DE
    rep #$20
    ldx.w #$021B
Path_5835A1:
    dex
    bne Path_5835A1
    ldx.w #$0003
Path_5835A7:
    dex
    bne Path_5835A7
    bra Path_5835AC
Path_5835AC:
    bra Path_5835AE
Path_5835AE:
    bra Path_5835B0
Path_5835B0:
    sep #$20
    jml.l ArmyDispatch_Call_C311CA

; ArmyDispatch   $587C00..$587C03
.ORG $7C00
ArmyDispatch_587C00:
    jml.l ArmyDispatch_Call_5810EB

; ArmyDispatch   $587C0A..$587C0D
.ORG $7C0A
ArmyDispatch_587C0A:
    jml.l ArmyDispatch_Call_582419

; ArmyDispatch   $587C10..$587C45
.ORG $7C10
ArmyDispatch_587C10:
    cpx.w #$4173
    bne Path_587C1F
    lda.b $1F
    clc
    adc.w #$0002
    sta.b $1F
    bra Path_587C2D
Path_587C1F:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bra Path_587C2D
Path_587C2D:
    ldx.w #$021D
Path_587C30:
    dex
    bne Path_587C30
    ldx.w #$0003
Path_587C36:
    dex
    bne Path_587C36
    bra Path_587C3B
Path_587C3B:
    bra Path_587C3D
Path_587C3D:
    bit.w #$0000
    sep #$20
    jml.l ArmyDispatch_Call_C311CA
