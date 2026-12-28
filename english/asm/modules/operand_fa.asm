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

.ORG $5950
Hook_rowan_rescue_3A5950:
    ldx.w #$5D80

.ORG $5956
Hook_rowan_rescue_3A5956:
    mvn $ED,$7E

.ORG $5983
Hook_rowan_rescue_3A5983:
    ldx.w #$5DE0

.ORG $598C
Hook_rowan_rescue_3A598C:
    mvn $ED,$7E

.ORG $5B21
Hook_camp_loanne_3A5B21:
    bne -35 ; to FA5B00

.ORG $5BC1
Hook_juniper_tavern_3A5BC1:
    cmp.w #$E932

.ORG $5CCF
Hook_juniper_tavern_3A5CCF:
    cmp.w #$E6F3

.ORG $5D00
Hook_juniper_tavern_3A5D00:
    cmp.w #$E6D0

.ORG $5D30
Hook_juniper_tavern_3A5D30:
    cpx.w #$E6D0

.ORG $5D5C
Hook_juniper_tavern_3A5D5C:
    ldx.w #$0008

.ORG $5DDF
Hook_juniper_tavern_3A5DDF:
    cmp.w #$E6D1

.ORG $5E41
Hook_saffron_actions_3A5E41:
    cpx.w #$3738
