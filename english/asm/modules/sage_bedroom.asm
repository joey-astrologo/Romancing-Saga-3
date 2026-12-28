; Castle guest scene. X/Y are 16-bit, A is 8-bit on the ferry reader miss.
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
.ORG $ca40
    rep #$20
    jsr Scene
    bcc Reject
    ldx.w #0
Find:
    lda.w $d522
    cmp.l $5dcc10,x
    beq Found
    txa
    clc
    adc.w #10
    tax
    cpx.w #30
    bcc Find
Reject:
    sep #$20
    jml $fa5b90
Found:
    lda.b $7b
    cmp.l $5dcc14,x
    bne Reject
    lda.w $d56d
    cmp.l $5dcc16,x
    bne Reject
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $5dcc18,x
    bne Reject
    lda.b $78
    cmp.b $7b
    beq Draw
    bcs Reject
Draw:
    sec
    sbc.w #$d56e
    bcc Reject
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $5dcc12,x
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
Scene:
    lda.w $d51b
    cmp.w #$04dd
    bne Miss
    lda.b $77
    and.w #$ff
    cmp.w #2
    bne Miss
    lda.w $d524
    and.w #$ff
    cmp.w #$53
    bne Miss
    lda.w $d525
    cmp.l $5dcc00
    bne Miss
    sec
    rts
Miss:
    clc
    rts

; Edited Monika takes the period in the introduction and comma after Lady.
.ORG $cb00
    jsr Scene
    bcc Other
    lda.w $d522
    cmp.l $5dcc10
    beq Period
    jsr Locate
    bcc Other
    lda.w #$001c
    jml $c6a287
Period:
    lda.w #$0010
    jml $c6a287
Other:
    jml $ef87c0
Locate:
    lda.w $d522
    cmp.l $5dcc02
    beq First
    cmp.l $5dcc04
    beq First
    cmp.l $5dcc06
    bne Miss
    ; The punctuation caller still needs Y as the letter index.
    lda.w $f301
    cmp.w #$5050
    bne Two
    lda.w #$fffd
    bra Ready
Two:
    lda.w #$ffed
Ready:
    sec
    rts
First:
    lda.w #13
    sec
    rts

; Continue the final partial block of Lady at the exact proportional pen.
.ORG $cb80
    jsr Scene
    bcc Done
    jsr Locate
    bcc Done
    tax
    clc
    adc.b $93
    sta.b $93
    cpx.w #13
    bne Done
    lda.b $78
    cmp.w #$d56e
    bne Done
    ldx.w #62
Carry:
    lda.l $5d7e80,x
    sta.w $d33f,x
    dex
    dex
    bpl Carry
Done:
    rtl
