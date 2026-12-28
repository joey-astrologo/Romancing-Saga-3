; First-depth names after the 84B guard. Preserve prior handling on a miss.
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
.ORG $9040
    lda.w $d520
    cmp.l $679180
    bne Old
    lda.w $d51b
    cmp.w #$0840
    bne Old
    ldx.w #0
Next:
    lda.w $d51d
    cmp.l $679190,x
    beq Found
    txa
    clc
    adc.w #10
    tax
    cpx.w #40
    bcc Next
Old:
    jml $5d7a60
Found:
    lda.b $7b
    cmp.l $679194,x
    bne Old
    lda.w $d56d
    cmp.l $679196,x
    bne Old
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $679198,x
    bne Old
    lda.b $78
    cmp.b $7b
    beq Draw
    bcs Old
Draw:
    sec
    sbc.w #$d56e
    bcc Old
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $679192,x
    tax
    ldy.w #0
Copy:
    lda.l $670000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
; Edited Monika begins after the end of "that " in the same partial block.
.ORG $9100
    cmp.l $679180
    bne Prior
    lda.w $d51b
    cmp.w #$0840
    bne Done
    lda.w $d51d
    cmp.l $679182
    beq First
    cmp.l $679184
    beq First
    cmp.l $679186
    bne Done
    lda.w #$fffa
    ldy.w $f301
    cpy.w #$5050
    beq Set
    sec
    sbc.w #16
Set:
    clc
    adc.b $93
    sta.b $93
Done:
    rtl
Prior:
    jml $5d1a70
First:
    lda.w #10
    clc
    adc.b $93
    sta.b $93
    lda.b $78
    cmp.w #$d56e
    bne Done
    ldx.w #62
Carry:
    lda.l $6795c0,x
    sta.w $d33f,x
    dex
    dex
    bpl Carry
    rtl


; Preserve the time to Pidona, Sinon and Yew on the slow ROM bus.
; The duplicate compares are deliberate. First the Pidona hit in 64
; master clocks, matching CMP long and an untaken branch in 5D.
.ORG $9600
    cmp.w #$2783
    bne OtherLimit
    cmp.w #$2783
    lda.w $d51b
    cmp.w #$0b4b
    bne PidonaDone
    lda.w $d51d
    cmp.l $5d1d36
    beq PidonaStart
    cmp.l $5d1d38
    beq PidonaStart
    cmp.l $5d1d3a
    beq PidonaSecond
PidonaDone:
    rtl
PidonaStart:
    jmp PidonaFirst
    .db $ea,$ea,$ea,$ea
PidonaSecond:
    jmp PidonaOffset
.ORG $9640
PidonaFirst:
    lda.w #9
    clc
    adc.b $93
    sta.b $93
    lda.b $78
    cmp.w #$d56e
    bne PidonaExit
    ldx.w #62
PidonaFill:
    lda.l $5d1cb0,x
    sta.w $d33f,x
    dex
    dex
    bpl PidonaFill
PidonaExit:
    rtl
.ORG $9660
PidonaOffset:
    lda.w #$fff9
    ldy.w $f301
    cpy.w #$5050
    beq PidonaSet
    sec
    sbc.w #16
PidonaSet:
    clc
    adc.b $93
    sta.b $93
    rtl

; Two taken branches and three NOPs give 166 clocks to Sinon.
; The old miss path to Yew takes 204 clocks including the JML.
OtherLimit:
    cmp.w #$b8e5
    beq Sinon
    cmp.w #$8fe2
    beq Storm
    cmp.w #$b8e5
    bne Fallback
Fallback:
    jml $534740
Sinon:
    nop
    nop
    nop
    jml $5d3106
Storm:
    jml $679100
