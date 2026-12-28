; The normal opening and party-panel entry are unchanged. On a switch,
; use the permanent English stat tiles left in VRAM by Atlas. Parties with
; any unsupported title must stay on the Atlas path for the whole cycle.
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
.ORG $2e70
Switch:
    php
    jsl $e3fa00
    bcs Done
    plp
    jmp $2e45
Done:
    plp
    rts
.ORG $2e7f
Return:
    rtl

.ORG $fa00
CheckParty:
    php
    phx
    phy
    rep #$20
    lda.l $7ef319
    and.w #$00ff
    beq Native
    cmp.w #7
    bcs Native
    tay
    ldx.w #0
Actor:
    lda.l $7ef002,x
    and.w #$00ff
    cmp.w #28
    bcs Native
    txa
    clc
    adc.w #128
    tax
    dey
    bne Actor
    ply
    plx
    plp
    jmp $f460
Native:
    ply
    plx
    plp
    clc
    rtl
