; 5E:6B80. Fast path for the two verified FD action records.
; The FA dispatch already pushed P. X holds the source and the caller
; uses 8-bit A, 16-bit indices and direct page $0900. Reject any other
; source, actor, origin or width before changing the native renderer.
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
.ORG $6b80
    cpx.w #$3792
    beq Here
    cpx.w #$3864
    beq Here
.IFDEF THIRD
    ; Untaken on every miss. Its two fetches restore the 16 master clocks
    ; of the older dispatch when Monika meets the FD:3C92 action.
    beq Here
.ENDIF
    jmp $6210
Here:
    rep #$30
    pha
    lda.b $7e
    cmp.w #$0105
    bne Native
    lda.b $ac
    and.w #$00ff
    cmp.w #$00fd
    bne Native
    lda.b $9e
    cpx.w #$3792
    bne Wind
    cmp.w #$1597
    bne Native
    lda.b $80
    cmp.w #6
    beq Draw
Native:
    pla
    plp
    jml $feaada
Wind:
    cpx.w #$3864
    bne Native
    cmp.w #$15a6
.IFDEF THIRD
    ; Each accepted actor uses 102 master clocks, including the first CMP.
    ; Remove 62 clocks from WaitWind to balance the original actor test.
    beq Second
    cmp.w #$15b5
    bne Native
    bra Third
Second:
    nop
    nop
    nop
    nop
Third:
.ELSE
    bne Native
.ENDIF
    lda.b $80
    cmp.w #7
    bne Native
Draw:
    pla
    plp
    ; Both sources start with a single-byte Japanese glyph. Position the
    ; remaining glyphs two 8px cells farther right before replacing all
    ; the text. That skips a glyph while leaving the original end position.
    inc.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    php
    ; Restore the native glyph count, source, origin, X and flags.
    inc.b $64
    dec.b $aa
    dec.b $7e
    dec.b $7e
    ldx.b $aa
    cpx.w #$3792
    bne WaitWind
    ; The three short branches are a calibrated delay. Keep them and the
    ; three LDXs below. The exact master-clock return is checked in Mesen.
    bra D1
D1:
    bra D2
D2:
    bra D3
D3:
    ldx.w #1238
Delay:
    dex
    bne Delay
    bra Return
WaitWind:
.IFNDEF THIRD
    ldx.w #1418
    ldx.w #1418
    nop
.ENDIF
    ldx.w #1418
Delay2:
    dex
    bne Delay2
Return:
    ldx.b $aa
    plp
    ; Reuse the guarded graphics copy after its native JSL.
    jmp $621a
