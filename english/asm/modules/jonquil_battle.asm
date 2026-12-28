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
.ORG $3502
; P and A saved in 5E:DB01. Original bank, actor and origin checks hold.
    cpx.w #$2dc4
    beq Party
    cpx.w #$2d9c
    bne Reject
Party:
    lda.l $7ed51b
    cmp.w #$0b3c
    bne Reject
    lda.b $4b
    and.w #255
    cmp.w #10
    bne Reject
    lda.b $80
    cpx.w #$2dc4
    bne Kick
    cmp.w #4
    bne Reject
    jmp $3700
Kick:
    cmp.w #3
    bne Reject
    jmp $3780
Reject:
    pla
    plp
    jml $feaada
.ORG $3580
    php
; Both Poison Fangs and Poison Strike have two original cells.
    cpx.w #$32f6
    beq Poison
    cpx.w #$3300
    bne Native
Poison:
    cmp.b #$fd
    bne Native
    rep #$30
    pha
    lda.b $7e
    cmp.w #$0105
    bne Restore
    lda.b $80
    cmp.w #2
    bne Restore
    lda.l $7ed51b
    cmp.w #$0b3c
    bne Restore
    lda.b $4b
    and.w #255
    cmp.w #10
    bne Restore
    lda.b $9e
    cpx.w #$32f6
    bne Strike
    cmp.w #$15a6
    bne Restore
    jmp $3802
Strike:
    cmp.w #$1597
    bne Restore
    jmp $3900
Restore:
    pla
Native:
    plp
    jml $feaada
.ORG $3600
; Existing 5E:CB09 checked FD. A is still FD.
    cpx.w #$0b10
    beq Soil
    cpx.w #$0b08
    bne LowerNative
    ldy.b $80
    cpy.w #6
    bne LowerNative
    ldy.b $7e
    cpy.w #$1909
    bne UpperWarbat
    ldy.b $9e
    cpy.w #$15a6
    beq Area
    bra LowerNative
UpperWarbat:
    cpy.w #$120b
    bne LowerNative
    ldy.b $9e
    cpy.w #$1597
    beq Area
    bra LowerNative
Soil:
    ldy.b $80
    cpy.w #3
    bne LowerNative
    ldy.b $7e
    cpy.w #$1107
    bne LowerNative
    ldy.b $9e
    cpy.w #$1597
    bne LowerNative
Area:
    rep #$20
    lda.l $7ed51b
    cmp.w #$0b3c
    sep #$20
    bne Wrong
    lda.b $4b
    cmp.b #8
    bne Wrong
    lda.b #$fd
    cpx.w #$0b10
    beq Fish
    ldy.b $7e
    cpy.w #$1909
    bne Split
    jmp $3a00
Split:
    jmp $3c00
Fish:
    jmp $3b00
Wrong:
    lda.b #$fd
LowerNative:
    jml $5eb3c5
