; English entry points, grouped by original program bank.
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
.DEFINE trade_firms_Entry_C401C7_near $01C7
.DEFINE trade_firms_Entry_C43AA8_near $3AA8
.DEFINE trade_money_Entry_C43BB7_near $3BB7
.DEFINE trade_money_Entry_C43BD0_near $3BD0
.DEFINE trade_money_Entry_C43BF0_near $3BF0
.DEFINE trade_panels_Entry_C43C00_near $3C00
.DEFINE trade_panels_Entry_C43C0D_near $3C0D
.DEFINE trade_panels_Entry_C43C25_near $3C25
.DEFINE trade_firms_Entry_C43C34_near $3C34
.DEFINE trade_results_Entry_C43CA0_near $3CA0
.DEFINE trade_results_Entry_C43CC2_near $3CC2
.DEFINE trade_results_Entry_C43CD0_near $3CD0
.DEFINE trade_results_Entry_C43CF0_near $3CF0
.DEFINE trade_setup_Entry_C44BDE_near $4BDE
.DEFINE trade_panels_Entry_C47B42_near $7B42
.DEFINE trade_panels_Entry_C4C2B5_near $C2B5
.DEFINE trade_results_Entry_C4C3F8_near $C3F8
.DEFINE trade_panels_Entry_C4C5A4_near $C5A4
.DEFINE teak_labels_Entry_6C1118 $6C1118
.DEFINE teak_labels_Entry_6C1126 $6C1126
.DEFINE trade_firms_Entry_6C1B00 $6C1B00
.DEFINE trade_firms_Entry_6C2000 $6C2000
.DEFINE trade_firms_Entry_6C20A0 $6C20A0
.DEFINE trade_panels_Entry_6C3F00 $6C3F00
.DEFINE trade_panels_Entry_6C3F50 $6C3F50
.DEFINE trade_panels_Entry_6C3F68 $6C3F68
.DEFINE trade_money_Entry_6C7000 $6C7000
.DEFINE trade_money_Entry_6C7010 $6C7010
.DEFINE trade_panels_Entry_6C8FC0 $6C8FC0
.DEFINE teak_president_Entry_6CAB00 $6CAB00
.DEFINE teak_headings_Entry_6CB900 $6CB900
.DEFINE teak_headings_Entry_6CB940 $6CB940
.DEFINE trade_firms_Entry_6CBD00 $6CBD00

.ORG $22D3
Hook_trade_results_0422D3:
    jsr.w trade_results_Entry_C43CA0_near

.ORG $39FB
Hook_trade_firms_0439FB:
    jml.l trade_firms_Entry_6C1B00

.ORG $3AA8
Hook_trade_firms_043AA8:
    jml.l trade_firms_Entry_6C2000

.ORG $3C9A
Hook_trade_money_043C9A:
    jml.l trade_money_Entry_6C7000
    nop

.ORG $47B4
Hook_trade_money_0447B4:
    jsr.w trade_money_Entry_C43BF0_near
    bra 13 ; to C447C6
    nop
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $4865
Hook_trade_money_044865:
    jsr.w trade_money_Entry_C43BB7_near
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $4883
Hook_trade_results_044883:
    jsr.w trade_results_Entry_C43CF0_near
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $48C2
Hook_trade_panels_0448C2:
    lda.w $AAF8
    jsr.w trade_panels_Entry_C43C25_near
    nop

.ORG $48F0
Hook_trade_results_0448F0:
    lda.w $AAF8
    jsr.w trade_panels_Entry_C43C25_near
    nop

.ORG $49A6
Hook_trade_money_0449A6:
    jsr.w trade_money_Entry_C43BD0_near
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $49C7
Hook_trade_panels_0449C7:
    lda.w $AA9D
    jsr.w trade_panels_Entry_C43C25_near
    nop

.ORG $4C25
Hook_trade_money_044C25:
    jsr.w trade_money_Entry_C43BD0_near
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $4CBC
Hook_trade_panels_044CBC:
    jml.l trade_panels_Entry_6C3F68
    nop
    nop

.ORG $7352
Hook_trade_money_047352:
    ldy.w #$0000
    bra 25 ; to C47370

.ORG $73CB
Hook_trade_money_0473CB:
    jml.l trade_money_Entry_6C7010

.ORG $7751
Hook_trade_results_047751:
    jsr.w trade_results_Entry_C43CC2_near

.ORG $7771
Hook_trade_results_047771:
    pla
    jsr.w trade_results_Entry_C43CD0_near
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $7B42
Hook_trade_firms_047B42:
    jml.l trade_firms_Entry_6CBD00

.ORG $7C28
Hook_trade_firms_047C28:
    jml.l trade_firms_Entry_6C20A0

