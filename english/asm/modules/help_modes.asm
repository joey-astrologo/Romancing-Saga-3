; Private two-row menu paging. M8/X16/DB=7E.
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
; The remaining modal loops each branch only on an idle input.
; Preserve the existing confirm path, including the requested operation.
.ORG $6500
Tick:
    cmp.b #1
    bne Idle
    rtl
Idle:
    php
    rep #$20
    pha
    phx
    sep #$20
    jsr $6061
    bcc Wait
    lda.l $456801,x
    beq Wait
    lda.w $3728
    cmp.b #$ff
    bne Wait
    lda.w $3d99
    inc a
    sta.w $3d99
    and.b #$7f
    cmp.b #120
    bcc Wait
    lda.w $3d99
    eor.b #$80
    and.b #$80
    sta.w $3d99
    rep #$20
    lda.w #832
    sta.w $372a
    lda.w #$3bb0
    sta.w $3728
Wait:
    rep #$20
    plx
    lda.b $04,s
    cmp.w #$3ecc
    bne Learn
    lda.w #$3f08
    bra Return
Learn:
    cmp.w #$3fff
    bne Skills
    lda.w #$3f5e
    bra Return
Skills:
    cmp.w #$41c3
    bne Spells
    lda.w #$4140
    bra Return
Spells:
    lda.w #$56b2
Return:
    sta.b $04,s
    pla
    plp
    rtl

; C5:4295 sees FF when dismissing an ability. C5:6997 sets the
; original panel's HDMA height to 08 for one row or 18 for two.
; C5:69E5 hides it but leaves the height in effect until menu exit.
; Restore that original row count before hiding the wide panel.
.ORG $6600
Hide:
    cmp.b #$ff
    bne Ready
    rep #$20
    lda.w #$42f5
    sta.b $01,s
    sep #$20
    phx
    jsr $6061
    bcc Native
    rep #$20
    txa
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $456680,x
    beq Native
    sta.w $57b7
Native:
    plx
    lda.b #$ff
    cmp.b #$ff
Ready:
    rtl
