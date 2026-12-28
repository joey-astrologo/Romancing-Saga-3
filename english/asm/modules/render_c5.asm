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
.DEFINE spell_list_Call_C52FDF_local $2FDF
.DEFINE field_build_Call_C5D84E_local $D84E
.DEFINE field_build_Call_5C1600 $5C1600
.DEFINE spell_list_Call_EBF300 $EBF300

; spell_list   $C52945..$C5294E
.ORG $2945
spell_list_C52945:
    jsl.l spell_list_Call_EBF300
    bcc Path_C5294C
    rts
Path_C5294C:
    jmp.w spell_list_Call_C52FDF_local

; field_build   $C53B22..$C53B42
.ORG $3B22
field_build_C53B22:
    jsl.l field_build_Call_5C1600
    nop
    nop
    sty.b $75
    lda.b #$D7
    sta.b $77
    ldy.w #$4400
    sty.b $0A
    ldy.w #$FFFF
    sty.b $0E
    ldy.w #$0000
    sty.b $10
    nop
    nop
    nop
    jsr.w field_build_Call_C5D84E_local
