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
.DEFINE army_totals_Call_58104C $58104C
.DEFINE army_reports_Call_587527 $587527
.DEFINE army_totals_Call_58775C $58775C
.DEFINE army_totals_Call_661834 $661834
.DEFINE army_unit_Call_662300 $662300
.DEFINE army_totals_Call_662B41 $662B41
.DEFINE army_reports_Call_68B600 $68B600
.DEFINE army_castle_Call_68BC05 $68BC05
.DEFINE army_castle_Call_69A300 $69A300
.DEFINE army_totals_Call_C3084F $C3084F
.DEFINE army_reports_Call_C30FAD $C30FAD
.DEFINE army_castle_Call_C311CA $C311CA

; army_reports   $580081..$5800F0
.ORG $0081
army_reports_580081:
    cmp.w #$C214
    beq Path_580091
    cmp.w #$C238
    beq Path_5800BA
    nop
    nop
    jml.l army_reports_Call_68B600
Path_580091:
    lda.l $0003D6
    asl a
    tax
    lda.l $6634FE,x
    bne Path_5800A1
    jml.l army_reports_Call_68B600
Path_5800A1:
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$0010
Path_5800AE:
    dex
    bne Path_5800AE
    bra Path_5800B3
Path_5800B3:
    bit.w #$0000
    jml.l army_reports_Call_C30FAD
Path_5800BA:
    lda.l $0003D6
    asl a
    tax
    lda.l $6634FE,x
    bne Path_5800CA
    jml.l army_reports_Call_68B600
Path_5800CA:
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$000F
Path_5800D7:
    dex
    bne Path_5800D7
    nop
    nop
    nop
    jml.l army_reports_Call_C30FAD
    ldx.w #$001E
Path_5800E4:
    dex
    bne Path_5800E4
    bra Path_5800E9
Path_5800E9:
    bra Path_5800EB
Path_5800EB:
    bra Path_5800ED
Path_5800ED:
    jml.l army_reports_Call_587527

; army_castle   $580C2F..$580C97
.ORG $0C2F
army_castle_580C2F:
    cmp.w #$0076
    bne Path_580C41
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    jml.l army_castle_Call_68BC05
Path_580C41:
    ldx.w $C95B
    cpx.w #$D496
    beq Path_580C52
    nop
    nop
    nop
    nop
    sec
    jml.l army_castle_Call_69A300
Path_580C52:
    lda.l $0003D6
    asl a
    tax
    lda.l $579F4E,x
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
    ldx.w #$022A
Path_580C86:
    dex
    bne Path_580C86
    ldx.w #$0003
Path_580C8C:
    dex
    bne Path_580C8C
    nop
    nop
    nop
    sep #$20
    jml.l army_castle_Call_C311CA

; army_unit   $580EAB..$580EED
.ORG $0EAB
army_unit_580EAB:
    lda.w $C95B
    and.w #$00FF
    asl a
    tax
    lda.l $582D29,x
    sta.b $07
    lda.l $7EF000
    and.w #$00FF
    asl a
    adc.b $07
    tax
    lda.l $580000,x
    sta.b $07
    lda.l $0003DB
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b $07
    tay
    sty.b $0C
    lda.w #$5400
    sta.b $08
    stz.b $07
    bit.w #$0000
    bit.w #$0000
    bra Path_580EEA
Path_580EEA:
    jml.l army_reports_Call_C30FAD

; army_unit   $580FC2..$580FEC
.ORG $0FC2
army_unit_580FC2:
    txy
    lda.l $7FC95B
    and.w #$00FF
    asl a
    tax
    lda.b $07
    clc
    adc.w #$0380
    cmp.w #$0508
    bcs Path_580FDC
    bit.w #$0000
    bra Path_580FE1
Path_580FDC:
    lda.w #$0000
    bcc Path_580FE1
Path_580FE1:
    clc
    adc.l $580907,x
    tyx
    sta.b $0B,x
    jml.l army_unit_Call_662300

