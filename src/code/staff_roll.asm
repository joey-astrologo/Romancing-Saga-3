; AF1 enters via C2:0006. Save S before switching to battle
; services. Render eighteen pages then replay the final packet.
.BANK 2 SLOT 0
.ORG $FD6F
.SECTION "RunStaffRoll" FORCE
RunStaffRoll:
    rep #$20
    tsc
    sta.l $7E1917
    sep #$20
    jsl.l EnterBattleBank
    jsl.l BlankBattleDisplay
    jsl.l ResetBattleState
    jsl.l NormalizeBattlePlacement
    jsl.l CountBattlePlacement
    jsl.l ClearBattleWorkspace
    jsl.l SaveAndInstallFeHandlers
    lda.b #$20
    sta.w wBattleRequest
    lda.b #$5A
    sta.w $F4A4
    jsl.l RequestBattleAudio
    jsr.w PlayStaffSequence
    lda.w wStaffFinalFormation
    sta.b battleFormation
    jsr.w LocateBattleFormation
    jsl.l ReplayFinalStaffScene
    jsr.w FinishStaffRoll
    jml.l LeaveBattleBank
RunStaffRollEnd:
.ENDS

; Start both bank D7 streams. Only advance the pointers
; after an interlude. The last page has no demo.
.BANK 2 SLOT 0
.ORG $FDB8
.SECTION "PlayStaffSequence" FORCE
PlayStaffSequence:
    stz.w wStaffPage
    stz.w wStaffLine
    ldx.w #$EA3C
    stx.w wStaffDemoCursor
    ldx.w #$EB90
    stx.w wStaffActionCursor
NextStaffPage:
    jsr.w ShowStaffPage
    inc.w wStaffPage
    lda.w wStaffPage
    cmp.b #$12
    beq EndStaffSequence
    jsr.w PrepareStaffDemo
    jsl.l PlayStaffAction
    rep #$20
    lda.w wStaffDemoCursor
    clc
    adc.w #$0014
    sta.w wStaffDemoCursor
    lda.w wStaffActionCursor
    clc
    adc.w #$000E
    sta.w wStaffActionCursor
    sep #$20
    lda.b #$0F
    sta.b staffWait
    jsl.l WaitBattleFrames
    jsl.l FadeBattleOut
    bra NextStaffPage
EndStaffSequence:
    jsl.l WaitBattleFrame
    rts
PlayStaffSequenceEnd:
.ENDS

; Read scene word, backdrop, formation and option at
; offsets 0, 3, 2 and 9. Request C1 command 19.
.BANK 2 SLOT 0
.ORG $FE09
.SECTION "PrepareStaffDemo" FORCE
PrepareStaffDemo:
    jsl.l BlankBattleDisplay
    ldx.w wStaffDemoCursor
    stx.b staffDemoPtr
    lda.b #$D7
    sta.b staffDemoBank
    jsl.l ClearBattlePacket
    rep #$20
    ldy.w #$0000
    lda [staffDemoPtr],y
    sta.b staffSceneMode
    sep #$20
    ldy.w #$0003
    lda [staffDemoPtr],y
    sta.w wBattleBackdrop
    ldy.w #$0002
    lda [staffDemoPtr],y
    sta.b battleFormation
    ldy.w #$0009
    lda [staffDemoPtr],y
    sta.b staffDemoOption
    jsr.w LocateBattleFormation
    jsl.l PlaceStaffParty
    jsr.w LocateEnemyLayout
    jsl.l PlaceStaffEnemies
    lda.b #$19
    sta.w wBattleMessage
    jsl.l PresentBattle
    lda.l RDNMI
    lda.b #$81
    sta.l NMITIMEN
    lda.b #$0F
    sta.b staffLight
    rts
PrepareStaffDemoEnd:
.ENDS

