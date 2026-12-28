; The exile reader already selected bank 53 and X for stack depth 2/3.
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
.ORG $7ac0
    cmp.w #$0b67
    beq Mikhail
    cmp.w #$0b64
    bne Reject
    lda.w $d522,x
    cmp.w #ItemReturn
    bne Reject
    lda.w $d525,x
    cmp.w #ReplyLimit
    bne Reject
    lda.b $7b
    cmp.w #$d573
    bne Reject
    lda.w $d56d
    cmp.w #$8ea0
    bne Reject
    lda.w $d56f
    cmp.w #$ab87
    bne Reject
    lda.w $d571
    cmp.w #$d983
    bne Reject
    ldy.w #$7e80
    jmp $7a85
Reject:
    sep #$20
    jml $fa5b90
Mikhail:
    jsr Locate
    bcc Reject
    lda.b $7b
    cmp.w #$d571
    bne Reject
    lda.w $d56d
    cmp.w #$87a1
    bne Reject
    lda.w $d56f
    cmp.w #$aa85
    bne Reject
    ldy.w #$7900
    jmp $7a85
Locate:
    lda.w $d522,x
    cmp.w #NameReturn
    bne Unknown
    lda.w $d525,x
    cmp.w #ObjectionLimit
    bne Unknown
    sec
    rts
Unknown:
    clc
    rts

.ORG $7b40
    ; Edited Mikhail with the comma appended by the B69 keyboard.
    cmp.w #$0b67
    bne Native
    ldx.w #0
    lda.b $77
    and.w #255
    cmp.w #2
    beq Check
    cmp.w #3
    bne Native
    ldx.w #5
Check:
    lda.w $d524,x
    and.w #255
    cmp.w #$53
    bne Native
    jsr Locate
    bcc Native
    pla
    sep #$20
    pla
    rep #$20
    ldx.w #62
    jml $557b00
Native:
    jml $4550b7