; army_totals   $5820EC..$582121
.ORG $20EC
army_totals_5820EC:
    cmp.w #$D700
    bcs Path_582113
    cmp.w #$C300
    bcc Path_58210F
    cmp.w #$C600
    bcs Path_582103
    bit.w #$0000
    nop
    jml.l army_totals_Call_662B41
Path_582103:
    lda.l $0003DB
    and.w #$00FF
    asl a
    tax
    jmp ($244B,x)
Path_58210F:
    jml.l army_totals_Call_58775C
Path_582113:
    bit.w #$0000
    bit.w #$0000
    bra Path_58211B
Path_58211B:
    nop
    nop
    nop
    jml.l army_totals_Call_662B41

; army_totals   $5822CA..$58231C
.ORG $22CA
army_totals_5822CA:
    cmp.w #$0100
    beq Path_5822EB
    tax
    lda.l $5833FA,x
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    bit.w #$0000
    bit.w #$0000
    bra Path_5822E6
Path_5822E6:
    nop
    jml.l army_reports_Call_C30FAD
Path_5822EB:
    lda.l $00033C
    beq Path_582307
    lda.w #$0650
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    bit.w #$0000
    nop
    nop
    jml.l army_reports_Call_C30FAD
Path_582307:
    lda.w #$0670
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    bit.w #$0000
    bra Path_582319
Path_582319:
    jml.l army_reports_Call_C30FAD

; army_totals   $5823DE..$5823F5
.ORG $23DE
army_totals_5823DE:
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$0011
Path_5823EB:
    dex
    bne Path_5823EB
    nop
    nop
    nop
    nop
    jml.l army_reports_Call_C30FAD

; army_totals   $582F29..$582FF4
.ORG $2F29
army_totals_582F29:
    lda.l $580006,x
    cmp.w #$5000
    bcc Path_582F44
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bra Path_582F3D
Path_582F3D:
    nop
    nop
    nop
    jml.l army_totals_Call_58104C
Path_582F44:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    nop
    nop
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
    lda.b #$58
    sta.w $0522,y
    sta.w $052B,y
    sta.w $0534,y
    sta.w $053D,y
    lda.l $00041E
    sta.b $DC
    lda.l $00041F
    sta.b $DE
    jml.l army_totals_Call_C3084F

; army_totals   $587527..$587575
.ORG $7527
army_totals_587527:
    phb
    pea.w $6B6B
    plb
    plb
    lda.l $0003DB
    and.w #$00FF
    asl a
    tax
    lda.l $7FC95B
    cmp.w #$C313
    bne Path_587555
    lda.w $2FEE,x
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    nop
    nop
    nop
    sta.b $07
    jml.l army_totals_Call_661834
Path_587555:
    cmp.w #$C417
    bne Path_587565
    lda.w $2FFA,x
    clc
    adc.w #$00C4
    bra Path_587563
Path_587563:
    bra Path_587570
Path_587565:
    lda.w $3000,x
    bit.w #$0000
    bit.w #$0000
    nop
    nop
Path_587570:
    sta.b $07
    jml.l army_totals_Call_661834

; army_totals   $5875C2..$587611
.ORG $75C2
army_totals_5875C2:
    lda.l $00033C
    lsr a
    lsr a
    lsr a
    and.w #$00FE
    tax
    lda.l $587576,x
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
    ldx.w #$0226
Path_5875FB:
    dex
    bne Path_5875FB
    ldx.w #$0003
Path_587601:
    dex
    bne Path_587601
    bra Path_587606
Path_587606:
    bit.w #$0000
    bit.w #$0000
    sep #$20
    jml.l army_castle_Call_C311CA

; army_totals   $587625..$5876A3
.ORG $7625
army_totals_587625:
    lda.l $0003D6
    asl a
    tax
    lda.l $6634FE,x
    bne Path_58764B
    lda.w #$0630
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$0011
Path_587641:
    dex
    bne Path_587641
    bit.w #$0000
    jml.l army_reports_Call_C30FAD
