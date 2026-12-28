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
.DEFINE ash_actions_Call_5B5900_local $5900
.DEFINE yew_magic_Call_5B6400_local $6400
.DEFINE larch_magic_Call_5B7900_local $7900
.DEFINE larch_magic_Call_5B7B40_local $7B40
.DEFINE larch_strips_Call_5B9E00_local $9E00
.DEFINE larch_strips_Call_5BA040_local $A040
.DEFINE magnolia_center_Call_5BD500_local $D500
.DEFINE holly_center_Call_5BD940_local $D940
.DEFINE laurel_wide_Call_5BDB20_local $DB20
.DEFINE laurel_wide_Call_5BDC40_local $DC40
.DEFINE magnolia_slots_Call_5BF000_local $F000
.DEFINE magnolia_slots_Call_5BF040_local $F040
.DEFINE magnolia_slots_Call_5BF090_local $F090
.DEFINE magnolia_guard_Call_5BF360_local $F360
.DEFINE magnolia_slots_Call_5BF3A0_local $F3A0
.DEFINE magnolia_slots_more_Call_5BF3D0_local $F3D0
.DEFINE magnolia_center_Call_5BF540_local $F540
.DEFINE magnolia_center_Call_5BF604_local $F604
.DEFINE magnolia_center_Call_5BF6C8_local $F6C8
.DEFINE magnolia_center_Call_5BF78C_local $F78C
.DEFINE magnolia_center_Call_5BF850_local $F850
.DEFINE magnolia_center_Call_5BF914_local $F914
.DEFINE magnolia_center_Call_5BF9D8_local $F9D8
.DEFINE magnolia_center_Call_5BFA9C_local $FA9C
.DEFINE magnolia_center_Call_5BFB60_local $FB60
.DEFINE magnolia_center_Call_5BFC24_local $FC24
.DEFINE magnolia_center_Call_5BFCE8_local $FCE8
.DEFINE magnolia_center_Call_5BFDAC_local $FDAC
.DEFINE magnolia_center_Call_5BFE70_local $FE70
.DEFINE magnolia_center_Call_5BFF34_local $FF34
.DEFINE magnolia_slots_more_Call_5BF480 $5BF480
.DEFINE sundew_robin_Call_5EF900 $5EF900

; magnolia_slots   $5B5038..$5B503D
.ORG $5038
magnolia_slots_5B5038:
    jmp.w magnolia_slots_Call_5BF040_local
    jmp.w magnolia_slots_Call_5BF3A0_local

; ash_actions   $5B5086..$5B508A
.ORG $5086
ash_actions_5B5086:
    cmp.w #$2E64
    bcc 73 ; to $5B50D4

; ash_actions   $5B508B..$5B508D
.ORG $508B
ash_actions_5B508B:
    jmp.w ash_actions_Call_5B5900_local

; sundew_robin   $5B5431..$5B543A
.ORG $5431
sundew_robin_5B5431:
    rep #$22
    beq Path_5B5435
Path_5B5435:
    lda.b $AA
    jml.l sundew_robin_Call_5EF900

; magnolia_slots   $5B57B8..$5B57BA
.ORG $57B8
magnolia_slots_5B57B8:
    jmp.w magnolia_slots_Call_5BF000_local

; magnolia_slots   $5B58E0..$5B58E2
.ORG $58E0
magnolia_slots_5B58E0:
    jmp.w magnolia_slots_Call_5BF090_local

; magnolia_slots_more   $5B58E6..$5B58E8
.ORG $58E6
magnolia_slots_more_5B58E6:
    jmp.w magnolia_slots_more_Call_5BF3D0_local

; yew_magic   $5B58F0..$5B58F2
.ORG $58F0
yew_magic_5B58F0:
    jmp.w yew_magic_Call_5B6400_local

; magnolia_center   $5B59D0..$5B59DC
.ORG $59D0
magnolia_center_5B59D0:
    lda.b $AA
    cmp.w #$2E64
    bne Path_5B59DA
    jmp.w magnolia_center_Call_5BF540_local
Path_5B59DA:
    jmp.w magnolia_center_Call_5BF78C_local

