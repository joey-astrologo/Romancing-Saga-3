; The two records live at $2FD1 and $2FD8. C5:2F22 matches source bank,
; pointer and cell count using offsets relative to the table at $2FA0.
; A hit leaves the D7 tile table offset in X, a miss takes the Field route.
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
.ORG $2FDF
SpellName:
    php
    phx
    ldx.w #$31
    jsr $2f22
    bcs RenderSpell
    plx
    plp
    jmp $2f00
SpellHelp:
    php
    phx
    ldx.w #$38
    jsr $2f22
    bcs RenderSpell
    plx
    plp
    jmp $2f10
RenderSpell:
    jmp $ffa3
