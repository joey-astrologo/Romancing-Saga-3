; ExHiROM trial. The original game has already resolved the Japanese event.
; Each ID has a five-byte override. A zero bank preserves the native bounds.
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
.ORG $58E0
    sta.b $7b
    php
    pha
    phx
    cld
    lda.b $8d
    cmp.w #$0c00
    bcs Done
    asl a
    asl a
    clc
    adc.b $8d
    tax
    sep #$20
    lda.l $410002,x
    beq Original
    sta.b $7a
    rep #$20
    lda.l $410000,x
    sta.b $78
    lda.l $410003,x
    sta.b $7b
.ifdef AlignHit
    ; Move the completed hit by two cycles. This keeps the item transfer
    ; in the full bank-42 arrest replay on the same tick as the 4 MiB ROM.
    nop
.endif
    bra Done
Original:
    rep #$20
.ifdef AlignMiss
    ; Julian's expanded forest replay crosses the APU handshake boundary
    ; one frame early without these four cycles on a native fallback.
    nop
    nop
.endif
Done:
    plx
    pla
    plp
    sep #$20
    rtl
