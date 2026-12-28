; Named exits of Sparkling Mist and Flashfire only. Reproduce the native
; command tail in place, changing no general battle calls.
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
.MACRO Mark
    sta.l \1+6
    sta.l \1+8
    sta.l \1+10
    sta.l \1+12
    sta.l \1+14
    sta.l \1+$200
    sta.l \1+$202
    sta.l \1+$206
    sta.l \1+$208
.ENDM
.ORG $d940
    ; The nested JSL returns first to D9:E580 (Brook), then to C2:CC1E.
    ; Guard both complete addresses and only redirect the outer return.
    lda $06,s
    cmp.w #$e57f
    bne Keep
    lda $08,s
    cmp.w #$1dd9
    bne Keep
    lda $0a,s
    cmp.w #$c2cc
    bne Keep
    lda.w #$7fd9
    sta $08,s
    lda.w #$5bd9
    sta $0a,s
Keep:
    jmp $59c2
.ORG $d980
    ; C2:CC1E, then its JSR to C2:0707 inlined.
    lda.b #$28
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00ff
    asl a
    tax
    lda.l $fd9800,x
    clc
    adc.w #$9a00
    sta.b $aa
    sep #$20
    lda.b #$fd
    sta.b $ac
    lda.b $1e
    ora.b #$10
    sta.b $1e
    ; C2:CC25..CC36 places the original mark.
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    lda.b $7e
    clc
    adc.b $82
    sta.b $7e
    jsl $feaada
    php
    rep #$20
    pha
    lda.b $80
    cmp.w #12
    bne Flashfire
    lda.w #$ff00
    Mark $7ea9d0
    lda.w #$bf40
    Mark $7ea9a0
    bra Done
Flashfire:
    lda.w #$ff00
    Mark $7ea9b0
    lda.w #$ef10
    Mark $7ea980
Done:
    pla
    plp
    jml $c2cc37
