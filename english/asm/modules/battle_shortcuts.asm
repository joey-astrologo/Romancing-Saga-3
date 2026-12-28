; Defend and Flee bypass the ordinary command loop. Both handlers leave
; FE:AADA in place and preserve its returned A (including the high byte).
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
.ORG $6800
Shortcut:
    jsr Underlay
    php
    rep #$30
    pha
    jsr Position
    bcc Done
    lda.b $aa
    cmp.w #$9b16
    beq Defend
    cmp.w #$9a00
    bne Done
    phx
    ldx.w #$6ac0
    bra Paint
Defend:
    phx
    ldx.w #$6a00
Paint:
    phy
    phb
    lda.b $2a
    and.w #$ff
    xba
    asl a
    asl a
    clc
    adc.w #$8a30
    tay
    lda.w #95
    .db $54,$7e,$5e
    tya
    clc
    adc.w #$01a0
    tay
    lda.w #95
    .db $54,$7e,$5e
    plb
    ply
    plx
Done:
    pla
    plp
    rtl

.ORG $6880
Cancel:
    jsr Underlay
    php
    rep #$30
    pha
    jsr Position
    bcc Keep
    ; Continue through the existing weapon handler after its native call.
    ; Longsword normally skips the native draw and needs its own copy here.
    lda.b $aa
    cmp.w #$02c0
    beq Sword
    cmp.w #$28ec
    bne Restore
    lda.b $7e
    cmp.w #$0a04
    bne Keep
    lda.b $80
    cmp.w #5
    bne Keep
    sep #$20
    inc.b $aa
    jsl $5d4060
    rep #$20
    bra Keep
Restore:
    sep #$20
    jsl $ffe176
    jsl $5d4060
    rep #$20
Keep:
    pla
    plp
    rtl
Sword:
    lda.b $80
    cmp.w #4
    bne Keep
    phx
    phy
    phb
    ldx.w #$e360
    ldy.w #$8a30
    lda.w #143
    .db $54,$7e,$ff
    ldy.w #$8c30
    lda.w #143
    .db $54,$7e,$ff
    plb
    ply
    plx
    bra Keep

.ORG $6900
; On wide panels a full two-glyph underlay pushes the clock update past
; VBlank. Draw only the second glyph at its original position. Save the
; byte limit and measurement flags, restore the source and count on exit.
Underlay:
    php
    rep #$20
    pha
    jsr Position
    bcc Native
    lda.b $aa
    cmp.w #$9b16
    beq Shorter
    cmp.w #$9a00
    beq Shorter
    cmp.w #$02c0
    bne Native
    lda.b $80
    cmp.w #4
    bne Native
Shorter:
    pla
    plp
    lda.b $4b
    pha
    lda.b $1e
    pha
    and.b #$ef
    sta.b $1e
    lda.b #2
    sta.b $4b
    inc.b $aa
    inc.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    pla
    sta.b $1e
    pla
    sta.b $4b
    dec.b $aa
    dec.b $aa
    dec.b $7e
    dec.b $7e
    inc.b $64
    ; Match the original draw window. Longsword uses a longer copy.
    ldx.w #1800
    lda.b $aa
    cmp.b #$c0
    bne Pause
    ldx.w #1625
Pause:
    dex
    bne Pause
    lda.b $ac
    ldx.b $aa
    rts
Native:
    pla
    plp
    jsl $feaada
    rts

.ORG $6990
Position:
    lda.b $ac
    and.w #$ff
    cmp.w #$fd
    bne No
    lda.b $80
    cmp.w #3
    bcc No
    lda.b $2a
    and.w #$ff
    cmp.w #4
    bcs No
    xba
    asl a
    clc
    adc.w #$0404
    cmp.b $7e
    bne No
    sec
    rts
No:
    clc
    rts
