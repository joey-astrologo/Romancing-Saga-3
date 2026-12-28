; Save menu pointers. Implicit targeting advances immediately,
; otherwise enter the bounds-based selection loop.
.BANK 2 SLOT 0
.ORG $3F35
.SECTION "ChooseMemberTarget" FORCE
ChooseMemberTarget:
    ldx.b battleResult
    phx
    ldx.b battleSlot
    phx
    ldx.b battleFirstChoice
    phx
    ldx.b battleSecondChoice
    phx
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    lda.b #$E4
    sta.w wFeMarkerY
    jsr.w SetImplicitMemberTarget
    bne ChooseMemberTargetAt20
    inc.b battleInputIndex
    bra ChooseMemberTargetAt58
ChooseMemberTargetAt20:
    lda.b battleModeBits
    ora.b #$08
    sta.b battleModeBits
    jsr.w InitializeTargetCursor
    jsr.w DrawTargetPanel
    jsl.l DrawBattleSecondMarker
    stz.b feRepeatDelay
    jsr.w ReadTargetInput
    jsl.l AdjustModeTenTarget
    lda.b #$E4
    sta.w wFeMarkerY
    jsl.l ResetBattleLayer
    ldx.w #$FC20
    stx.w wFePaletteOffset
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    lda.b battleModeBits
    and.b #$F7
    sta.b battleModeBits
ChooseMemberTargetAt58:
    pla
    sta.b feTextBank
    plx
    stx.b battleNamePtr
    plx
    stx.b battleSecondChoice
    plx
    stx.b battleFirstChoice
    plx
    stx.b battleSlot
    plx
    stx.b battleResult
    rts
ChooseMemberTargetEnd:
.ENDS

; Decode flags for self, side and special targets. Return FF when
; a manual selection is required, retaining the reach override.
.BANK 2 SLOT 0
.ORG $3FA0
.SECTION "SetImplicitMemberTarget" FORCE
SetImplicitMemberTarget:
    jsr.w LocateBattleAction
    ldy.w #$0008
    lda [battleData],y
    bit.b #$02
    beq SetImplicitMemberTargetAt10
    lda.b #$8B
    bra SetImplicitMemberTargetAt5B
SetImplicitMemberTargetAt10:
    ldy.w #$0006
    lda (battleActor),y
    and.b #$03
    cmp.b #$02
    bne SetImplicitMemberTargetAt1F
    lda.b #$00
    bra SetImplicitMemberTargetAt5B
SetImplicitMemberTargetAt1F:
    ldy.w #$0005
    lda [battleData],y
    and.b #$20
    cmp.b #$20
    bne SetImplicitMemberTargetAt49
    ldy.w #$0005
    lda [battleData],y
    and.b #$06
    cmp.b #$02
    bne SetImplicitMemberTargetAt39
    lda.b #$00
    bra SetImplicitMemberTargetAt5B
SetImplicitMemberTargetAt39:
    cmp.b #$04
    bne SetImplicitMemberTargetAt41
    lda.b #$80
    bra SetImplicitMemberTargetAt5B
SetImplicitMemberTargetAt41:
    cmp.b #$06
    bne SetImplicitMemberTargetAt64
    lda.b #$0A
    bra SetImplicitMemberTargetAt5B
SetImplicitMemberTargetAt49:
    ldy.w #$0005
    lda [battleData],y
    and.b #$06
    cmp.b #$00
    bne SetImplicitMemberTargetAt64
    ldy.w #$0000
    lda (battleCommand),y
    ora.b #$00
SetImplicitMemberTargetAt5B:
    ldy.w #$0005
    sta (battleCommand),y
    lda.b #$00
    bra SetImplicitMemberTargetAt7F
SetImplicitMemberTargetAt64:
    ldy.w #$0005
    lda [battleData],y
    and.b #$40
    cmp.b #$40
    bne SetImplicitMemberTargetAt77
    lda.b battleEffectFlags
    ora.b #$01
    sta.b battleEffectFlags
    bra SetImplicitMemberTargetAt7D
SetImplicitMemberTargetAt77:
    lda.b battleEffectFlags
    and.b #$FE
    sta.b battleEffectFlags
SetImplicitMemberTargetAt7D:
    lda.b #$FF
SetImplicitMemberTargetAt7F:
    rts
