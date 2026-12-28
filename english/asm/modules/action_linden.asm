; The four opening action panels. Inputs are the original FD name source
; in X, the original actor pointer, text position and width in direct page.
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
.IFNDEF Weave
    .DEFINE Weave $8C40
    .DEFINE WeaveBank $D8
.ENDIF
.BANK 0 SLOT 0
.ORG 0
; FA:5E20. Divide the two source ranges to keep the native path short.
    php
    cpx.w #$3616
    bcc Low
    beq Wide
    cpx.w #$3846
    beq Wide
    cpx.w #$3828
    beq Wide
    cpx.w #$37a6
    beq Wide
    cpx.w #$3788
    beq Willow
    cpx.w #$363e
    beq Willow
    cpx.w #$380a
    beq Willow
Old:
    plp
    jml $feaada
Wide:
    plp
    jml $ffe013
Willow:
    plp
    jml $f99f15
Low:
    cpx.w #$28b0
    beq Wide
    cpx.w #$34cc
    beq Match
    cpx.w #$3260
    beq Match
    cpx.w #$2860
    beq Match
    cpx.w #$2cd4
    bne Old
Match:
    jml $e37784
.ORG $0700
; E3:7784
Guard:
    rep #$30
    pha
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Reject
    lda.b $7e
    cmp.w #$0105
    bne Reject
    phx
    phy
    phb
    ldy.b $80
    lda.b $9e
    cpx.w #$34cc
    bne TryBite
    jml $d9e150
TryBite:
    cpx.w #$3260
    bne TryKnee
    jml $d9bfb0
TryKnee:
    cpx.w #$2860
    bne Shadow
    jml $ceffb0
Shadow:
    jml $f902a0
.ORG $0740
Fallback:
    plb
    ply
    plx
Reject:
    pla
    plp
    jml $feaada

.ORG $0100
; FA:57E0. The right-hand Shadow Weave anchor needs two more cells.
    rep #$20
    lda.b $aa
    cmp.w #$2cd4
    bne Original
    lda.b $9e
    cmp.w #$156a
    bne Original
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Original
    lda.b $7e
    cmp.w #$0105
    bne Original
    lda.b $80
    cmp.w #3
    bne Original
    lda.w #5
    rtl
Original:
    jml $ffe0cb
.ORG $0140
; FA:5820. Match the original draw time before returning to the game.
Wait:
    dex
    bne Wait
    plb
    ply
    plx
    pla
    plp
    rtl
.ORG $0200
; F902A0 Shadow Weave
    cmp.w #$156a
    bne Miss0
    cpy.w #3
    beq Draw0
Miss0:
    jml $e377c4
Draw0:
    ldx.w #$e540
    ldy.w #$8440
    lda.w #63
    .db $54,$7e,$e6
    ldx.w #$4fc0
    lda.w #63
    .db $54,$7e,$ea
    ldx.w #$ffd0
    lda.w #47
    .db $54,$7e,$d0
    ldx.w #$7b40
    ldy.w #$8640
    lda.w #63
    .db $54,$7e,$ea
    ldx.w #Weave
    lda.w #63
    .db $54,$7e,WeaveBank
    ldx.w #$71d0
    lda.w #47
    .db $54,$7e,$e2
    jml $e3d4f0
.ORG $0600
; E3:D4F0. Extend both horizontal borders and restore their corners.
    ldx.w #$2f70
    ldy.w #$82a0
    lda.w #79
    .db $54,$7e,$ef
    ldx.w #$4830
    ldy.w #$88a0
    lda.w #79
    .db $54,$7e,$ef
    ldx.w #6429
    jml $fa5820

.ORG $0300
; CEFFB0 Knee Split
    cmp.w #$153d
    bne Miss1
    cpy.w #4
    beq Draw1
Miss1:
    jml $e377c4
Draw1:
    ldx.w #$ffc0
    ldy.w #$8440
    lda.w #63
    .db $54,$7e,$dd
    ldx.w #$edd0
    lda.w #47
    .db $54,$7e,$d8
    ldx.w #$ffc0
    ldy.w #$8640
    lda.w #63
    .db $54,$7e,$e0
    ldx.w #$4750
    lda.w #47
    .db $54,$7e,$ef
    ldx.w #8235
    jml $fa5820

.ORG $0400
; D9BFB0 Bite
    cmp.w #$1597
    bne Miss2
    cpy.w #1
    beq Draw2
Miss2:
    jml $e377c4
Draw2:
    ldx.w #$6cb0
    ldy.w #$8440
    lda.w #79
    .db $54,$7e,$d9
    ldx.w #$fab0
    ldy.w #$8640
    lda.w #79
    .db $54,$7e,$e3
    ldx.w #$2f90
    ldy.w #$8260
    lda.w #47
    .db $54,$7e,$ef
    ldx.w #$4850
    ldy.w #$8860
    lda.w #47
    .db $54,$7e,$ef
    ldx.w #2221
    jml $fa5820

.ORG $0500
; D9E150 Feint
    cmp.w #$15a6
    bne Miss3
    cpy.w #5
    beq Draw3
Miss3:
    jml $e377c4
Draw3:
    ldx.w #$6580
    ldy.w #$8440
    lda.w #63
    .db $54,$7e,$ee
    ldx.w #$6780
    ldy.w #$8640
    lda.w #63
    .db $54,$7e,$ee
    ldx.w #10934
    jml $fa5820
