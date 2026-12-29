; Queue the English category atlas before the actor name.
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
.ORG $a200
    lda.w $3728
    cmp.b #$ff
    bne Resume
    rep #$20
    lda.w #$06c0
    sta.w $372a
    lda.w #$3bb0
    sta.w $3728
    sep #$20
Resume:
    lda.b #3
    sta.w $3d7f
    rtl

.IFDEF RestoreCategories
; The technique list borrows VRAM $6800. Both equip and cancel return
; through C5:4051 just after WaitMenuVBlank. Reuse the entry upload,
; then replay LDA #1 / STA menuResult before PrepareTechniquePanel.
; These two fragments link separately, in bank 5D and bank C5.
.ORG $a21d
RestoreCategoryNames:
    jsl.l $5da200
    lda.b #1
    sta.b $06
    rtl
CategoryReturnHook:
    jsl.l $5da21d
.ENDIF

.ORG $a240
    lda.w $3d7f
    and.w #255
    cmp.w #3
    beq Transfer
    jml $5dfcb0
Transfer:
    lda.w #$1801
    sta.l $004300
    lda.w #$3400
    sta.l $002116
    lda.w #$f600
    sta.l $004302
    lda.w #$06c0
    sta.l $004305
    sep #$20
    lda.b #$d7
    sta.l $004304
    lda.b #1
    sta.l $00420b
    jml $5dfd33
