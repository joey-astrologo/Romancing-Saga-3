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

; camp_rowan   $7A58E8..$7A592E
.ORG $58E8
camp_rowan_7A58E8:
    lsr a
    lsr a
    lsr a
    tax
    lda.l $EDFE78,x
    and.w #$00FF
    pha
    asl a
    asl a
    asl a
    sec
    sbc $01,s
    tax
    pla
Path_7A58FC:
    lda.b $8D
    cmp.l $EDFC00,x
    beq Path_7A5913
    bcc Path_7A5929
    txa
    clc
    adc.w #$0007
    tax
    cpx.w #$0188
    bcc Path_7A58FC
    bra Path_7A5929
Path_7A5913:
    lda.l $EDFC02,x
    sta.b $78
    lda.l $EDFC05,x
    sta.b $7B
    sep #$20
    lda.l $EDFC04,x
    sta.b $7A
    rep #$20
Path_7A5929:
    plx
    pla
    plp
    sep #$20
    rtl
