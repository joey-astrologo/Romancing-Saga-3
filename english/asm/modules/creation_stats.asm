; Confirmation profile only. Relay's redraw leaves title, M/F and all
; numbers ready. Queue the two defense headings and Sex before the prompt.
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
.ORG $fa37
Profile:
    jsl $e3f460
    php
    phx
    phy
    rep #$20
    ldx.w #0
    ldy.w #0
Copy:
    lda.l $fd7290,x
    and.w #255
    sta.w $2b28,y
    iny
    iny
    inx
    lda.l $fd7290,x
    and.w #255
    sta.w $2b28,y
    iny
    iny
    inx
    cpx.w #$0160
    bne Copy
    lda.w #$1140
    sta.w $2b24
    lda.w #$02c0
    sta.w $2b26
    lda.w #$fb00
    sta.b $75
    lda.w #$4800
    sta.b $0a
    lda.w #$ffff
    sta.b $0e
    sep #$20
    lda.b #$e3
    sta.b $77

; Compensate for differences in the native reader on each protagonist
; before the startup wait and the game's horizontal-counter sample.
    lda.w $f000
    rep #$20
    and.w #255
    asl a
    tax
    lda.l $e3fb30,x
    tax
Wait:
    dex
    bne Wait
    sep #$20
; The menu writer in C5 uses RTS. Return via the existing C5 RTL.
    phk
    pea.w Return-1
    pea.w $2e7e
    jml $c5d84e
Return:
    ply
    plx
    plp
    rtl
