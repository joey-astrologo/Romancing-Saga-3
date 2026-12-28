; FF:1FF7 enters with an 8-bit accumulator and 16-bit indices.
; One bit per script byte. Only actual English block starts have a bit set.
; $78 is already one byte beyond the marker, even after a nested return.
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
.ORG Origin
    lda.b $7a
    cmp.b #$e1
    beq First
    cmp.b #$ed
    beq Second
    cmp.b #$ef
    beq Third
Fallback:
    jml Pilot
First:
    rep #$20
    lda.w #$0000
    bra Check
Second:
    rep #$20
    lda.w #$0400
    bra Check
Third:
    rep #$20
    lda.w #$0800
Check:
    phx
    pha
    lda.b $78
    dec a
    cmp.w #$6000
    bcc Outside
    cmp.w #$8000
    bcs Outside
    and.w #$1fff
    lsr a
    lsr a
    lsr a
    clc
    adc $01,s
    tax
    pla
    lda.b $8d
    cmp.w #16
    bcs Miss
    sep #$20
    lda.l Bitmap,x
    pha
    rep #$20
    lda.b $78
    dec a
    and.w #7
    tax
    sep #$20
    pla
    and.l OriginBank+Bits,x
    beq Restore
    plx
    rep #$20
    jml Latin
Outside:
    pla
Miss:
    sep #$20
Restore:
    plx
    bra Fallback
Bits:
    .db 1,2,4,8,16,32,64,128
