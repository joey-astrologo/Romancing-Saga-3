; Title hooks. A8 XY16 D=0 DBR=7E. The existing picture uses BG1 tiles
; through 13D, BG2 through 9C. Reserve BG1 180..1BF and palettes 4..7
; for this screen only. Drain all transfers through the field NMI queue.
TitleReady:
    ldx.b $0e
    lda.b #$80
    sta.b $00,x
    lda.b #$40
    sta.b $08,x
    lda.b #$4d
    sta.b $05,x
    sta.b $0d,x
    rep #$20
    lda.w #$1800
    sta.b $01,x
    lda.w #$4800
    sta.b $03,x
    lda.w #$0800
    sta.b $06,x
    lda.w #$0040
    sta.b $09,x
    lda.w #PanelColors
    sta.b $0b,x
    lda.w #128
    sta.b $0e,x
    txa
    clc
    adc.w #16
    sta.b $0e
    sep #$20
    jsr.w Hint
    lda.l $7e0600
    rtl

Hint:
    lda.b #$39
    sta.w Ink
    ldx.w #HintText
    ldy.w #0
    jsr.w Print
    ldx.b $0e
    rep #$20
    lda.w #$52ea
    sta.b $01,x
    lda.w #24
    bra MapLength

ShowPanel:
    ldx.b $0e
    rep #$20
    lda.w #$51a0
    sta.b $01,x
    lda.w #768
MapLength:
    sta.b $06,x
    lda.w #$4800
    sta.b $03,x
    txa
    clc
    adc.w #8
    sta.b $0e
    sep #$20
    lda.b #$7f
    sta.b $05,x
    stz.b $08,x
    lda.b #$80
    sta.b $00,x
    rts

; Print one zero-terminated ASCII string into the 32-column map at 7F:4800.
; Glyphs begin at 180 for space. Each word has priority and a palette.
Print:
    phb
    lda.b #$7f
    pha
    plb
PrintNext:
    lda.l $4d0000,x
    beq PrintEnd
    clc
    adc.b #$60
    sta.w $4800,y
    lda.l $7e1fa8
    sta.w $4801,y
    inx
    iny
    iny
    bra PrintNext
PrintEnd:
    plb
    rts

; Original New and Continue tile rows, copied from the game's title data.
RestoreChoices:
    rep #$20
    ldx.w #766
    lda.w #0
ClearPanel:
    sta.l $7f4800,x
    dex
    dex
    bpl ClearPanel
    ldx.w #14
RestoreRow:
    lda.l $ff6321,x
    sta.l $7f4998,x
    lda.l $ff6331,x
    sta.l $7f4a18,x
    dex
    dex
    bpl RestoreRow
    sep #$20
    jsr.w ShowPanel
    jsl.l $c0065e
    jsr.w Hint
    jsl.l $c0065e
    rts

; $D002 is the game's repeat/edge word. X opens the optional path.
TitleInput:
    lda.w $d002
    bit.b #$40
    bne OpenPanel
    bit.b #$80
    rtl
OpenPanel:
    phx
    phy
    lda.b #$e0
    sta.w $ad01
    stz.w Box
    stz.w Pick
    stz.w Notice
    stz.w Undo
    jsr.w TitleScan
    jsr.w FirstFilled
PanelRefresh:
    jsr.w Paint
PanelLoop:
    jsl.l $c0065e
    lda.w $d003
    bit.b #$80
    bne PanelBack
    lda.w Box
    cmp.b #2
    bcs AcceptButton
    lda.w $d003
    bit.b #$0a
    bne PanelUp
    bit.b #$05
    bne PanelDown
    bit.b #$40
    bne TestUndo
AcceptButton:
    lda.w $d002
    bit.b #$80
    beq PanelLoop
    jsr.w ChooseInPanel
    bcc PanelRefresh
    ; Use the ordinary protagonist and name screens. Body data waits for
    ; fresh leader initialization. Cancellation returns through TitleBoot.
    stz.w $d58e
    ply
    plx
    lda.b #$80
    rtl
PanelUp:
    lda.w Pick
    bne PanelPrev
    lda.b #3
PanelPrev:
    dec a
    bra SetPick
PanelDown:
    lda.w Pick
    inc a
    cmp.b #3
    bcc SetPick
    lda.b #0
SetPick:
    sta.w Pick
    stz.w Notice
    bra PanelRefresh
TestUndo:
    lda.w Box
    bne PanelLoop
    jsr.w OfferUndo
    bra PanelRefresh
PanelBack:
    lda.w Box
    beq ReturnTitle
    jsr.w BackOne
    bra PanelRefresh
ReturnTitle:
    jsr.w RestoreChoices
ReleasePad:
    jsl.l $c0065e
    lda.b $01
    ora.b $02
    bne ReleasePad
    stz.w $d002
    stz.w $d003
    ply
    plx
    lda.b #0
    rtl

TitleScan:
    phd
    ldx.w #DP
    phx
    pld
    jsr.w FreshScan
    pld
    rts
FirstFilled:
    stz.w Pick
PickTest:
    jsr.w PickRow
    lda.w DP+Rows,x
    cmp.b #1
    beq PickDone
    inc.w Pick
    lda.w Pick
    cmp.b #3
    bcc PickTest
    stz.w Pick
PickDone:
    rts
PickRow:
    lda.w Pick
    rep #$20
    and.w #$00ff
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    rts

BackOne:
    stz.w Notice
BackSource:
    stz.w Box
    lda.w Origin
    sta.w Pick
    rts

OfferUndo:
    lda.w DP+ReadOnly
    bne Busy
    jsr.w PickRow
    lda.w DP+Rows+15,x
    beq Busy
    lda.w Pick
    sta.w Origin
    jsr.w SaveSelection
    lda.b #3
    sta.w Box
    stz.w Notice
    rts
Busy:
    lda.b #3
    sta.w Notice
    rts

SaveSelection:
    phd
    ldx.w #DP
    phx
    pld
    lda.w Pick
    jsr.w SetSlot
    jsr.w Snapshot
    pld
    rts

ChooseInPanel:
    lda.w Box
    cmp.b #3
    bne TestReady
    jmp.w ConfirmUndo
TestReady:
    cmp.b #2
    bne Choosing
    jmp.w ConfirmRun
Choosing:
    lda.w DP+ReadOnly
    bne RejectPick
    jsr.w PickRow
    lda.w DP+Rows,x
    cmp.b #1
    bne RejectPick
    lda.w Pick
    sta.w Origin
    jsr.w SaveSelection
    phd
    ldx.w #DP
    phx
    pld
    jsr.w PreviewGoods
    pld
    lda.b #2
    sta.w Box
    clc
    rts
RejectPick:
    lda.b #1
RejectWith:
    sta.w Notice
    clc
    rts

ConfirmRun:
    jsr.w TitleScan
    lda.w DP+ReadOnly
    bne Changed
    phd
    ldx.w #DP
    phx
    pld
    lda.w Origin
    jsr.w CompareRow
    bcc ConfirmStale
    jsr.w BindRow
    pld
    lda.b #1
    sta.w Restart
    sec
    rts
ConfirmStale:
    pld
Changed:
    jsr.w BackSource
    bra RejectPick
ConfirmUndo:
    phd
    ldx.w #DP
    phx
    pld
    lda.b #1
    sta.w Undo
    jsr.w SaveTransaction
    stz.w Undo
    lda.b Result
    pha
    jsr.w FreshScan
    pla
    pld
    cmp.b #0
    bne Changed
    jsr.w BackSource
    lda.b #4
    bra RejectWith
