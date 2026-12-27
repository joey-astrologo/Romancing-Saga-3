; Clear two BG3 rows across the label and queue both transfers.
.BANK 3 SLOT 0
.ORG $13D2
.SECTION "ClearArmyText" FORCE
ClearArmyText:
    ldx.w #$7C00
    stx.b $32
    lda.b armyOptions
    bit.b #$20
    beq ClearArmyTextAt10
    ldx.w #$7C00
    stx.b $32
ClearArmyTextAt10:
    lda.b armyTextLength
    sta.b $2E
    stz.b $2F
    lda.b #$00
    xba
    lda.b armyTextRow
    rep #$20
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $2C
    sep #$20
    lda.b #$00
    xba
    lda.b armyTextColumn
    rep #$20
    asl a
    clc
    adc.b $2C
    sta.b $2C
    clc
    adc.w #$5265
    sta.w wArmyUploadSource
    tax
    clc
    adc.w #$0040
    sta.w $04F2
    lda.b $2C
    lsr a
    clc
    adc.b $32
    sta.w wArmyUploadAddress
    clc
    adc.w #$0020
    sta.w $04EE
    lda.b $2E
    asl a
    asl a
    sta.w wArmyUploadLength
    sta.w $04F5
    sep #$20
    lda.b #$7F
    sta.w wArmyUploadBank
    sta.w $04F4
ClearArmyTextLoop67:
    stz.w $0000,x
    stz.w $0001,x
    stz.w $0002,x
    stz.w $0003,x
    stz.w $0040,x
    stz.w $0041,x
    stz.w $0042,x
    stz.w $0043,x
    inx
    inx
    inx
    inx
    dec.b $2E
    bne ClearArmyTextLoop67
    lda.b #$01
    sta.w wArmyUploadMode
    sta.w $04F0
    lda.b #$18
    sta.w wArmyUploadPort
    sta.w $04F1
    lda.b #$03
    tsb.w $0041
    rts
ClearArmyTextEnd:
.ENDS

; Save selection coordinates, add 2E to tile attributes and
; copy highlight colors. Use DMA slots zero and one.
.BANK 3 SLOT 0
.ORG $146F
.SECTION "HighlightArmyText" FORCE
HighlightArmyText:
    ldx.w #$7C00
    stx.b $32
    lda.b armyOptions
    bit.b #$20
    beq HighlightArmyTextAt10
    ldx.w #$7C00
    stx.b $32
HighlightArmyTextAt10:
    lda.b armyTextLength
    asl a
    sta.b $30
    stz.b $31
    asl a
    sta.w wArmyUploadLength
    stz.w $04ED
    sta.w $04F5
    stz.w $04F6
    lda.b armyTextRow
    sta.b armyTextPreviousRow
    sta.b $2D
    lda.b armyTextColumn
    sta.b armyTextPreviousColumn
    sta.b $2C
    jsr.w IndexArmyCell
    rep #$20
    sta.w wArmyUploadSource
    clc
    adc.w #$0040
    sta.w $04F2
    lda.b $2C
    lsr a
    clc
    adc.b $32
    sta.w wArmyUploadAddress
    clc
    adc.w #$0020
    sta.w $04EE
HighlightArmyTextLoop4F:
    lda.w $0000,x
    clc
    adc.b $2E
    sta.w $0000,x
    lda.w $0040,x
    clc
    adc.b $2E
    sta.w $0040,x
    inx
    inx
    dec.b $30
    bne HighlightArmyTextLoop4F
    lda.w $35FF
    sta.w $3607
    lda.w $3603
    sta.w $360B
    sta.w $361B
    sep #$20
    inc.b captionPaletteDirty
    lda.b #$7F
    sta.w wArmyUploadBank
    sta.w $04F4
    lda.b #$01
    sta.w wArmyUploadMode
    sta.w $04F0
    lda.b #$18
    sta.w wArmyUploadPort
    sta.w $04F1
    lda.b #$03
    tsb.w $0041
    rts
HighlightArmyTextEnd:
.ENDS

; Subtract 2E at the saved coordinates and use slots two and
; three so a new selection can be drawn on the same frame.
.BANK 3 SLOT 0
.ORG $1507
.SECTION "UnhighlightArmyText" FORCE
UnhighlightArmyText:
    ldx.w #$7C00
    stx.b $32
    lda.b armyOptions
    bit.b #$20
    beq UnhighlightArmyTextAt10
    ldx.w #$7C00
    stx.b $32
UnhighlightArmyTextAt10:
    lda.b armyTextLength
    asl a
    sta.b $30
    stz.b $31
    asl a
    sta.w $04FE
    stz.w $04FF
    sta.w $0507
    stz.w $0508
    lda.b armyTextPreviousRow
    sta.b $2D
    lda.b armyTextPreviousColumn
    sta.b $2C
    jsr.w IndexArmyCell
    rep #$20
    sta.w $04FB
    clc
    adc.w #$0040
    sta.w $0504
    lda.b $2C
    lsr a
    clc
    adc.b $32
    sta.w $04F7
    clc
    adc.w #$0020
    sta.w $0500
