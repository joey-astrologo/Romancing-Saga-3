; Secondary menu packet, queued only when entering and leaving Equipment.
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
.IFDEF CLOSER
    .DEFINE SOURCE $D800
    .DEFINE LAST $053F
    .DEFINE LENGTH $0540
    .DEFINE BACKUP $3C6C
    .DEFINE ATTACK $3C82
    .DEFINE MAGIC $3C8D
.ELSE
    .DEFINE SOURCE $B6C0
    .DEFINE LAST $04BF
    .DEFINE LENGTH $04C0
    .DEFINE BACKUP $3BEC
    .DEFINE ATTACK $3C02
    .DEFINE MAGIC $3C0D
.ENDIF
.ORG $D000
Enter:
    phx
    ldx.w #SOURCE
    jsr Swap
    plx
    lda.b #$54
    sta.b $8d
    rtl

.ORG $D010
Leave:
    phk
    pea.w Close-1
    pea.w $2e7e
    jml $c569e5
Close:
    phk
    pea.w Restore-1
    pea.w $2e7e
    jml $c53d1c
Restore:
    jsr RestoreMap
    phx
    ldx.w #$D200
    jsr Swap
    plx
    rtl
Swap:
    php
    rep #$20
    pha
    phy
    phb
    ldy.w #$372c
    lda.w #LAST
    .db $54,$7e,$5d
    lda.w #LENGTH
    sta.w $372a
    lda.w #$2190
    sta.w $3728
    plb
    ply
    pla
    plp
    rts

.ORG $D060
Initial:
    jsr Totals
    lda.b #4
    rtl
Update:
    stx.b $10
    jsr Totals
    rtl
Totals:
    phk
    pea.w Adjust-1
    pea.w $2e7e
    jml $c56714
Adjust:
    php
    pha
    phy
    rep #$20
    lda.b $10
    sec
    sbc.w #$0029
    tay
    jsr CacheTotals
    jsr Format
    tya
    clc
    adc.w #$000b
    tay
    jsr Format
    ply
    sep #$20
    pla
    plp
    rts

.ORG $D0A0
Detail:
    stz.b $0f
    jsr Render
    rtl
Count:
    jsr Render
    jml $c563dc
Render:
    php
    lda.b $00
    bne Original
    lda.b $0b
    cmp.b #$54
    bne Original
    lda.b $d6
    bne Original
    lda.b $0e
    cmp.b #100
    bcs Original
    plp
    jsr $f8ec
    php
    rep #$20
    jsr CacheDetail
    jsr Format
    plp
    rts
Original:
    plp
    jmp $f8ec
Format:
    lda.w $3fd6,y
    cmp.w #$2000
    beq Units
    clc
    adc.w #$002c
    sta.w $3fd6,y
    inc a
    inc a
    sta.w $3fd8,y
Units:
    lda.w $3fda,y
    clc
    adc.w #$0054
    sta.w $3fda,y
    inc a
    inc a
    sta.w $3fdc,y
    rts

; Equipment calls the help renderer for every cursor move, even when
; the new item has no stat. Drop the old detail packets before repaint.
.ORG $D100
NewItem:
    lda.b #$ff
    sta.w ATTACK
    lda.w $f047,x
    jml $c56aa6

; Preserve the four original 11-byte map packets in the unused tail of
; the secondary graphics queue. The graphics transfer ends at $3beb.
CacheTotals:
    phx
    phy
    phb
    tya
    clc
    adc.w #$3fd3
    tax
    ldy.w #BACKUP
    lda.w #21
    .db $54,$7e,$7e
    plb
    ply
    plx
    rts
CacheDetail:
    lda.w $3fd3,y
    cmp.w #$56b6
    beq FirstRow
    cmp.w #$56f6
    bne NoDetail
    phx
    ldx.w #MAGIC
    bra Copy
FirstRow:
    phx
    ldx.w #ATTACK
Copy:
    phy
    phb
    tya
    clc
    adc.w #$3fd3
    txy
    tax
    lda.w #10
    .db $54,$7e,$7e
    sep #$20
    lda.b #$ff
    sta.w $0000,y
    rep #$20
    plb
    ply
    plx
NoDetail:
    rts
RestoreMap:
    php
    rep #$20
    pha
    phx
    phy
    phb
    ldx.w #BACKUP
    ldy.w #$3fde
    lda.w #44
    .db $54,$7e,$7e
    plb
    ply
    plx
    pla
    plp
    rts
