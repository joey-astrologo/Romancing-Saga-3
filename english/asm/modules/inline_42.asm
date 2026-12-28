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
.DEFINE gain_linden_Call_C0FF0D $C0FF0D
.DEFINE reward_willow_Call_D8DB70 $D8DB70
.DEFINE reward_willow_Call_D8DE70 $D8DE70
.DEFINE battle_techniques_Call_D9E394 $D9E394
.DEFINE battle_cedar_Call_D9FAA2 $D9FAA2
.DEFINE battle_maple_Call_D9FAD0 $D9FAD0
.DEFINE battle_techniques_Call_EA0EE0 $EA0EE0
.DEFINE battle_maple_Call_EA0F80 $EA0F80
.DEFINE battle_maple_Call_EA0FD0 $EA0FD0
.DEFINE cypress_Call_FA5E20 $FA5E20
.DEFINE cypress_Call_FEA414 $FEA414
.DEFINE cypress_Call_FEB585 $FEB585
.DEFINE cypress_Call_FEBD77 $FEBD77
.DEFINE battle_techniques_Call_FFEC40 $FFEC40
.DEFINE enemy_willow_Call_FFFB04 $FFFB04

; battle_techniques   $42380B..$423816
.ORG $380B
battle_techniques_42380B:
    jsl.l battle_techniques_Call_FFEC40
    jsl.l battle_techniques_Call_EA0EE0
    jsl.l battle_techniques_Call_D9E394

; battle_cedar   $42384B..$42384E
.ORG $384B
battle_cedar_42384B:
    jsl.l battle_cedar_Call_D9FAA2

; enemy_willow   $42C9E2..$42C9E5
.ORG $C9E2
enemy_willow_42C9E2:
    jsl.l enemy_willow_Call_FFFB04

; battle_maple   $42CBFF..$42CC02
.ORG $CBFF
battle_maple_42CBFF:
    jsl.l battle_maple_Call_EA0FD0

; battle_maple   $42CC1A..$42CC1D
.ORG $CC1A
battle_maple_42CC1A:
    jsl.l battle_maple_Call_EA0F80

; cypress   $42CC41..$42CC7B
.ORG $CC41
cypress_42CC41:
    jsl.l cypress_Call_FEB585
    sta.b $80
    ldx.w #$FC20
    stx.w $1919
    jsl.l cypress_Call_FEBD77
    lda.b $1B
    ora.b #$08
    sta.b $1B
    lda.b #$19
    sta.w $191F
    lda.b #$04
    sta.b $7A
    lda.b #$01
    sta.b $7B
    lda.b #$02
    sta.b $7D
    ldx.b $AA
    phx
    lda.b $AC
    pha
    jsl.l cypress_Call_FEA414
    pla
    sta.b $AC
    plx
    stx.b $AA
    jsl.l cypress_Call_FA5E20

; battle_maple   $42CD06..$42CD09
.ORG $CD06
battle_maple_42CD06:
    jsl.l battle_maple_Call_D9FAD0

; reward_willow   $42CDDE..$42CDE1
.ORG $CDDE
reward_willow_42CDDE:
    jsl.l reward_willow_Call_D8DB70

; gain_linden   $42CE3B..$42CE3E
.ORG $CE3B
gain_linden_42CE3B:
    jsl.l gain_linden_Call_C0FF0D

; reward_willow   $42CEE6..$42CEE9
.ORG $CEE6
reward_willow_42CEE6:
    jsl.l reward_willow_Call_D8DE70
