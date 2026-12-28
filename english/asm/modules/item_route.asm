; Called from the item-only branch at C2:065B.
; C2:CC3E calls C2:0607 with JSR, so its saved PC is CC40.
; Keep the original return address and native path for all other callers.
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
.ORG $6100
    ldx.w #$0280
    rep #$20
    lda $01,s
    cmp.w #$cc40
    beq Item
    sep #$20
    lda.b #8
    jml $c2067c
Item:
    pla
    sep #$20
    lda.b #8
; The builder appends the original native pointer calculation,
; inlining the multiply, then jumps to the item action prefix.
