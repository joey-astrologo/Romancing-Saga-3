; Follow prior winning paths for all twelve slots. Reset
; the path scan at the boundary between halves.
.BANK 5 SLOT 0
.ORG $C74D
.SECTION "DrawPastRounds" FORCE
DrawPastRounds:
    sep #$20
    lda.w wBracketRound
    cmp.b #$02
    bcs BeginPastRounds
    rts
BeginPastRounds:
    ldy.w #$0000
    sty.b bracketLayer
    stz.b bracketIndex
    stz.b $42
    ldx.w #$FFFF
NextPastSlot:
    lda.w wBracketRound
    dec a
    cmp.b #$04
    bcc StorePastCount
    lda.b #$03
StorePastCount:
    sta.b $41
    stz.b $43
SeekPastPath:
    inx
    lda.l BracketPaths,x
    cmp.b #$F0
    bne SeekPastPath
    inx
TestPastRound:
    lda.b $43
    sta.b bracketArgument
    lda.b bracketIndex
    jsr.w TestBracketSlot
    cmp.b #$00
    beq AdvancePastSlot
DrawPastSegment:
    lda.l BracketPaths,x
    cmp.b #$E0
    bcs NextPastRound
    lda.b #$FF
    sec
    sbc.b $42
    jsr.w PlotBracketSegment
    bra DrawPastSegment
NextPastRound:
    inx
    inc.b $43
    dec.b $41
    bne TestPastRound
    dex
AdvancePastSlot:
    dex
    inc.b bracketIndex
    lda.b bracketIndex
    cmp.b #$06
    bne TestPastEnd
    ldx.w #$FFFF
    inc.b $42
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b bracketLayer
TestPastEnd:
    lda.b bracketIndex
    cmp.b #$0C
    bne NextPastSlot
    jsr.w WaitMenuVBlank
    rts
DrawPastRoundsEnd:
.ENDS

; Allocate one four-byte record per slot with countdown
; and path cursor for the current round.
.BANK 5 SLOT 0
.ORG $C7C2
.SECTION "SetUpBracketLines" FORCE
SetUpBracketLines:
    sep #$20
    lda.w wBracketRound
    bne BeginLineSetup
    rts
BeginLineSetup:
    stz.b bracketIndex
    ldy.w #$0000
    ldx.w #$FFFF
StartSlotLine:
    lda.w wBracketRound
    dec a
    cmp.b #$03
    bcs ClearSlotLine
    ora.b #$F0
    sta.b bracketTemp
SeekLineStart:
    inx
    lda.l BracketPaths,x
    cmp.b bracketTemp
    bne SeekLineStart
    lda.w wBracketRound
    dec a
    sta.b bracketArgument
    lda.b bracketIndex
    jsr.w TestBracketSlot
    cmp.b #$00
    bne TestLineMarker
ClearSlotLine:
    lda.b #$00
    sta.w wBracketProgress,y
    bra NextSlotLine
TestLineMarker:
    lda.l BracketPaths+1,x
    cmp.b #$E0
    bcs ClearSlotLine
    lda.b #$01
    sta.w wBracketProgress,y
    lda.w wBracketRound
    dec a
    beq StoreLineCursor
    lda.l BracketPaths-1,x     ; Previous segment length, after the round or cursor test.
    and.b #$0F
    inc a
    sta.w wBracketProgress,y
StoreLineCursor:
    inx
    rep #$20
    txa
    sta.w wBracketPath,y
    sep #$20
    dex
NextSlotLine:
    iny
    iny
    iny
    iny
    inc.b bracketIndex
    lda.b bracketIndex
    cmp.b #$06
    bne TestSlotEnd
    ldx.w #$FFFF
    bra StartSlotLine
TestSlotEnd:
    cmp.b #$0C
    bne StartSlotLine
    rts
SetUpBracketLinesEnd:
.ENDS

