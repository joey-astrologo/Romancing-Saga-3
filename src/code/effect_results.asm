; Skip the standalone number pass if there are no results.
.BANK 1 SLOT 0
.ORG $B6CB
.SECTION "PresentResultValues" FORCE
PresentResultValues:
    lda.w wC1Results
    cmp.b #$00
    bne PresentResultValuesAt08
    rts
PresentResultValuesAt08:
    jmp.w QueueFixedAmounts
PresentResultValuesEnd:
.ENDS

; Process nonempty packets in five passes over the same fourteen-byte records.
.BANK 1 SLOT 0
.ORG $B6D6
.SECTION "RunResultPasses" FORCE
RunResultPasses:
    lda.w wC1Results
    cmp.b #$00
    bne RunResultPassesAt08
    rts
RunResultPassesAt08:
    jsr.w QueueResultBitSix
    jsr.w QueueResultAmounts
    jsr.w QueueResultBitThree
    jsr.w QueueResultBitFour
    jmp.w QueueResultBitFive
RunResultPassesEnd:
.ENDS

; Queue the two-symbol marker when bit 6 is set.
.BANK 1 SLOT 0
.ORG $B6ED
.SECTION "QueueResultBitSix" FORCE
QueueResultBitSix:
    jsr.w PrimeResultTracks
    lda.w wC1Results
    sta.w $0D6F
    stz.w $0D70
    ldx.w #$0000
QueueResultBitSixLoop0F:
    lda.w wC1ResultSpecial,x
    bit.b #$40
    beq QueueResultBitSixAt19
    jsr.w QueueDoubleMarker
QueueResultBitSixAt19:
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    dec.w $0D6F
    bne QueueResultBitSixLoop0F
    lda.w $0D70
    cmp.b #$00
    beq QueueResultBitSixAt32
    jmp.w RunBattleTracks
QueueResultBitSixAt32:
    rts
QueueResultBitSixEnd:
.ENDS

; Low bits select number attributes. Bit 7 can also request the marker.
.BANK 1 SLOT 0
.ORG $B720
.SECTION "QueueResultAmounts" FORCE
QueueResultAmounts:
    jsr.w PrimeResultTracks
    lda.w wC1Results
    sta.w $0D6F
    stz.w $0D70
    ldx.w #$0000
QueueResultAmountsLoop0F:
    lda.w wC1ResultSpecial,x
    and.b #$03
    beq QueueResultAmountsAt19
    jsr.w QueueActorAmount
QueueResultAmountsAt19:
    lda.w wC1ResultSpecial,x
    bit.b #$80
    beq QueueResultAmountsAt23
    jsr.w QueueDoubleMarker
QueueResultAmountsAt23:
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    dec.w $0D6F
    bne QueueResultAmountsLoop0F
    lda.w $0D70
    cmp.b #$00
    beq QueueResultAmountsAt3C
    jmp.w RunBattleTracks
QueueResultAmountsAt3C:
    rts
QueueResultAmountsEnd:
.ENDS

; Schedule symbol 1.
.BANK 1 SLOT 0
.ORG $B75D
.SECTION "QueueResultBitThree" FORCE
QueueResultBitThree:
    jsr.w PrimeResultTracks
    lda.w wC1Results
    sta.w $0D6F
    stz.w $0D70
    ldx.w #$0000
QueueResultBitThreeLoop0F:
    lda.w wC1ResultSpecial,x
    bit.b #$08
    beq QueueResultBitThreeAt19
    jsr.w QueueSingleMarker
QueueResultBitThreeAt19:
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    dec.w $0D6F
    bne QueueResultBitThreeLoop0F
    lda.w $0D70
    cmp.b #$00
    beq QueueResultBitThreeAt32
    jmp.w RunBattleTracks
QueueResultBitThreeAt32:
    rts
QueueResultBitThreeEnd:
.ENDS

