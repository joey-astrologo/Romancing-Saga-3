; Equipment only. Keep the profile graphics and the 48-cell overlay.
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
; C1:D108. Enter with HP, X=actor. Reuse Rowan's WP renderer first
; for MP. Its last cell lives in the old second sex tile.
    phx
    inx
    inx
    jsl $e15dc1
    pha
    ldx.w #62
Copy:
    lda.w $2ea8,x
    sta.w $2fa8,x
    lda.w $2ee8,x
    sta.w $2fe8,x
    lda.w $2f28,x
    sta.w $3028,x
    lda.w $2f68,x
    sta.w $2d68,x
    dex
    dex
    bpl Copy
    pla
    plx
    jsl $e15dc1
    jml $ea4bbb

.ORG $0040
; C1:D148. E3:FCE1 has colored LP and WP. Append MP and let the same
; three-cell evaluator set the warning palette for the current value.
    phx
    ldx.w #30
Queue:
    lda.l $c1d188,x
    sta.w $4021,x
    dex
    dex
    bpl Queue
    ldx.w #82
    stx.b $10
    plx
    lda.l $7ef01c,x
    phk
    pea.w $d108+Colored-1
    pea.w $2e7e
    jml $c5d6ab
Colored:
    rep #$20
    lda.w #97
    sta.b $10
    rtl

.ORG $0080
; C1:D188. Current MP, maximum MP. The BG's native blank is $2000
; for both halves, unlike the former pair of empty equipment tiles.
    .DB $55,$49,$03,$00,$20,$00,$20,$48,$22,$4a,$22,$4c,$22,$4e,$22
    .DB $59,$49,$03,$50,$22,$52,$22,$24,$22,$26,$22,$00,$20,$00,$20
    .DB $ff,$00

.ORG $00a0
; C1:D1A8. Emit the layout while the first record is still private.
; The native layout writer always adds two for the lower half. Correct
; those blank cells before releasing the packet to the transfer queue.
    phk
    pea.w $d108+Loaded-1
    pea.w $2e7e
    jml $c5d84e
Loaded:
    rep #$20
    lda.w #$2000
    sta.w $4063
    sta.w $4072
    sta.w $4079
    sta.w $4081
    sta.w $4088
    sta.w $4090
    sta.w $40ae
    sta.w $40db
    sta.w $40ea
    sta.w $40f9
    sta.w $4100
    sta.w $4104
    sta.w $410b
; Column 30 on the sex row previously pointed into the dynamic MP cell.
    sta.w $4118
    sta.w $411a
    lda.w #$485e
    sta.w $4115
    lda.w #$0001
    sta.w $4117
    lda.w #$00ff
    sta.w $411c
    lda.w #$013e
    sta.b $10
    sep #$20
    jml $e3f871

.ORG $0140
; FD:7630. Use the original first seven defense cells and two sex cells.
; Skip blank cells 7 and 10, then expand all remaining packed labels.
    jsr $9cfb
    lda.w #$0780
    sta.b $14
    lda.w #$0040
    sta.b $12
    lda.w #$7390
    sta.b $75
    jsr $9cfb
    lda.w #$0c00
    sta.b $14
    lda.w #$0240
    sta.b $12
    lda.w #$73f0
    sta.b $75
    jmp $9cfb
