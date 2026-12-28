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
.DEFINE weapon_skill_audit_Call_5B0000 $5B0000
.DEFINE menu_detail_digits_Call_5E0120 $5E0120
.DEFINE menu_detail_digits_Call_5E0150 $5E0150
.DEFINE help_packet_Call_5E5000 $5E5000

; weapon_skill_audit   $5A00CC..$5A00CF
.ORG $00CC
weapon_skill_audit_5A00CC:
    jml.l weapon_skill_audit_Call_5B0000

; help_packet   $5A40D0..$5A40D5
.ORG $40D0
help_packet_5A40D0:
    jml.l help_packet_Call_5E5000
    nop
    nop

; menu_detail_digits   $5AE057..$5AE060
.ORG $E057
menu_detail_digits_5AE057:
    jml.l menu_detail_digits_Call_5E0120
    nop
    nop
    nop
    nop
    nop
    nop

; menu_detail_digits   $5AE0A5..$5AE0AA
.ORG $E0A5
menu_detail_digits_5AE0A5:
    jsl.l menu_detail_digits_Call_5E0150
    nop
    nop