; Schedule symbols 0B..0D.
.BANK 1 SLOT 0
.ORG $B790
.SECTION "QueueResultBitFour" FORCE
QueueResultBitFour:
    jsr.w PrimeResultTracks
    lda.w wC1Results
    sta.w $0D6F
    stz.w $0D70
    ldx.w #$0000
QueueResultBitFourLoop0F:
    lda.w wC1ResultSpecial,x
    bit.b #$10
    beq QueueResultBitFourAt19
    jsr.w QueueFirstTriple
QueueResultBitFourAt19:
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    dec.w $0D6F
    bne QueueResultBitFourLoop0F
    lda.w $0D70
    cmp.b #$00
    beq QueueResultBitFourAt32
    jmp.w RunBattleTracks
QueueResultBitFourAt32:
    rts
QueueResultBitFourEnd:
.ENDS

; Schedule symbols 0E, 0F, 17.
.BANK 1 SLOT 0
.ORG $B7C3
.SECTION "QueueResultBitFive" FORCE
QueueResultBitFive:
    jsr.w PrimeResultTracks
    lda.w wC1Results
    sta.w $0D6F
    stz.w $0D70
    ldx.w #$0000
QueueResultBitFiveLoop0F:
    lda.w wC1ResultSpecial,x
    bit.b #$20
    beq QueueResultBitFiveAt19
    jsr.w QueueSecondTriple
QueueResultBitFiveAt19:
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    dec.w $0D6F
    bne QueueResultBitFiveLoop0F
    lda.w $0D70
    cmp.b #$00
    beq QueueResultBitFiveAt32
    jmp.w RunBattleTracks
QueueResultBitFiveAt32:
    rts
QueueResultBitFiveEnd:
.ENDS

; Use explicit cell positions instead of combatant positions.
.BANK 1 SLOT 0
.ORG $B7F6
.SECTION "QueueFixedAmounts" FORCE
QueueFixedAmounts:
    jsr.w PrimeResultTracks
    lda.w wC1Results
    sta.w $0D6F
    stz.w $0D70
    ldx.w #$0000
QueueFixedAmountsLoop0F:
    jsr.w QueueCellAmount
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    dec.w $0D6F
    bne QueueFixedAmountsLoop0F
    lda.w $0D70
    cmp.b #$00
    beq QueueFixedAmountsAt2B
    jmp.w RunBattleTracks
QueueFixedAmountsAt2B:
    rts
QueueFixedAmountsEnd:
.ENDS

; Clear tracks and install the EA group from E6:CADB.
.BANK 1 SLOT 0
.ORG $B822
.SECTION "PrimeResultTracks" FORCE
PrimeResultTracks:
    jsr.w ClearBattleTracks
    rep #$20
    lda.l $E6CADB
    sta.w wC1Param1
    sep #$20
    jmp.w AppendEaTracks
PrimeResultTracksEnd:
.ENDS

; Derive attributes from result type plus four. Position below target.
.BANK 1 SLOT 0
.ORG $B833
.SECTION "QueueActorAmount" FORCE
QueueActorAmount:
    inc.w $0D70
    clc
    adc.b #$04
    asl a
    sta.w $0D71
    lda.w wC1ResultTarget,x
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w $0D66
    sep #$20
    jsr.w SplitResultAmount
    jsr.w CountResultDigits
    jsr.w AlignResultText
    lda.b #$04
    sta.w $0D6D
    lda.b #$04
    sta.w $0D74
    lda.w $0D68
    jsr.w AppendResultSymbol
    lda.w $0D69
    jsr.w AppendResultSymbol
    lda.w $0D6A
    jsr.w AppendResultSymbol
    lda.w $0D6B
    jmp.w AppendResultSymbol
QueueActorAmountEnd:
.ENDS

