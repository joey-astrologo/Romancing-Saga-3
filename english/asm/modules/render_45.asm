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
.DEFINE spell_list_Call_452FEE_local $2FEE
.DEFINE creation_labels_Call_45F96C_local $F96C
.DEFINE camp_supplies_Call_45001D $45001D
.DEFINE camp_supplies_Call_451100 $451100
.DEFINE spell_list_Call_EBF300 $EBF300

; camp_supplies   $4515A0..$4515AF
.ORG $15A0
camp_supplies_4515A0:
    lda.w $D51B
    cmp.w #$0853
    bne Path_4515AC
    jml.l camp_supplies_Call_45001D
Path_4515AC:
    jml.l camp_supplies_Call_451100

; spell_list   $452993..$45299C
.ORG $2993
spell_list_452993:
    jsl.l spell_list_Call_EBF300
    bcc Path_45299A
    rts
Path_45299A:
    jmp.w spell_list_Call_452FEE_local

; creation_labels   $452A12..$452A1F
.ORG $2A12
creation_labels_452A12:
    php
    phx
    ldx.w #$00C3
Path_452A17:
    dex
    bne Path_452A17
    ldx.w #$1B20
    jmp.w creation_labels_Call_45F96C_local
