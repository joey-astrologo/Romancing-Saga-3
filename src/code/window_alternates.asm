; Disconnected A16 alternative to the facing calculation.
; Compare absolute distances on each axis, preferring Y for ties.
; Y indexes the event actor. A saved slot must already be on stack.
.BANK 0 SLOT 0
.ORG $0C2E
.SECTION "CompareWindowActor" FORCE
CompareWindowActor:
    lda.w wObjectX,y
    sec
    sbc.w wObjectX
    bpl CompareWindowActorAt0D
    eor.w #$FFFF
    inc a
CompareWindowActorAt0D:
    sta.w wEventParam9D
    lda.w wObjectY,y
    sec
    sbc.w wObjectY
    bpl CompareWindowActorAt1D
    eor.w #$FFFF
    inc a
CompareWindowActorAt1D:
    cmp.w wEventParam9D
    bcs CompareWindowActorAt36
    lda.w wObjectX,y
    cmp.w wObjectX
    bcs CompareWindowActorAt30
    sep #$20
    lda.b #$02
    bra CompareWindowActorAt48
CompareWindowActorAt30:
    sep #$20
    lda.b #$03
    bra CompareWindowActorAt48
CompareWindowActorAt36:
    lda.w wObjectY,y
    cmp.w wObjectY
    bcs CompareWindowActorAt44
    sep #$20
    lda.b #$00
    bra CompareWindowActorAt48
CompareWindowActorAt44:
    sep #$20
    lda.b #$01
CompareWindowActorAt48:
    sta.w wEventParam9D
    bra ChooseActorWindow
CompareWindowActorEnd:
.ENDS

; Skipped entry. Preserve the jump to the leader-based path.
.BANK 0 SLOT 0
.ORG $0FCF
.SECTION "JumpToAlternateTail" FORCE
JumpToAlternateTail:
    jmp.w PlaceTailNearLeader
JumpToAlternateTailEnd:
.ENDS

; Compare the leading actor to the proposed window position.
; Beyond ten vertical pixels, place on the opposite edge.
; Allow a side flip only for tail styles other than 0, 3 and 4.
.BANK 0 SLOT 0
.ORG $1147
.SECTION "PlaceTailNearLeader" FORCE
PlaceTailNearLeader:
    rep #$20
    lda.w wObjectY
    sec
    sbc.b dpWindowRow
    bcc PlaceTailNearLeaderAt3E
    sec
    sbc.b dpWindowReferenceY
    sta.b dpWindowDistance
    bpl PlaceTailNearLeaderAt15
    eor.w #$FFFF
    inc a
PlaceTailNearLeaderAt15:
    cmp.w #$000A
    bcc PlaceTailNearLeaderAt5E
    lda.b dpWindowDistance
    bmi PlaceTailNearLeaderAt44
    clc
    adc.b dpWindowReferenceY
    sec
    sbc.w #$0010
    lsr a
    lsr a
    lsr a
    sep #$20
    sec
    sbc.w wWindowHeight
    sta.w wWindowTop
    lda.w wWindowTail
    dec a
    and.b #$04
    eor.b #$01
    sta.w wWindowTail
    bra PlaceTailNearLeaderAt5E
PlaceTailNearLeaderAt3E:
    lda.w #$FFFC
    sec
    sbc.b dpWindowReferenceY
PlaceTailNearLeaderAt44:
    clc
    adc.b dpWindowReferenceY
    clc
    adc.w #$0010
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wWindowTop
    lda.w wWindowTail
    dec a
    and.b #$04
    eor.b #$02
    sta.w wWindowTail
PlaceTailNearLeaderAt5E:
    sep #$20
    lda.w wWindowTail
    beq ClampTailPosition
    cmp.b #$03
    beq ClampTailPosition
    cmp.b #$04
    beq ClampTailPosition
    rep #$20
    lda.w wObjectX
    sec
    sbc.b dpWindowBase
    bcc PlaceTailNearLeaderAtC2
    sec
    sbc.b dpWindowReferenceX
    sta.b dpWindowDistance
    bpl PlaceTailNearLeaderAt82
    eor.w #$FFFF
    inc a
PlaceTailNearLeaderAt82:
    cmp.w #$0010
    bcc ClampTailPosition
    lda.b dpWindowDistance
    bmi PlaceTailNearLeaderAtB6
    clc
    adc.b dpWindowReferenceX
    sec
    sbc.w #$0010
    lsr a
    lsr a
    lsr a
    sep #$20
    pha
    lda.b #$20
    sec
    sbc.w wWindowWidth
    sta.w wWindowLeft
    pla
    sec
    sbc.w wWindowLeft
    sec
    sbc.b #$02
    sta.w wWindowTailPosition
    lda.w wWindowTail
    ora.b #$04
    sta.w wWindowTail
    bra ClampTailPosition
PlaceTailNearLeaderAtB6:
    clc
    adc.b dpWindowReferenceX
    lsr a
    lsr a
    lsr a
    sep #$20
    cmp.b #$02
    bcs PlaceTailNearLeaderAtC6
PlaceTailNearLeaderAtC2:
    sep #$20
    lda.b #$02
PlaceTailNearLeaderAtC6:
    sta.w wWindowTailPosition
    lda.w wWindowTail
    and.b #$FB
    sta.w wWindowTail
    lda.b #$00
    sta.w wWindowLeft
PlaceTailNearLeaderEnd:
.ENDS
