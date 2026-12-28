; FF:2001 enters with A8 and X/Y16. The input cursor is already one byte
; past this name token. Keep the stock one-token-per-letter cadence even
; when a proportional label needs fewer 16-pixel output blocks.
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
.ORG VwfOrigin
    lda.b $7a
    cmp.b #$7e
    bne Japanese
    rep #$20
    lda.b $78
    cmp.w #$d56e
    bcc Other
    cmp.w #$d576
    bcs Other
    lda.b $7b
    cmp.w #$d576
    bcs Other
    cmp.b $78
    bcc Other
    ; Every selected letter must match the actual player's saved bytes.
    ; The leading uppercase marker also protects pre-existing kana names.
    sep #$20
    lda.w $d56d
    cmp.b #$e6
    bcc Mixed
    ldy.w #0
Check:
    lda.w $d56d,y
    cmp.w $f300,y
    bne Mixed
    cmp.b #$e6
    bcs Valid
    cmp.b #$51
    bcc Mixed
    cmp.b #$6b
    bcs Mixed
Valid:
    iny
    rep #$20
    tya
    clc
    adc.w #$d56d
    cmp.b $7b
    sep #$20
    bcc Check
    bra Start
Other:
    sep #$20
Japanese:
    ldx.b $90
    ldy.w #0
    jml $ff2006
Mixed:
    jml MixedName

Start:
    rep #$20
    ; Negative x is the clip on the left edge of the current block.
    lda.w #$d56e
    sec
    sbc.b $78
    asl a
    asl a
    asl a
    asl a
    ; Shift for an attached punctuation mark, then clear both tile buffers.
    jsl $455080
    nop
    jsl $542400
    nop
    nop
    nop
    ldy.w #0
Letter:
    lda.w $d56d,y
    and.w #$00ff
    tax
    lda.l $c52d00,x
    and.w #$00ff
Plot:
    tax
    lda.l $fa5a80,x
    and.w #$00ff
    sta.b $96
    clc
    adc.b $93
    bmi Advance
    ; Keep the last outline pixel if x + advance is exactly zero.
    phy
    txa
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Row:
    ; Same two 16-bit masks and left/right tile order as room.asm.
    lda.l $edd000,x
    sta.b $8d
    lda.l $edd002,x
    phx
    ldx.b $93
    bmi Left
    beq Placed
Right:
    lsr a
    lsr.b $8d
    dex
    bne Right
    bra Placed
Left:
    asl a
    asl.b $8d
    inx
    bne Left
Placed:
    plx
    sta.b $90
    sep #$20
    lda.b $8e
    ora.w $d33f,y
    sta.w $d33f,y
    lda.b $91
    ora.w $d340,y
    sta.w $d340,y
    lda.b $8d
    ora.w $d35f,y
    sta.w $d35f,y
    lda.b $90
    ora.w $d360,y
    sta.w $d360,y
    rep #$20
    inx
    inx
    inx
    inx
    iny
    iny
    cpy.w #32
    bne Row
    ply
    lda.b $93
    clc
    adc.b $96
Advance:
    sta.b $93
    bmi Continue
    cmp.w #16
    bcs Transfer
Continue:
    iny
    tya
    clc
    adc.w #$d56d
    cmp.b $7b
    bcc More
    bne Last
    ; The Sarah invitation has one comma immediately after the name.
    ; Compose it in the same line even if it crosses a tile boundary.
    jsr Invitation
    ; Alder intercepts the invitation. Preserve Plot and Letter addresses.
    jml $ed5c76
    .db $00
    jmp Plot
More:
    jmp Letter
Last:
    lda.b $78
    cmp.b $7b
    bne Complete
    jsr Invitation
    bcc Complete
    inc.w $d51d
    inc.w $d51d
Complete:
    lda.b $93
    bpl Transfer
    ; This block lies entirely after the end of the name. Discard only
    ; the local FF:1FD3 JSR return, bypassing the stock tile transfer.
    plx
    ldy.w $d5a5
    sep #$20
    jml $ff282c
Transfer:
    ldy.w $d5a5
    lda.w $d5c2,y
    and.w #$00ff
    beq Aligned
    lda.b $a5
    sta.b $a2
    sep #$20
    jsl $ff1f78
Aligned:
    sep #$20
    lda.b #0
    sta.w $d5b1,y
    jml $ff2066

Invitation:
    lda.b $77
    and.w #$00ff
    cmp.w #1
    bne No
    lda.w $d51b
    cmp.w #$084a
    bne No
    lda.w $d51f
    and.w #$00ff
    cmp.w #$00fc
    bne No
    lda.w $d51d
    cmp.w #$e59c
    bne No
    sec
    rts
No:
    clc
    rts
