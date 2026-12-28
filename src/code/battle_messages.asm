; Flag 10 selects offset-bounded control text instead of a fixed field.
.BANK 62 SLOT 0
.ORG $B585
.SECTION "CountBattleGlyphs" FORCE
CountBattleGlyphs:
    lda.b battleNoticeFlags
    bit.b #$10
    beq CountBattleGlyphsAt0B
    jsr.w CountBattleTokens
    bra CountBattleGlyphsAt0E
CountBattleGlyphsAt0B:
    jsr.w CountBattleField
CountBattleGlyphsAt0E:
    lda.b feCount
    rtl
CountBattleGlyphsEnd:
.ENDS

; Stop at 50 or the byte limit. Codes below 24 consume two bytes.
.BANK 62 SLOT 0
.ORG $B596
.SECTION "CountBattleField" FORCE
CountBattleField:
    ldx.b battleCommand
    phx
    stz.b feCount
    lda.b feTextLimit
    sta.b battleCommand
    stz.b $9F
    ldy.w #$0000
CountBattleFieldLoop0E:
    lda [battleNamePtr],y
    cmp.b #$50
    beq CountBattleFieldAt20
    cmp.b #$24
    bcs CountBattleFieldAt19
    iny
CountBattleFieldAt19:
    iny
    inc.b feCount
    cpy.b battleCommand
    bne CountBattleFieldLoop0E
CountBattleFieldAt20:
    plx
    stx.b battleCommand
    rts
CountBattleFieldEnd:
.ENDS

; Count both control codes and visible characters. Five prefix
; bytes, including delay, take one additional byte.
.BANK 62 SLOT 0
.ORG $B5BA
.SECTION "CountBattleTokens" FORCE
CountBattleTokens:
    ldx.b battleWorkWord
    phx
    lda.b battleWorkA
    pha
    jsr.w MeasureBattleMessage
    stz.b feCount
    ldy.w #$0000
CountBattleTokensLoop0E:
    lda [battleNamePtr],y
    sta.b battleWorkA
    ldx.w #$0000
CountBattleTokensLoop15:
    lda.l BattleWideTokens,x
    cmp.b #$FF
    beq CountBattleTokensAt25
    cmp.b battleWorkA
    beq CountBattleTokensAt24
    inx
    bra CountBattleTokensLoop15
CountBattleTokensAt24:
    iny
CountBattleTokensAt25:
    iny
    inc.b feCount
    cpy.b battleWorkWord
    bne CountBattleTokensLoop0E
    pla
    sta.b battleWorkA
    plx
    stx.b battleWorkWord
    rts
CountBattleTokensEnd:
.ENDS

; Subtract adjacent FD directory entries selected by pointer
; below 9A00 for 6000, otherwise 9800. Length goes to 8A.
.BANK 62 SLOT 0
.ORG $B5F3
.SECTION "MeasureBattleMessage" FORCE
MeasureBattleMessage:
    rep #$20
    lda.b battleNamePtr
    cmp.w #$9A00
    sep #$20
    bcs MeasureBattleMessageAt33
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l romDescriptionsIndex,x
    sta.b battleWorkWord
    sep #$20
    lda.b $65
    rep #$20
    and.w #$00FF
    inc a
    asl a
    tax
    lda.l romDescriptionsIndex,x
    sec
    sbc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
    bra MeasureBattleMessageAt59
MeasureBattleMessageAt33:
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    sta.b battleWorkWord
    sep #$20
    lda.b $65
    rep #$20
    and.w #$00FF
    inc a
    asl a
    tax
    lda.l $FD9800,x
    sec
    sbc.b battleWorkWord
    sta.b battleWorkWord
    sep #$20
MeasureBattleMessageAt59:
    rts
MeasureBattleMessageEnd:
.ENDS

; Zero-extend BF and use the same threshold search as C4.
.BANK 62 SLOT 0
.ORG $B64D
.SECTION "SelectBattleByteDigits" FORCE
SelectBattleByteDigits:
    lda.b $BF
    sta.b battleDividend
    stz.b $C5
    jsl.l SelectBattleWordDigits
    rtl
SelectBattleByteDigitsEnd:
.ENDS

; Return digit count in 1A and first digit address in AA..AC.
; Zero still needs one character.
.BANK 62 SLOT 0
.ORG $B658
.SECTION "SelectBattleWordDigits" FORCE
SelectBattleWordDigits:
    rep #$20
    lda.b battleDividend
    bne SelectBattleWordDigitsAt10
    ldx.w #$09D8
    stx.b battleNamePtr
    lda.w #$0001
    bra SelectBattleWordDigitsAt30