; Scale the two position bytes by eight and queue four decimal slots.
.BANK 1 SLOT 0
.ORG $B87C
.SECTION "QueueCellAmount" FORCE
QueueCellAmount:
    inc.w $0D70
    lda.b #$0A
    sta.w $0D71
    rep #$20
    lda.w wC1ResultStatus,x
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w $0D66
    lda.w wC1ResultStatusHi,x
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w $0D64
    sep #$20
    jsr.w SplitResultAmount
    jsr.w CountResultDigits
    jsr.w AlignResultText
    lda.b #$04
    sta.w $0D6D
    lda.b #$04
    sta.w $0D74
    lda.w $0D68
    jsr.w AppendResultSymbol
    lda.w $0D69
    jsr.w AppendResultSymbol
    lda.w $0D6A
    jsr.w AppendResultSymbol
    lda.w $0D6B
    jmp.w AppendResultSymbol
QueueCellAmountEnd:
.ENDS

; Use one symbol and attribute 0C at target bottom.
.BANK 1 SLOT 0
.ORG $B8CB
.SECTION "QueueSingleMarker" FORCE
QueueSingleMarker:
    inc.w $0D70
    lda.b #$0C
    sta.w $0D71
    lda.w wC1ResultTarget,x
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w $0D66
    sep #$20
    lda.b #$01
    sta.w $0D6C
    sta.w $0D6D
    lda.b #$04
    sta.w $0D74
    jsr.w AlignResultText
    lda.b #$01
    jmp.w AppendResultSymbol
QueueSingleMarkerEnd:
.ENDS

; Use two symbols 0A and 0B.
.BANK 1 SLOT 0
.ORG $B8FC
.SECTION "QueueDoubleMarker" FORCE
QueueDoubleMarker:
    inc.w $0D70
    lda.b #$0A
    sta.w $0D71
    lda.w wC1ResultTarget,x
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w $0D66
    sep #$20
    lda.b #$02
    sta.w $0D6C
    sta.w $0D6D
    lda.b #$04
    sta.w $0D74
    jsr.w AlignResultText
    lda.b #$0A
    jsr.w AppendResultSymbol
    lda.b #$0B
    jmp.w AppendResultSymbol
QueueDoubleMarkerEnd:
.ENDS

; Use 0B, 0C, 0D and attribute 0A.
.BANK 1 SLOT 0
.ORG $B932
.SECTION "QueueFirstTriple" FORCE
QueueFirstTriple:
    inc.w $0D70
    lda.b #$0A
    sta.w $0D71
    lda.w wC1ResultTarget,x
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w $0D66
    sep #$20
    lda.b #$03
    sta.w $0D6C
    sta.w $0D6D
    lda.b #$04
    sta.w $0D74
    jsr.w AlignResultText
    lda.b #$0B
    jsr.w AppendResultSymbol
    lda.b #$0C
    jsr.w AppendResultSymbol
    lda.b #$0D
    jmp.w AppendResultSymbol
QueueFirstTripleEnd:
.ENDS

; Use 0E, 0F, 17 and attribute 0A.
.BANK 1 SLOT 0
.ORG $B96D
.SECTION "QueueSecondTriple" FORCE
QueueSecondTriple:
    inc.w $0D70
    lda.b #$0A
    sta.w $0D71
    lda.w wC1ResultTarget,x
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D66
    clc
    adc.w $0D68
    sta.w $0D66
    sep #$20
    lda.b #$03
    sta.w $0D6C
    sta.w $0D6D
    lda.b #$04
    sta.w $0D74
    jsr.w AlignResultText
    lda.b #$0E
    jsr.w AppendResultSymbol
    lda.b #$0F
    jsr.w AppendResultSymbol
    lda.b #$17
    bra AppendResultSymbol
QueueSecondTripleEnd:
.ENDS

; Add eight to Y and displace X by the visible count times four,
; with the additional eight-pixel correction on the party side.
.BANK 1 SLOT 0
.ORG $B9A7
.SECTION "AlignResultText" FORCE
AlignResultText:
    rep #$20
    lda.w $0D66
    clc
    adc.w #$0008
    sta.w $0D66
    sep #$20
    lda.w wC1ResultTarget,x
    bit.b #$80
    bne AlignResultTextAt33
    rep #$20
    lda.w $0D6C
    and.w #$00FF
    asl a
    asl a
    clc
    adc.w #$0008
    sta.w $0D72
    lda.w $0D64
    sec
    sbc.w $0D72
    sta.w $0D64
    sep #$20
    rts
