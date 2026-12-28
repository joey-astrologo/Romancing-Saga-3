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

.ORG $e394
Panel:
    jsl $ffe600
    php
    rep #$20
    pha
    sep #$20
    lda.b $ac
    cmp.b #$fd
    beq PanelBank
    jmp PanelDone
PanelBank:
    rep #$20
    ; Long Spear
    lda.b $aa
    cmp.w #$0448
    bne PanelSpearNext
    lda.b $7e
    cmp.w #$0404
    bne PanelSpearNext
    lda.b $80
    cmp.w #6
    bne PanelSpearNext
    phx
    ldx.w #190
PanelSpearCopy:
    lda.l $ea04c0,x
    sta.l $7e8a30,x
    lda.l $ea0590,x
    sta.l $7e8c30,x
    dex
    dex
    bpl PanelSpearCopy
    plx
    jmp PanelDone
PanelSpearNext:
    ; Sweep
    lda.b $aa
    cmp.w #$2c0c
    bne PanelSweepNext
    lda.b $7e
    cmp.w #$0604
    bne PanelSweepNext
    lda.b $80
    cmp.w #6
    bne PanelSweepNext
    phx
    ldx.w #190
PanelSweepCopy:
    lda.l $ea0660,x
    sta.l $7e8e30,x
    lda.l $ea0730,x
    sta.l $7e9030,x
    dex
    dex
    bpl PanelSweepCopy
    plx
    jmp PanelDone
PanelSweepNext:
    ; Punch
    lda.b $aa
    cmp.w #$9a0d
    bne PanelPunchNext
    lda.b $7e
    cmp.w #$0404
    bne PanelPunchNext
    lda.b $80
    cmp.w #3
    bne PanelPunchNext
    phx
    ldx.w #110
PanelPunchCopy:
    lda.l $ea0800,x
    sta.l $7e8a30,x
    lda.l $ea0870,x
    sta.l $7e8c30,x
    dex
    dex
    bpl PanelPunchCopy
    plx
    jmp PanelDone
PanelPunchNext:
    ; Cross Slash
    lda.b $aa
    cmp.w #$287e
    bne PanelCrossNext
    lda.b $7e
    cmp.w #$0804
    bne PanelCrossNext
    lda.b $80
    cmp.w #5
    bne PanelCrossNext
    phx
    ldx.w #174
PanelCrossCopy:
    lda.l $ea08e0,x
    sta.l $7e9230,x
    lda.l $ea0990,x
    sta.l $7e9430,x
    dex
    dex
    bpl PanelCrossCopy
    plx
    jmp PanelDone
PanelCrossNext:
    ; Riptide
    lda.b $aa
    cmp.w #$2888
    bne PanelRiptideNext
    lda.b $7e
    cmp.w #$0804
    bne PanelRiptideNext
    lda.b $80
    cmp.w #5
    bne PanelRiptideNext
    phx
    ldx.w #174
PanelRiptideCopy:
    lda.l $ea0a40,x
    sta.l $7e9230,x
    lda.l $ea0af0,x
    sta.l $7e9430,x
    dex
    dex
    bpl PanelRiptideCopy
    plx
    jmp PanelDone
PanelRiptideNext:
    ; Backstab
    lda.b $aa
    cmp.w #$2892
    bne PanelBackstabNext
    lda.b $7e
    cmp.w #$0804
    bne PanelBackstabNext
    lda.b $80
    cmp.w #7
    bne PanelBackstabNext
    phx
    ldx.w #222
PanelBackstabCopy:
    lda.l $ea0ba0,x
    sta.l $7e9230,x
    lda.l $ea0c90,x
    sta.l $7e9430,x
    dex
    dex
    bpl PanelBackstabCopy
    plx
    jmp PanelDone
PanelBackstabNext:
    ; Monsoon Slash
    lda.b $aa
    cmp.w #$28c4
    bne PanelMonsoonNext
    lda.b $7e
    cmp.w #$0804
    bne PanelMonsoonNext
    lda.b $80
    cmp.w #5
    bne PanelMonsoonNext
    phx
    ldx.w #174
PanelMonsoonCopy:
    lda.l $ea0d80,x
    sta.l $7e9230,x
    lda.l $ea0e30,x
    sta.l $7e9430,x
    dex
    dex
    bpl PanelMonsoonCopy
    plx
    jmp PanelDone