; Mode 7. Index D7:ED18 by page, then read string IDs
; until FF. The coordinate index spans all eighteen cards.
.BANK 2 SLOT 0
.ORG $FE61
.SECTION "ShowStaffPage" FORCE
ShowStaffPage:
    jsl.l BlankBattleDisplay
    lda.b #$01
    sta.w wStaffTile
    lda.b staffDisplayFlags
    ora.b #$20
    sta.b staffDisplayFlags
    jsl.l ConfigureStaffVideo
    jsl.l ClearStaffVram
    jsl.l LoadStaffMonochrome
    stz.w $0901
    stz.w $0900
    lda.w wStaffPage
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l StaffPageIndex,x
    sta.b staffPagePtr
    sep #$20
    lda.b #$D7
    sta.b staffPageBank
    lda [staffPagePtr]
    sta.b staffString
    jsl.l LocateStaffString
    jsl.l LocateStaffLine
    jsl.l DrawStaffLine
    inc.w wStaffLine
    ldx.b staffPagePtr
    inx
    stx.b staffPagePtr
NextStaffString:
    lda [staffPagePtr]
    cmp.b #$FF
    beq RevealStaffPage
    sta.b staffString
    jsl.l LocateStaffString
    jsl.l LocateStaffLine
    jsl.l DrawStaffLine
    inc.w wStaffLine
    ldx.b staffPagePtr
    inx
    stx.b staffPagePtr
    bra NextStaffString
RevealStaffPage:
    jsl.l RevealStaffCard
    lda.b #$B4
    sta.b staffWait
    jsl.l WaitBattleFrames
    jsl.l FadeBattleOut
    lda.b staffDisplayFlags
    and.b #$DF
    sta.b staffDisplayFlags
    rts
ShowStaffPageEnd:
.ENDS

; Bleach both palette halves, hold and load the end
; screen. The branch at FF05 waits for VBlank forever.
.BANK 2 SLOT 0
.ORG $FEE5
.SECTION "FinishStaffRoll" FORCE
FinishStaffRoll:
    ldx.w #$CA00
    stx.b staffPalettePtr
    jsr.w BrightenStaffPalette
    ldx.w #$CB00
    stx.b staffPalettePtr
    jsr.w BrightenStaffPalette
    lda.b #$3C
    sta.b staffWait
    jsl.l WaitBattleFrames
    jsl.l FadeBattleOut
    jsl.l LoadEndScreen
HoldEndScreen:
    jsl.l WaitBattleFrame
    bra HoldEndScreen
FinishStaffRollEnd:
.ENDS

; 32 passes over 128 colors at (9E). Increase each
; five-bit channel separately, saturating at white.
.BANK 2 SLOT 0
.ORG $FF0B
.SECTION "BrightenStaffPalette" FORCE
BrightenStaffPalette:
    jsl.l WaitBattleFrame
    lda.b #$20
NextWhiteStep:
    pha
    rep #$20
    ldy.w #$0000
BrightenStaffColor:
    lda (staffPalettePtr),y
    sta.b staffWord
    lda.b staffWord
    and.w #$001F
    cmp.w #$001F
    beq StaffRedClamped
    inc a
StaffRedClamped:
    sta.b staffRedGreen
    lda.b staffWord
    and.w #$03E0
    jsr.w ShiftBattleRightFive
    cmp.w #$001F
    beq StaffGreenClamped
    inc a
StaffGreenClamped:
    jsr.w ScaleBattleIndex32
    ora.b staffRedGreen
    sta.b staffRedGreen
    lda.b staffWord
    and.w #$7C00
    jsr.w ShiftBattleRightTen
    cmp.w #$001F
    beq StaffBlueClamped
    inc a
StaffBlueClamped:
    jsr.w ShiftBattleLeftTen
    ora.b staffRedGreen
    sta (staffPalettePtr),y
    iny
    iny
    cpy.w #$0100
    bne BrightenStaffColor
    sep #$20
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    lda.b #$02
    sta.b staffWait
    jsl.l WaitBattleFrames
    pla
    dec a
    bne NextWhiteStep
    rts
BrightenStaffPaletteEnd:
.ENDS
