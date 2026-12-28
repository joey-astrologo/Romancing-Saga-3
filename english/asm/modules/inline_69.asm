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
.DEFINE oregano_menu_phase_Call_69A400_local $A400
.DEFINE oregano_menu_edited_Call_69A440_local $A440
.DEFINE huang_Call_6911B1 $6911B1
.DEFINE oregano_menu_phase_Call_6B1400 $6B1400
.DEFINE oregano_menu_phase_Call_6BC000 $6BC000

; huang   $691018..$69101B
.ORG $1018
huang_691018:
    jml.l huang_Call_6911B1

; oregano_menu_edited   $69A383..$69A385
.ORG $A383
oregano_menu_edited_69A383:
    jmp.w oregano_menu_edited_Call_69A440_local

; oregano_menu_phase   $69BE22..$69BE25
.ORG $BE22
oregano_menu_phase_69BE22:
    jml.l oregano_menu_phase_Call_6BC000

; oregano_menu_phase   $69BE64..$69BE6A
.ORG $BE64
oregano_menu_phase_69BE64:
    jmp.w oregano_menu_phase_Call_69A400_local
    jml.l oregano_menu_phase_Call_6B1400
