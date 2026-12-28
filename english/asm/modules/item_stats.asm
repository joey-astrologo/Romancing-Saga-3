; Rev 1 menu calls pass A8, X16, Y16. $75 points at the Japanese glyph list.
; Dispatch into the Menus preview's fixed-cell reader after its PHP, PHX, LDX.
; X is a byte index relative to the original shop table at D6:A400.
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
.ORG $2E00
Stats:
    php
    phx
    ldx.w #$0300
    jmp $f96c
Shield:
    php
    phx
    ldx.w #$0340
    jmp $f96c
Element:
    php
    phx
    rep #$20
    lda.b $75
    sec
    sbc.w #$fa67
    cmp.w #16
    bcs Native
    clc
    adc.w #$0348
    tax
    jmp $f96c
Native:
    plx
    plp
    jmp $de03
.ORG $2E2C
Ailment:
    php
    phx
    rep #$20
    lda.b $49
    and.w #$00ff
    cmp.w #8
    bcs Native
    asl
    asl
    asl
    clc
    adc.w #$0360
    tax
    jmp $f96c