SetImplicitMemberTargetEnd:
.ENDS

; Action byte five mask 02 selects the party list.
.BANK 2 SLOT 0
.ORG $4020
.SECTION "InitializeTargetCursor" FORCE
InitializeTargetCursor:
    ldy.w #$0005
    lda [battleData],y
    bit.b #$02
    beq InitializeTargetCursorAt0E
    jsr.w StartPartyCursor
    bra InitializeTargetCursorAt11
InitializeTargetCursorAt0E:
    jsr.w StartEnemyCursor
InitializeTargetCursorAt11:
    rts
InitializeTargetCursorEnd:
.ENDS

; Default to self except D4, which prefers a different member.
.BANK 2 SLOT 0
.ORG $4032
.SECTION "StartPartyCursor" FORCE
StartPartyCursor:
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$D4
    bne StartPartyCursorAt20
    lda.b battlePartySize
    cmp.b #$01
    beq StartPartyCursorAt20
    ldy.w #$0000
    lda (battleCommand),y
    cmp.b #$00
    beq StartPartyCursorAt1C
    lda.b #$00
    bra StartPartyCursorAt25
StartPartyCursorAt1C:
    lda.b #$01
    bra StartPartyCursorAt25
StartPartyCursorAt20:
    ldy.w #$0000
    lda (battleCommand),y
StartPartyCursorAt25:
    pha
    sta.b battleBoundSlot
    jsr.w LocateActorWork
    ldx.b battleBoundPtr
    stx.b battleSlot
    pla
    ora.b #$00
    ldy.w #$0005
    sta (battleCommand),y
    lda.b battlePartySize
    dec a
    sta.b battleBoundSlot
    jsr.w LocateActorWork
    ldx.b battleBoundPtr
    stx.b battleFirstChoice
    rep #$20
    lda.w wBattleKeyList
    clc
    adc.w #$0005
    sta.b battleSecondChoice
    sep #$20
    rts
StartPartyCursorEnd:
.ENDS

; Walk the D7 priority list to a nonempty enemy rectangle.
.BANK 2 SLOT 0
.ORG $4083
.SECTION "StartEnemyCursor" FORCE
StartEnemyCursor:
    ldx.w wBattleRowTail
    stx.b battleNamePtr
    lda.b #$D7
    sta.b feTextBank
StartEnemyCursorLoop09:
    lda [battleNamePtr]
    cmp.b #$FF
    beq StartEnemyCursorAt2D
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$1681
    sta.b battleSlot
    sep #$20
    ldy.w #$0000
    lda (battleSlot),y
    cmp.b #$FF
    bne StartEnemyCursorAt34
StartEnemyCursorAt2D:
    ldx.b battleNamePtr
    inx
    stx.b battleNamePtr
    bra StartEnemyCursorLoop09
StartEnemyCursorAt34:
    ldy.w #$0005
    lda.b battleRandomLow
    ora.b #$80
    sta (battleCommand),y
    lda.b battleEnemyCount
    dec a
    ora.b #$80
    sta.b battleBoundSlot
    jsr.w LocateActorWork
    ldx.b battleBoundPtr
    stx.b battleFirstChoice
    rts
StartEnemyCursorEnd:
.ENDS

; A accepts, B backs up when permitted and Y opens resources.
; Up and right advance while down and left reverse.
.BANK 2 SLOT 0
.ORG $40CF
.SECTION "ReadTargetInput" FORCE
ReadTargetInput:
    jsl.l ReadBattleRepeat
    bne ReadTargetInput
    jsr.w SetTargetNavigationEnd
    ldx.b battleConfirm
    cpx.w #$0080
    bne ReadTargetInputAt1D
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    inc.b battleInputIndex
    jmp.w FinishTargetInput
ReadTargetInputAt1D:
    cpx.w #$8000
    bne ReadTargetInputAt51
    lda.b battleModeBits
    bit.b #$01
    beq ReadTargetInputAt37
    lda.b #$01
    sta.b battleSound
    jsl.l TryBattleSound
    jsl.l AwaitBattleRelease
    jmp.w ReadTargetInputAtDB
ReadTargetInputAt37:
    lda.b #$02
    sta.b battleSound
    jsl.l TryBattleSound
    ldy.w #$0007
    lda (battleActor),y
    and.b #$BF
    sta (battleActor),y
    lda.b battleEffectFlags
    ora.b #$08
    sta.b battleEffectFlags
    jmp.w FinishTargetInput
