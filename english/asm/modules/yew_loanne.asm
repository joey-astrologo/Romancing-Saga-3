; Bank 53, after the two Loanne victory checks have missed. The live
; keyboard takes the old path unless both the caller and limit match.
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
.ORG $4600
    lda.w $d520
    cmp.w #Limit
    bne Old
    lda.w $d51b
    cmp.w #$0b4a
    bne Old
    ldx.w #0
Next:
    lda.w $d51d
    cmp.l $534800,x
    beq Found
    txa
    clc
    adc.w #10
    tax
    cpx.w #40
    bcc Next
Old:
    jml $54212a
Found:
    lda.b $7b
    cmp.l $534804,x
    bne Old
    lda.w $d56d
    cmp.l $534806,x
    bne Old
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $534808,x
    bne Old
    lda.b $78
    cmp.b $7b
    beq Index
    bcs Old
Index:
    sec
    sbc.w #$d56e
    bcc Old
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
    adc.l $534802,x
    tax
    ldy.w #0
Draw:
    lda.l $530000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Draw
    jml $fa5cac

; The keyboard renderer already checks bank 53, depth one and player bytes.
.ORG $4700
    cmp.w #Limit
    bne Fallback
    lda.w $d51b
    cmp.w #$0b4a
    bne Fallback
    lda.w $d51d
    cmp.w #Khalid
    bne Fallback
    lda.w #$10
    jml $c6a287
Fallback:
    jml $ef87c0

; The static prefix ends at 16 pixels plus a four-pixel space. Restore
; the last column of its outline in the first cell of the live name.
.ORG $4740
    cmp.w #Limit
    bne Done
    lda.w $d51b
    cmp.w #$0b4a
    bne Done
    lda.w $d51d
    cmp.w #Khalid
    bne Done
    lda.b $93
    clc
    adc.w #4
    sta.b $93
    lda.b $78
    cmp.w #$d56e
    bne Done
    ldx.w #62
Prefix:
    lda.l $534840,x
    sta.w $d33f,x
    dex
    dex
    bpl Prefix
Done:
    rtl
