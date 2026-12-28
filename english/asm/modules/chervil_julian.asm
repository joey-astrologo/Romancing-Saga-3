; The shared 491 window runs at depth two. The reply at depth one
; retains 491 as the last event ID, with the restored limit of 48C.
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
.ORG $2530
    lda.w $d524
    and.w #$ff
    cmp.w #$53
    bne Miss
    lda.w $d525
    cmp.l $6a2700
    bne Miss
    ldx.w #0
    lda.w $d522
    cmp.l $6a2710
    beq Hit
    ldx.w #10
    cmp.l $6a271a
    beq Hit
Miss:
    jml $5dc01d
Hit:
    jsr Check
    bcc Miss
    jmp Draw

.ORG $2590
    cmp.w #$0491
    bne Old
    lda.w $d520
    cmp.l $6a2702
    bne Old
    phx
    phy
    ldx.w #20
    lda.w $d51d
    cmp.l $6a2724
    beq Found
    ldx.w #30
    cmp.l $6a272e
    bne Reject
Found:
    jsr Check
    bcs Pass
Reject:
    ply
    plx
Old:
    jml $67e080
Pass:
    pla
    pla
    jmp Draw

.ORG $25f0
    cmp.w #$0491
    bne Prior
    lda.w $d520
    cmp.l $6a2702
    bne Prior
    lda.w $d51d
    cmp.l $6a2704
    bne Prior
    lda.w #$0010
    jml $c6a287
Prior:
    jml $5d7ae0

Check:
    lda.b $7b
    cmp.l $6a2714,x
    bne Fail
    lda.w $d56d
    cmp.l $6a2716,x
    bne Fail
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $6a2718,x
    bne Fail
    lda.b $78
    cmp.b $7b
    beq Valid
    bcs Fail
Valid:
    sec
    sbc.w #$d56e
    bcc Fail
    cpx.w #0
    bne Single
    ; Three two-byte kanji in the live Princess Guard slot.
    lsr a
Single:
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $6a2712,x
    tax
    sec
    rts
Fail:
    clc
    rts
Draw:
    ldy.w #0
Copy:
    lda.l $6a0000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
