; Receive FA:5E5A CPX #$34cc, carry set. Only $34cc..$3615 reach this
; point. Exact equality preserves the existing Feint route. Keep the
; untaken branch in this bank so that unrelated actions keep their clocks.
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
.ORG $6c80
    beq Feint
    cpx.w #$358a
    beq Check
    plp
    jml $feaada
Feint:
    jml $ed5e7d
Check:
    rep #$30
    pha
    lda.b $ac
    and.w #$00ff
    cmp.w #$00fd
    bne Native
    lda.b $7e
    cmp.w #$0105
    bne Native
    lda.b $9e
    cmp.w #$15a6
    beq Second
    cmp.w #$15b5
    bne Native
    bra Both
Second:
    ; Match the time of the third enemy check.
    nop
    nop
    nop
    nop
Both:
    lda.b $80
    cmp.w #6
    beq Draw
Native:
    pla
    plp
    jml $feaada
Draw:
    pla
    plp
.IFDEF EARLY
    ; Putting the wait here lets the first blank interrupt occur before
    ; the extra graphics call. This preserves the original stack depth.
    nop
    nop
    ldx.w #1533
EarlyWait:
    dex
    bne EarlyWait
.ENDIF
    ; Skip only the leading one-byte glyph. Return the original cursor,
    ; glyph count and source before overlaying both English rows.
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
    ldx.w #$6d20
    ldy.w #$8430
    lda.w #191
    .db $54,$7e,$5e
    ldy.w #$8630
    lda.w #191
    .db $54,$7e,$5e
.IFNDEF EARLY
    ; Two NOPs in this bank take four clocks more than LDX immediate.
    ; The faster version moves the clear in the item 6 Snes9x replay.
    nop
    nop
    ldx.w #1533
Wait:
    dex
    bne Wait
.ENDIF
    plb
    ply
    plx
    pla
    plp
    rtl