; larch_magic   $5B63FC..$5B63FE
.ORG $63FC
larch_magic_5B63FC:
    jmp.w larch_magic_Call_5B7900_local

; magnolia_center   $5B647B..$5B647D
.ORG $647B
magnolia_center_5B647B:
    jmp.w magnolia_center_Call_5BFC24_local

; magnolia_center   $5B6573..$5B6575
.ORG $6573
magnolia_center_5B6573:
    jmp.w magnolia_center_Call_5BFB60_local

; larch_magic   $5B6576..$5B6578
.ORG $6576
larch_magic_5B6576:
    jmp.w larch_magic_Call_5B7B40_local

; larch_strips   $5B7AA4..$5B7AA6
.ORG $7AA4
larch_strips_5B7AA4:
    jmp.w larch_strips_Call_5B9E00_local

; magnolia_center   $5B7B7C..$5B7B7E
.ORG $7B7C
magnolia_center_5B7B7C:
    jmp.w magnolia_center_Call_5BF6C8_local

; magnolia_center   $5B7CB7..$5B7CB9
.ORG $7CB7
magnolia_center_5B7CB7:
    jmp.w magnolia_center_Call_5BF9D8_local

; larch_strips   $5B7DB6..$5B7DB8
.ORG $7DB6
larch_strips_5B7DB6:
    jmp.w larch_strips_Call_5BA040_local

; laurel_wide   $5BA022..$5BA024
.ORG $A022
laurel_wide_5BA022:
    jmp.w laurel_wide_Call_5BDB20_local

; magnolia_center   $5BA0BB..$5BA0BD
.ORG $A0BB
magnolia_center_5BA0BB:
    jmp.w magnolia_center_Call_5BF604_local

; holly_center   $5BA0FA..$5BA0FC
.ORG $A0FA
holly_center_5BA0FA:
    jmp.w holly_center_Call_5BD940_local

; magnolia_center   $5BA139..$5BA13B
.ORG $A139
magnolia_center_5BA139:
    jmp.w magnolia_center_Call_5BFF34_local

; holly_center   $5BA1F6..$5BA1F8
.ORG $A1F6
holly_center_5BA1F6:
    jmp.w holly_center_Call_5BD940_local

; magnolia_center   $5BA235..$5BA237
.ORG $A235
magnolia_center_5BA235:
    jmp.w magnolia_center_Call_5BF850_local

; magnolia_center   $5BA274..$5BA276
.ORG $A274
magnolia_center_5BA274:
    jmp.w magnolia_center_Call_5BF914_local

; magnolia_center   $5BA2B3..$5BA2B5
.ORG $A2B3
magnolia_center_5BA2B3:
    jmp.w magnolia_center_Call_5BFA9C_local

; magnolia_center   $5BA2F2..$5BA2F4
.ORG $A2F2
magnolia_center_5BA2F2:
    jmp.w magnolia_center_Call_5BFCE8_local

; magnolia_center   $5BA331..$5BA333
.ORG $A331
magnolia_center_5BA331:
    jmp.w magnolia_center_Call_5BFDAC_local

; magnolia_center   $5BA370..$5BA375
.ORG $A370
magnolia_center_5BA370:
    jmp.w magnolia_center_Call_5BFE70_local
    jmp.w magnolia_center_Call_5BD500_local

; laurel_wide   $5BD518..$5BD51A
.ORG $D518
laurel_wide_5BD518:
    jmp.w laurel_wide_Call_5BDC40_local

; magnolia_slots_more   $5BDE42..$5BDE45
.ORG $DE42
magnolia_slots_more_5BDE42:
    jml.l magnolia_slots_more_Call_5BF480

; magnolia_guard   $5BDFCA..$5BDFDE
.ORG $DFCA
magnolia_guard_5BDFCA:
    bne Path_5BDFCF
    brl -1344 ; to $5BDA8F
Path_5BDFCF:
    brl -1336 ; to $5BDA9A
    cmp.w #$2F36
    beq Path_5BDFDC
    sep #$20
    nop
    pla
    rtl
Path_5BDFDC:
    jmp.w magnolia_guard_Call_5BF360_local
