; C2:3813's FD technique handler enters here only for widths under four.
; Keep the previous stack intact, including its saved 16-bit A.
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
.ORG $d400
    rep #$20
    pha
    lda.b $80
    cmp.w #3
    bne Done
    lda.b $7e
    cmp.w #$0404
    bne Done
    lda.b $9e
    cmp.w #$1579
    bne Done
    lda.w $1672
    cmp.w #$1b15
    bne Done
    lda.b $aa
    cmp.w #$2e6e
    beq Snooze
    cmp.w #$2fa4
    bne Done
    phx
    ldx.w #94
CoronaLoop:
    lda.l $5bd7a0,x
    sta.l $7e8a30,x
    lda.l $5bd800,x
    sta.l $7e8c30,x
    dex
    dex
    bpl CoronaLoop
    bra Restore
Snooze:
    phx
    ldx.w #94
SnoozeLoop:
    lda.l $5bd600,x
    sta.l $7e8a30,x
    lda.l $5bd660,x
    sta.l $7e8c30,x
    dex
    dex
    bpl SnoozeLoop
Restore:
    plx
Done:
    pla
    sep #$20
    jml $ffe63d

; Both speech windows already have the correct native mark at x204.
; The original three glyphs and the English name fit the same seven tiles.
.ORG $d500
    cmp.w #$2e6e
    beq Frame
    cmp.w #$2fa4
    bne Prior
Frame:
    lda.b $80
    cmp.w #5
    bne Prior
    lda.b $7e
    cmp.w #$1316
    beq Say
Prior:
    jmp $50d4
Say:
    pla
    plp
    jsl $feaada
    php
    rep #$20
    pha
    phx
    ldx.w #110
    lda.b $aa
    cmp.w #$2e6e
    beq SnoozeName
CoronaName:
    lda.l $5bd860,x
    sta.l $7ea930,x
    lda.l $5bd8d0,x
    sta.l $7eab30,x
    dex
    dex
    bpl CoronaName
    jmp $59c2
SnoozeName:
    lda.l $5bd6c0,x
    sta.l $7ea930,x
    lda.l $5bd730,x
    sta.l $7eab30,x
    dex
    dex
    bpl SnoozeName
    jmp $59c2
