; The New Game caller already chose selector 05. Use a complete menu
; service per screen so each gets its own map, NMI queue and OAM reset.
; No title graphics, field interrupts or gameplay buffers are borrowed.
.DEFINE Answer     $1fa5 ; 0 Yes, 1 No, 2 B
.DEFINE Notice     $1fab ; 1 changed, 2 no healthy source
.DEFINE TextWidth  $1fac
.DEFINE TextOffset $1fad ; word
.DEFINE InkTile    $1fba ; word, VRAM tile number

NewGameFlow:
    php
    phb
    sep #$20
    rep #$10
    lda.b #$7e
    pha
    plb
    stz.w Notice
    lda.b #$ff
    sta.w SourceSlot
AskNewGame:
    stz.w Restart
    lda.b #$ff
    sta.w ProfileSlot
    lda.b #1
    jsr.w NewScreen
    lda.w Answer
    cmp.b #2
    beq ExitNewGame
    cmp.b #1
    beq ChooseHero
PickSource:
    lda.b #2
    jsr.w NewScreen
    lda.w $0600
    bne AskNewGame
    lda.b #3
    jsr.w NewScreen
    lda.w Notice
    bne AskNewGame
    lda.w Answer
    bne PickSource
    lda.w Restart
    cmp.b #1
    bne AskNewGame
ChooseHero:
    stz.w NewStage
    stz.w Notice
    lda.b #5
    sta.w $0600
    jsl.l $c50003
    lda.w $0600
    beq EndNewGame
    lda.w Restart
    stz.w Restart
    beq AskNewGame
    lda.b #$ff
    sta.w ProfileSlot
    bra PickSource
ExitNewGame:
    stz.w NewStage
    lda.b #1
    sta.w $0600
EndNewGame:
    plb
    plp
    rtl

NewScreen:
    sta.w NewStage
    lda.b #1
    sta.w $0600
    jsl.l $c50003
    rts

; Reached only through the normal selector 01 dispatch, DBR=7E D=0600.
MenuGate:
    lda.w NewStage
    beq OrdinaryLoad
    cmp.b #2
    beq OpenSources
    cmp.b #3
    beq PreviewParty
    jsr.w FindSource
    jsr.w InitializePage
    jsr.w DrawQuestion
    jsr.w AnswerQuestion
    stz.w Notice
    rtl
OrdinaryLoad:
    jml NativeOpenLoad

OpenSources:
    jsr.w FindSource
    lda.w Notice
    bne NoSources
    jsl.l NativeOpenLoad
    lda.b $00
    bne NoSources
    ; The checked preview saved the selected identity. The party and
    ; final handoff both require this same page, even across a long wait.
    lda.b $dc
    dec a
    sta.w SourceSlot
NoSources:
    rtl

PreviewParty:
    jsr.w ValidateSource
    bcc SourceChanged
    jsr.w InitializePage
    jsr.w DrawParty
    jsr.w AnswerQuestion
    lda.w Answer
    bne PartyBack
    jsr.w ValidateSource
    bcc SourceChanged
    phd
    ldx.w #DP
    phx
    pld
    ldx.b Row
    jsr.w BindRow
    pld
    lda.b #1
    sta.w Restart
PartyBack:
    rtl
SourceChanged:
    lda.b #1
    sta.w Notice
    rtl

ValidateSource:
    phd
    ldx.w #DP
    phx
    pld
    jsr.w FreshScan
    lda.b ReadOnly
    bne BadSource
    lda.w SourceSlot
    jsr.w CompareRow
    bcc BadSource
    lda.b Rows,x
    cmp.b #1
    bne BadSource
    pld
    sec
    rts
BadSource:
    pld
    clc
    rts

; Preserve the cursor on Back. Never enter the stock no-saves reset.
FindSource:
    phd
    ldx.w #DP
    phx
    pld
    jsr.w FreshScan
    lda.b ReadOnly
    bne NoneEligible
    lda.w SourceSlot
    cmp.b #3
    bcs SearchFirst
    jsr.w SelectRow
    lda.b Rows,x
    cmp.b #1
    beq HaveSource
SearchFirst:
    stz.w SourceSlot
FindNext:
    lda.w SourceSlot
    jsr.w SelectRow
    lda.b Rows,x
    cmp.b #1
    beq HaveSource
    inc.w SourceSlot
    lda.w SourceSlot
    cmp.b #3
    bcc FindNext
NoneEligible:
    lda.b #2
    sta.w Notice
HaveSource:
    pld
    rts

; At C5:850E. Only Continue may issue operation 0. The source picker
; returns success to CloseLoadMenu after the stock operation 2 preview.
SubmitLoad:
    lda.w NewStage
    bne SourceOnly
    stz.b $06
    jml NativeSlot
SourceOnly:
    lda.b #0
    rtl

; After drawing all three previews, use only free BG2 tiles $3C0..$3FF.
; Stock English Play Time, Empty and Location still own the preceding tiles.
LoadHeading:
    lda.w NewStage
    cmp.b #2
    bne LoadRow
    jsl.l NativeWait
    ldy.w #$03c0
    sty.w InkTile
    ldy.w #$0404
    jsr.w NewHeading
    ldy.w #$040b
    ldx.w #TextSelect
    lda.b #5
    jsr.w NewLine
    ; Distinguish rejected media from an ordinary empty slot. Each
    ; unavailable row references the same four-cell strip.
    ldx.w #0
    ldy.w #$0c0e
