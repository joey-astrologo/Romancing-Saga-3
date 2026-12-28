; The previous fallback has already checked first depth and bank 53.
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
.ORG $19b0
    lda.w $d520
    cmp.l $5d1d30
.IFDEF BASIL
    ; Preserve the short path from 84C and the Myules ferry.
    bcc Old
    bne Later
.ELSE
    bne Old
.ENDIF
    lda.w $d51b
    cmp.w #$0b4b
    bne Old
    lda.b $7b
    cmp.w #$d571
    bne Old
    lda.w $d56d
    cmp.w #$e595
    bne Old
    lda.w $d56f
    cmp.w #$8ea0
    bne Old
    ldx.w #$1aa0
    lda.w $d51d
    cmp.l $5d1d32
    beq Select
    ldx.w #$1ba0
    cmp.l $5d1d34
    bne Old
Select:
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #4
    bcs Old
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $96
    txa
    clc
    adc.b $96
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
Old:
    jml $54212a
.IFDEF BASIL
Later:
    jml $5d5400
.ENDIF

; The editable name path must append the same comma.
.ORG $1a30
    lda.w $d520
    cmp.l $5d1d30
    bne Fallback
    lda.w $d51b
    cmp.w #$0b4b
    bne Fallback
    lda.w $d51d
    cmp.l $5d1d34
    beq Comma
    cmp.l $5d1d36
    beq Comma
    cmp.l $5d1d38
    beq Comma
    cmp.l $5d1d3a
    bne Fallback
Comma:
    lda.w #$001c
    jml $c6a287
Fallback:
    jml $ef87c0

; Exact position for a typed name following Master.
.ORG $1a70
    cmp.l $5d1d30
    bne Prior
    lda.w $d51b
    cmp.w #$0b4b
    bne Done
    lda.w $d51d
    cmp.l $5d1d36
    beq Start
    cmp.l $5d1d38
    beq Start
    cmp.l $5d1d3a
    beq Second
Done:
    rtl
Start:
    jmp First
Prior:
    jml $534740
Second:
    jmp Offset
.ORG $1d10
Offset:
    lda.w #$fff9
    ldy.w $f301
    cpy.w #$5050
    beq Set
    sec
    sbc.w #16
Set:
    clc
    adc.b $93
    sta.b $93
    rtl

.ORG $1cf0
First:
    lda.w #9
    clc
    adc.b $93
    sta.b $93
    lda.b $78
    cmp.w #$d56e
    bne Exit
    ldx.w #62
Fill:
    lda.l $5d1cb0,x
    sta.w $d33f,x
    dex
    dex
    bpl Fill
Exit:
    rtl