Path_58764B:
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$0011
Path_587658:
    dex
    bne Path_587658
    nop
    nop
    nop
    jml.l army_reports_Call_C30FAD
    lda.l $0003D6
    asl a
    tax
    lda.l $6634FE,x
    bne Path_587689
    lda.w #$0630
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$000F
Path_58767E:
    dex
    bne Path_58767E
    bra Path_587683
Path_587683:
    bra Path_587685
Path_587685:
    jml.l army_reports_Call_C30FAD
Path_587689:
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$000F
Path_587696:
    dex
    bne Path_587696
    nop
    bit.w #$0000
    bit.w #$0000
    jml.l army_reports_Call_C30FAD

; army_totals   $5876D0..$5877C5
.ORG $76D0
army_totals_5876D0:
    lda.l $00033C
    and.w #$000F
    asl a
    tax
    lda.l $582D03,x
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
    ldx.w #$0227
Path_587707:
    dex
    bne Path_587707
    ldx.w #$0003
Path_58770D:
    dex
    bne Path_58770D
    nop
    bit.w #$0000
    bit.w #$0000
    sep #$20
    jml.l army_castle_Call_C311CA
    lda.w #$3CD5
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
    ldx.w #$022B
Path_58774A:
    dex
    bne Path_58774A
    ldx.w #$0003
Path_587750:
    dex
    bne Path_587750
    nop
    nop
    nop
    sep #$20
    jml.l army_castle_Call_C311CA
    lda.l $00033C
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.b $07
    lda.l $0003DC
    and.w #$00FF
    asl a
    clc
    adc.b $07
    sta.b $07
    lda.l $0003DB
    and.w #$0001
    asl a
    clc
    adc.b $07
    tax
    lda.l $582642,x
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
    ldx.w #$0222
Path_5877AF:
    dex
    bne Path_5877AF
    ldx.w #$0002
Path_5877B5:
    dex
    bne Path_5877B5
    nop
    nop
    bit.w #$0000
    bit.w #$0000
    sep #$20
    jml.l army_castle_Call_C311CA

; army_reports   $587A5B..$587ABE
.ORG $7A5B
army_reports_587A5B:
    cmp.w #$C46F
    beq Path_587A7C
    lda.w $0085
    asl a
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    bit.w #$0000
    nop
    nop
    jml.l army_reports_Call_C30FAD
Path_587A7C:
    lda.l $57DB6C,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0222
Path_587AAA:
    dex
    bne Path_587AAA
    ldx.w #$0003
Path_587AB0:
    dex
    bne Path_587AB0
    bit.w #$0000
    bit.w #$0000
    sep #$20
    jml.l army_castle_Call_C311CA

; army_banner   $587AF3..$587BE7
.ORG $7AF3
army_banner_587AF3:
    cmp.w #$1B00
    bcc Path_587B21
    cmp.w #$3900
    bcc Path_587B4A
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
    bra Path_587B1A
Path_587B1A:
    bra Path_587B1C
Path_587B1C:
    nop
    jml.l army_reports_Call_C30FAD
Path_587B21:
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
    bit.w #$0000
    bra Path_587B44
Path_587B44:
    bra Path_587B46
Path_587B46:
    jml.l army_reports_Call_C30FAD
Path_587B4A:
    cmp.w #$3700
    bcs Path_587B8F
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
    ldx.w #$0224
Path_587B7B:
    dex
    bne Path_587B7B
    ldx.w #$0003
Path_587B81:
    dex
    bne Path_587B81
    nop
    nop
    bit.w #$0000
    sep #$20
    jml.l army_castle_Call_C311CA
Path_587B8F:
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
    ldx.w #$021C
Path_587BD1:
    dex
    bne Path_587BD1
    ldx.w #$0003
Path_587BD7:
    dex
    bne Path_587BD7
    bra Path_587BDC
Path_587BDC:
    bit.w #$0000
    bit.w #$0000
    sep #$20
    jml.l army_castle_Call_C311CA

; army_reports   $587C61..$587CCE
.ORG $7C61
army_reports_587C61:
    cmp.w #$C46F
    beq Path_587C8B
    lda.w $0085
    asl a
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    nop
    jml.l army_reports_Call_C30FAD
