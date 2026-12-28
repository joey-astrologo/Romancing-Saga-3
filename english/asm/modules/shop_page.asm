; The shop loads its first eight heading cells via the primary DMA.
; Upload the three Page cells in the same blank using the other queue.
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
.ORG $ce00
    phk
    pea.w Drawn-1
    pea.w $2e7e
    jml $c5f960
Drawn:
    php
    rep #$20
    pha
    phx
    phy
    phb
    ldx.w #$cf00
    ldy.w #$372c
    lda.w #191
    .db $54,$7e,$5c
    plb
    ply
    plx
    lda.w #192
    sta.w $372a
    lda.w #$2190
    sta.w $3728
    pla
    plp
    phk
    pea.w Returned-1
    pea.w $2e7e
    jml $c5f955
Returned:
    rtl
