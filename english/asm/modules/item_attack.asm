; C2:384B and C2:CC41. Increase only the measured result. Retain $64
; and the original name bytes for the native draw path.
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
.ORG $4000
CommandMeasure:
    jsl $5d0800
    rep #$20
    pha
    sep #$20
    lda.b $2a
    bne Unchanged
    bra Match
.ORG $4010
ActionMeasure:
    jsl $5d0810
    rep #$20
    pha
    sep #$20
Match:
    lda.b $ac
    cmp.b #$fd
    bne Unchanged
    lda.b $4b
    cmp.b #8
    bne Unchanged
    rep #$20
    lda.b $aa
    cmp.w #$02a8
    beq MeasureStone
    cmp.w #$02b0
    beq MeasureDust
    cmp.w #$02b8
    beq MeasureCrystal
Unchanged:
    rep #$20
    pla
    sep #$20
    rtl
MeasureStone:
    pla
    sep #$20
    cmp.b #3
    bne Done
    lda.b #5
Done:
    rtl
MeasureDust:
    pla
    sep #$20
    cmp.b #4
    bne Done
    lda.b #5
    rtl
MeasureCrystal:
    pla
    sep #$20
    cmp.b #4
    bne Done
    ; The six-cell frame clips at 88 px. Seven leaves 104 px.
    lda.b #7
    rtl

.ORG $4060
Command:
    jsl $5d0840
    php
    rep #$30
    pha
    lda.b $7e
    cmp.w #$0404
    bne Return
    lda.b $2a
    and.w #255
    bne Return
    phy
    ldy.w #$8a30
    bra Common
.ORG $4080
Action:
    jsl $5d4180
    php
    rep #$30
    pha
    lda.b $7e
    cmp.w #$0105
    bne Return
    phy
    ldy.w #$8430
Common:
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Restore
    lda.b $4b
    and.w #255
    cmp.w #8
    bne Restore
    lda.b $aa
    cmp.w #$02a8
    beq Stone
    cmp.w #$02b0
    beq Dust
    cmp.w #$02b8
    beq Crystal
Restore:
    ply
Return:
    pla
    plp
    rtl
Stone:
    lda.b $80
    cmp.w #5
    bne Restore
    phx
    ldx.w #$4200
    lda.w #175
    bra Blit
Dust:
    lda.b $80
    cmp.w #5
    bne Restore
    phx
    ldx.w #$4360
    lda.w #175
    bra Blit
Crystal:
    lda.b $80
    cmp.w #7
    bne Restore
    phx
    ldx.w #$44c0
    lda.w #207
Blit:
    phb
    pha
    phy
    .db $54,$7e,$5d
    pla
    clc
    adc.w #$0200
    tay
    pla
    .db $54,$7e,$5d
    plb
    plx
    bra Restore
; Seven native cells cost an extra command upload interval if the entire
; Japanese underlay is also drawn. Restrict the disposable underlay to
; one complete glyph. Restore $4B and the native count after the pass.
.ORG $4100
Underlay:
    php
    rep #$20
    pha
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Native
    lda.b $2a
    bne Native
    lda.b $4b
    cmp.b #8
    bne Native
    rep #$20
    lda.b $7e
    cmp.w #$0404
    bne Native
    lda.b $aa
    cmp.w #$02a8
    beq StripStone
    cmp.w #$02b8
    bne Native
    lda.b $80
    cmp.w #7
    bne Native
    sep #$20
    lda.b #2
    sta.b $4b
    rep #$20
    pla
    plp
    jsl $ea0ee0
    php
    pha
    lda.b #8
    sta.b $4b
    phx
    ldx.w #860
AlignCrystal:
    dex
    bne AlignCrystal
    plx
    lda.b #4
    sta.b $64
    pla
    plp
    rtl
StripStone:
    lda.b $80
    cmp.w #5
    bne Native
    sep #$20
    lda.b #2
    sta.b $4b
    rep #$20
    pla
    plp
    jsl $ea0ee0
    php
    pha
    lda.b #8
    sta.b $4b
    lda.b #3
    sta.b $64
    pla
    plp
    rtl
Native:
    rep #$20
    pla
    plp
    jml $ea0ee0


.ORG $4180
ActionUnderlay:
    php
    rep #$20
    pha
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne StockAction
    lda.b $4b
    cmp.b #8
    bne StockAction
    rep #$20
    lda.b $aa
    cmp.w #$02a8
.IFDEF ATTACK_DIRECT
    bcc StockAction
    bne CheckAttack
.ELSE
    bne StockAction
.ENDIF
    lda.b $7e
    cmp.w #$0105
    bne StockAction
    lda.b $80
    cmp.w #5
    bne StockAction
    sep #$20
    lda.b #2
    sta.b $4b
    rep #$20
    pla
    plp
    jsl $5d0860
    php
    pha
    lda.b #8
    sta.b $4b
    lda.b #3
    sta.b $64
    pla
    plp
    rtl
StockAction:
    rep #$20
    pla
    plp
    jml $5d0860
.IFDEF ATTACK_DIRECT
; Celestial Dust and Everfrost Crystal are both drawn by the caller.
; The lower potion hooks cannot match either pointer. Keep the native
; action transfer and exit with the original accumulator and status.
CheckAttack:
    cmp.w #$02b8
    beq Direct
    cmp.w #$02b0
    bne StockAction
Direct:
    pla
    plp
    jml $fa5e20
.ENDIF