AlignResultTextAt33:
    rep #$20
    lda.w $0D6C
    and.w #$00FF
    asl a
    asl a
    clc
    adc.w $0D64
    sta.w $0D64
    sep #$20
    rts
AlignResultTextEnd:
.ENDS

; Skip leading positions. Select a side-specific EA template, set the
; tile word to CA00 + 4*symbol and advance by one track.
.BANK 1 SLOT 0
.ORG $B9EE
.SECTION "AppendResultSymbol" FORCE
AppendResultSymbol:
    sta.w $0D6E
    lda.w $0D6C
    cmp.w $0D6D
    bne AppendResultSymbolAt7A
    phx
    phy
    ldy.w wC1TrackBytes
    lda.w wC1ResultTarget,x
    and.b #$80
    beq AppendResultSymbolAt1F
    lda.w $0D6D
    clc
    adc.b #$04
    bra AppendResultSymbolAt22
AppendResultSymbolAt1F:
    lda.w $0D74
AppendResultSymbolAt22:
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $E6CADB,x
    tax
    inx
    lda.l $EA0000,x
    sta.w wC1TrackPc,y
    lda.l $EA0002,x
    sta.w wC1TrackControl,y
    lda.w $0D64
    sta.w wC1TrackX,y
    lda.w $0D66
    sta.w wC1TrackY,y
    lda.w $0D6E
    rep #$20
    and.w #$00FF
    asl a
    asl a
    clc
    adc.w #$CA00
    sta.w wC1TrackTile,y
    sep #$20
    lda.w wC1TrackAttrs,y
    ora.w $0D71
    sta.w wC1TrackAttrs,y
    rep #$20
    tya
    clc
    adc.w #$001F
    tay
    sep #$20
    sty.w wC1TrackBytes
    ply
    plx
    dec.w $0D6C
    dec.w $0D74
AppendResultSymbolAt7A:
    dec.w $0D6D
    rts
AppendResultSymbolEnd:
.ENDS

; Divide by 1000, 100 and 10, using successive remainders.
.BANK 1 SLOT 0
.ORG $BA6C
.SECTION "SplitResultAmount" FORCE
SplitResultAmount:
    rep #$20
    lda.w wC1ResultValue,x
    sta.w wC1MathLeft
    lda.w #$03E8
    sta.w wC1MathRight
    sep #$20
    jsr.w DividePresentationWords
    lda.w wC1MathResult
    sta.w $0D68
    rep #$20
    lda.w wC1MathRemainder
    sta.l WRDIVL
    sep #$20
    lda.b #$64
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    lda.l $004214
    sta.w $0D69
    rep #$20
    lda.l RDMPYL
    sta.l WRDIVL
    sep #$20
    lda.b #$0A
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    lda.l $004214
    sta.w $0D6A
    lda.l RDMPYL
    sta.w $0D6B
    rts
SplitResultAmountEnd:
.ENDS

; Select one through four visible places, retaining one for zero.
.BANK 1 SLOT 0
.ORG $BACA
.SECTION "CountResultDigits" FORCE
CountResultDigits:
    lda.w $0D68
    cmp.b #$00
    beq CountResultDigitsAt0D
    lda.b #$04
    sta.w $0D6C
    rts
CountResultDigitsAt0D:
    lda.w $0D69
    cmp.b #$00
    beq CountResultDigitsAt1A
    lda.b #$03
    sta.w $0D6C
    rts
CountResultDigitsAt1A:
    lda.w $0D6A
    cmp.b #$00
    beq CountResultDigitsAt27
    lda.b #$02
    sta.w $0D6C
    rts
CountResultDigitsAt27:
    lda.b #$01
    sta.w $0D6C
    rts
CountResultDigitsEnd:
.ENDS
