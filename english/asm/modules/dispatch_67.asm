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
.DEFINE Camp_Call_67A26C_local $A26C

; Camp   $67A298..$67A29C
.ORG $A298
Camp_67A298:
    bcc 5 ; to $67A29F
    jmp.w Camp_67A330

; Camp   $67A330..$67A344
.ORG $A330
Camp_67A330:
    beq 74 ; to $67A37C
    lsr a
    bcs Path_67A33B
Path_67A335:
    ldy.w #$0000
    jmp.w Camp_Call_67A26C_local
Path_67A33B:
    lda.w $F2FF
    cmp.w #$E600
    bcs Path_67A335
    bra 8 ; to $67A34D
