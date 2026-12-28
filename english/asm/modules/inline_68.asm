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
.DEFINE daphne_Call_687100_local $7100
.DEFINE daphne_Call_6D8212 $6D8212
.DEFINE campanula_Call_ED6270 $ED6270
.DEFINE balsam_exact_Call_ED7048 $ED7048

; daphne   $6871F8..$6871FB
.ORG $71F8
daphne_6871F8:
    jml.l daphne_Call_6D8212

; daphne   $6871FD..$6871FF
.ORG $71FD
daphne_6871FD:
    jmp.w daphne_Call_687100_local

; narcissus   $687208..$687215
.ORG $7208
narcissus_687208:
    lda.l $686B00,x
    beq 23 ; to $687225
    bmi daphne_6871F8
    tax
    bmi daphne_6871F8
    lda.w $D51B

; balsam_exact   $68C2A8..$68C2AB
.ORG $C2A8
balsam_exact_68C2A8:
    jml.l balsam_exact_Call_ED7048

; campanula   $68C300..$68C305
.ORG $C300
campanula_68C300:
    bit.b #$FF
    jml.l campanula_Call_ED6270