ReadTargetInputAt51:
    cpx.w #$0800
    bne ReadTargetInputAt5C
    jsr.w AdvanceTargetCursor
    jmp.w ReadTargetInputAtD0
ReadTargetInputAt5C:
    cpx.w #$0400
    bne ReadTargetInputAt67
    jsr.w ReverseTargetCursor
    jmp.w ReadTargetInputAtD0
ReadTargetInputAt67:
    cpx.w #$0200
    bne ReadTargetInputAt71
    jsr.w ReverseTargetCursor
    bra ReadTargetInputAtD0
ReadTargetInputAt71:
    cpx.w #$0100
    bne ReadTargetInputAt7B
    jsr.w AdvanceTargetCursor
    bra ReadTargetInputAtD0
ReadTargetInputAt7B:
    cpx.w #$0040
    bne ReadTargetInputAtDB
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    lda.w wFeMainScreen
    and.b #$FB
    sta.w wFeMainScreen
    jsl.l ClearBattlePixels
    ldx.w #$FC20
    stx.w wFePaletteOffset
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    jsr.w ShowPartyResources
    lda.w wFeMainScreen
    ora.b #$04
    sta.w wFeMainScreen
    jsl.l AwaitBattleRelease
    jsl.l ResetBattleLayer
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    beq ReadTargetInputAtD0
    ldx.w #$FC48
    stx.w wFePaletteOffset
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
ReadTargetInputAtD0:
    jsl.l DrawBattleSecondMarker
    jsr.w DrawTargetName
    jsl.l FlushFirstBattleStrip
ReadTargetInputAtDB:
    jmp.w ReadTargetInput
ReadTargetInputEnd:
.ENDS

; Return after acceptance or cancellation.
.BANK 2 SLOT 0
.ORG $41AD
.SECTION "FinishTargetInput" FORCE
FinishTargetInput:
    rts
FinishTargetInputEnd:
.ENDS

; Vertical motion selects a second enemy ordering by adding one row width.
.BANK 2 SLOT 0
.ORG $41AE
.SECTION "SetTargetNavigationEnd" FORCE
SetTargetNavigationEnd:
    ldy.w #$0005
    lda [battleData],y
    bit.b #$02
    bne SetTargetNavigationEndAt28
    lda.w wBattleLayoutWidth
    rep #$20
    and.w #$00FF
    sta.b battleWorkWord
    dec a
    clc
    adc.w wBattleRowList
    sta.b battleSecondChoice
    lda.b battleConfirm
    bit.w #$0C00
    beq SetTargetNavigationEndAt28
    lda.b battleSecondChoice
    clc
    adc.b battleWorkWord
    sta.b battleSecondChoice
SetTargetNavigationEndAt28:
    sep #$20
    rts
SetTargetNavigationEndEnd:
.ENDS

; Route positive movement according to target bit seven.
.BANK 2 SLOT 0
.ORG $41D9
.SECTION "AdvanceTargetCursor" FORCE
AdvanceTargetCursor:
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne AdvanceTargetCursorAt16
    jsr.w NextPartyTarget
    bra AdvanceTargetCursorAt19
AdvanceTargetCursorAt16:
    jsr.w NextEnemyTarget
AdvanceTargetCursorAt19:
    rts
AdvanceTargetCursorEnd:
.ENDS

; Route negative movement according to target bit seven.
.BANK 2 SLOT 0
.ORG $41F3
.SECTION "ReverseTargetCursor" FORCE
ReverseTargetCursor:
    lda.b #$10
    sta.b battleSound
    jsl.l TryBattleSound
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne ReverseTargetCursorAt16
    jsr.w PreviousPartyTarget
    bra ReverseTargetCursorAt19
ReverseTargetCursorAt16:
    jsr.w PreviousEnemyTarget
ReverseTargetCursorAt19:
    rts
ReverseTargetCursorEnd:
.ENDS

; Scan forward at most six positions, skipping empty and forbidden entries.
.BANK 2 SLOT 0
.ORG $420D
.SECTION "NextPartyTarget" FORCE
NextPartyTarget:
    ldx.b battleFirstChoice
    phx
    jsl.l FindBattleKey
    ldx.b battleNamePtr
    stx.b battleFirstChoice
    lda.b #$06
