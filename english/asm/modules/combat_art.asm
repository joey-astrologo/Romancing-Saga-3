; Private Thomas command and Squall bubble, only in the measured formation.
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
.ORG $5000
; Existing 4-cell FD technique dispatcher at FF:E634.
Panel:
    rep #$20
    lda.b $aa
    cmp.w #$2f36
    bne Resume
    lda.b $7e
    cmp.w #$0404
    bne Other
    lda.b $9e
    cmp.w #$1579
    bne Other
    phx
    ldx.w #126
Command:
    lda.l $5b5100,x
    sta.l $7e8a40,x
    lda.l $5b5180,x
    sta.l $7e8c40,x
    dex
    dex
    bpl Command
    plx
Other:
    lda.b $aa
Resume:
    jml $ffe638

.ORG $5080
; Only the prior fallback after the existing spoken skill checks.
Speech:
    php
    rep #$20
    pha
    lda.b $aa
    cmp.w #$2f36
    bne Native
    lda.b $7e
    cmp.w #$1315
    bne Native
    lda.b $80
    cmp.w #6
    bne Native
    lda.b $9e
    cmp.w #$1579
    bne Native
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Native
    rep #$20
    pla
    plp
    jsl $feaada
    php
    rep #$20
    pha
    phx
    ldx.w #126
Copy:
    lda.l $5b5200,x
    sta.l $7ea920,x
    lda.l $5b5280,x
    sta.l $7eab20,x
    dex
    dex
    bpl Copy
    plx
    ; FE:AADA rounds the next origin to a 14-pixel cell. One cell left
    ; preserves the native punctuation at x=190 for both spacing trials.
    dec.b $7e
    dec.b $7e
    pla
    plp
    rtl
Native:
    rep #$20
    pla
    plp
    jml $feaada
