; Only C04 uses this two-frame update. Every starting value takes the
; same number of instructions and the same number of video transfers.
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
.ORG $f500
Points:
    php
    phx
    phy
    phb
    rep #$20
    jsl $5c3180
    ldx.w #$b6c0
    ldy.w #$2f68
    lda.w #1215
    .db $54,$7e,$5d
    lda.w #$0c00
    sta.w $2b26
    lda.w $f016
    asl a
    tax
    lda.l $5cf200,x
    tax
    ldy.w #$3428
    lda.w #127
    .db $54,$7e,$5c
    ldx.w #$3840
    ldy.w #$34a8
    lda.w #255
    .db $54,$7e,$5c
    lda.w $f01a
    and.w #255
    asl a
    tax
    lda.l $5cf400,x
    tax
    ldy.w #$35a8
    lda.w #255
    .db $54,$7e,$5c
    lda.w $f01c
    and.w #255
    asl a
    tax
    lda.l $5cf440,x
    tax
    ldy.w #$36a8
    lda.w #127
    .db $54,$7e,$5c
    ; The point references have a queue of their own in this frame.
    ldx.w #$fe00
    ldy.w #$3fde
    lda.w #98
    .db $54,$7e,$5c
    plb
    ply
    plx
    plp
    rtl

; Append after the 51-byte question map. Emit the two character cells
; even for a zero or blank row to keep the same timing for each branch.
.MACRO Pair
    lda.w #\2
    sta.w $4011+\1*11
    lda.w #2
    sta.w $4013+\1*11
    lda.w \3
    and.w #255
    .IF \1 == 14
        tax
        lda.l $5c3e40,x
    .ENDIF
    asl a
    asl a
    asl a
    tax
    .REPT 4 INDEX cell
        lda.l $5c3b00+cell*2,x
        sta.w $4014+\1*11+cell*2
    .ENDR
.ENDM
.ORG $fa00
Heading:
    jsl $5c3200
    php
    phx
    pha
    rep #$20
    Pair 0 $4895 $3d42
    Pair 1 $489c $3d43
    Pair 2 $4995 $4f81
    Pair 3 $49d5 $4f82
    Pair 4 $4a15 $4f83
    Pair 5 $4a55 $4f84
    Pair 6 $4a95 $4f85
    Pair 7 $4ad5 $4f86
    Pair 8 $4b15 $4f87
    Pair 9 $499d $f025
    Pair 10 $49dd $f026
    Pair 11 $4a1d $f027
    Pair 12 $4a5d $f028
    Pair 13 $4a9d $f029
    Pair 14 $4add $f01c
    lda.w #$00ff
    sta.w $40b6
    lda.w #216
    sta.b $10
    sep #$20
    pla
    plx
    plp
    rtl