NextPartyTargetLoop0D:
    pha
    ldx.b battleNamePtr
    cpx.b battleFirstChoice
    beq NextPartyTargetAt3A
    lda [battleNamePtr]
    cmp.b #$FF
    beq NextPartyTargetAt3A
    sta.b battleWorkA
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$164B
    sta.b battleResult
    sep #$20
    ldy.w #$0000
    lda (battleResult),y
    cmp.b #$FF
    bne NextPartyTargetAt50
NextPartyTargetAt3A:
    ldx.b battleNamePtr
    cpx.b battleSecondChoice
    beq NextPartyTargetAt45
    inx
    stx.b battleNamePtr
    bra NextPartyTargetAt4A
NextPartyTargetAt45:
    ldx.w wBattleKeyList
    stx.b battleNamePtr
NextPartyTargetAt4A:
    pla
    dec a
    bne NextPartyTargetLoop0D
    bra NextPartyTargetAt63
NextPartyTargetAt50:
    jsr.w CheckSelectableAlly
    bne NextPartyTargetAt3A
    pla
    ldx.b battleResult
    stx.b battleSlot
    ldy.w #$0005
    lda.b battleRandomLow
    ora.b #$00
    sta (battleCommand),y
NextPartyTargetAt63:
    plx
    stx.b battleFirstChoice
    rts
NextPartyTargetEnd:
.ENDS

; Scan backward with wrap at the start of the party list.
.BANK 2 SLOT 0
.ORG $4274
.SECTION "PreviousPartyTarget" FORCE
PreviousPartyTarget:
    ldx.b battleFirstChoice
    phx
    jsl.l FindBattleKey
    ldx.b battleNamePtr
    stx.b battleFirstChoice
    lda.b #$06
PreviousPartyTargetLoop0D:
    pha
    ldx.b battleNamePtr
    cpx.b battleFirstChoice
    beq PreviousPartyTargetAt3A
    lda [battleNamePtr]
    cmp.b #$FF
    beq PreviousPartyTargetAt3A
    sta.b battleWorkA
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$164B
    sta.b battleResult
    sep #$20
    ldy.w #$0000
    lda (battleResult),y
    cmp.b #$FF
    bne PreviousPartyTargetAt50
PreviousPartyTargetAt3A:
    ldx.b battleNamePtr
    cpx.w wBattleKeyList
    beq PreviousPartyTargetAt46
    dex
    stx.b battleNamePtr
    bra PreviousPartyTargetAt4A
PreviousPartyTargetAt46:
    ldx.b battleSecondChoice
    stx.b battleNamePtr
PreviousPartyTargetAt4A:
    pla
    dec a
    bne PreviousPartyTargetLoop0D
    bra PreviousPartyTargetAt63
PreviousPartyTargetAt50:
    jsr.w CheckSelectableAlly
    bne PreviousPartyTargetAt3A
    pla
    ldx.b battleResult
    stx.b battleSlot
    ldy.w #$0005
    lda.b battleRandomLow
    ora.b #$00
    sta (battleCommand),y
PreviousPartyTargetAt63:
    plx
    stx.b battleFirstChoice
    rts
PreviousPartyTargetEnd:
.ENDS

; Scan one row. Require 81 unless any nonempty rectangle is allowed.
.BANK 2 SLOT 0
.ORG $42DB
.SECTION "NextEnemyTarget" FORCE
NextEnemyTarget:
    ldx.b battleFirstChoice
    phx
    jsl.l FindBattleRow
    ldx.b battleNamePtr
    stx.b battleFirstChoice
    lda.w wBattleLayoutWidth
NextEnemyTargetLoop0E:
    pha
    ldx.b battleNamePtr
    cpx.b battleFirstChoice
    beq NextEnemyTargetAt48
    lda [battleNamePtr]
    cmp.b #$FF
    beq NextEnemyTargetAt48
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$1681
    sta.b battleResult
    sep #$20
    ldy.w #$0000
    lda (battleResult),y
    pha
    lda.b battleEffectFlags
    bit.b #$01
    bne NextEnemyTargetAt43
    pla
    cmp.b #$81
    beq NextEnemyTargetAt78
    bra NextEnemyTargetAt48