; Only update active records. Compare against segment
; length, advance cursor and stop at a terminal marker.
.BANK 5 SLOT 0
.ORG $C83A
.SECTION "StepBracketLines" FORCE
StepBracketLines:
    sep #$20
    lda.w wBracketRound
    bne StartBracketStep
    rts
StartBracketStep:
    ldy.w #$0000
    sty.b bracketLayer
    stz.b bracketIndex
    stz.b $41
    ldy.w #$0000
StepSlotLine:
    lda.w wBracketProgress,y
    beq AdvanceSlotLine
    phy
    ldx.w wBracketPath,y
    lda.w wBracketProgress,y
    clc
    adc.b $41
    jsr.w PlotBracketSegment
    ply
    lda.w wBracketProgress,y
    inc a
    sta.w wBracketProgress,y
    lda.l BracketPaths-1,x     ; Previous segment length, after the round or cursor test.
    and.b #$0F
    inc a
    cmp.w wBracketProgress,y
    bne AdvanceSlotLine
    rep #$20
    txa
    sta.w wBracketPath,y
    sep #$20
    lda.b #$01
    sta.w wBracketProgress,y
    lda.l BracketPaths,x
    cmp.b #$E0
    bcc AdvanceSlotLine
    lda.b #$00
    sta.w wBracketProgress,y
AdvanceSlotLine:
    iny
    iny
    iny
    iny
    inc.b bracketIndex
    lda.b bracketIndex
    cmp.b #$06
    bne TestLastSlotLine
    lda.b #$14
    sta.b $41
    bra StepSlotLine
TestLastSlotLine:
    cmp.b #$0C
    bne StepSlotLine
    rts
StepBracketLinesEnd:
.ENDS

; Read three layout bytes. FE selects the opposite side,
; FF uses the stored variant. Otherwise apply progress.
.BANK 5 SLOT 0
.ORG $C8A5
.SECTION "PlotBracketSegment" FORCE
PlotBracketSegment:
    sep #$20
    sta.b bracketTemp
    lda.l BracketPaths,x
    sta.b bracketArgument
    inx
    lda.l BracketPaths,x
    sta.b $08
    inx
    lda.l BracketPaths,x
    sta.b bracketMask
    inx
    lda.b bracketTemp
    cmp.b #$FE
    bne SelectSegmentVariant
    lda.b bracketMask
    clc
    adc.b #$14
    sta.b bracketMask
    bra StoreSegmentVariant
SelectSegmentVariant:
    cmp.b #$FF
    beq StoreSegmentVariant
    lda.b bracketMask
    and.b #$80
    beq UseLineProgress
    lda.b bracketTemp
    ora.b #$80
    sta.b bracketMask
    bra StoreSegmentVariant
UseLineProgress:
    lda.b bracketTemp
    sta.b bracketMask
StoreSegmentVariant:
    lda.b bracketMask
    sta.b $12
    jsr.w DrawBracketCell
    rts
PlotBracketSegmentEnd:
.ENDS

; Two halves of four columns by eleven rows. Flush at
; the midpoint and at each half boundary.
.BANK 5 SLOT 0
.ORG $C925
.SECTION "DrawBracketGrid" FORCE
DrawBracketGrid:
    ldy.w #$0000
    sty.b bracketLayer
    lda.b #$00
    sta.b $22
    sta.b $23
    stz.b $24
DrawGridTile:
    lda.b $22
    sta.b bracketArgument
    lda.b $23
    sta.b $08
    lda.b $24
    sta.b $12
    jsr.w DrawBracketCell
    lda.b $22
    inc a
    and.b #$03
    sta.b $22
    bne DrawGridTile
    inc.b $23
    lda.b $23
    cmp.b #$06
    bne CheckGridRows
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b bracketLayer
CheckGridRows:
    lda.b $23
    cmp.b #$0B
    bne DrawGridTile
    lda.b #$0F
    sta.b bracketArgument
    lda.b #$0D
    sta.b $08
    lda.b #$02
    sta.b $0C
    ldy.w #$0382
    sty.b bracketLane
    jsr.w QueueMenuText
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b bracketLayer
    lda.b #$00
    sta.b $22
    sta.b $23
    lda.b $24
    clc
    adc.b #$14
    sta.b $24
    cmp.b #$28
    bne DrawGridTile
    rts
