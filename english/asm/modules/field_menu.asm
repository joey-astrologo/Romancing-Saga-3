; Field menu. Build the right-hand labels in the Events tile area.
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
.ORG $2ABA
Commands:
    php
    phx
    ldx.w #0
    jmp $ffa3
Formation:
    php
    phx
    rep #$20
    lda.b $75
    cmp.w #$0140
    bcs Original
    asl a
    clc
    adc.w #88
    tax
    lda.l $d7ee10,x
    beq Original
    ; A ten-byte record can contain two-byte kanji. The tile reader
    ; counts glyphs, so give it a known ten-single-byte source instead.
    lda.b $75
    pha
    lda.w #$0136
    sta.b $75
    sep #$20
    jsr Draw
    rep #$20
    pla
    sta.b $75
    plx
    plp
    rts
Original:
    plx
    plp
    jmp $de2d
Draw:
    php
    phx
    jmp $ffa3
