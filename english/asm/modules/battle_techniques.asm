; Two hooks surround the existing weapon-name draw call. Prepare below
; replaces C2:380B. Techniques replaces C2:3813 before the row advances.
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
.ORG $e600
Techniques:
    php
    rep #$20
    pha
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Original
    lda.b $4b
    cmp.b #8
    bne CheckSkill
    jmp Bow
CheckSkill:
    cmp.b #10
    bne Original
    lda.b $80
    cmp.b #4
    bcc Original
    beq ShortPanel
    rep #$20
    lda.b $aa
    cmp.w #$286a
    beq Artful
    cmp.w #$28ed
    beq Demilune
    cmp.w #$29f0
    beq Tomahawk
ShortPanel:
    rep #$20
    lda.b $aa
    cmp.w #$2856
    beq Parry
Original:
    rep #$20
    pla
    plp
    lda.b $1e
    and.b #$ef
    rtl
Artful:
    lda.b $7e
    cmp.w #$0804
    bne Original
    phx
    ldx.w #174
CopyArtful:
    lda.l $ffe820,x
    sta.l $7e9230,x
    lda.l $ffe8d0,x
    sta.l $7e9430,x
    dex
    dex
    bpl CopyArtful
    plx
    bra Original
Demilune:
    lda.b $7e
    cmp.w #$0a04
    bne Original
    dec.b $aa           ; Restore the start of the ten-byte technique record
    phx
    ldx.w #174
CopyDemilune:
    lda.l $ffe980,x
    sta.l $7e9630,x
    lda.l $ffea30,x
    sta.l $7e9830,x
    dex
    dex
    bpl CopyDemilune
    plx
    bra Original
Tomahawk:
    lda.b $7e
    cmp.w #$0604
    bne Original
    phx
    ldx.w #174
CopyTomahawk:
    lda.l $ffeae0,x
    sta.l $7e8e30,x
    lda.l $ffeb90,x
    sta.l $7e9030,x
    dex
    dex
    bpl CopyTomahawk
    plx
    bra Original
Parry:
    lda.b $7e
    cmp.w #$0604
    bne Original
    phx
    ldx.w #142
CopyParry:
    lda.l $ffe700,x
    sta.l $7e8e30,x
    lda.l $ffe790,x
    sta.l $7e9030,x
    dex
    dex
    bpl CopyParry
    plx
    jmp Original

.ORG $ec80
Bow:
    rep #$20
    lda.b $aa
    cmp.w #$0498
    bne SkipBow
    lda.b $7e
    cmp.w #$0404
    bne SkipBow
    sep #$20
    lda.b $80
    cmp.b #4
    bcc SkipBow
    rep #$20
    phx
    ldx.w #142
CopyBow:
    lda.l $ffed00,x
    sta.l $7e8a30,x
    lda.l $ffed90,x
    sta.l $7e8c30,x
    dex
    dex
    bpl CopyBow
    plx
SkipBow:
    jmp Original
.ORG $ec40
Prepare:
    ; Drawing all three full Japanese rows and then replacing each one costs
    ; a frame on the four-row panel. After the native width scan, skip the
    ; first one-byte character of Demilune's temporary Japanese rendering.
    ; Only the English replacement reaches the screen.
    php
    rep #$20
    pha
    sep #$20
    lda.b $7a
    cmp.b #4
    bne Skip
    lda.b $7f
    cmp.b #10
    bne Skip
    lda.b $ac
    cmp.b #$fd
    bne Skip
    lda.b $4b
    cmp.b #10
    bne Skip
    lda.b $80
    cmp.b #5
    bcc Skip
    rep #$20
    lda.b $aa
    cmp.w #$28ec
    bne Skip
    inc.b $aa
Skip:
    rep #$20
    pla
    plp
    lda.b $7a
    sta.b $7e
    rtl
