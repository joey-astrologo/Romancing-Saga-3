; Reach only Thomas's matched row after the previous spell checks.
; Input A is the 16-bit pointer. The calling block retains the original A/P.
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
.MACRO Panel
    cmp.w #\1
    bne NextPanel\@
    lda.b $80
    cmp.w #\2
    beq DrawPanel\@
    jmp $580f
DrawPanel\@:
    phx
    ldx.w #\2*32-2
CopyPanel\@:
    lda.l \3,x
    sta.l $7e8a30,x
    lda.l \3+\2*32,x
    sta.l $7e8c30,x
    dex
    dex
    bpl CopyPanel\@
    jmp $589b
NextPanel\@:
.ENDM
.MACRO Speak
    cmp.w #\1
    bne NextSpeech\@
    lda.b $80
    cmp.w #\2
    bne WrongSpeech\@
    lda.b $7e
    cmp.w #\3
    beq RightSpeech\@
WrongSpeech\@:
    jmp $50d4
RightSpeech\@:
    pla
    plp
    jsl $feaada
    php
    rep #$20
    pha
    phx
    ldx.w #\4-2
CopySpeech\@:
    lda.l \5,x
    sta.l \6,x
    lda.l \5+\4,x
    sta.l \6+$200,x
    dex
    dex
    bpl CopySpeech\@
    dec.b $7e
    dec.b $7e
    jmp $59c2
NextSpeech\@:
.ENDM

.ORG $7900
    Panel $2e82,7,$5b7f00
    Panel $2f22,7,$5b8260
    Panel $2f86,7,$5b85c0
    Panel $2fd6,7,$5b8920
    Panel $2ed2,6,$5b8c80
    Panel $2ee6,6,$5b8f60
    Panel $2f18,6,$5b9240
    Panel $2f7c,6,$5b9520
    Panel $2f9a,6,$5b9800
    Panel $2fcc,6,$5b9ae0
    jmp $580f

; The extra 8-pixel tile on all 7-cell labels clears x224 as well.
; Both geometries move the native mark one 14-pixel cell left.
.ORG $7b40
    Speak $2e82,9,$1312,208,$5b80c0,$7ea900
    Speak $2f22,9,$1312,208,$5b8420,$7ea900
    Speak $2f86,9,$1312,208,$5b8780,$7ea900
    Speak $2fd6,9,$1312,208,$5b8ae0,$7ea900
    Speak $2ed2,8,$1313,176,$5b8e00,$7ea900
    Speak $2ee6,8,$1313,176,$5b90e0,$7ea900
    Speak $2f18,8,$1313,176,$5b93c0,$7ea900
    Speak $2f7c,8,$1313,176,$5b96a0,$7ea900
    Speak $2f9a,8,$1313,176,$5b9980,$7ea900
    Speak $2fcc,8,$1313,176,$5b9c60,$7ea900
    jmp $50d4
