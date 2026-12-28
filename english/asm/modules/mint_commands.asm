; Use the five-cell bow list without altering width measurement.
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
.ORG $a540
; EA has already compared the command pointer to Shadow Weave.
Bow:
    beq Shadow
    cmp.w #$2cde
    beq Volley
    ; Both spell pointers have bit 2 clear. Check them separately. The other
    ; pointers are already above $2CD4, so skip the item test in FF.
    bit.w #$0004
    beq Spells
    .db $f0,$00
    jml $ffe170
Spells:
    cmp.w #$2fb8
    beq Magic
    cmp.w #$2f40
    beq Magic
    jml $ffe146
Magic:
    jml $5bde00
Shadow:
    lda.b $80
    cmp.w #5
    beq Weave
    ; Preserve the original time through the four-cell draw. This
    ; pointer cannot be the item at $02c0 checked by FF:E146.
    jml $ffe16e
Weave:
    phx
    ldx.w #$98a0
    bra Row
Volley:
    phx
    ldx.w #$97c0
    lda.b $00
    and.w #255
    beq Reopen
Row:
    lda.b $2a
    and.w #255
    cmp.w #1
    beq Ready
Second:
    txa
    clc
    adc.w #16
    tax
    ; The initial menu and the redraw have different entry times.
    lda.b $00
    and.w #255
    beq Redraw
Ready:
    jmp $9044
.ORG $a5c5
Redraw:
    cpx.w #$97d0
    bne Lower
    ldx.w #$9790
    .REPT 4
        .db $80,$00
    .ENDR
    bra Ready
Lower:
    ; Finish both transfers before the interrupt, then use the
    ; remainder of the draw interval before restoring X and P.
    ldx.w #$9990
    .REPT 6
        .db $80,$00
    .ENDR
    jmp $a644
.ORG $a59b
Reopen:
    lda.b $2a
    and.w #255
    cmp.w #1
    beq First
    nop
    nop
    nop
    jmp Second
.ORG $a5ed
First:
    ldx.w #$9780
    nop
    nop
    nop
    jmp $a644
.ORG $a5ac
Cancel:
    lda.b $80
    cmp.w #5
    bne Other
    lda.b $aa
    cmp.w #$2cd4
    beq Weave
    cmp.w #$2cde
    beq Volley
Other:
    lda.b $aa
    jmp $a440