.ORG $7D90
Hook_teak_headings_047D90:
    jml.l teak_headings_Entry_6CB900

.ORG $7DE0
Hook_trade_firms_047DE0:
    lda.w #$0036
    jsr.w trade_firms_Entry_C43AA8_near
    lda.w $F54E
    ldx.w #$0000
    txy
    jsr.w trade_firms_Entry_C401C7_near
    lda.w #$0002
    ldx.w #$0A00
    jsr.w trade_firms_Entry_C43C34_near

.ORG $7E7D
Hook_trade_panels_047E7D:
    lda.b #$18
    sta.b $D9
    lda.b #$84
    sta.b $DA

.ORG $8272
Hook_trade_panels_048272:
    jsr.w trade_panels_Entry_C43C00_near

.ORG $8878
Hook_trade_panels_048878:
    lda.b #$0D
    sta.b $D9

.ORG $902E
Hook_trade_panels_04902E:
    lda.b #$0E
    sta.b $D9
    lda.b #$86
    sta.b $DA

.ORG $93B0
Hook_trade_panels_0493B0:
    jsr.w trade_panels_Entry_C43C0D_near

.ORG $9480
Hook_trade_panels_049480:
    lda.b #$18
    sta.b $D9
    lda.b #$84
    sta.b $DA

.ORG $97AC
Hook_trade_panels_0497AC:
    jml.l trade_panels_Entry_6C3F50
    nop
    nop
    nop
    nop
    nop

.ORG $97E5
Hook_trade_panels_0497E5:
    ldx.w #$0006

.ORG $991C
Hook_trade_panels_04991C:
    jml.l trade_panels_Entry_6C3F00
    nop

.ORG $99AF
Hook_trade_panels_0499AF:
    jsr.w trade_panels_Entry_C47B42_near
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $99D8
Hook_trade_panels_0499D8:
    jsr.w trade_panels_Entry_C4C5A4_near
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $A591
Hook_trade_money_04A591:
    jsr.w trade_panels_Entry_C43C00_near

.ORG $A6EB
Hook_trade_setup_04A6EB:
    lda.w #$0031
    jsr.w trade_firms_Entry_C43AA8_near

.ORG $A6F1
Hook_trade_firms_04A6F1:
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $ACF3
Hook_trade_setup_04ACF3:
    jsr.w trade_panels_Entry_C43C00_near

.ORG $ADF1
Hook_trade_setup_04ADF1:
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $AE65
Hook_trade_setup_04AE65:
    lda.w #$0031
    jsr.w trade_firms_Entry_C43AA8_near

.ORG $AE6B
Hook_trade_setup_04AE6B:
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $AEB8
Hook_trade_setup_04AEB8:
    jsr.w trade_panels_Entry_C47B42_near
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $B921
Hook_trade_panels_04B921:
    jsr.w trade_panels_Entry_C4C2B5_near
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $BAA2
Hook_trade_panels_04BAA2:
    jsr.w trade_panels_Entry_C4C2B5_near
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $BC88
Hook_trade_setup_04BC88:
    jsr.w trade_setup_Entry_C44BDE_near

.ORG $C0E0
Hook_teak_labels_04C0E0:
    jml.l teak_labels_Entry_6C1118

.ORG $C2B5
Hook_trade_panels_04C2B5:
    jml.l trade_panels_Entry_6C8FC0
    nop
    nop

.ORG $C2C9
Hook_teak_president_04C2C9:
    jml.l teak_president_Entry_6CAB00

.ORG $C2D8
Hook_teak_labels_04C2D8:
    jml.l teak_labels_Entry_6C1126

.ORG $C30F
Hook_trade_firms_04C30F:
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $C3C5
Hook_teak_headings_04C3C5:
    jml.l teak_headings_Entry_6CB940

.ORG $C416
Hook_trade_firms_04C416:
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $C5A4
Hook_trade_money_04C5A4:
    lda.w #$0036
    jsr.w trade_firms_Entry_C43AA8_near
    lda.w $F54E
    ldx.w #$0000
    txy
    jsr.w trade_firms_Entry_C401C7_near
    lda.w #$0002
    ldx.w #$0A00
    jsr.w trade_firms_Entry_C43C34_near

.ORG $C5FD
Hook_trade_results_04C5FD:
    nop
    nop
    nop
    nop
    nop
    nop

.ORG $C637
Hook_trade_results_04C637:
    lda.w #$07AE
    sta.b $BF

.ORG $C692
Hook_trade_results_04C692:
    jsr.w trade_results_Entry_C4C3F8_near

.ORG $C6C7
Hook_trade_results_04C6C7:
    jmp.w trade_panels_Entry_C47B42_near
    nop
    nop
    nop
