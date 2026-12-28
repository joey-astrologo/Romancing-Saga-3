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
.DEFINE hibiscus_Call_5D8074_local $8074
.DEFINE hibiscus_Call_5D8098_local $8098
.DEFINE laurel_clock_Call_5DFB80_local $FB80
.DEFINE thyme_castle_Call_5D7AE0 $5D7AE0
.DEFINE thyme_castle_Call_5D7AE3 $5D7AE3
.DEFINE thyme_castle_Call_6AA9C0 $6AA9C0
.DEFINE hibiscus_Call_6BD900 $6BD900

; hibiscus   $5D31F0..$5D3203
.ORG $31F0
hibiscus_5D31F0:
    cmp.w #$0913
    bne Path_5D31F9
    jml.l hibiscus_Call_6BD900
Path_5D31F9:
    txa
    bne Path_5D31FF
    jmp.w hibiscus_Call_5D8098_local
Path_5D31FF:
    sep #$20
    jmp.w hibiscus_Call_5D8074_local

; thyme_castle   $5D60E1..$5D60F1
.ORG $60E1
thyme_castle_5D60E1:
    jml.l thyme_castle_Call_5D7AE0
    bit.w #$5846
    beq Path_5D60EE
    jml.l thyme_castle_Call_5D7AE3
Path_5D60EE:
    jml.l thyme_castle_Call_6AA9C0

; laurel_clock   $5DF060..$5DF086
.ORG $F060
laurel_clock_5DF060:
    stz.b $0F
    jsr.w laurel_clock_Call_5DFB80_local
    php
    rep #$20
    lda.w $3FD6,y
    cmp.w #$2000
    bne Path_5DF085
    lda.w #$2250
    sta.w $3FD6,y
    lda.w #$2252
    sta.w $3FD8,y
    plp
    rtl
    ; After the new RTL, the unused high byte of Laurel's
    ; LDA #$2000 and the two stores from the previous Minutes.
    .DB $20
    sta.w $3FDA,y
    sta.w $3FDC,y
Path_5DF085:
    plp
    rtl
