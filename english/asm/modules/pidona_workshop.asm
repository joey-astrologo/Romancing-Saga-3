; A16. Reached exclusively after the depth-one bank $55 lookup at $556080 misses.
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
.ORG $d180
    php
    pha
    lda.w $d520
    cmp.w #Story
    beq Workshop
    cmp.w #Recruit
    bne Miss
    lda.w $d51d
    cmp.w #Name
    bne Miss
    lda.w #$d388
    bra CheckName
Workshop:
    lda.w $d51d
    cmp.w #Call
    beq Exclaim
    cmp.w #Option
    bne Miss
    lda.w #$d2c8
    bra CheckName
Exclaim:
    lda.w #$d208
CheckName:
    pha
    lda.b $7b
    cmp.w #$d570
    bne Other
    lda.w $d56d
    cmp.w #$e59a
    bne Other
    lda.w $d56e
    cmp.w #$a8e5
    bne Other
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #3
    bcs Other
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b 1,s
    tax
    pla
    pla
    plp
    jmp.w $6051
Other:
    pla
Miss:
    pla
    plp
    jmp.w $6068