Path_587C8B:
    lda.l $57DB6C,x
    tax
    stx.b $07
    sep #$20
    lda.b #$7C
    sta.b $09
    lda.l $0003DC
    sta.b $1E
    lda.l $0003DE
    sta.b $1F
    lda.l $557E00,x
    sta.l $0003DC
    lda.l $557E01,x
    sta.l $0003DE
    rep #$20
    ldx.w #$0223
Path_587CB9:
    dex
    bne Path_587CB9
    ldx.w #$0003
Path_587CBF:
    dex
    bne Path_587CBF
    bra Path_587CC4
Path_587CC4:
    bra Path_587CC6
Path_587CC6:
    bit.w #$0000
    sep #$20
    jml.l army_castle_Call_C311CA

; army_totals   $588002..$5880C0
.ORG $8002
army_totals_588002:
    lda.l $0003D6
    asl a
    tax
    lda.l $6634FE,x
    bne Path_58802D
    lda.w #$0630
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$000D
Path_58801E:
    dex
    bne Path_58801E
    nop
    nop
    bit.w #$0000
    bit.w #$0000
    jml.l army_reports_Call_C30FAD
Path_58802D:
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$000F
Path_58803A:
    dex
    bne Path_58803A
    bra Path_58803F
Path_58803F:
    jml.l army_reports_Call_C30FAD
    lda.l $0003D6
    asl a
    tax
    lda.l $6634FE,x
    bne Path_588066
    lda.w #$0630
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$000E
Path_58805F:
    dex
    bne Path_58805F
    jml.l army_reports_Call_C30FAD
Path_588066:
    tay
    sty.b $0C
    lda.w #$6600
    sta.b $08
    stz.b $07
    ldx.w #$000C
Path_588073:
    dex
    bne Path_588073
    bra Path_588078
Path_588078:
    bra Path_58807A
Path_58807A:
    bra Path_58807C
Path_58807C:
    bit.w #$0000
    jml.l army_reports_Call_C30FAD
    lda.l $0003DB
    and.w #$00FF
    cmp.w #$0009
    bcc Path_588096
    sbc.w #$0009
    bra Path_588094
Path_588094:
    bra Path_58809D
Path_588096:
    bit.w #$0000
    bit.w #$0000
    nop
Path_58809D:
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
    ldx.w #$0008
Path_5880B2:
    dex
    bne Path_5880B2
    nop
    nop
    bit.w #$0000
    bit.w #$0000
    jml.l army_reports_Call_C30FAD

; army_totals   $588784..$58885F
.ORG $8784
army_totals_588784:
    lda.l $00033C
    and.w #$000F
    asl a
    tax
    lda.l $582CEF,x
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
    ldx.w #$0227
Path_5887BB:
    dex
    bne Path_5887BB
    ldx.w #$0003
Path_5887C1:
    dex
    bne Path_5887C1
    nop
    bit.w #$0000
    bit.w #$0000
    sep #$20
    jml.l army_castle_Call_C311CA
    lda.w #$3D35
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
    ldx.w #$022B
Path_5887FE:
    dex
    bne Path_5887FE
    ldx.w #$0003
Path_588804:
    dex
    bne Path_588804
    nop
    nop
    nop
    sep #$20
    jml.l army_castle_Call_C311CA
    lda.l $00033C
    lsr a
    lsr a
    lsr a
    and.w #$00FE
    tax
    lda.l $587576,x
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
    ldx.w #$0226
Path_588849:
    dex
    bne Path_588849
    ldx.w #$0003
Path_58884F:
    dex
    bne Path_58884F
    bra Path_588854
Path_588854:
    bit.w #$0000
    bit.w #$0000
    sep #$20
    jml.l army_castle_Call_C311CA

; army_totals   $5888A9..$5888F0
.ORG $88A9
army_totals_5888A9:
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
Path_5888DD:
    dex
    bne Path_5888DD
    ldx.w #$0003
Path_5888E3:
    dex
    bne Path_5888E3
    bra Path_5888E8
Path_5888E8:
    bit.w #$0000
    sep #$20
    jml.l army_castle_Call_C311CA
