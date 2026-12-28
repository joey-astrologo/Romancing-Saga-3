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
; Replace 14 unused Equipment cells while the Events panel owns the screen.
.ORG $E300
Load:
    sta.b $06
    sep #$20
    phx
    ldx.w #$e600
    jsr Swap
    plx
    rtl

.ORG $E310
Restore:
    sta.b $a7
    sta.b $a8
    phx
    ldx.w #$ec00
    jsr Swap
    php
    rep #$20
    pha
    phy
    phb
    ldx.w #$3aac
    ldy.w #$3fde
    lda.w #65
    .db $54,$7e,$7e
    sep #$20
    lda.b #$ff
    sta.w $0000,y
    plb
    rep #$20
    ply
    pla
    plp
    plx
    rtl

Swap:
    php
    rep #$20
    pha
    phy
    phb
    ldy.w #$372c
    lda.w #$037f
    .db $54,$7e,$65
    lda.w #$0380
    sta.w $372a
    lda.w #$2190
    sta.w $3728
    plb
    ply
    pla
    plp
    rts

; $10 = $76 after the native two-digit formatter. Keep all six original
; 11-byte map records in the tail immediately following the 896-byte transfer.
.ORG $E360
Number:
    phx
    phy
    phb
    lda.b $67
    cmp.b #6
    beq Start
    ldy.w $3af0
    bra Copy
Start:
    ldy.w #$3aac
Copy:
    rep #$20
    ldx.w #$4049
    lda.w #10
    .db $54,$7e,$7e
    sty.w $3af0
    lda.w $404c
    cmp.w #$2000
    beq Units
    clc
    adc.w #$002c
    sta.w $404c
    inc a
    inc a
    sta.w $404e
Units:
    lda.w $4050
    clc
    adc.w #$0040
    sta.w $4050
    inc a
    inc a
    sta.w $4052
    sep #$20
    plb
    ply
    plx
    lda.w $4f04,x
    inx
    inx
    rtl
