; English entry points, grouped by original program bank.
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

.ORG $3880
Hook_aspen_expansion_2F3880:
    cmp.b #$44

.ORG $8CEA
Hook_camp_supplies_2F8CEA:
    ldx.w #$8DC0

.ORG $8D4D
Hook_camp_supplies_2F8D4D:
    cmp.b #$42

.ORG $8D55
Hook_camp_supplies_2F8D55:
    cmp.w #$34D0

.ORG $8D6E
Hook_camp_supplies_2F8D6E:
    lda.w #$0010

.ORG $9535
Hook_reward_rowan_2F9535:
    lda.l $7E09D8

.ORG $9546
Hook_reward_rowan_2F9546:
    sta.l $7E8A90,x

.ORG $954E
Hook_reward_rowan_2F954E:
    sta.l $7E8C90,x

.ORG $C5D0
Hook_aspen_expansion_2FC5D0:
    cmp.b #$44

.ORG $FFB6
Hook_gain_alder_2FFFB6:
    ora.w #$0002
