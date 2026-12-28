; Former Japanese DMA setup, reused after the resident labels are installed.
; Both copies keep the original low word of every return PC.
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
.ORG $F836
DirectRedraw:
.if Inventory == 1
    jsr.w $FAA0
    jmp.w $F882
    nop
    nop
.else
    ldx.w #0
    stx.b $10
    jmp.w $F882
.endif
Title:
    jsl.l $FD9CB0
    lda.l $7EF016,x
    jml.l $FD7670
Profile:
    lda $05,s
    cmp.w #$C52E
    beq Prepare
    jmp.w $F8EC
Prepare:
.if Inventory == 1
    jsr.w $FA60
    nop
    nop
    nop
.else
    lda.w #$0540
    sta.w $2B26
.endif
    lda.b $0E
    jsl.l $FD7670
    pla
    sep #$20
    lda.b #$D3
    sta.w $3FDE
    jmp.w $F5E5
Digits:
    jsr.w $F8F8
    rep #$20
    rtl
Finish:
    ldx.w #$1000
    stx.w $2B24
    lda.b #$D3
    sta.w $3FDE
    rtl
