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
.ORG $f900
; EA:0FC1 restored A/P before D9:E540 saved the same pair again.
; Keep the original stack. Rejoin D9:E546 with A16 = source pointer.
    cmp.w #$2bd0
    beq Match
    bit.w #$d413
    beq Possible
    nop
Regular:
    jml $d9e546
Possible:
    cmp.w #$28ec
    beq Match
    cmp.w #$2b6c
    bne Regular
Match:
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Native
; Check the actual JSL caller, then the actor, origin and native cell count.
    lda 4,s
    cmp.w #$cc1d
    bne Native
    lda 5,s
    cmp.w #$c2cc
    bne Native
    lda.b $aa
    cmp.w #$28ec
    beq Moon
    cmp.w #$2bd0
    beq Wake
    lda.b $9e
    cmp.w #$154c
    bne Native
    lda.b $7e
    cmp.w #$070e
    bne Native
    lda.b $80
    cmp.w #11
    bne Native
    jsr Mark
    jmp $fac0
Native:
    lda.b $aa
    jmp Regular
Moon:
    lda.b $9e
    cmp.w #$153d
    bne Native
    lda.b $80
    cmp.w #7
    bne Native
    lda.b $7e
    cmp.w #$0912
    beq Street
    cmp.w #$0d12
    bne Native
    jsr Mark
    jmp $fea0
Street:
    jsr Mark
    jmp $fa00
Wake:
    lda.b $9e
    cmp.w #$155b
    bne Native
    lda.b $7e
    cmp.w #$1310
    bne Native
    lda.b $80
    cmp.w #9
    bne Native
    jsr Mark
    jmp $fa60
Mark:
; Inline C2:CC1E..CC36 including the original punctuation draw once.
; Move the long return to C2:CC37 before rendering the centered title.
    lda.w #$cc36
    sta 6,s
    sep #$20
    jmp $f9c0
