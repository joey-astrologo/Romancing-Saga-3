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
.ORG $db00
    php
; FD:2CE8 comes through the second entry with P already pushed.
    rep #$30
    pha
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Miss
    lda.b $7e
    cmp.w #$0105
    bne Miss
    lda.b $9e
    cpx.w #$2b62
    beq Feint
    cpx.w #$2ce8
    beq IdBreak
    cmp.w #$155b
    bne Miss
    lda.b $80
    cpx.w #$2874
    beq Slice
    cpx.w #$286a
    beq Slash
    cpx.w #$2950
    bne Miss
    cmp.w #4
    bne Miss
    jmp $dd80
Slice:
    cmp.w #3
    bne Miss
    jmp $dc00
Slash:
    cmp.w #5
    bne Miss
    jmp $dc80
Feint:
    cmp.w #$154c
    bne Miss
    lda.b $80
    cmp.w #5
    bne Miss
    jmp $dd00
IdBreak:
    cmp.w #$153d
    bne Miss
    lda.b $80
    cmp.w #7
    bne Miss
    jmp $de00
Miss:
    pla
    plp
    jml $feaada
.ORG $db80
; FA:57E7 branches with A16 holding the source, except for Shadow Weave.
; Continue to the unaltered Mirage Blade reader on unrecognized sources.
    bcs High
    cmp.w #$2861
    bcc Low
    cmp.w #$2874
    beq Three
    cmp.w #$2950
    bne Original
    lda.b $80
    cmp.w #4
    bne Original
    bra Actor
Three:
    lda.b $80
    cmp.w #3
    bne Original
Actor:
    lda.b $9e
    cmp.w #$155b
    bne Original
    lda.b $7e
    cmp.w #$0105
    bne Original
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Original
    lda.w #5
    rtl
; Outside 2861–2CD3, keep the native timing and width exactly.
High:
    lda.b $80
    bcs Width
Low:
    nop
Width:
    lda.b $80
    rtl
Original:
    jml $ffe0cb
