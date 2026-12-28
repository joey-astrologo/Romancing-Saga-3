; Form the setup question around the town. Underline only the live
; suffix in the same tile row as the company name. DB 7E, AXY16.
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
.IFDEF PREFIX
.ORG $4bde
    pha
    ldx.w #$9880
    jsr $3be5
    pla
    jmp $3a6a
.ELSE
.IFDEF SUFFIX
.ORG $bd93
    jsr $4c60
    lda.b $20
    beq Blank
    lda.b $bf
    pha
    lda.b $20
    clc
    adc.w #173
    jsr $3aa8
    pla
    clc
    adc.w #4
    jml $6c9900
Blank:
    jmp $bdbe
.ELSE
.ORG $9900
    tax
Pixel:
    phx
    txa
    and.w #$ff80
    asl a
    sta.b $12
    txa
    and.w #$78
    ora.b $12
    clc
    adc.w #135
    tay
    txa
    and.w #7
    tax
    sep #$20
    lda.l $c4c730,x
    ora.w $2000,y
    sta.w $2000,y
    rep #$20
    plx
    inx
    cpx.b $bf
    bcc Pixel
    jml $c4bdbe
.ENDIF
.ENDIF
