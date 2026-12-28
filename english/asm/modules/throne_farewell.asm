; B69 can be called by any of B5F, B60, B61. The saved event cursor
; sits five bytes deeper when the caller is itself a subroutine.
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
.ORG $7700
    ; Enter only on a 53-reader miss or rejection. Re-read the bank
    ; from the saved return, since a failed 53 guard can change A.
    lda.w $d524
    cmp.b #$55
    beq Try
    bra Original
.ORG $7710
Deep:
    cmp.b #3
    bne Original
    lda.w $d529
    cmp.b #$55
    beq Try
Original:
    jml $fa5b90
Try:
    rep #$20
    jsr Locate
    bcc Reject
    ldy.b $7b
    cpy.w #$d570
    bne Reject
    cmp.w #LanceReturn
    beq Place
    cmp.w #MonikaReturn
    bne Reject
    lda.w $d56d
    cmp.w #$97a4
    bne Reject
    lda.w $d56e
    cmp.w #$8797
    bne Reject
    ldy.w #$79c0
    lda.b $78
    cmp.w #$d570
    bne Copy
    ; The default name has a final static comma fragment.
    inc.w $d522,x
    inc.w $d522,x
    bra Copy
Place:
    lda.w $d56d
    cmp.w #$aea8
    bne Reject
    lda.w $d56e
    cmp.w #$8eae
    bne Reject
    ldy.w #$7900
Copy:
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #3
    bcs Reject
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sty.w $d33f
    clc
    adc.w $d33f
    tax
    ldy.w #0
Loop:
    lda.l $550000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Loop
    jml $fa5cac
Reject:
    sep #$20
    jml $fa5b90

.ORG $77c0
Locate:
    lda.w $d51b
    cmp.w #$0b69
    bne Unknown
    ldx.w #0
    lda.b $77
    and.w #255
    cmp.w #2
    beq Validate
    cmp.w #3
    bne Unknown
    ldx.w #5
Validate:
    lda.w $d524,x
    and.w #255
    cmp.w #$55
    bne Unknown
    lda.w $d525,x
    cmp.w #Limit
    bne Unknown
    lda.w $d522,x
    sec
    rts
Unknown:
    clc
    rts

.ORG $7800
; The keyboard renderer entered via a JSL. Its local copy handles
; only this live Monika return, ending the name with the Steam comma.
    jsr Locate
    bcc Resume
    cmp.w #MonikaReturn
    beq First
    cmp.w #SecondReturn
    bne Resume
    lda.b $93
    sec
    sbc.w #16
    ldy.b $7b
    cpy.w #$d56f
    bne Store
    sec
    sbc.w #16
Store:
    sta.b $93
    bra Last
Resume:
    jml $4550b7
First:
    lda.b $7b
    cmp.w #$d570
    bcc Pen
Last:
    lda.b $78
    cmp.b $7b
    bne Pen
    lda.w #AfterComma
    sta.w $d522,x
Pen:
    lda.b $93
    clc
    adc.w #13
    sta.b $93
    pla
    sep #$20
    pla
    rep #$20
    ldx.w #62
    jmp $7b00

.ORG $7880
; The last part of Lady shares the first name cell.
    ldy.w $d522
    lda.b $77
    and.w #255
    cmp.w #2
    beq Selected
    ldy.w $d527
Selected:
    cpy.w #MonikaReturn
    bne Blank
    lda.b $78
    cmp.w #$d56e
    bne Blank
Fill:
    lda.l $557a80,x
    sta.w $d33f,x
    dex
    dex
    bpl Fill
    rtl
Blank:
    stz.w $d33f,x
    dex
    dex
    bpl Blank
    rtl
