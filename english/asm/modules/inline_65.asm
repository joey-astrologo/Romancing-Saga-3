; English rendering and dispatch routines, grouped by original program bank.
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
.DEFINE saffron_menu_Call_65D180_local $D180

; saffron_menu   $65D000..$65D003
.ORG $D000
saffron_menu_65D000:
    phx
    ldx.w #$D800

; saffron_menu   $65D0C3..$65D0C5
.ORG $D0C3
saffron_menu_65D0C3:
    jsr.w saffron_menu_Call_65D180_local

; saffron_menu   $65D0D2..$65D0D4
.ORG $D0D2
saffron_menu_65D0D2:
    jmp.w saffron_menu_Call_65D180_local