UnavailableRow:
    lda.w DP+Rows,x
    cmp.b #2
    bcc NextPreviewRow
    phx
    phy
    ldx.w #$03e8
    stx.w InkTile
    ldx.w #TextUnavailable
    lda.b #4
    jsr.w NewLine
    ply
    plx
NextPreviewRow:
    rep #$20
    tya
    clc
    adc.w #$0600
    tay
    txa
    clc
    adc.w #16
    tax
    sep #$20
    cpx.w #48
    bcc UnavailableRow
LoadRow:
    lda.b #5
    sta.w $4ee6
    rtl

InitializePage:
    stz.b $a7
    stz.b $a8
    stz.b $8a
    lda.b #$5c
    sta.b $8d
    stz.b $05
    jsl.l NativeWait
    ; Clear BG2 including any names from the previous screen. Only the
    ; menu NMI writes VRAM. Publish a complete transfer with address last.
    rep #$20
    ldx.w #$07fe
ClearPage:
    stz.w $2b28,x
    dex
    dex
    bpl ClearPage
    lda.w #$0800
    sta.w $2b26
    lda.w #$5c00
    sta.w $2b24
    lda.w #$0180
    sta.w InkTile
    sep #$20
    jsr.w AwaitText
    lda.w NewStage
    cmp.b #3
    beq PartyHeading
    ldy.w #$0100
    sty.b $91
    ldy.w #$040e
    bra NewHeading
PartyHeading:
    ldy.w #$03a0
    sty.w InkTile
    ldy.w #$0415
NewHeading:
    phy
    sty.b $08
    lda.b #5
    sta.b $06
    stz.b $07
    jsl.l NativeBar
    ply
    ldx.w #TextHeading
    lda.b #5
    bra NewLine

DrawQuestion:
    ldy.w #$0b0a
    ldx.w #TextQuestion
    lda.b #12
    jsr.w NewLine
    lda.w Notice
    beq CenterChoices
    ldy.w #$170c
    cmp.b #2
    bne ChangedMessage
    ldx.w #TextMissing
    lda.b #7
    bra ExplainChoice
ChangedMessage:
    ldx.w #TextChanged
    lda.b #8
ExplainChoice:
    jsr.w NewLine
CenterChoices:
    ldy.w #$0f0f
    jsr.w DrawAnswers
    ldy.w #$7866
    sty.b $06
    rts

DrawAnswers:
    phy
    ldx.w #TextYes
    lda.w Notice
    cmp.b #2
    bne ShowYes
    ldx.w #TextDisabled
ShowYes:
    lda.b #2
    jsr.w NewLine
    ply
    rep #$20
    tya
    clc
    adc.w #$0300
    tay
    sep #$20
    ldx.w #TextNo
    lda.b #2

; A width in 16-pixel cells, Y row:column, X source offset. Expand the
; translated ink into bitplane zero. Queue the map after the glyph DMA.
NewLine:
    sty.w TextOffset
    sta.w TextWidth
    rep #$20
    and.w #$00ff
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $2b26
    ldy.w #0
    sep #$20
CopyInk:
    lda.l $4d4800,x
    sta.w $2b28,y
    lda.b #0
    sta.w $2b29,y
    inx
    iny
    iny
    cpy.w $2b26
    bcc CopyInk
    rep #$20
    lda.w InkTile
    sta.b $0e
    asl a
    asl a
    asl a
    sta.w $2b24
    sep #$20
    jsr.w AwaitText
    lda.w TextOffset
    sta.b $06
    lda.w TextOffset+1
    sta.b $08
    lda.w TextWidth
    sta.b $0c
MapText:
    ldy.w #$5c00
    sty.b $0a
    ldy.w #0
    sty.b $10
    jsl.l NativeSpan
    ldy.b $0e
    sty.w InkTile
    jsl.l NativeWait
    rts
AwaitText:
    jsl.l NativeWait
    lda.w $2b24
    cmp.b #$ff
    bne AwaitText
    rts

AnswerQuestion:
    ldy.b $06
    sty.w TextOffset
    lda.b #1
    sta.w Answer
    lda.b #$13
    sta.b $a7
    sta.b $a8
    jsr.w PointAtAnswer
ShowQuestion:
    jsl.l NativeWait
    inc.b $8a
    lda.b $8a
    cmp.b #15
    bcc ShowQuestion
ReleaseQuestion:
    jsl.l NativeWait
    jsl.l NativeButtons
    lda.b $03
    ora.b $04
    bne ReleaseQuestion
WaitAnswer:
    jsl.l NativeWait
    jsl.l NativeVertical
    lda.b $06
    beq CheckAnswer
    lda.w Notice
    cmp.b #2
    bne ChangeAnswer
    lda.b #1
    sta.b $06
    jsl.l NativeSound
    bra WaitAnswer
ChangeAnswer:
    lda.w Answer
    eor.b #1
    sta.w Answer
    jsr.w PointAtAnswer
CheckAnswer:
    jsl.l NativeButtons
    lda.b $06
    beq WaitAnswer
    cmp.b #2
    bne FadeQuestion
    sta.w Answer
FadeQuestion:
    jsl.l NativeWait
    dec.b $8a
    bne FadeQuestion
    rts
PointAtAnswer:
    ldy.w TextOffset
    sty.b $06
    lda.w Answer
    beq PlaceAnswer
    clc
    lda.b $07
    adc.b #24
    sta.b $07
PlaceAnswer:
    lda.b #0
    jsl.l NativeCursor
    rts
