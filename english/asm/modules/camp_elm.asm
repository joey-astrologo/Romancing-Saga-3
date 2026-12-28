; First and second level name fallbacks for bank 42 only.
; Both paths have a 16-bit accumulator. Returning from 85A to 859 retains
; the event ID 85A, while the saved name return and script limit change.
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
.ORG $4000
    ; CMP #0852 at 45:3003 already fetched the event. Keep its carry
    ; and zero flags across JML. Earlier events still take the old branch.
    bne NewName
    lda.w $d520
    cmp.w #$0d9a
    bne Miss
    jml $453016
NewName:
    cmp.w #$085a
    bne Miss
    lda.w $d520
    cmp.w #Limit85A
    beq Jumped
    cmp.w #Limit859
    bne Miss
    lda.w $d51d
    cmp.w #Return61715
    bne Miss
    lda.b $7b
    cmp.w #$d570
    bne Miss
    lda.w $d56d
    cmp.w #$97a4
    bne Miss
    lda.w $d56e
    cmp.w #$8797
    bne Miss
    ldy.w #Mask61715
    jmp Linear
; A failed fifth or sixth item grant in 859 jumps straight into 85A,
; without pushing a return slot. The name uses the shallower stack.
Jumped:
    lda.w $d51d
    bra Shared
Miss:
    sep #$20
    jml $fa5b90
.ORG $4050
    lda.w $d51b
    cmp.w #$085a
    bne Miss
    lda.w $d525
    cmp.w #Limit85A
    bne Miss
    lda.w $d522
Shared:
    ldy.w #Mask61779
    cmp.w #Return61779
    beq Godwin
    ldy.w #Mask61799
    cmp.w #Return61799
    beq Godwin
    ldy.w #Mask61844
    cmp.w #Return61844
    beq Godwin
    ldy.w #Mask61883
    cmp.w #Return61883
    beq Godwin
    cmp.w #Return61892
    beq Loanne
    cmp.w #Return61808
    bne Miss
    lda.b $7b
    cmp.w #$d571
    bne Miss
    lda.w $d56d
    cmp.w #$1621
    bne Miss
    lda.w $d56f
    cmp.w #$6621
    bne Miss
    ldy.w #Mask61808
    lda.b $78
    cmp.w #$d56f
    beq First
    cmp.w #$d571
    bne Other
    lda.w #1
    bra Copy
First:
    lda.w #0
    bra Copy
Godwin:
    lda.b $7b
    cmp.w #$d572
    bne Other
    lda.w $d56d
    cmp.w #$d9cf
    bne Other
    lda.w $d56f
    cmp.w #$b084
    bne Other
    lda.w $d570
    cmp.w #$aeb0
    beq Linear
Other:
    sep #$20
    jml $fa5b90
Loanne:
    lda.b $7b
    cmp.w #$d571
    bne Other
    lda.w $d56d
    cmp.w #$82ac
    bne Other
    lda.w $d56f
    cmp.w #$98e5
    bne Other
    ldy.w #Mask61892
Linear:
    lda.b $78
    cmp.b $7b
    beq Position
    bcs Other
Position:
    sec
    sbc.w #$d56e
    bcc Other
Copy:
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
    lda.l $450000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Loop
    jml $fa5cac