UnhighlightArmyTextLoop4B:
    lda.w $0000,x
    sec
    sbc.b $2E
    sta.w $0000,x
    lda.w $0040,x
    sec
    sbc.b $2E
    sta.w $0040,x
    inx
    inx
    dec.b $30
    bne UnhighlightArmyTextLoop4B
    sep #$20
    lda.b #$7F
    sta.w $04FD
    sta.w $0506
    lda.b #$01
    sta.w $04F9
    sta.w $0502
    lda.b #$18
    sta.w $04FA
    sta.w $0503
    lda.b #$0C
    tsb.w $0041
    rts
UnhighlightArmyTextEnd:
.ENDS

; A is the length of the selected string. Remove palette 1
; and clear the two highlight bits.
.BANK 3 SLOT 0
.ORG $158A
.SECTION "DismissArmySelection" FORCE
DismissArmySelection:
    sta.b armyTextLength
    ldx.w #$0400
    stx.b $2E
    jsr.w UnhighlightArmyText
    lda.b #$01
    trb.b armyTextStyle
    lda.b #$02
    trb.b armyTextStyle
    rts
DismissArmySelectionEnd:
.ENDS

; Dispatch the first active pulse in priority order.
; Y supplies the vector row and 15D4 gives the byte offset.
.BANK 3 SLOT 0
.ORG $159D
.SECTION "ScanArmyButtons" FORCE
ScanArmyButtons:
    lda.b #$0C
    sta.b $2C
    ldx.w #$0000
    stx.b $2E
ScanArmyButtonsLoop09:
    phx
    lda.b #$00
    xba
    lda.l ArmyButtonPriority,x
    tax
    lda.b $06,x
    bne ScanArmyButtonsAt20
    plx
    inx
    inx
    dec.b $2C
    bne ScanArmyButtonsLoop09
    lda.b #$00
    rts
ScanArmyButtonsAt20:
    plx
    lda.l ArmyButtonPriority+1,x
    rep #$20
    sta.b $2C
    tya
    clc
    adc.b $2C
    tax
    sep #$20
    jsr ($0000,x)
    lda.b #$01
    rts
ScanArmyButtonsEnd:
.ENDS

; Read one-byte commands from FA:X through FF. Recompute
; the tile address at every step. Bit 80 suppresses the script.
.BANK 3 SLOT 0
.ORG $15EB
.SECTION "RunArmyPanel" FORCE
RunArmyPanel:
    lda.b armyOrderLock
    bit.b #$80
    bne RunArmyPanelAt36
    lda.b armyTextColumn
    sta.b armyTextX
    lda.b armyTextRow
    sta.b armyTextY
RunArmyPanelLoop0E:
    stx.b armyPanelScript
    lda.b armyTextX
    sta.b $2C
    lda.b armyTextY
    sta.b $2D
    jsr.w IndexArmyCell
    sep #$20
    ldx.b armyPanelScript
    lda.b #$00
    xba
    lda.l $FA0000,x
    cmp.b #$FF
    beq RunArmyPanelAt36
    asl a
    tax
    phy
    jsr (ArmyPanelCommands,x)
    ply
    ldx.b armyPanelScript
    inx
    bra RunArmyPanelLoop0E
RunArmyPanelAt36:
    ldx.w $0080
    stx.w $0082
    rts
RunArmyPanelEnd:
.ENDS

; Advance two tile rows and return to the left column.
.BANK 3 SLOT 0
.ORG $163C
.SECTION "NextArmyPanelRow" FORCE
NextArmyPanelRow:
    inc.b armyTextY
    inc.b armyTextY
    lda.b armyTextColumn
    sta.b armyTextX
    rts
NextArmyPanelRowEnd:
.ENDS

; Publish the whole 32 by 32 tilemap at VRAM 7C00.
.BANK 3 SLOT 0
.ORG $1645
.SECTION "TransferArmyPanel" FORCE
TransferArmyPanel:
    ldx.w #$5265
    stx.w wArmyUploadSource
    ldx.w #$0800
    stx.w wArmyUploadLength
    ldx.w #$7C00
    stx.w wArmyUploadAddress
    lda.b #$01
    sta.w wArmyUploadMode
    lda.b #$18
    sta.w wArmyUploadPort
    lda.b #$7F
    sta.w wArmyUploadBank
    lda.b #$01
    sta.w $0041
    jsr.w WaitStrategyFrame
    rts
TransferArmyPanelEnd:
.ENDS

; Duplicate transfer path, also called directly after text edits.
.BANK 3 SLOT 0
.ORG $166F
.SECTION "RefreshArmyPanel" FORCE
RefreshArmyPanel:
    ldx.w #$5265
    stx.w wArmyUploadSource
    ldx.w #$0800
    stx.w wArmyUploadLength
    ldx.w #$7C00
    stx.w wArmyUploadAddress
    lda.b #$01
    sta.w wArmyUploadMode
    lda.b #$18
    sta.w wArmyUploadPort
    lda.b #$7F
    sta.w wArmyUploadBank
    lda.b #$01
    sta.w $0041
    jsr.w WaitStrategyFrame
    rts
RefreshArmyPanelEnd:
.ENDS
