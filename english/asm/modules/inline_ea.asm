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
.DEFINE sundew_robin_Call_5B5348 $5B5348
.DEFINE ash_spells_Call_5B53E0 $5B53E0
.DEFINE yew_magic_Call_5B65A0 $5B65A0
.DEFINE yew_magic_Call_5BA3E8 $5BA3E8
.DEFINE sundew_robin_Call_5BDAA0 $5BDAA0
.DEFINE yew_magic_Call_5BDE00 $5BDE00
.DEFINE sundew_robin_Call_5EF8FB $5EF8FB
.DEFINE yew_magic_Call_6AA540 $6AA540
.DEFINE yew_magic_Call_D9E503 $D9E503
.DEFINE rowan_tables_Call_ED5B8C $ED5B8C
.DEFINE sorrel_targets_Call_ED6070 $ED6070
.DEFINE sundew_robin_Call_ED61B0 $ED61B0
.DEFINE sundew_robin_Call_FEB585 $FEB585

; yew_magic   $EA0F5D..$EA0F7F
.ORG $0F5D
yew_magic_EA0F5D:
    cmp.w #$2F72
    bne Path_EA0F77
    jml.l yew_magic_Call_5B65A0
    bcc Path_EA0F6C
    jml.l yew_magic_Call_5BA3E8
Path_EA0F6C:
    lda.b $AA
    cmp.w #$2CD4
    bcs Path_EA0F7B
    jml.l yew_magic_Call_D9E503
Path_EA0F77:
    jml.l yew_magic_Call_5BDE00
Path_EA0F7B:
    jml.l yew_magic_Call_6AA540
    nop

; ash_spells   $EA0F86..$EA0F8E
.ORG $0F86
ash_spells_EA0F86:
    bit.w #$D031
    bne Path_EA0FC5
    jml.l ash_spells_Call_5B53E0

; sundew_robin   $EA0FC1..$EA0FCD
.ORG $0FC1
sundew_robin_EA0FC1:
    jml.l sundew_robin_Call_5EF8FB
Path_EA0FC5:
    jml.l sundew_robin_Call_ED61B0
Path_EA0FC9:
    pha
    lda.b $AC
    bra 45 ; to $EA0FFB

; sundew_robin   $EA0FD0..$EA0FF5
.ORG $0FD0
sundew_robin_EA0FD0:
    cmp.b #$FD
    bne Path_EA0FC9
    rep #$20
    lda.b $AA
    bit.w #$D031
    beq Path_EA0FEC
    cmp.w #$2EA0
    bcs Path_EA0FF1
    sep #$20
    sec
    rep #$00
    nop
    jml.l sundew_robin_Call_FEB585
Path_EA0FEC:
    phb
    jml.l sundew_robin_Call_5B5348
Path_EA0FF1:
    phb
    jml.l sundew_robin_Call_5BDAA0

; rowan_tables   $EA200C..$EA200F
.ORG $200C
rowan_tables_EA200C:
    jml.l rowan_tables_Call_ED5B8C

; sorrel_targets   $EA4B50..$EA4B53
.ORG $4B50
sorrel_targets_EA4B50:
    jsl.l sorrel_targets_Call_ED6070