DrawBracketGridEnd:
.ENDS

; Upload four 512-byte name buffers per batch. Advance
; VRAM word destination by 0400 after each transfer.
.BANK 5 SLOT 0
.ORG $CA21
.SECTION "DrawTeamNames" FORCE
DrawTeamNames:
    sep #$20
    ldy.w #$24D0
    sty.b $22
    stz.b $24
    ldy.w #$0000
    sty.b bracketBuffer
    ldx.w #$0000
StageTeamName:
    lda.w wBracketTeams,x
    sta.b bracketArgument
    jsr.w RenderTeamName
    inc.b $24
    lda.b $24
    and.b #$03
    bne NextTeamName
    ldy.b $22
    sty.w wMenuTransferB
    ldy.w #$0800
    sty.w $2B26
    jsr.w WaitMenuVBlank
    rep #$20
    stz.b bracketBuffer
    lda.b $22
    clc
    adc.w #$0400
    sta.b $22
    sep #$20
NextTeamName:
    inx
    cpx.w #$000C
    bne StageTeamName
    rts
DrawTeamNamesEnd:
.ENDS

; FD:5960 plus ID times eight. Skip double-byte tails
; while counting non-padding glyphs. Center within the
; lane and always advance the caller's offset by 0200.
.BANK 5 SLOT 0
.ORG $CA65
.SECTION "RenderTeamName" FORCE
RenderTeamName:
    php
    phx
    phy
    rep #$20
    lda.b bracketArgument
    and.w #$00FF
    asl a
    asl a
    asl a
    adc.w #$5960
    sta.b bracketPointer
    sep #$20
    lda.b #$FD
    sta.b bracketBank
    lda.b #$80
    sta.b bracketTemp
    ldy.b bracketBuffer
    lda.b #$00
ClearTeamNamePair:
    sta.w wMenuFontBuffer,y
    iny
    sta.w wMenuFontBuffer,y
    iny
    dec.b bracketTemp
    bne ClearTeamNamePair
    stz.b bracketTemp
    ldy.w #$0000
CountTeamGlyph:
    lda [bracketPointer],y
    cmp.b #$50
    beq SkipTeamPad
    inc.b bracketTemp
SkipTeamPad:
    iny
    cmp.b #$50
    bcs TestTeamWidth
    iny
TestTeamWidth:
    cpy.w #$0008
    bne CountTeamGlyph
    ldy.b bracketBuffer
    sty.b bracketIndex
    lda.b #$08
    sec
    sbc.b bracketTemp
    rep #$20
    and.w #$00FE
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b bracketBuffer
    sta.b bracketBuffer
    sep #$20
    lda.b #$08
    sta.b bracketArgument
    jsr.w RenderMenuField
    rep #$20
    lda.b bracketIndex
    clc
    adc.w #$0200
    sta.b bracketBuffer
    sep #$20
    ply
    plx
    plp
    rts
RenderTeamNameEnd:
.ENDS

; Scan live high bits in slot order. Return 12 when empty.
.BANK 5 SLOT 0
.ORG $CADA
.SECTION "FirstActiveTeam" FORCE
FirstActiveTeam:
    sep #$20
    stz.b bracketTemp
    lda.b #$80
TestFirstEight:
    bit.w wBracketActive
    bne ReturnActiveTeam
    inc.b bracketTemp
    lsr a
    bne TestFirstEight
    lda.b #$80
TestFinalFour:
    bit.w $070D
    bne ReturnActiveTeam
    inc.b bracketTemp
    lsr a
    cmp.b #$08
    bne TestFinalFour
ReturnActiveTeam:
    lda.b bracketTemp
    rts
FirstActiveTeamEnd:
.ENDS
