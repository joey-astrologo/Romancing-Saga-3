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
.DEFINE haworthia_Call_FEAADA $FEAADA

; haworthia   $6E55C0..$6E5600
.ORG $55C0
haworthia_6E55C0:
    lda.w #$CC36
    sta $06,s
    sep #$20
    lda.b #$28
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    lda.b $7E
    clc
    adc.b $82
    sta.b $7E
    jsl.l haworthia_Call_FEAADA
    rep #$20
    sta $03,s
    rts