NextEnemyTargetAt43:
    pla
    cmp.b #$FF
    bne NextEnemyTargetAt78
NextEnemyTargetAt48:
    ldx.b battleNamePtr
    cpx.b battleSecondChoice
    beq NextEnemyTargetAt53
    inx
    stx.b battleNamePtr
    bra NextEnemyTargetAt70
NextEnemyTargetAt53:
    lda.w wBattleLayoutWidth
    rep #$20
    and.w #$00FF
    sta.b battleWorkWord
    lda.w wBattleRowList
    sta.b battleNamePtr
    lda.b feRepeatKeys
    bit.w #$0C00
    beq NextEnemyTargetAt70
    lda.b battleNamePtr
    clc
    adc.b battleWorkWord
    sta.b battleNamePtr
NextEnemyTargetAt70:
    sep #$20
    pla
    dec a
    bne NextEnemyTargetLoop0E
    bra NextEnemyTargetAt86
NextEnemyTargetAt78:
    pla
    ldx.b battleResult
    stx.b battleSlot
    ldy.w #$0005
    lda.b battleRandomLow
    ora.b #$80
    sta (battleCommand),y
NextEnemyTargetAt86:
    plx
    stx.b battleFirstChoice
    rts
NextEnemyTargetEnd:
.ENDS

; Reverse through the active row with a wrap to its final entry.
.BANK 2 SLOT 0
.ORG $4365
.SECTION "PreviousEnemyTarget" FORCE
PreviousEnemyTarget:
    ldx.b battleFirstChoice
    phx
    jsl.l FindBattleRow
    ldx.b battleNamePtr
    stx.b battleFirstChoice
    lda.w wBattleLayoutWidth
PreviousEnemyTargetLoop0E:
    pha
    ldx.b battleNamePtr
    cpx.b battleFirstChoice
    beq PreviousEnemyTargetAt48
    lda [battleNamePtr]
    cmp.b #$FF
    beq PreviousEnemyTargetAt48
    sta.b battleRandomLow
    lda.b #$09
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    rep #$20
    lda.b battleDividend
    clc
    adc.w #$1681
    sta.b battleResult
    sep #$20
    ldy.w #$0000
    lda (battleResult),y
    pha
    lda.b battleEffectFlags
    bit.b #$01
    bne PreviousEnemyTargetAt43
    pla
    cmp.b #$81
    beq PreviousEnemyTargetAt81
    bra PreviousEnemyTargetAt48
PreviousEnemyTargetAt43:
    pla
    cmp.b #$FF
    bne PreviousEnemyTargetAt81
PreviousEnemyTargetAt48:
    rep #$20
    lda.b feRepeatKeys
    bit.w #$0C00
    bne PreviousEnemyTargetAt5C
    sep #$20
    ldx.b battleNamePtr
    cpx.w wBattleRowList
    beq PreviousEnemyTargetAt77
    bra PreviousEnemyTargetAt72
PreviousEnemyTargetAt5C:
    lda.w wBattleLayoutWidth
    rep #$20
    and.w #$00FF
    sta.b battleWorkWord
    lda.w wBattleRowList
    clc
    adc.b battleWorkWord
    cmp.b battleNamePtr
    sep #$20
    beq PreviousEnemyTargetAt77
PreviousEnemyTargetAt72:
    dex
    stx.b battleNamePtr
    bra PreviousEnemyTargetAt7B
PreviousEnemyTargetAt77:
    ldx.b battleSecondChoice
    stx.b battleNamePtr
PreviousEnemyTargetAt7B:
    pla
    dec a
    bne PreviousEnemyTargetLoop0E
    bra PreviousEnemyTargetAt8F
PreviousEnemyTargetAt81:
    pla
    ldx.b battleResult
    stx.b battleSlot
    ldy.w #$0005
    lda.b battleRandomLow
    ora.b #$80
    sta (battleCommand),y
PreviousEnemyTargetAt8F:
    plx
    stx.b battleFirstChoice
    rts
PreviousEnemyTargetEnd:
.ENDS

