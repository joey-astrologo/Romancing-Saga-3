; Reach only Thomas's matched row after the previous three spell checks.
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
    .IF \2 == 9
        dec.b $7e
        dec.b $7e
    .ENDIF
    jmp $59c2
NextSpeech\@:
.ENDM
.ORG $6300
    Panel $2ec8,7,$5b6600
    Panel $2f0e,7,$5b6940
    Panel $2f72,7,$5b6c80
    Panel $2fc2,7,$5b6fc0
    Panel $2fe0,7,$5b7300
    Panel $2f04,4,$5b7640
    jmp $580f
.ORG $6400
    Speak $2ec8,9,$1312,192,$5b67c0,$7ea900
    Speak $2f0e,9,$1312,192,$5b6b00,$7ea900
    Speak $2f72,9,$1312,192,$5b6e40,$7ea900
    Speak $2fc2,9,$1312,192,$5b7180,$7ea900
    Speak $2fe0,9,$1312,192,$5b74c0,$7ea900
    Speak $2f04,6,$1315,144,$5b7740,$7ea910
    jmp $50d4


; One character of Hasten Time's disposable Japanese underlay is skipped.
; Only Thomas's first-row spell may take this path on a seven-cell frame.
.ORG $65a0
    lda.b $7e
    cmp.w #$0404
    bne Prior
    lda.b $9e
    cmp.w #$1579
    bne Prior
    lda.w $1672
    cmp.w #$1b15
    bne Prior
    sep #$20
    lda.b $4b
    cmp.b #10
    bne Prior
    inc.b $aa
    inc.b $7e
    inc.b $7e
    rep #$20
    pla
    plp
    jsl $ffe140
    php
    sep #$20
    dec.b $aa
    dec.b $7e
    dec.b $7e
    inc.b $64
    dex
    plp
    rtl
Prior:
    jml $ea0f55
