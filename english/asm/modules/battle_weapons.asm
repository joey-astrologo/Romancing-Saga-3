; FF:E100. Called only by the opening battle command list's width and draw loops.
; The stock measurement routine returns an 8-bit cell count. The caller takes
; the maximum of this row and all its technique rows before building the frame.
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
.ORG $e100
Width:
    jsl $feb585
    pha
    lda.b $2a
    bne OriginalWidth
    lda.b $ac
    cmp.b #$fd
    bne OriginalWidth
    lda.b $4b
    cmp.b #8
    bne OriginalWidth
    rep #$20
    lda.b $aa
    cmp.w #$02c0
    beq Four
    cmp.w #$0370
    beq Four
    sep #$20
OriginalWidth:
    pla
    rtl
Four:
    sep #$20
    pla
    lda.b #4
    rtl

.ORG $e140
Draw:
    ; The expanded Longsword frame leaves less time for the first row.
    ; Stage its tiles directly. For the other two rows, retain the native
    ; draw pass to keep the command loop on its original frame.
    php
    rep #$20
    pha
    lda.b $aa
    cmp.w #$02c0
    bne Ordinary
    lda.b $7e
    cmp.w #$0404
    bne Ordinary
    sep #$20
    lda.b $2a
    bne Ordinary
    lda.b $ac
    cmp.b #$fd
    bne Ordinary
    lda.b $4b
    cmp.b #8
    bne Ordinary
    lda.b $80
    cmp.b #4
    bcc Ordinary
    rep #$20
    bra Longsword
Ordinary:
    rep #$20
    pla
    plp
    jsl $feaada
    php
    rep #$20
    pha
    sep #$20
    lda.b $2a
    bne Fallback
    lda.b $ac
    cmp.b #$fd
    bne Fallback
    lda.b $4b
    cmp.b #8
    bne Fallback
    lda.b $80
    cmp.b #4
    bcc Fallback
    rep #$20
    lda.b $7e
    cmp.w #$0404
    bne Different
    lda.b $aa
    cmp.w #$0a78
    beq Khamsin
    cmp.w #$0370
    beq HandAxe
Different:
    sep #$20
Fallback:
    rep #$20
    pla
    plp
    rtl

; The first tile includes the left-hand frame edge at x=24..29.
Khamsin:
    phx
    ldx.w #174
KLoop:
    lda.l $ffe200,x
    sta.l $7e8a30,x
    lda.l $ffe2b0,x
    sta.l $7e8c30,x
    dex
    dex
    bpl KLoop
    bra Done
Longsword:
    phx
    ldx.w #142
LLoop:
    lda.l $ffe360,x
    sta.l $7e8a30,x
    lda.l $ffe3f0,x
    sta.l $7e8c30,x
    dex
    dex
    bpl LLoop
    bra Done
HandAxe:
    phx
    ldx.w #142
HLoop:
    lda.l $ffe480,x
    sta.l $7e8a30,x
    lda.l $ffe510,x
    sta.l $7e8c30,x
    dex
    dex
    bpl HLoop
Done:
    plx
    pla
    plp
    rtl
