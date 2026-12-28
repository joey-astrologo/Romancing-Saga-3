; First-depth bank 42 fallback from Juniper. The previous limit check
; failed, leaving the accumulator in 16-bit mode.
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
.ORG $3000
    lda.w $d51b
    cmp.w #$0852
    bne Reject
    lda.w $d520
    cmp.w #Limit
    beq Begin
Reject:
    sep #$20
    jml $fa5b90
Begin:
    lda.w $d51d
    ; These fourteen calls retain their original masks and byte checks.
    cmp.w #Greet
    bne A1
    jml $e1587b
A1: cmp.w #Brother1
    bne A2
    jml $edc5b5
A2: cmp.w #Godwin1
    bne A3
    jml $edc5e5
A3: cmp.w #Title
    bne A4
    jml $edc615
A4: cmp.w #Sinon
    bne A5
    jml $ed9a2b
A5: cmp.w #Loanne1
    bne A6
    jml $ed9525
A6: cmp.w #Godwin2
    bne A7
    jml $ed94f9
A7: cmp.w #North
    bne A8
    jml $e1587b
A8: cmp.w #Escort
    bne A9
    jml $ef38dc
A9: cmp.w #Podorui1
    bne A10
    jml $ef38b0
A10: cmp.w #Podorui2
    bne A11
    jml $edc3eb
A11: cmp.w #Loanne3
    bne A12
    jml $e15990
A12: cmp.w #Request
    bne A13
    jml $e159b4
A13: cmp.w #Loanne4
    bne Added
    jml $e15e22
Added:
    ldy.w #$3800
    cmp.w #Warning
    beq Monika
    ldy.w #$38c0
    cmp.w #Doubt
    beq Monika
    ldy.w #$3980
    cmp.w #Sunlight
    beq Monika
    cmp.w #Count
    beq CountName
    cmp.w #Leonid
    beq LeonidName
    cmp.w #Loanne2
    bne CheckBrother
    jmp Location
CheckBrother:
    cmp.w #Brother2
    bne Native
    jmp Reply
Monika:
    lda.b $7b
    cmp.w #$d570
    bne Native
    lda.w $d56d
    cmp.w #$97a4
    bne Native
    lda.w $d56e
    cmp.w #$8797
    bne Native
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #3
    bcs Native
    cmp.w #2
    bne Standard
    inc.w $d51d
    inc.w $d51d
Standard:
    jmp Load
Native:
    sep #$20
    jml $fa5b90
CountName:
    lda.b $7b
    cmp.w #$d571
    bne Native
    lda.w $d56d
    cmp.w #$1823
    bne Native
    lda.w $d56f
    cmp.w #$6621
    bne Native
    ldy.w #$3a40
    lda.b $78
    cmp.w #$d56f
    beq First
    cmp.w #$d571
    bne Native
    lda.w #1
    jmp Load
First:
    lda.w #0
    jmp Load
LeonidName:
    lda.b $7b
    cmp.w #$d572
    bne Native
    lda.w $d56d
    cmp.w #$86ab
    bne Native
    lda.w $d56f
    cmp.w #$e597
    bne Native
    lda.w $d570
    cmp.w #$d9e5
    bne Native
    ldy.w #$3ac0
    bra Linear
Location:
    lda.b $7b
    cmp.w #$d571
    bne Other
    lda.w $d56d
    cmp.w #$82ac
    bne Other
    lda.w $d56f
    cmp.w #$98e5
    bne Other
    ldy.w #$3c00
Linear:
    lda.b $78
    cmp.b $7b
    beq Position
    bcs Other
Position:
    sec
    sbc.w #$d56e
    bcc Other
    bra Load
Other:
    sep #$20
    jml $fa5b90
Reply:
    lda.b $7b
    cmp.w #$d571
    bne Other
    lda.w $d56d
    cmp.w #$2155
    bne Other
    lda.w $d56f
    cmp.w #$ed29
    bne Other
    ldy.w #$3d00
    lda.b $78
    cmp.w #$d56e
    beq FirstReply
    sec
    sbc.w #$d56f
    beq Other
    cmp.w #3
    bcs Other
    bra Load
FirstReply:
    lda.w #0
Load:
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
