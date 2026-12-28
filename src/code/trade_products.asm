; Add EF:23AA by cluster and fold series seven and eight into nine.
.BANK 4 SLOT 0
.ORG $16C3
.SECTION "CombineTradeSeriesNine" FORCE
CombineTradeSeriesNine:
    lda.w #$0000
CombineTradeSeriesNineLoop03:
    pha
    tay
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w wTradeCluster,y
    and.w #$00FF
    asl a
    tay
    clc
    lda.l $EF23AA,x
    and.w #$00FF
    adc.w $4240,y
    bcc CombineTradeSeriesNineAt23
    lda.w #$FFFF
CombineTradeSeriesNineAt23:
    sta.w $4240,y
    pla
    inc a
    cmp.w #$001A
    bne CombineTradeSeriesNineLoop03
    ldy.w #$0000
CombineTradeSeriesNineLoop30:
    clc
    lda.w $41C0,y
    adc.w $4240,y
    bcc CombineTradeSeriesNineAt3C
    lda.w #$FFFF
CombineTradeSeriesNineAt3C:
    sta.w $4240,y
    clc
    lda.w $4200,y
    adc.w $4240,y
    bcc CombineTradeSeriesNineAt4B
    lda.w #$FFFF
CombineTradeSeriesNineAt4B:
    sta.w $4240,y
    iny
    iny
    cpy.w #$0040
    bne CombineTradeSeriesNineLoop30
    rts
CombineTradeSeriesNineEnd:
.ENDS

; Add EF:23AB by cluster and accumulate series twelve into eleven.
.BANK 4 SLOT 0
.ORG $1719
.SECTION "CombineTradeSeriesEleven" FORCE
CombineTradeSeriesEleven:
    lda.w #$0000
CombineTradeSeriesElevenLoop03:
    pha
    tay
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w wTradeCluster,y
    and.w #$00FF
    asl a
    tay
    clc
    lda.l $EF23AB,x
    and.w #$00FF
    adc.w $42C0,y
    bcc CombineTradeSeriesElevenAt23
    lda.w #$FFFF
CombineTradeSeriesElevenAt23:
    sta.w $42C0,y
    pla
    inc a
    cmp.w #$001A
    bne CombineTradeSeriesElevenLoop03
    ldy.w #$0000
CombineTradeSeriesElevenLoop30:
    clc
    lda.w $42C0,y
    adc.w $4300,y
    bcc CombineTradeSeriesElevenAt3C
    lda.w #$FFFF
CombineTradeSeriesElevenAt3C:
    sta.w $42C0,y
    iny
    iny
    cpy.w #$0040
    bne CombineTradeSeriesElevenLoop30
    rts
CombineTradeSeriesElevenEnd:
.ENDS

; Sum four preceding series into 37 with saturation after every add.
.BANK 4 SLOT 0
.ORG $1760
.SECTION "SumTradeSeriesThirtySeven" FORCE
SumTradeSeriesThirtySeven:
    ldy.w #$0000
SumTradeSeriesThirtySevenLoop03:
    clc
    lda.w $4940,y
    adc.w $4840,y
    bcc SumTradeSeriesThirtySevenAt10
    clc
    lda.w #$FFFF
SumTradeSeriesThirtySevenAt10:
    adc.w $4880,y
    bcc SumTradeSeriesThirtySevenAt19
    clc
    lda.w #$FFFF
SumTradeSeriesThirtySevenAt19:
    adc.w $48C0,y
    bcc SumTradeSeriesThirtySevenAt22
    clc
    lda.w #$FFFF
SumTradeSeriesThirtySevenAt22:
    adc.w $4900,y
    bcc SumTradeSeriesThirtySevenAt2B
    clc
    lda.w #$FFFF
SumTradeSeriesThirtySevenAt2B:
    sta.w $4940,y
    iny
    iny
    cpy.w #$0040
    bne SumTradeSeriesThirtySevenLoop03
    rts
SumTradeSeriesThirtySevenEnd:
.ENDS

; Weight series 18 by area record byte 1. Keep the next byte capped at FF.
.BANK 4 SLOT 0
.ORG $1796
.SECTION "ScaleTradeSeriesNineteen" FORCE
ScaleTradeSeriesNineteen:
    ldy.w #$0000
ScaleTradeSeriesNineteenLoop03:
    phy
    tya
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l romTradeAreas+$1,x
    and.w #$00FF
    tay
    plx
    phx
    lda.w wTradeCluster,x
    and.w #$00FF
    asl a
    tax
    lda.w $4680,x
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    pla
    pha
    asl a
    tay
    lda.b $01
    bit.w #$FF00
    beq ScaleTradeSeriesNineteenAt34
    lda.w #$00FF
ScaleTradeSeriesNineteenAt34:
    sta.w $46C0,y
    ply
    iny
    cpy.w #$001A
    bne ScaleTradeSeriesNineteenLoop03
    rts
ScaleTradeSeriesNineteenEnd:
.ENDS
