; Slot data is a copy of the selected file, independent of the active party.
; The stock call at C5:CE33 passes A16 and X/Y16.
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
.ORG $fa90
Slot:
    lda.w $43de
    and.w #$00ff
    jmp $2a30

; The shared reader uses X relative to D6:A400.
.ORG $faa0
Load:
    php
    phx
    ldx.w #$1500
    jmp $f96c
.ORG $fab0
Confirm:
    php
    phx
    ldx.w #$1538
    jmp $f96c
.ORG $fac0
Saved:
    php
    phx
    ldx.w #$155a
    jmp $f96c
.ORG $fad0
Palace:
    php
    phx
    ldx.b $75
    cpx.w #$1ffa
    bne Other
    ldx.w #$156c
    jmp $f96c
Other:
    plx
    plp
    jmp $de2d
.ORG $fae8
Save:
    jsr Draw
    jmp $ff70
Draw:
    php
    phx
    ldx.w #$151c
    jmp $f96c

.ORG $ff70
    php
    phy
    ldy.w #$5c00
    sty.b $0a
    ldy.w #0
    sty.b $10
    lda.b #4
    sta.b $06
    lda.b #2
    sta.b $08
    lda.b #3
    sta.b $0c
    ldy.w #$03a0
    sty.b $0e
    jsr $d84e
    lda.b #16
    sta.b $06
    lda.b #7
    sta.b $08
    ldy.w #$03ac
    sty.b $0e
    jsr $d84e
    ply
    plp
    rts