SelectBattleWordDigitsAt10:
    ldy.w #$0005
    ldx.w #$0000
SelectBattleWordDigitsLoop16:
    lda.l BattleDigitStarts,x
    cmp.b battleDividend
    beq SelectBattleWordDigitsAt27
    bcc SelectBattleWordDigitsAt27
    inx
    inx
    inx
    inx
    dey
    bra SelectBattleWordDigitsLoop16
SelectBattleWordDigitsAt27:
    inx
    inx
    lda.l BattleDigitStarts,x
    sta.b battleNamePtr
    tya
SelectBattleWordDigitsAt30:
    sep #$20
    sta.b feDigitCount
    lda.b #$00
    sta.b feTextBank
    rtl
SelectBattleWordDigitsEnd:
.ENDS

; Preserve the long source over the whole string. Advance by
; one or two bytes per token. Optional pacing waits on each glyph.
.BANK 62 SLOT 0
.ORG $B6A5
.SECTION "DrawBattleMessage" FORCE
DrawBattleMessage:
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    lda.b feTextFlags
    and.b #$FB
    sta.b feTextFlags
    lda.b feTextX
    sta.b feColumn
    lda.b feTextY
    sta.b feRow
    jsl.l CountBattleGlyphs
DrawBattleMessageLoop18:
    pha
    lda [battleNamePtr]
    cmp.b #$50
    bcc DrawBattleMessageAt28
    sec
    sbc.b #$50
    sta.b feGlyphId
    stz.b feGlyphPage
    bra DrawBattleMessageAt42
DrawBattleMessageAt28:
    cmp.b #$24
    bcs DrawBattleMessageAt3B
    and.b #$DF
    sta.b feGlyphPage
    ldx.b battleNamePtr
    inx
    stx.b battleNamePtr
    lda [battleNamePtr]
    sta.b feGlyphId
    bra DrawBattleMessageAt42
DrawBattleMessageAt3B:
    sta.b feGlyphId
    jsr.w DispatchBattleTextControl
    bra DrawBattleMessageAt5D
DrawBattleMessageAt42:
    jsr.w DrawBattleGlyph
    jsr.w AdvanceBattlePixels
    ldx.b battleNamePtr
    inx
    stx.b battleNamePtr
    jsr.w AdvanceBattleText
    jsr.w ScrollBattleText
    lda.b $22
    bit.b #$40
    bne DrawBattleMessageAt5D
    jsl.l WaitBattleFrame
DrawBattleMessageAt5D:
    lda.b feColumn
    sta.b feTextX
    lda.b feRow
    sta.b feTextY
    pla
    dec a
    bne DrawBattleMessageLoop18
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    rtl
DrawBattleMessageEnd:
.ENDS

; Wrap at column 24 to column four, two rows lower.
.BANK 62 SLOT 0
.ORG $B715
.SECTION "AdvanceBattleText" FORCE
AdvanceBattleText:
    inc.b feColumn
    inc.b feColumn
    lda.b feColumn
    cmp.b #$18
    bcc AdvanceBattleTextAt12
    lda.b #$04
    sta.b feColumn
    inc.b feRow
    inc.b feRow
AdvanceBattleTextAt12:
    rts
AdvanceBattleTextEnd:
.ENDS

; At row ten commit, copy 6 to 4 and 8 to 6, rebuild the bottom
; window row and resume after eight frames.
.BANK 62 SLOT 0
.ORG $B728
.SECTION "ScrollBattleText" FORCE
ScrollBattleText:
    lda.b feBoxY
    pha
    lda.b feBoxX
    pha
    lda.b feColumn
    pha
    lda.b feRow
    cmp.b #$0A
    bcc ScrollBattleTextAt4D
    lda.b feRowFlags
    and.b #$EF
    sta.b feRowFlags
    jsl.l QueueBattleTextUpload
    lda.b #$06
    sta.b battleWorkA
    lda.b #$04
    sta.b battleWorkB
    jsr.w MoveBattleRowPair
    lda.b #$08
    sta.b battleWorkA
    lda.b #$06
    sta.b battleWorkB
    jsr.w MoveBattleRowPair
    lda.b #$08
    sta.b feBoxY
    jsl.l DrawBattleBoxRow
    jsl.l QueueBattleTextUpload
    lda.b #$08
    sta.b feWait
    jsl.l WaitBattleFrames
    lda.b #$08
    sta.b feRow
    lda.b feRowFlags
    ora.b #$10
    sta.b feRowFlags
