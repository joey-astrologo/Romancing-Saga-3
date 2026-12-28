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
.DEFINE vale_skills_Call_EBFF98_local $FF98
.DEFINE menu_leonid_Call_65A100 $65A100

; vale_skills   $EB0774..$EB0776
.ORG $0774
vale_skills_EB0774:
    jmp.w vale_skills_Call_EBFF98_local

; tech_list   $EBF30E..$EBF310
.ORG $F30E
tech_list_EBF30E:
    jmp.w tech_more_EBF452

; menu_leonid   $EBF318..$EBF31C
.ORG $F318
menu_leonid_EBF318:
    jml.l menu_leonid_Call_65A100
    nop

; tech_more   $EBF452..$EBF454
.ORG $F452
tech_more_EBF452:
    jmp.w tech_next_EBF48D

; tech_next   $EBF48D..$EBF48F
.ORG $F48D
tech_next_EBF48D:
    jmp.w vale_skills_EB0774
