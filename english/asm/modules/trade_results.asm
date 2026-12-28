; C4:3C9A jumps to the grouped amount renderer, returning to 3D09.
; Use the superseded digit loop for display calls only. AXY16, DB 7E.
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
.ORG $3ca0
News:
    cmp.w #347
    bcc Short
    cmp.w #352
    bcs Short
    pha
    jsr $3aa8
    lda.w #$0300
    sta.b $bf
    pla
    asl a
    tax
    lda.l $6c8eaa,x ; $9160 - 2 * 347
    tax
    jmp $3be5
Short:
    jmp $3aa8
.ORG $3cc2
; The acquired property panel uses double-width tiles.
Property:
    and.w #255
    asl a
    tax
    lda.l $6c5820,x
    tax
    jmp $3be5
.ORG $3cd0
Learned:
    pha
    lda.w #84
    jsr $3aa8
    lda.w #128
    sta.b $bf
    pla
    clc
    adc.w #85
    jsr $3aa8
    lda.w #52
    jmp $3aa8
.ORG $3cf0
Sale:
    ldx.w #$9180
    jsr $3be5
    lda.w #8
    ldx.w #$aaca
    jsr $3c34
    lda.w #70
    jmp $3aa8