ScrollBattleTextAt4D:
    pla
    sta.b feColumn
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rts
ScrollBattleTextEnd:
.ENDS

; Source already points past the control. Subtract 24 and
; use a bank-local word. No explicit upper bound.
.BANK 62 SLOT 0
.ORG $B77F
.SECTION "DispatchBattleTextControl" FORCE
DispatchBattleTextControl:
    ldx.b battleNamePtr
    inx
    stx.b battleNamePtr
    lda.b feGlyphId
    rep #$20
    and.w #$00FF
    sec
    sbc.w #$0024
    asl a
    tax
    sep #$20
    jmp (BattleTextControls,x)
DispatchBattleTextControlEnd:
.ENDS

; Return to column four and advance two rows.
.BANK 62 SLOT 0
.ORG $B7A2
.SECTION "BattleLineBreak" FORCE
BattleLineBreak:
    lda.b #$04
    sta.b feColumn
    inc.b feRow
    inc.b feRow
    jsr.w ScrollBattleText
    rts
BattleLineBreakEnd:
.ENDS

; Consume one frame count. A zero count returns immediately.
.BANK 62 SLOT 0
.ORG $B7AE
.SECTION "BattleTextDelay" FORCE
BattleTextDelay:
    lda [battleNamePtr]
    sta.b feWait
    jsl.l WaitBattleFrames
    ldx.b battleNamePtr
    inx
    stx.b battleNamePtr
    rts
BattleTextDelayEnd:
.ENDS

; Resolve selector zero through C2:0943.
.BANK 62 SLOT 0
.ORG $B7BC
.SECTION "InsertBattleNameZero" FORCE
InsertBattleNameZero:
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    stz.w wFeSubstitution
    jsl.l ResolveBattleSubstitution
    jsr.w DrawBattleSubstitution
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    rts
InsertBattleNameZeroEnd:
.ENDS

; Resolve selector one through C2:0943.
.BANK 62 SLOT 0
.ORG $B7D3
.SECTION "InsertBattleNameOne" FORCE
InsertBattleNameOne:
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    lda.b #$01
    sta.w wFeSubstitution
    jsl.l ResolveBattleSubstitution
    jsr.w DrawBattleSubstitution
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    rts
InsertBattleNameOneEnd:
.ENDS

; Substitute up to eight bytes from 7E:F300.
.BANK 62 SLOT 0
.ORG $B7EC
.SECTION "InsertBattlePartyName" FORCE
InsertBattlePartyName:
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    ldx.w #$F300
    stx.b battleNamePtr
    lda.b #$7E
    sta.b feTextBank
    lda.b #$08
    sta.b feTextLimit
    jsr.w DrawBattleSubstitution
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    rts
InsertBattlePartyNameEnd:
.ENDS

; Resolve selector two through C2:0943.
.BANK 62 SLOT 0
.ORG $B809
.SECTION "InsertBattleNameTwo" FORCE
InsertBattleNameTwo:
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    lda.b #$02
    sta.w wFeSubstitution
    jsl.l ResolveBattleSubstitution
    jsr.w DrawBattleSubstitution
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    rts
InsertBattleNameTwoEnd:
.ENDS

; Preserve outer flags. Clear the control mode for the inner draw.
.BANK 62 SLOT 0
.ORG $B822
.SECTION "DrawBattleSubstitution" FORCE
DrawBattleSubstitution:
    lda.b feColumn
    sta.b feTextX
    lda.b feRow
    sta.b feTextY
    lda.b battleNoticeFlags
    pha
    and.b #$EF
    sta.b battleNoticeFlags
    jsl.l DrawBattleMessage
    pla
    sta.b battleNoticeFlags
    rts
DrawBattleSubstitutionEnd:
.ENDS

; Optionally mask BG3. Run C1:0000 with NMI off and enable auto-read
; and NMI after acknowledging the latch.
.BANK 62 SLOT 0
.ORG $B839
.SECTION "RunBattleAnimation" FORCE
RunBattleAnimation:
    jsr.w HideBattleMessageLayer
    jsl.l WaitBattleFrame
    lda.b #$00
    sta.l NMITIMEN
    sta.l MDMAEN
    jsl.l PresentBattle
    lda.l RDNMI
    lda.b #$81
    sta.l NMITIMEN
    rtl
RunBattleAnimationEnd:
.ENDS
