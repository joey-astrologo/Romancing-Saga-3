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

.ORG $7219
Hook_oleander_cancel_687219:
    bne -30 ; to 6871FD

.ORG $724A
Hook_narcissus_68724A:
    bne -16 ; to 68723C

.ORG $733E
Hook_jasmine_68733E:
    cmp.l $687500,x

.ORG $7350
Hook_jasmine_687350:
    cmp.l $687502,x

.ORG $7358
Hook_jasmine_687358:
    cmp.l $687504,x

.ORG $7360
Hook_jasmine_687360:
    cmp.l $687506,x

.ORG $736B
Hook_jasmine_68736B:
    cmp.l $68750E,x

.ORG $7373
Hook_jasmine_687373:
    lda.l $687510,x
