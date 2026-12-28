; Status HP expander called only in Hazel's field path. Reuse its three
; digit masks for the actor's two Tech values before drawing HP itself.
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
.ORG $0000
; E1:5DC1
    pha
    phx
    lda.l $7ef01a,x
    pha
    and.w #255
    jsl $ea4bbb
    ldx.w #126
Current:
    lda.w $2ca8,x
    sta.w $2ea8,x
    dex
    dex
    bpl Current
    pla
    xba
    and.w #255
    pha
    jsl $ea4bbb
    pla
    cmp.w #100
    bcs Full
    jmp $58c4
Full:
    ldx.w #126
Maximum:
    lda.w $2ca8,x
    sta.w $2f28,x
    dex
    dex
    bpl Maximum
    jmp $58c4+Done-$40
.ORG $0040
; E1:58C4
    jsl $fd77e7
    ldx.w #46
Row:
    lda.w $2cb8,x
    sta.w $2f28,x
    lda.w $2ce8,x
    bcs Double
    and.w #$00c0
    sta.w $2f38,x
    stz.w $2f68,x
    bra Next
Double:
    sta.w $2f38,x
    lda.w $2cf8,x
    sta.w $2f68,x
Next:
    stz.w $2f78,x
    dex
    dex
    bmi Done
    txa
    and.w #$002e
    tax
    bra Row
Done:
    plx
    pla
    jml $ea4bbb
.ORG $0080
; E3:FCE1. First let the original game color LP. Then append both
; Tech records and apply the game's three-cell evaluator to the current.
    jsr $f8f8
    rep #$20
    jsl $cce9de
    lda.l $7ef01a,x
    jsr $f904
    rep #$20
    phx
    ldx.w #67
    stx.b $10
    plx
    rtl
.ORG $00C0
; D2:FFDE
    .DB $15,$49,$03,$24,$22,$26,$22,$38,$22,$3a,$22,$3c,$22,$3e,$22
    .DB $19,$49,$03,$40,$22,$42,$22,$44,$22,$46,$22,$24,$22,$26,$22
    .DB $ff,$00,$00,$00
.ORG $0100
; FD:77D2. Keep both blank cells in ROM. Skip the eleventh cell when
; filling the equipment buffer, mapping it to the identical eighth.
    jsr $9cfb
    lda.w #$0c00
    sta.b $14
    lda.w #$0280
    sta.b $12
    lda.w #$73f0
    sta.b $75
    jmp $9cfb

; FD:77E7
    cmp.w #10
    bcs Many
    asl a
    sta.b $3e
    asl a
    asl a
    adc.b $3e
    adc.w #100
    jsl $ea4bbb
    clc
Many:
    rtl

.ORG $0140
; CC:E9DE
    phx
    ldx.w #32
Queue:
    lda.l $d2ffde,x
    sta.w $4003,x
    dex
    dex
    bpl Queue
    ldx.w #52
    stx.b $10
    plx
    rtl
