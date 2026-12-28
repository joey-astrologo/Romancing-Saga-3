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

.ORG $db70
; C2:CDDE. The MP message shares the ending at FD:9A5E. Require
; either selector 0 (WP) or 1 (MP) in the measured solo bubble.
Gain:
    jsl $feaada
    php
    rep #$20
    pha
    lda.b $aa
    cmp.w #$9a5e
    bne EndGain
    lda.b $7e
    cmp.w #$0d16
    bne EndGain
    lda.b $80
    cmp.w #9
    bne EndGain
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne EndGain
    lda.b $3d
    cmp.b #2
    bcs EndGain
    rep #$20
    phx
    ldx.w #238
GainLoop:
    lda.l $ef5f00,x
    sta.l $7e9ce0,x
    lda.l $ef5c0a,x
    sta.l $7e9ee0,x
    dex
    dex
    bpl GainLoop
    ; M and W have the same advance. Replace only two tiles per strip.
    lda.b $3d
    and.w #$ff
    beq PopGain
    ldx.w #30
MagicLoop:
    lda.l $ef2862,x
    sta.l $7e9d00,x
    lda.l $ef2882,x
    sta.l $7e9f00,x
    dex
    dex
    bpl MagicLoop
PopGain:
    plx
EndGain:
    rep #$20
    pla
    plp
    rtl

.ORG $dc00
; Tail of Willow's ordinary gold renderer, relocated to EF:952D.
; Keep Willow's saved digit and first 32 pixels of "aurum".
Singular:
    sep #$20
    lda.b $1a
    cmp.b #1
    bne EndGold
    lda.l $7e09d7
    cmp.b #1
    bne EndGold
    rep #$20
    ldx.w #94
CoinLoop:
    lda.l $ea4deb,x
    sta.l $7e8aa0,x
    lda.l $ea5373,x
    sta.l $7e8ca0,x
    dex
    dex
    bpl CoinLoop
EndGold:
    rep #$20
    ply
    plx
    pla
    plp
    rtl

.ORG $dc40
; C2:CEE6. Match the ordinary item message, slots DC and DB,
; and observed five-cell panel. Each strip includes the left border.
Item:
    jsl $feaada
    php
    rep #$20
    pha
    lda.b $aa
    cmp.w #$9a72
    bne EndItem
    lda.b $7e
    cmp.w #$0604
    bne EndItem
    lda.b $80
    cmp.w #5
    bne EndItem
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne EndItem
    lda.b $46
    cmp.b #$dc
    beq Scale
    cmp.b #$db
    bne EndItem
Scale:
    rep #$20
    phx
    ldx.w #174
ItemLoop:
    lda.l $e3f94c,x
    sta.l $7e8a30,x
    lda.l $eff84b,x
    sta.l $7e8c30,x
    lda.l $fafccd,x
    sta.l $7e8e30,x
    lda.l $d9ef40,x
    sta.l $7e9030,x
    dex
    dex
    bpl ItemLoop
    ; The two scale names share the last five tiles of each strip.
    lda.b $46
    and.w #$ff
    cmp.w #$db
    bne PopItem
    ldx.w #78
FishLoop:
    lda.l $ee3700,x
    sta.l $7e8e40,x
    lda.l $ef1b85,x
    sta.l $7e9040,x
    dex
    dex
    bpl FishLoop
PopItem:
    plx
EndItem:
    rep #$20
    pla
    plp
    rtl