; D4 rejects self. Other allies must pass actor flags at 07 and 09.
.BANK 2 SLOT 0
.ORG $43F8
.SECTION "CheckSelectableAlly" FORCE
CheckSelectableAlly:
    ldx.b battleActor
    phx
    ldy.w #$0008
    lda (battleCommand),y
    cmp.b #$D4
    bne CheckSelectableAllyAt15
    ldy.w #$0000
    lda (battleCommand),y
    cmp.b battleWorkA
    beq CheckSelectableAllyAt3E
CheckSelectableAllyAt15:
    ldy.w #$0000
    lda (battleCommand),y
    cmp.b battleWorkA
    beq CheckSelectableAllyAt37
    lda.b battleWorkA
    sta.b battleCommandSide
    jsr.w LocateBattleActor
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne CheckSelectableAllyAt3E
    ldy.w #$0009
    lda (battleActor),y
    bit.b #$20
    bne CheckSelectableAllyAt3E
CheckSelectableAllyAt37:
    plx
    stx.b battleActor
    lda.b #$00
    bra CheckSelectableAllyAt43
CheckSelectableAllyAt3E:
    plx
    stx.b battleActor
    lda.b #$FF
CheckSelectableAllyAt43:
    rts
CheckSelectableAllyEnd:
.ENDS

; Use a separate palette and layer setup for enemy selections.
.BANK 2 SLOT 0
.ORG $443C
.SECTION "DrawTargetPanel" FORCE
DrawTargetPanel:
    ldy.w #$0005
    lda (battleCommand),y
    bit.b #$80
    bne DrawTargetPanelAt13
    jsl.l ClearBattlePixels
    jsl.l BuildBattleTextMap
    bra DrawTargetPanelAt27
DrawTargetPanelAt13:
    jsl.l ResetBattleLayer
    ldx.w #$FC48
    stx.w wFePaletteOffset
    jsl.l LoadBattlePanelColors
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
DrawTargetPanelAt27:
    jsr.w DrawTargetName
    jsl.l QueueBattleTextUpload
    rts
DrawTargetPanelEnd:
.ENDS

; Resolve the target to an actor, forcing slot zero in mode 0A.
.BANK 2 SLOT 0
.ORG $446B
.SECTION "DrawTargetName" FORCE
DrawTargetName:
    ldx.b battleActor
    phx
    ldy.w #$0005
    lda (battleCommand),y
    sta.b battleCommandSide
    bit.b #$80
    bne DrawTargetNameAt1D
    jsr.w LocateBattleActor
    ldx.w #$0000
    jsl.l ClearBattlePixelBand
    jsr.w DrawMemberHeading
    bra DrawTargetNameAt38
DrawTargetNameAt1D:
    lda.w wBattleMode
    cmp.b #$0A
    bne DrawTargetNameAt2B
    ldx.w #$2000
    stx.b battleActor
    bra DrawTargetNameAt2E
DrawTargetNameAt2B:
    jsr.w LocateBattleActor
DrawTargetNameAt2E:
    ldx.w #$0000
    jsl.l ClearBattlePixelBand
    jsr.w DrawEnemyHeading
DrawTargetNameAt38:
    plx
    stx.b battleActor
    rts
DrawTargetNameEnd:
.ENDS

; Measure the enemy label and preserve box state.
; The popped bank byte is written to AA before X overwrites it.
.BANK 2 SLOT 0
.ORG $44A7
.SECTION "DrawEnemyHeading" FORCE
DrawEnemyHeading:
    lda.b feBoxX
    pha
    lda.b feBoxY
    pha
    lda.b feBoxWidth
    pha
    lda.b feBoxHeight
    pha
    lda.b feTextWidth
    pha
    lda.b #$04
    sta.b feBoxX
    lda.b #$01
    sta.b feBoxY
    jsr.w LocateBattleEnemyName
    jsl.l CountBattleGlyphs
    sta.b feTextWidth
    lda.b #$02
    sta.b feBoxHeight
    ldx.b battleNamePtr
    phx
    lda.b feTextBank
    pha
    jsl.l DrawBattleBox
    pla
    sta.b battleNamePtr
    plx
    stx.b battleNamePtr
    jsl.l DrawBattleString
    pla
    sta.b feTextWidth
    pla
    sta.b feBoxHeight
    pla
    sta.b feBoxWidth
    pla
    sta.b feBoxY
    pla
    sta.b feBoxX
    rts
DrawEnemyHeadingEnd:
.ENDS
