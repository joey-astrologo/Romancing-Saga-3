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
.DEFINE throne_sisters_Entry_556D20 $556D20

.ORG $0008
Hook_throne_farewell_550008:
    bne 107 ; to 550075

.ORG $5F43
Hook_iris_555F43:
    bne -85 ; to 555EF0

.ORG $600C
Hook_pidona_workshop_55600C:
    bcc 98 ; to 556070

.ORG $608B
Hook_catalpa_55608B:
    cmp.w #$5B6F

.ORG $60A2
Hook_catalpa_5560A2:
    cpx.w #$00D8

.ORG $611A
Hook_throne_sisters_55611A:
    jml.l throne_sisters_Entry_556D20

.ORG $77C6
Hook_throne_hair_5577C6:
    bne 47 ; to 5577F7

.ORG $7C05
Hook_throne_confession_557C05:
    bra -23 ; to 557BF0
