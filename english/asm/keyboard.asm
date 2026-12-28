; Only the dedicated creation-screen draws and the original player-name fields
; call these routines. All unrelated Japanese strings keep their own readers.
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
.ORG $2860
Header:
    phx
    ldx.w #$2a00
    stx.b $75
    plx
    lda.b #$c5
    sta.b $77
    jmp English
.ORG $2870
Hint:
    phx
    ldx.w #$2a20
    stx.b $75
    plx
    lda.b #$c5
    sta.b $77
    jmp English
.ORG $2880
Player:
    php
    sep #$20
    lda.b $77
    cmp.b #$7e
    bne Stock
    rep #$20
    lda.b $75
    cmp.w #$f300
    bne Stock
    jsr HasEnglish
    bcc Stock
    plp
    jmp English
Stock:
    plp
    jmp $de2d
HasEnglish:
    sep #$20
    phx
    ldx.w #0
Scan:
    lda.l $7ef300,x
    cmp.b #$e6
    bcs Found
    inx
    cpx.w #8
    bne Scan
    clc
Found:
    plx
    rts
.ORG $28c0
Pick:
    ; 8-bit A and a zero-based keyboard cell. Capitalize the first
    ; player-entered letter even when the lower-case tab is selected.
    jsr HasEnglish
    bcs Keep
    lda.w $3d85
    beq Keep
    lda.b #$1f
    jsr $dd03
    ; The two native grids use different indices for several cells.
    stz.w $3d85
    jsr $8d01
    inc.w $3d85
    rts
Keep:
    jmp $8d01
.ORG $2900
English:
    php
    phx
    phy
    rep #$20
    ldy.w #0
    lda.b $06
    and.w #$00ff
    sta.b $12
    lda.b $0a
    sta.b $06
Cell:
    lda.b [$75],y
    and.w #$00ff
    asl a
    tax
    lda.l $c52b00,x
    beq Native
    sta.b $78
    sep #$20
    lda.b #NameBank
    sta.b $7a
    iny
    jsr $def5
    bra Advance
Native:
    lda.b [$75],y
    jsr $de62
Advance:
    rep #$20
    lda.b $06
    clc
    adc.w #$0040
    sta.b $06
    dec.b $12
    bne Cell
    ply
    plx
    plp
    rts
