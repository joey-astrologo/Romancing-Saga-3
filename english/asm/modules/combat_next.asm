; Water of Life in Thomas's opening formation.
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
.ORG $5300
PanelWidth:
    ; Bank FD, first row, matching high bits in the pointer.
    rep #$20
    lda.b $aa
    cmp.w #$0308
    bne CheckSpell
    sep #$20
    lda.b $4b
    cmp.b #8
    bne Stock
    pla
    lda.b #4
    sta.b $64
    lda.b #7
    rtl
CheckSpell:
    cmp.w #$2f40
    bne Stock
    lda.b $9e
    cmp.w #$1579
    bne Stock
    lda.w $1672
    cmp.w #$1b15
    bne Stock
    sep #$20
    lda.b $4b
    cmp.b #10
    bne Stock
    pla
    lda.b #4
    sta.b $64
    lda.b #5
    rtl
Stock:
    sep #$20
    jml $d9fac6

.ORG $5348
SpeechWidth:
    cmp.w #$28ce
    bne WidthCheck
    lda.b $9e
    cmp.w #$153d
    jml $ea0fe5
WidthCheck:
    cmp.w #$2f40
    bne Native
    lda.b $9e
    cmp.w #$1579
    bne Native
    lda.w $1672
    cmp.w #$1b15
    bne Native
    sep #$20
    pla
    lda.b #4
    sta.b $64
    lda.b #5
    rtl
Native:
    jml $ea0ff9

.ORG $5380
Panel:
    ; The original draw has already staged the command row.
    rep #$20
    lda.b $aa
Row:
    cmp.w #$2f40
    bne PanelNative
    lda.b $9e
    cmp.w #$1579
    bne PanelNative
    lda.b $7e
    cmp.w #$0404
    bne PanelNative
    lda.b $80
    cmp.w #5
    bne PanelNative
    lda.w $1672
    cmp.w #$1b15
    bne PanelNative
    phx
    ldx.w #174
PanelCopy:
    lda.l $5b5440,x
    sta.l $7e8a30,x
    lda.l $5b54f0,x
    sta.l $7e8c30,x
    dex
    dex
    bpl PanelCopy
    plx
PanelNative:
    jml $5b5000

.ORG $53e0
Speech:
    cmp.w #$28ce
    bne Speak
    lda.b $7e
    cmp.w #$0d13
    jml $ea0f90
Speak:
    cmp.w #$2f40
    bne SpeechNative
    lda.b $9e
    cmp.w #$1579
    bne SpeechNative
    lda.b $7e
    cmp.w #$1314
    bne SpeechNative
    lda.b $80
    cmp.w #7
    bne SpeechNative
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne SpeechNative
    jsr Last
    rep #$20
    phx
    ldx.w #190
SpeechCopy:
    lda.l $5b55a0,x
    sta.l $7ea910,x
    lda.l $5b5660,x
    sta.l $7eab10,x
    dex
    dex
    bpl SpeechCopy
    plx
    pla
    plp
    rtl
SpeechNative:
    jml $ea0fc1

.ORG $5720
Interior:
    cmp.w #$28ce
    bne NewInterior
    lda.b $7a
    cmp.w #$0d13
    jml $d9fade
NewInterior:
    cmp.w #$2f40
    bne Other
    lda.b $7a
    cmp.w #$1314
    bne Other
    lda.b $80
    cmp.w #7
    bne Other
    lda.b $7c
    cmp.w #$020b
    bne Other
    lda.b $9e
    cmp.w #$1579
    bne Other
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Other
    inc.b $7c
    lda.b $7a
    pha
    sta.b $7e
    lda.b $7b
    pha
    sta.b $7f
    lda.b $1e
    bit.b #$40
    bne Edges
    ora.b #$20
    sta.b $1e
Edges:
    phk
    pea.w Inside-1
    pea.w $a50f
    pea.w $a712
    pea.w $a686
    jml $fea633
Inside:
    lda.b #10
    sta.b $7c
    lda.b #$16
    sta.b $7a
    phk
    pea.w Restore-1
    pea.w $a50f
    jml $fea7af
Restore:
    lda.b #12
    sta.b $7c
    jml $fea504
Other:
    sep #$20
    jml $fea4d0

.ORG $57a0
; Retain the final kanji draw. The other cells will be fully replaced.
Last:
    rep #$20
    lda.b $aa
    pha
    lda.w #$2f45
    sta.b $aa
    sep #$20
    jsl $d9e540
    rep #$20
    pla
    sta.b $aa
    rts
