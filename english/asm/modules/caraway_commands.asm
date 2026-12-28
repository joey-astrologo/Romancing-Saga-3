; Underlay entry with P and the full accumulator already stacked.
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
.ORG $9000
    ; The slow path at 5B:F4E5 used to restore P/A and immediately
    ; stack them again. Use those clocks to recognize three commands.
    lda.b $aa
    cmp.w #$04a0
    beq Bow
    cmp.w #$2ce8
    beq Id
    cmp.w #$2cd4
    beq Shadow
    nop
    nop
    jml $ffe146
Bow:
    jmp BowDelay
.ORG $901d
Id:
    phx
    ldx.w #$9810
    bra Check
.ORG $9023
Shadow:
    phx
    ldx.w #$9870
    bra Check
.ORG $903b
Knee:
    ; Five 14-clock NOPs replace two 36-clock iterations. A two-clock
    ; shift here affects the next encounter on Sarah's snow route.
    .REPT 5
        nop
    .ENDR
    phx
    ldx.w #$9830
Check:
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Fallback
    lda.b $4b
    and.w #255
    cmp.l $6a0000,x
    bne Fallback
    lda.b $80
    cmp.l $6a0002,x
    bne Another
    lda.b $7e
    cmp.l $6a0004,x
    bne Exchange
    lda.b $2a
    and.w #255
    cmp.l $6a0006,x
    bne Fallback
    bra Render
Fallback:
    plx
    lda.b $aa
    jml $ffe146
Another:
    cpx.w #$9830
    bne Fallback
    ldx.w #$9840
    bra Check
Exchange:
    ; Thomas learns the two bow techniques in the other order.
    cpx.w #$9810
    beq IdBelow
    cpx.w #$9840
    beq Fourth
    cpx.w #$9870
    bne Fallback
    ; Match the phase of the first-row Shadow Weave reader after adding
    ; the alternate sword position. 40 + 140 replaces five loops.
    .REPT 10
        nop
    .ENDR
    ldx.w #$9880
    bra Check
Fourth:
    ldx.w #$9860
    bra Check
IdBelow:
    ldx.w #$9820
    bra Check
Render:
    phx
    lda.l $6a000e,x
    tax
Wait:
    dex
    bne Wait
    plx
    phx
    ; Skip one full Japanese glyph after measurement. Keep the rest
    ; at its ordinary origin, including the final scratch values.
    sep #$20
    inc.b $aa
    lda.l $6a0000,x
    cmp.b #8
    beq Wide
    cpx.w #$9870
    bcc Ready
Wide:
    inc.b $aa
Ready:
    inc.b $7e
    inc.b $7e
    jsl $feaada
    dec.b $7e
    dec.b $7e
    inc.b $64
    dec.b $aa
    plx
    cpx.w #$9800
    beq Undo
    cpx.w #$9870
    bcc Copy
Undo:
    dec.b $aa
Copy:
    rep #$30
    ; Preserve the return value and Y from the native lettering routine.
    pha
    phy
    phb
    lda.l $6a0008,x
    pha
    lda.l $6a000a,x
    tay
    phy
    lda.l $6a000c,x
    tax
    .db $a3,$03
    .db $54,$7e,$6a
    pla
    clc
    adc.w #512
    tay
    pla
    .db $54,$7e,$6a
    plb
    ply
    pla
    plx
    ; Drop the pre-draw saved A. The stock result is in A.
    sta.b 1,s
    pla
    plp
    ldx.b $aa
    rtl


.ORG $9140
; B after Defend or Flee restores the selected row through a separate
; call. Enter with the same stacked P and A as the command renderer.
Cancel:
    php
    rep #$20
    pha
    lda.b $aa
    cmp.w #$04a0
    beq CancelBow
    cmp.w #$2ce8
    beq CancelId
    cmp.w #$2cd4
    beq CancelShadow
    cmp.w #$2860
    beq CancelKnee
    pla
    plp
    jml $feaada
CancelBow:
    jmp Bow
CancelId:
    jmp Id
CancelShadow:
    jmp Shadow
CancelKnee:
    jmp Knee

; A weapon change ($0A) redraws the panel during command selection.
; Its entry phase differs from the initial draw ($08). The two extra
; NOPs cost 28 clocks, less six for the untaken branch.
.ORG $9180
BowDelay:
    lda.b $00
    and.w #255
    cmp.w #10
    bne Initial
    nop
    nop
Initial:
    .REPT 4
        nop
    .ENDR
    phx
    ldx.w #$9800
    jmp Check
