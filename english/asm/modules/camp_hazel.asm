; The caller has checked the bank, depth, event 853 and script limit.
; Return Z for Monika. A nonzero result asks for the native reader.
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
.ORG $8c40
    lda.w $d522
    cmp.w #$74d1
    beq Return
    cmp.w #Town
    beq Location
    cmp.w #Question
    beq Name
    cmp.w #Thanks
    bne Return
Name:
    lda.b $7b
    cmp.w #$d571
    bne Return
    lda.w $d56d
    cmp.w #$e595
    bne Return
    lda.w $d56f
    cmp.w #$8ea0
    bne Return
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #4
    bcs Native
    cmp.w #3
    beq Fill
    ldx.w #$cac0
    bra Base
Location:
    lda.b $7b
    cmp.w #$d572
    bne Return
    lda.w $d56d
    cmp.w #$d9e3
    bne Return
    lda.w $d56f
    cmp.w #$aae5
    bne Return
    lda.w $d570
    cmp.w #$83aa
    bne Return
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #5
    bcs Native
    cmp.w #3
    bcs Fill
    ldx.w #$c440
    bra Base
Fill:
    jmp Blank
Native:
    lda.w #1
Return:
    rtl
; The first two blocks already appear in existing name and place masks.
Base:
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $d33f
    txa
    clc
    adc.w $d33f
    tax
Copy:
    ldy.w #0
Loop:
    lda.l $ed0000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Loop
    cpx.w #$c500
    beq EndPlace
    cpx.w #$cb80
    bne Draw
EndName:
    ldx.w #$8da0
    lda.w $d522
    cmp.w #Question
    beq Punctuated
    ldx.w #$8dc0
    bra Punctuated
EndPlace:
    ldx.w #$8de0
Punctuated:
    ldy.w #32
Suffix:
    lda.l $ef0000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Suffix
    bra Draw
Blank:
    ldx.w #62
Clear:
    stz.w $d33f,x
    dex
    dex
    bpl Clear
Draw:
    ; Bypass the JSL return and let the existing renderer complete the draw.
    pla
    sep #$20
    pla
    rep #$20
    jml $fa5cac

; The existing Latin keyboard renderer has checked the invitation comma
; and Julian's period. Only these two replies gain terminal punctuation.
.ORG $8d30
    lda.b $77
    and.w #$00ff
    cmp.w #2
    bne Last
    lda.w $d51b
    cmp.w #$0853
    bne Last
    lda.w $d524
    and.w #$00ff
    cmp.w #$ef
    beq Active
    cmp.w #$43
    bne Last
Active:
    lda.w $d525
    cmp.w #Limit
    bne Last
    lda.w $d522
    cmp.w #Question
    beq Ask
    cmp.w #Thanks
    bne Last
    lda.w #$0010
    jml $c6a287
Ask:
    lda.w #$001d
    jml $c6a287
Last:
    jml $c6a31c
