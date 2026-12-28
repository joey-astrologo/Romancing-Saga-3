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
.DEFINE camp_alder_Call_6BF452_local $F452
.DEFINE hibiscus_gates_Call_6B0900 $6B0900
.DEFINE hibiscus_shadow_Call_6B0A30 $6B0A30

; hibiscus_gates   $6B083B..$6B083E
.ORG $083B
hibiscus_gates_6B083B:
    jml.l hibiscus_gates_Call_6B0900

; hibiscus_shadow   $6B0967..$6B096A
.ORG $0967
hibiscus_shadow_6B0967:
    jml.l hibiscus_shadow_Call_6B0A30

; camp_alder   $6BF300..$6BF31C
.ORG $F300
camp_alder_6BF300:
    php
    phx
    phy
    phb
    lda.b $77
    cmp.b #$FD
    bne 51 ; to $6BF33D
    rep #$20
    lda.b $75
    jmp.w camp_alder_Call_6BF452_local
    bcc 42 ; to $6BF33D
    cmp.w #$3008
    bcc 15 ; to $6BF327
    cmp.w #$6C99
    bcc 32 ; to $6BF33D
