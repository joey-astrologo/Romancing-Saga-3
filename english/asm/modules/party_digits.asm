; Paired party-list study. HP and LP occupy the last 128 bytes of
; each eligible name's 512-byte upload, in four half-height cells.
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
.ORG $7000
Names:
    jsr Check
    bcc Next
    phx
    phy
    phb
    txa
    asl a
    asl a
    clc
    adc.w #$2ca8
    tay
    lda.w $f018,x
    and.w #127
    .REPT 6
        asl a
    .ENDR
    ora.w #$8000
    pha
    lda.w $f016,x
    .REPT 6
        asl a
    .ENDR
    tax
    lda.w #63
    .db $54,$7e,$5f
    plx
    lda.w #63
    .db $54,$7e,$5e
    plb
    ply
    plx
Next:
    txa
    clc
    adc.w #$0080
    rtl

; Limit reuse to English keyboards and exact originals of the eight
; localized heroes. Other actors and legacy names keep the full field.
Check:
    cpx.w #$0300
    bcs Reject
    lda.w $f016,x
    cmp.w #1000
    bcs Reject
    lda.w $f000,x
    and.w #255
    cmp.w #8
    bcs Reject
    cpx.w #0
    bne Accept
    asl a
    asl a
    asl a
    tax
    lda.w $f300
    and.w #255
    cmp.w #$e6
    bcs Lead
    lda.l $fd1480,x
    cmp.w $f300
    bne Other
    lda.l $fd1482,x
    cmp.w $f302
    bne Other
    lda.l $fd1484,x
    cmp.w $f304
    bne Other
    lda.l $fd1486,x
    cmp.w $f306
    bne Other
Lead:
    ldx.w #0
Accept:
    sec
    rts
Other:
    ldx.w #0
Reject:
    clc
    rts

.ORG $7100
Initial:
    lda.w $f016,x
    sta.b $0e
    lda.w $f018,x
    sta.b $12
    jsr Check
    bcs Compact
    ; Native renderer returns via the stock C5:2E7F RTL.
    pea.w $2e7e
    jml $c5d07a
Compact:
    jsr Map
    ; Redirect the two vacated cells on the name row to blank tiles.
    lda.b $06
    sec
    sbc.w #$3a
    sta.l $002116
    lda.w #$2000
    sta.l $002118
    sta.l $002118
    lda.b $06
    sec
    sbc.w #$1a
    sta.l $002116
    lda.w #$2000
    sta.l $002118
    sta.l $002118
    rtl
Map:
    ; Preserve the palette thresholds used by the LP field.
    lda.b $12
    and.w #$7f7f
    sta.b $12
    lda.b $06
    sta.w $3fde
    lda.w #8
    sta.w $3fe0
    lda.w #$21a6
    sta.w $3fe1
    lda.w #0
    sta.w $3fe3
    sta.w $3fe7
    sta.w $3feb
    sta.w $3fef
    sta.w $3ff3
    sta.w $3ff7
    sta.w $3ffb
    sta.w $3fff
    lda.w #$2000
    sta.w $3fed
    sta.w $3ffd
    lda.w #255
    sta.w $4001
    lda.b $3c
    sec
    sbc.w #8
    ora.w #$2000
    sta.w $3fe5
    inc a
    inc a
    sta.w $3fe9
    sep #$20
    lda.b #$20
    sta.b $45
    stz.b $44
    lda.b #0
    sta.l $004205
    lda.b #$20
    sta.b $47
    lda.b $13
    sta.l $004204
    cmp.b $12
    beq Color
    lda.b $12
    sta.l $004206
    lda.b #$24
    sta.b $45
    .REPT 5
        nop
    .ENDR
    lda.l $004214
    cmp.b #4
    bcc Color
    lda.b #$28
    sta.b $45
Color:
    rep #$20
    lda.w #$01a8
    ora.b $44
    sta.w $3ff1
    lda.b $3c
    sec
    sbc.w #4
    ora.b $44
    sta.w $3ff5
    inc a
    inc a
    sta.w $3ff9
Ready:
    ldy.w #35
    rts

.ORG $7300
Refresh:
    lda.w $f016,x
    sta.b $0e
    lda.w $f018,x
    sta.b $12
    jsr Check
    bcs Update
    pea.w $2e7e
    jml $c5d07a
Update:
    lda.b $3c
    pha
    txa
    lsr a
    lsr a
    clc
    adc.w #$0106
    sta.b $3c
    ; Consumables can change current LP. Refresh its four tiles from
    ; the live value in the update window before the native map upload.
    sec
    sbc.w #4
    asl a
    asl a
    asl a
    sta.l $002116
    lda.b $12
    and.w #127
    .REPT 6
        asl a
    .ENDR
    tax
    .REPT 32 INDEX line
        lda.l $5e8000+line*2,x
        sta.l $002118
    .ENDR
    jsr Map
    pla
    sta.b $3c
    rtl

; The save preview shares the lead name in VRAM with the main menu.
; Leave both digit cells out of that name, but preserve all eight cells
; when this actor is using the stock layout.
.ORG $7500
SaveWidth:
    phx
    rep #$20
    ldx.w #0
    jsr Check
    sep #$20
    plx
    lda.b #8
    bcc FullName
    lda.b #6
FullName:
    sta.b $0c
    rtl