PanelMonsoonNext:
PanelDone:
    pla
    plp
    rtl

.ORG $e540
Speech:
    ; Cross Slash needs the first two-byte character skipped during
    ; temporary drawing to finish in the same frame. The width and
    ; source record exposed to the caller remain unchanged.
    php
    rep #$20
    pha
    lda.b $aa
    cmp.w #$287e
    bne Ordinary
    lda.b $7e
    cmp.w #$0d0e
    bne Ordinary
    lda.b $80
    cmp.w #7
    bne Ordinary
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Ordinary
    rep #$20
    inc.b $aa
    inc.b $aa
    pla
    plp
    jsl $fff000
    php
    rep #$20
    pha
    dec.b $aa
    dec.b $aa
    jmp CrossReady
Ordinary:
    rep #$20
    pla
    plp
    jsl $fff000
    php
    rep #$20
    pha
    sep #$20
    lda.b $ac
    cmp.b #$fd
    beq SpeechBank
    jmp SpeechDone
SpeechBank:
    rep #$20
    ; Sweep
    lda.b $aa
    cmp.w #$2c0c
    bne SpeechSweepNext
    lda.b $7e
    cmp.w #$0d0f
    bne SpeechSweepNext
    lda.b $80
    cmp.w #6
    bne SpeechSweepNext
    phx
    ldx.w #126
SpeechSweepCopy:
    lda.l $d9e700,x
    sta.l $7e9cc0,x
    lda.l $d9e780,x
    sta.l $7e9ec0,x
    dex
    dex
    bpl SpeechSweepCopy
    plx
    jmp SpeechDone
SpeechSweepNext:
    ; Cross Slash
    lda.b $aa
    cmp.w #$287e
    bne SpeechCrossNext
    lda.b $7e
    cmp.w #$0d0e
    bne SpeechCrossNext
    lda.b $80
    cmp.w #7
    bne SpeechCrossNext
CrossReady:
    phx
    ldx.w #158
SpeechCrossCopy:
    lda.l $d9e800,x
    sta.l $7e9cc0,x
    lda.l $d9e8a0,x
    sta.l $7e9ec0,x
    dex
    dex
    bpl SpeechCrossCopy
    plx
    jmp SpeechDone
SpeechCrossNext:
    ; Riptide
    lda.b $aa
    cmp.w #$2888
    bne SpeechRiptideNext
    lda.b $7e
    cmp.w #$0d0f
    bne SpeechRiptideNext
    lda.b $80
    cmp.w #6
    bne SpeechRiptideNext
    phx
    ldx.w #126
SpeechRiptideCopy:
    lda.l $d9e940,x
    sta.l $7e9cc0,x
    lda.l $d9e9c0,x
    sta.l $7e9ec0,x
    dex
    dex
    bpl SpeechRiptideCopy
    plx
    jmp SpeechDone
SpeechRiptideNext:
    ; Backstab
    lda.b $aa
    cmp.w #$2892
    bne SpeechBackstabNext
    lda.b $7e
    cmp.w #$0d0c
    bne SpeechBackstabNext
    lda.b $80
    cmp.w #9
    bne SpeechBackstabNext
    phx
    ldx.w #222
SpeechBackstabCopy:
    lda.l $d9ea40,x
    sta.l $7e9ca0,x
    lda.l $d9eb20,x
    sta.l $7e9ea0,x
    dex
    dex
    bpl SpeechBackstabCopy
    plx
    jmp SpeechDone
SpeechBackstabNext:
    ; Monsoon Slash
    lda.b $aa
    cmp.w #$28c4
    bne SpeechMonsoonNext
    lda.b $7e
    cmp.w #$0d0e
    bne SpeechMonsoonNext
    lda.b $80
    cmp.w #7
    bne SpeechMonsoonNext
    phx
    ldx.w #158
SpeechMonsoonCopy:
    lda.l $d9ec00,x
    sta.l $7e9cc0,x
    lda.l $d9eca0,x
    sta.l $7e9ec0,x
    dex
    dex
    bpl SpeechMonsoonCopy
    plx
    jmp SpeechDone
SpeechMonsoonNext:
SpeechDone:
    pla
    plp
    rtl
