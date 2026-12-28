; Only the destination cursor uses this path. D=0300, DB=7F.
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
.ORG $0400
; C3:3EAC. A holds the destination ID. Use the native 16-pixel
; tile transfer and restore the original mode before leaving.
    tax
    jsr $1f14
    lda.b $ed
    pha
    lda.b #1
    sta.b $ed
    jsl $790600
    lda.b #$7c
    trb.b $eb
    lda.b #$10
    tsb.b $eb
Next:
    jsl $790700
    jsr $0705
    jsr $0857
    inc.b $db
    dec.b $d9
    bne Next
    pla
    sta.b $ed
    nop
    nop
    nop
.ORG $0600
    rep #$20
    txa
    and.w #$00ff
    asl a
    tax
    ; Preserve the busy time for the destination so a held direction
    ; advances the cursor on the same polls. No additional input reads.
    lda.l $790300,x
    tay
Delay:
    dey
    bne Delay
    txa
    asl a
    tax
    lda.l $790400,x
    sta.b $d6
    sep #$20
    lda.l $790402,x
    sta.b $d9
    ; Limit the start column so all tiles fit in the visible 28 columns.
    lda.l $790403,x
    cmp.b $de
    bcs Fits
    sta.b $de
    sta.b $e4
Fits:
    lda.b $de
    cmp.b #2
    bcs Vertical
    lda.b #2
    sta.b $de
    sta.b $e4
Vertical:
    lda.b $dc
    cmp.b #23
    bcc Height
    lda.b #23
    sta.b $dc
    sta.b $e1
Height:
    rtl
.ORG $0700
    rep #$20
    lda.b $db
    and.w #$00ff
    asl a
    asl a
    asl a
    sta.b $ee
    asl a
    asl a
    tay
    ldx.b $d6
    sep #$20
    lda.b #16
    sta.b $da
    rep #$20
Copy:
    lda.l $790000,x
    sta.w $00be,y
    lda.l $790020,x
    sta.w $02de,y
    inx
    inx
    iny
    iny
    sep #$20
    dec.b $da
    rep #$20
    bne Copy
    txa
    clc
    adc.w #32
    sta.b $d6
    sep #$20
    rtl
