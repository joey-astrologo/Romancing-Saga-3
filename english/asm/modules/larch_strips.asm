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
    .IF \2 == 10
        ; Sparkling Mist has a native right rail at x176. Leave it intact.
        ldx.w #302
    .ELSE
        ldx.w #\2*32-2
    .ENDIF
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

.ORG $9e00
    Panel $2e8c,5,$5ba400
    Panel $2e78,8,$5ba680
    Panel $2f5e,10,$5baa60
    Panel $2ffe,9,$5baf20
    Panel $2e96,5,$5bb360
    Panel $2efa,5,$5bb5e0
    Panel $2eb4,8,$5bb860
    Panel $2ebe,8,$5bbc40
    Panel $2edc,8,$5bc020
    Panel $2ef0,8,$5bc400
    Panel $2f54,8,$5bc7e0
    Panel $2f68,8,$5bcbc0
    Panel $2f90,8,$5bcfa0
    jmp $580f

; Move the mark back by one 14-pixel native cell.
.ORG $a040
    Speak $2e8c,7,$1314,160,$5ba540,$7ea910
    Speak $2e78,10,$1311,240,$5ba880,$7ea8e0
    Speak $2f5e,12,$130f,288,$5bace0,$7ea8c0
    Speak $2ffe,11,$1310,256,$5bb160,$7ea8e0
    Speak $2e96,7,$1314,160,$5bb4a0,$7ea910
    Speak $2efa,7,$1314,160,$5bb720,$7ea910
    Speak $2eb4,10,$1311,240,$5bba60,$7ea8e0
    Speak $2ebe,10,$1311,240,$5bbe40,$7ea8e0
    Speak $2edc,10,$1311,240,$5bc220,$7ea8e0
    Speak $2ef0,10,$1311,240,$5bc600,$7ea8e0
    Speak $2f54,10,$1311,240,$5bc9e0,$7ea8e0
    Speak $2f68,10,$1311,240,$5bcdc0,$7ea8e0
    Speak $2f90,10,$1311,240,$5bd1a0,$7ea8e0
    jmp $50d4

; Handle only an eight-cell list of the verified one-byte spell records.
; Leave short commands on Cedar's original fast path.
.ORG $a380
    cmp.w #8
    bne Prior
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
    lda.b $ac
    cmp.b #$fd
    bne Prior
    lda.b $4b
    cmp.b #10
    bne Prior
    rep #$20
    lda.b $aa
    cmp.w #$2e78
    beq Wide
    cmp.w #$2eb4
    beq Wide
    cmp.w #$2ebe
    beq Wide
    cmp.w #$2edc
    beq Wide
    cmp.w #$2ef0
    beq Wide
    cmp.w #$2f54
    beq Wide
    cmp.w #$2f68
    beq Wide
    cmp.w #$2f90
    bne Prior
Wide:
    ; Balance the first glyph removed by the prior Hasten Time helper
    ; against two 256-byte transfers so the menu updates at the same time.
    phx
    ldx.w #1180
Delay:
    dex
    bne Delay
    plx
    jmp $65a0
Prior:
    jml $ea0f55
