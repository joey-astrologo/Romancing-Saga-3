; The entering dispatch saved P and loaded the source bank into 8-bit A.
; Keep the original source and coordinates on the native path.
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
.IFDEF CROSS
.ORG $a100
    cpx.w #$3c92
.ELSE
.ORG $a000
    cpx.w #$3350
.ENDIF
    bne Original
    cmp.b #$fd
    beq Check
Original:
    plp
    jml $feaada
Check:
    rep #$30
    pha
.IFDEF SNOW
    lda.b $9e
    cmp.w #$1597
    bne OtherActor
.ENDIF
    lda.b $7e
    cmp.w #$0105
    bne Reject
    lda.b $80
.IFDEF CROSS
    cmp.w #8
.ELSE
    cmp.w #4
.ENDIF
    bne Reject
.IFNDEF SNOW
    lda.b $9e
.IFDEF CROSS
    cmp.w #$1588
.ELSE
    cmp.w #$1597
.ENDIF
    bne Reject
.ENDIF
    pla
    plp
.IFDEF CROSS
    ; These three lead-in instructions and the loop are calibrated
    ; together against two interrupts in Monika's actual encounter.
    nop
    nop
    ldx.w #1352
    ldx.w #1350
.ELSE
.IFDEF CLOVE
    nop
    nop
    ldx.w #1674
    ldx.w #1674
    ldx.w #1671
.ELSE
    ; Three immediate loads keep both Peck timings after the transfer.
    ldx.w #1674
    ldx.w #1674
    ldx.w #1674
.ENDIF
.ENDIF
Wait:
    dex
    bne Wait
    inc.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    php
    inc.b $64
    dec.b $aa
    dec.b $7e
    dec.b $7e
    ldx.b $aa
    rep #$30
    pha
    phx
    phy
    phb
.IFDEF CROSS
    ldx.w #$a320
    ldy.w #$8430
    lda.w #255
.ELSE
    ldx.w #$a200
    ldy.w #$8430
    lda.w #143
.ENDIF
    .db $54,$7e,$5e
    ldy.w #$8630
.IFDEF CROSS
    lda.w #255
.ELSE
    lda.w #143
.ENDIF
    .db $54,$7e,$5e
    plb
    ply
    plx
    pla
    plp
    rtl
.IFDEF SNOW
OtherActor:
    ; Other actors use the original renderer. Restore the return clock
    ; without loading the two position words that the main path tests.
    nop
    nop
    nop
    bra Reject
.ENDIF
Reject:
    pla
    plp
    jml $feaada
