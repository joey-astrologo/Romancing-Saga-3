; Only entered on the upper-half branch of the 53/55 marker dispatcher.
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
.ORG $1000
    cmp.w #$9c00
    bcc Invalid
    cmp.w #Limit
    bcs Invalid
    ; Intentional timing branch. On the verified replay Extra is zero,
    ; so the last block still falls through one CPU cycle earlier.
    cmp.w #LastCell
    bne Mark
    .REPT Extra
        nop
    .ENDR
Mark:
    sec
    sbc.w #$9c00
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b $7a
    cmp.b #$53
    bne Pop
    lda.l $5d1100,x
    jml $41581f
Pop:
    plx
Invalid:
    sep #$20
    jml $fa5b10

; First-depth 53 return following the inn and door name guards.
; B4B is the last nested event on the way to this welcome.
.ORG $1040
    lda.w $d520
    cmp.w #Limit
    bne Old
    lda.w $d51b
    cmp.w #$0b4b
    bne Old
    ldx.w #0
Next:
    lda.w $d51d
    cmp.l $5d1280,x
    beq Found
    txa
    clc
    adc.w #10
    tax
    cpx.w #80
    bcc Next
Old:
    jml $54212a
Found:
    lda.b $7b
    cmp.l $5d1284,x
    bne Old
    lda.w $d56d
    cmp.l $5d1286,x
    bne Old
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $5d1288,x
    bne Old
    lda.b $78
    cmp.b $7b
    beq Index
    bcs Old
Index:
    sec
    sbc.w #$d56e
    bcc Old
    ; The title is two double-byte characters.
    cpx.w #20
    bne Single
    lsr a
Single:
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $5d1282,x
    tax
    ldy.w #0
Copy:
    lda.l $5d0000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac

; Edited names. The older punctuation fallback has already verified the
; bank and the active keyboard buffer. Each of three names has a long
; form and a short form spanning two calls.
.ORG $10c0
    lda.w $d520
    cmp.w #Limit
    bne Other
    jsr Find
    bcc Other
    lda.l $5d3486,x
    jml $c6a287
Other:
    jml $ef87c0
Find:
    lda.w $d51b
    cmp.w #$0b4b
    bne Missing
    lda.w $d51d
    ldx.w #0
Compare:
    cmp.l $5d3480,x
    beq Match
    pha
    txa
    clc
    adc.w #8
    tax
    pla
    cpx.w #72
    bcc Compare
Missing:
    clc
    rts
Match:
    sec
    rts

; Existing 84C/84D clear routine has verified first depth in bank 53.
.ORG $3380
    cmp.w #Limit
    bne Prior
    jsr Find
    bcc Done
    lda.l $5d3482,x
    bpl Position
    ldy.w $f301
    cpy.w #$5050
    beq Position
    sec
    sbc.w #16
Position:
    clc
    adc.b $93
    sta.b $93
    lda.b $78
    cmp.w #$d56e
    bne Done
    lda.l $5d3484,x
    beq Done
    tax
    ldy.w #0
Carry:
    lda.l $5d0000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Carry
Done:
    rtl
Prior:
    jml $534740
