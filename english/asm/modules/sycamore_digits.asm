; Use the existing five-place Funds map. Four of its cells now point
; into blank cells in the main menu's 44-cell graphics packet.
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
; First and second 8-pixel columns of a masked numeral. The right
; column sometimes falls into the next 16-pixel cell.
.MACRO Digit
    lda.w $3fde-\1,y
    and.w #$00ff
    .REPT 5
        asl a
    .ENDR
    tax
    .REPT 16 INDEX row
        .IF row > 1
        lda.l $5c4000+\2*$600+row*2,x
        .IF \3 == 1
            ora.w \4+(row&8)*2+row*2
        .ENDIF
        sta.w \4+(row&8)*2+row*2
        lda.l $5c4020+\2*$600+row*2,x
        sta.w \5+(row&8)*2+row*2
        .ENDIF
    .ENDR
.ENDM
.ORG $1600
Refresh:
    php
    rep #$30
    phx
    phb
    ldx.w #$2000
    ldy.w #$2b28
    lda.w #$0aff
    .db $54,$7e,$5c
    lda.w #22
    sta.b $06
    lda.w #24
    sta.b $08
    lda.w #$4400
    sta.b $0a
    lda.w #5
    sta.b $0c
    lda.w $f31a
    sta.b $0e
    stz.b $10
    phk
    pea.w Paint-1
    pea.w $2e7e
    jml $c5cba8
Paint:
    Digit 20 1 0 $2cb8 $2ce8
    Digit 16 2 1 $2ce8 $2cf8
    Digit 12 3 1 $2cf8 $2da8
    Digit 8 4 0 $2db8 $2de8
    Digit 4 5 1 $2de8 $2df8
    ; Restore Snes9x travel timing on the ordinary 100-aurum route.
    .REPT 7
        nop
    .ENDR
    .REPT 4
        lda.b $10
    .ENDR
    plb
    plx
    ldy.w #$f510
    plp
    rtl
