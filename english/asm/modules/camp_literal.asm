; Second-depth names after the existing 43 and EF checks.
; Entry has an 8-bit A holding the saved script bank.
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
.ORG $1000
    cmp.b #$42
    beq Branch
    cmp.b #$fc
    jml $fa5b41
Branch:
    rep #$20
    lda.w $d51b
    cmp.w #$0857
    beq Prayer
    cmp.w #$0855
    beq Ellen
    cmp.w #$0856
    bne Native
    lda.w $d525
    cmp.w #SarahEnd
    bne Native
    lda.w $d522
    cmp.w #SarahName
    bne Native
    ldx.w #$8e20
    jml $ef8704
Ellen:
    lda.w $d525
    cmp.w #EllenEnd
    bne Native
    lda.w $d522
    cmp.w #EllenName
    bne Native
    ldx.w #$8e00
    jml $ef8704
Prayer:
    lda.w $d525
    cmp.w #MonikaEnd
    bne Native
    lda.w $d522
    cmp.w #MonikaName
    bne Native
    jml $ef8755
Native:
    sep #$20
    jml $fa5b90

; Old keyboard fallback remains available for the other banks.
.ORG $1080
    lda.b $77
    and.w #$00ff
    cmp.w #2
    bne Last
    lda.w $d524
    and.w #$00ff
    cmp.w #$42
    bne Last
    lda.w $d51b
    cmp.w #$0856
    bne Last
    lda.w $d525
    cmp.w #SarahEnd
    bne Last
    lda.w $d522
    cmp.w #SarahName
    bne Last
    lda.w #1
    jml $c6a287
Last:
    jml $ef87c0
