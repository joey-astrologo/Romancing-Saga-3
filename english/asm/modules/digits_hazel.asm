; Equipment only. The field dispatcher has already distinguished the
; profile and the equipment panel. Reuse the original palette evaluator.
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
.ORG $0000
; E3:F854, replacement for field-only branch
    lda.w #$0380
    sta.w $2b26
    lda.b $0e
    jsl $fd7670
    pla                 ; drop the short return to the native LP draw
    sep #$20
    lda.b #$d3
    sta.w $3fde
    jmp $f571
; E3:F86B
Colour:
    jsr $f8f8
    rep #$20
    rtl
; E3:F871. Publish only after the full overlay wait has completed.
    ldx.w #$1000
    stx.w $2b24
    lda.b #$d3
    sta.w $3fde
    rtl
.ORG $0030
; FD:7670. A16 HP, X16 actor. Both initial and direct redraws.
Start:
    jsl $ea4bbb
    phx
    phy
    lda.l $7ef018,x
    pha
    ldx.w #126
Clear:
    .REPT 2 INDEX i
        stz.w $2da8+128*i,x
    .ENDR
    dex
    dex
    bpl Clear
    ldx.w #22
    jsr $7670+Pair-Start
    pla
    pha
    xba
    ldx.w #134
    jsr $7670+Pair-Start
    ldx.w #38
Copy:
    lda.l $fd9dc8,x
    sta.w $3fde,x
    dex
    dex
    bpl Copy
    ldy.w #26
    sty.b $10
    pla
    sep #$20
    jsl $e3f86b
    ldy.w #37
    sty.b $10
    ply
    plx
    rtl
Pair:
    phx
    and.w #127
    cmp.w #100
    bcc InRange
    lda.w #99
InRange:
    ldx.w #0
    cmp.w #10
    bcc Tens
    ldx.w #3
Again:
    sbc.w #10
    inx
    inx
    inx
    cmp.w #10
    bcs Again
Tens:
    pha
    lda.l $cce9bc,x
    sta.b $38
    lda.l $cce9bd,x
    sta.b $39
    pla
    sta.b $3b
    asl a
    adc.b $3b
    tax
    lda.l $cce9bf,x
    sta.b $3b
    lda.l $cce9c0,x
    sta.b $3c
    plx
    ldy.w #0
    lda.w #0
    sep #$20
; The first pair uses columns 1, 2, 3. The second uses 0, 1, 2.
; Column 1 to column 2 crosses a 16x16 cell and advances 48 bytes.
Row:
    lda.b [$38],y
    lsr a
    lsr a
    sta.w $2da8,x
    lda.b [$38],y
    .REPT 6
        asl a
    .ENDR
    sta.b $3e
    lda.b [$3b],y
    .REPT 4
        lsr a
    .ENDR
    ora.b $3e
    cpx.w #128
    bcs Right
    sta.w $2dd8,x
    bra Last
Right:
    sta.w $2db8,x
Last:
    lda.b [$3b],y
    .REPT 4
        asl a
    .ENDR
    sta.w $2de8,x
    inx
    inx
    iny
    cpy.w #5
    bne Next
    txa
    clc
    adc.b #16
    tax
Next:
    cpy.w #10
    bne Row
    rep #$20
    rts

.ORG $0110
; FD:9DC8
; The FF first byte keeps the packet private until the caller commits
; it by writing D3. At $10 = 26 the existing low-LP evaluator reaches
; just the current pair. At 37 the next draw appends after maximum LP.
Packet:
    .DB $ff,$48,$03,$24,$22,$26,$22,$18,$22,$1a,$22,$1c,$22,$1e,$22
    .DB $d9,$48,$02,$28,$22,$2a,$22,$2c,$22,$2e,$22
    .DB $dc,$48,$02,$30,$22,$32,$22,$34,$22,$36,$22,$ff,$00,$00
