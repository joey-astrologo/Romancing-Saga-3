; Rebuild the right panel and five selectable rows.
; Use the chosen group and the hero-specific label.
.BANK 5 SLOT 0
.ORG $9070
.SECTION "DrawHeroStarMenu" FORCE
DrawHeroStarMenu:
    lda.b #$01
    sta.b heroLayerMain
    sta.b heroLayerSub
    jsr.w WaitMenuVBlank
    lda.b #$08
    sta.b menuTextColumn
    lda.b #$04
    sta.b menuTextLine
    ldy.w #$5000
    sty.b menuTextBase
    lda.b #$02
    sta.b menuTextWidth
    lda.b heroLabel
    sta.b menuTextValue
    stz.b $0F
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuNumber
    lda.b #$0A
    sta.b menuTextColumn
    lda.b #$04
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$01F6
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$12
    sta.b menuTextColumn
    lda.b #$09
    sta.b menuTextLine
    lda.b #$08
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$07
    sta.b menuTextColumn
    lda.b #$02
    sta.b menuTextLine
    lda.b #$08
    sta.b menuTextWidth
    ldy.w #$03AE
    sty.b menuTextValue
    jsr.w QueueMenuText
    jsr.w WaitMenuVBlank
    lda.b #$12
    sta.b menuTextColumn
    lda.b #$05
    sta.b menuTextLine
    ldy.w #$5000
    sty.b menuTextBase
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$00C6
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$15
    sta.b menuTextColumn
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$002A
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$17
    sta.b menuTextColumn
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$00B6
    sty.b menuTextValue
    lda.w wHeroGroup
    beq DrawHeroStarMenuAtAC
    ldy.w #$00BA
    sty.b menuTextValue
DrawHeroStarMenuAtAC:
    jsr.w QueueMenuText
    lda.b #$12
    sta.b menuTextColumn
    lda.b #$03
    sta.b menuTextLine
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$00BE
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$15
    sta.b menuTextColumn
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$002A
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$17
    sta.b menuTextColumn
    lda.b #$08
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$17
    sta.b menuTextColumn
    lda.w wHeroNameLength
    sta.b menuTextWidth
    ldy.w #$03DE
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$12
    sta.b menuTextColumn
    lda.b #$07
    sta.b menuTextLine
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$00CE
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$15
    sta.b menuTextColumn
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$002A
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$17
    sta.b menuTextColumn
    lda.b #$08
    sta.b menuTextWidth
    ldy.w #$03AE
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$12
    sta.b menuTextColumn
    lda.b #$14
    sta.b menuTextLine
    lda.b #$0C
    sta.b menuTextWidth
    ldy.w #$0208
    sty.b menuTextValue
    jsr.w QueueMenuText
    jsr.w HideLateMenuSprites
    lda.b #$09
    sta.b menuTextColumn
    stz.b $07
    lda.b #$12
    sta.b menuTextLine
    lda.b #$14
    sta.b $09
    jsr.w DrawLateMenuBar
    jsr.w WaitMenuVBlank
    lda.b #$28
    jsr.w SelectMenuString
    rep #$20
    lda.w #$3040
    sta.w wMenuTransferB
    lda.w #$0300
    sta.w wHeroTransferLength
    lda.w #$000C
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    lda.b #$04
    sta.b menuTextColumn
    ldy.w #$5000
    sty.b menuTextBase
    ldy.w #$00E6
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b #$07
    sta.b $69
    lda.b #$09
    sta.b $68
    lda.b #$05
    sta.b $6A
DrawHeroStarMenuLoop191:
    lda.b $69
    sta.b menuTextLine
    lda.b #$07
    sta.b menuTextWidth
    ldy.b menuTextValue
    lda.b $6A
    beq DrawHeroStarMenuAt1A3
    dec.b $6A
    bra DrawHeroStarMenuAt1A7
DrawHeroStarMenuAt1A3:
    stz.b menuTextValue
    stz.b $0F
DrawHeroStarMenuAt1A7:
    phy
    jsr.w QueueMenuText
    ply
    sty.b menuTextValue
    rep #$20
    lda.b menuTextValue
    clc
    adc.w #$001C
    sta.b menuTextValue
    sep #$20
    lda.b $69
    clc
    adc.b #$02
    sta.b $69
    dec.b $68
    bne DrawHeroStarMenuLoop191
    jsr.w WaitMenuVBlank
DrawHeroStarMenuEnd:
.ENDS

; Five strings via FD:6000, split across two transfers.
.BANK 5 SLOT 0
.ORG $9238
.SECTION "LoadStarNames" FORCE
LoadStarNames:
    ldx.w #$0000
    lda.b #$05
    sta.b $68
    rep #$20
    lda.w #$2730
    sta.w wMenuTransferB
    lda.w #$0540
    sta.w wHeroTransferLength
    stz.b menuTextBase
    sep #$20
LoadStarNamesLoop19:
    lda.l $FE963B,x
    phx
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD6000,x
    clc
    adc.w #$6200
    sta.b menuWorkPtr
    sep #$20
    lda.b #$FD
    sta.b heroTextBank
    lda.b #$07
    sta.b menuTextColumn
    jsr.w RenderMenuString
    rep #$20
    lda.b menuTextBase
    clc
    adc.w #$01C0
    sta.b menuTextBase
    sep #$20
    lda.b $68
    cmp.b #$03
    bne LoadStarNamesAt63
    jsr.w WaitMenuVBlank
    rep #$20
    lda.w #$29D0
    sta.w wMenuTransferB
    lda.w #$0380
    sta.w wHeroTransferLength
    stz.b menuTextBase
    sep #$20
LoadStarNamesAt63:
    plx
    inx
    dec.b $68
    bne LoadStarNamesLoop19
LoadStarNamesEnd:
.ENDS

; Start at template offset 28. Wrap over five choices.
; B returns to the current name.
.BANK 5 SLOT 0
.ORG $92A1
.SECTION "PollStarChoice" FORCE
PollStarChoice:
    jsr.w HeroTemplateIndex
    lda.l $FE0628,x
    sta.w wHeroStarRow
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b #$01
    jsr.w HighlightHeroStar
    lda.b #$50
    sta.b heroMap
    lda.b #$13
    sta.b heroLayerMain
    sta.b heroLayerSub
    stz.w wHeroWeaponRow
TickHeroStar:
    jsr.w WaitMenuVBlank
    ldy.w #$3810
    sty.b menuTextColumn
    lda.w wHeroStarRow
    jsr.w PositionMenuCursor
    jsr.w ReadMenuVertical
    lda.b menuTextColumn
    cmp.b #$01
    bne PollStarChoiceAt53
    lda.b #$00
    jsr.w HighlightHeroStar
    dec.w wHeroStarRow
    lda.w wHeroStarRow
    cmp.b #$FF
    bne PollStarChoiceAt4C
    lda.b #$04
    sta.w wHeroStarRow
PollStarChoiceAt4C:
    lda.b #$01
    jsr.w HighlightHeroStar
    bra PollStarChoiceAt70
PollStarChoiceAt53:
    cmp.b #$02
    bne PollStarChoiceAt70
    lda.b #$00
    jsr.w HighlightHeroStar
    inc.w wHeroStarRow
    lda.w wHeroStarRow
    cmp.b #$05
    bne PollStarChoiceAt6B
    lda.b #$00
    sta.w wHeroStarRow
PollStarChoiceAt6B:
    lda.b #$01
    jsr.w HighlightHeroStar
PollStarChoiceAt70:
    lda.w wHeroWeaponRow
    inc a
    and.b #$1F
    sta.w wHeroWeaponRow
    lsr a
    lsr a
    lsr a
    sta.b menuTextBase
    sta.b $68
    ldx.w #$6000
    stx.b menuTextValue
    ldx.w #$0000
    stx.b menuTileCursor
    lda.w wHeroType
    jsr.w LoadPortraitByType
    lda.b $68
    sta.b $0B
    stz.b menuTextColumn
    stz.b menuTextBase
    lda.b #$14
    sta.b menuTextValue
    lda.b #$0C
    sta.b $0F
    stz.b $12
    jsr.w DrawFixedPortrait
    jsr.w ReadMenuButtons
    lda.b menuTextColumn
    cmp.b #$02
    bne PollStarChoiceAtBF
    lda.b #$05
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    lda.b #$01
    sta.b heroResume
    jsr.w WaitMenuVBlank
    brl OpenHeroKeyboard
PollStarChoiceAtBF:
    cmp.b #$01
    beq DrawHeroWeaponMenu
    brl TickHeroStar
PollStarChoiceEnd:
.ENDS

; Commit star to F308 and replace its label.
.BANK 5 SLOT 0
.ORG $9367
.SECTION "DrawHeroWeaponMenu" FORCE
DrawHeroWeaponMenu:
    lda.b #$06
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    lda.w wHeroStarRow
    sta.l wHeroStar
RefreshHeroWeapon:
    lda.b #$0C
    sta.b menuTextColumn
    stz.b $07
    lda.b #$12
    sta.b menuTextLine
    lda.b #$14
    sta.b $09
    jsr.w DrawLateMenuBar
    jsr.w WaitMenuVBlank
    lda.b #$E0
    sta.w $2001
    lda.b #$29
    jsr.w SelectMenuString
    rep #$20
    lda.w #$3040
    sta.w wMenuTransferB
    lda.w #$0300
    sta.w wHeroTransferLength
    lda.w #$000C
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    lda.b #$04
    sta.b menuTextColumn
    ldy.w #$5000
    sty.b menuTextBase
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b #$07
    sta.b $69
    lda.b #$05
    sta.b $68
DrawHeroWeaponMenuLoop5C:
    lda.b $69
    sta.b menuTextLine
    lda.b #$08
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b $69
    clc
    adc.b #$02
    sta.b $69
    dec.b $68
    bne DrawHeroWeaponMenuLoop5C
    jsr.w WaitMenuVBlank
    lda.b #$12
    sta.b menuTextColumn
    lda.b #$09
    sta.b menuTextLine
    ldy.w #$5000
    sty.b menuTextBase
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$00D6
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$15
    sta.b menuTextColumn
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$002A
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$17
    sta.b menuTextColumn
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$03A2
    sty.b menuTextValue
    jsr.w QueueMenuText
    rep #$20
    lda.w #$3D10
    sta.w wMenuTransferB
    lda.w #$0080
    sta.w wHeroTransferLength
    lda.w wHeroStarRow
    and.w #$00FF
    tax
    lda.l $FE963B,x
    and.w #$00FF
    asl a
    tax
    lda.l $FD6000,x
    clc
    adc.w #$6200
    sta.b menuWorkPtr
    stz.b menuTextBase
    sep #$20
    lda.b #$FD
    sta.b heroTextBank
    lda.b #$02
    sta.b menuTextColumn
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    ldx.w #$0000
DrawHeroWeaponMenuEnd:
.ENDS

; Nine specialties at FD:27C0, ten bytes per record.
; Use template offset 2A as the starting row.
.BANK 5 SLOT 0
.ORG $945C
.SECTION "LoadWeaponNames" FORCE
LoadWeaponNames:
    lda.b #$09
    sta.b $68
    rep #$20
    lda.w #$2730
    sta.w wMenuTransferB
    lda.w #$0900
    sta.w wHeroTransferLength
    stz.b menuTextBase
    sep #$20
LoadWeaponNamesLoop16:
    lda.l $FE9640,x
    phx
    rep #$20
    and.w #$00FF
    asl a
    sta.b $38
    asl a
    asl a
    clc
    adc.b $38
    adc.w #$27C0
    sta.b menuWorkPtr
    sep #$20
    lda.b #$FD
    sta.b heroTextBank
    lda.b #$04
    sta.b menuTextColumn
    jsr.w RenderMenuString
    rep #$20
    lda.b menuTextBase
    clc
    adc.w #$0100
    sta.b menuTextBase
    sep #$20
    plx
    inx
    dec.b $68
    bne LoadWeaponNamesLoop16
    jsr.w WaitMenuVBlank
    lda.b #$05
    sta.b menuTextColumn
    ldy.w #$5000
    sty.b menuTextBase
    ldy.w #$00E6
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b #$07
    sta.b $69
    lda.b #$09
    sta.b $68
LoadWeaponNamesLoop6A:
    lda.b $69
    sta.b menuTextLine
    lda.b #$04
    sta.b menuTextWidth
    jsr.w QueueMenuText
    lda.b $69
    clc
    adc.b #$02
    sta.b $69
    dec.b $68
    bne LoadWeaponNamesLoop6A
    jsr.w WaitMenuVBlank
    jsr.w HeroTemplateIndex
    lda.l $FE062A,x
    sta.w wHeroWeaponRow
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b #$01
    jsr.w HighlightHeroWeapon
    lda.b #$13
    sta.b heroLayerMain
    sta.b heroLayerSub
    lda.b #$50
    sta.b heroMap
    stz.w wHeroPreviewTick
LoadWeaponNamesEnd:
.ENDS

; Wrap over nine choices, with B returning to star.
.BANK 5 SLOT 0
.ORG $9500
.SECTION "PollWeaponChoice" FORCE
PollWeaponChoice:
    jsr.w WaitMenuVBlank
    ldy.w #$3818
    sty.b menuTextColumn
    lda.w wHeroWeaponRow
    jsr.w PositionMenuCursor
    jsr.w ReadMenuVertical
    lda.b menuTextColumn
    cmp.b #$01
    bne PollWeaponChoiceAt32
    lda.b #$00
    jsr.w HighlightHeroWeapon
    dec.w wHeroWeaponRow
    lda.w wHeroWeaponRow
    cmp.b #$FF
    bne PollWeaponChoiceAt2B
    lda.b #$08
    sta.w wHeroWeaponRow
PollWeaponChoiceAt2B:
    lda.b #$01
    jsr.w HighlightHeroWeapon
    bra PollWeaponChoiceAt4D
PollWeaponChoiceAt32:
    cmp.b #$02
    bne PollWeaponChoiceAt4D
    lda.b #$00
    jsr.w HighlightHeroWeapon
    inc.w wHeroWeaponRow
    lda.w wHeroWeaponRow
    cmp.b #$09
    bne PollWeaponChoiceAt48
    stz.w wHeroWeaponRow
PollWeaponChoiceAt48:
    lda.b #$01
    jsr.w HighlightHeroWeapon
PollWeaponChoiceAt4D:
    lda.w wHeroPreviewTick
    inc a
    and.b #$1F
    sta.w wHeroPreviewTick
    lsr a
    lsr a
    lsr a
    sta.b menuTextBase
    sta.b $68
    ldx.w #$6000
    stx.b menuTextValue
    ldx.w #$0000
    stx.b menuTileCursor
    lda.w wHeroType
    jsr.w LoadPortraitByType
    lda.b $68
    sta.b $0B
    stz.b menuTextColumn
    stz.b menuTextBase
    lda.b #$14
    sta.b menuTextValue
    lda.b #$0C
    sta.b $0F
    stz.b $12
    jsr.w DrawFixedPortrait
    jsr.w ReadMenuButtons
    lda.b menuTextColumn
    cmp.b #$02
    bne PollWeaponChoiceAt98
    lda.b #$05
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    brl DrawHeroStarMenu
PollWeaponChoiceAt98:
    cmp.b #$01
    beq PreviewHero
    brl PollWeaponChoice
PollWeaponChoiceEnd:
.ENDS

; Commit specialty and render the current name. Initialize
; member attributes and fill LP to its maximum.
.BANK 5 SLOT 0
.ORG $959F
.SECTION "PreviewHero" FORCE
PreviewHero:
    lda.b #$06
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    lda.w wHeroWeaponRow
    sta.l wHeroWeapon
    lda.w wHeroNameLength
    sta.b heroResume
    jsr.w WaitMenuVBlank
    lda.b #$7E
    sta.b heroTextBank
    rep #$20
    lda.w #$1EF0
    sta.w wMenuTransferB
    lda.w #$0200
    sta.w wHeroTransferLength
    lda.w #$F300
    sta.b menuWorkPtr
    stz.b menuTextBase
    sep #$20
    lda.b #$08
    sta.b menuTextColumn
    jsr.w RenderMenuField
    lda.b #$E0
    sta.w $2001
    lda.b #$11
    sta.b heroLayerMain
    sta.b heroLayerSub
    jsr.w HideLateMenuSprites
    jsr.w WaitMenuVBlank
    stz.b menuTextColumn
    jsr.w RestoreMemberTemplateFields
    stz.b menuTextColumn
    lda.b #$01
    sta.b menuTextLine
    jsr.w ApplyMemberTraits
    lda.w wMemberMaxLP
    sta.w wMemberLP
PreviewHeroEnd:
.ENDS

; Calculate FE:0600 + 48 * ID, mask the five levels to
; five bits and copy all eight equipment entries.
.BANK 5 SLOT 0
.ORG $95FC
.SECTION "CopyPreviewLoadout" FORCE
CopyPreviewLoadout:
    lda.w wProtagonist
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    adc.w #$0600
    sta.b menuWorkPtr
    sep #$20
    lda.b #$FE
    sta.b heroTextBank
    ldy.w #$000D
    ldx.w #$0000
    lda.b #$05
    sta.b $40
CopyHeroLevel:
    lda [menuWorkPtr],y
    and.b #$1F
    iny
    sta.w wWeaponLevels,x
    inx
    dec.b $40
    bne CopyHeroLevel
    ldy.w #$001F
    ldx.w #$0000
    lda.b #$08
    sta.b $40
CopyHeroEquipment:
    lda [menuWorkPtr],y
    iny
    sta.w wEquipment,x
    inx
    dec.b $40
    bne CopyHeroEquipment
CopyPreviewLoadoutEnd:
.ENDS

; Replace the second item. Increment the indexed byte.
; Specialty 8 selects +11 (F030), outside the five levels.
; WP is the sum of five levels plus twice the largest.
.BANK 5 SLOT 0
.ORG $9645
.SECTION "ApplyHeroSpecialty" FORCE
ApplyHeroSpecialty:
    lda.w wSecondTrait
    rep #$20
    and.w #$000F
    asl a
    tax
    sep #$20
    lda.l HeroSpecialties+1,x
    sta.w wHeroInitialItem
    lda.l HeroSpecialties,x
    rep #$20
    and.w #$000F
    tax
    sep #$20
    inc.w wWeaponLevels,x
    ldx.w #$0000
    stx.b $44
    lda.b #$05
    sta.b $40
SumHeroLevels:
    lda.w wWeaponLevels,x
    inx
    sta.b $38
    clc
    adc.b $45
    sta.b $45
    lda.b $38
    cmp.b $44
    bcc ApplyHeroSpecialtyAt3E
    sta.b $44
ApplyHeroSpecialtyAt3E:
    dec.b $40
    bne SumHeroLevels
    lda.b $44
    asl a
    clc
    adc.b $45
    sta.w wMemberWP
    sta.w wMemberMaxWP
ApplyHeroSpecialtyEnd:
.ENDS

; Clear six schools. Match specialty, F052 and flags
; against six records. A hit awards one school and five JP.
.BANK 5 SLOT 0
.ORG $9693
.SECTION "SetHeroStartingMagic" FORCE
SetHeroStartingMagic:
    ldx.w #$0000
    stx.w wSchoolLevels
    stx.w $F02C
    stx.w $F02E
    stx.w wMemberJP
    lda.b #$06
    sta.b $40
CheckHeroSchool:
    lda.l HeroSchools,x
    cmp.w wSecondTrait
    bne SetHeroStartingMagicAt45
    lda.l HeroSchools+1,x
    cmp.w wHeroSchoolTest
    bne SetHeroStartingMagicAt45
    lda.l HeroSchools+2,x
    and.w wMemberFlags
    beq SetHeroStartingMagicAt45
    lda.l HeroSchools+3,x
    phx
    rep #$20
    and.w #$000F
    tax
    sep #$20
    inc.w wSchoolLevels,x
    ldx.w #$0505
    stx.w wMemberJP
    plx
SetHeroStartingMagicAt45:
    inx
    inx
    inx
    inx
    dec.b $40
    bne CheckHeroSchool
SetHeroStartingMagicEnd:
.ENDS

; Draw name, HP and LP and configure the final prompt.
.BANK 5 SLOT 0
.ORG $96E0
.SECTION "DrawHeroSummary" FORCE
DrawHeroSummary:
    lda.b #$07
    sta.b menuTextColumn
    lda.b #$02
    sta.b menuTextLine
    ldy.w #$4800
    sty.b menuTextBase
    lda.b #$08
    sta.b menuTextWidth
    ldy.w #$03DE
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    ldy.w #$4887
    sty.b menuTextColumn
    ldy.b menuTileCursor
    sty.b menuTextBase
    ldy.w wMemberHP
    sty.b menuTextValue
    ldy.w wMemberLP
    sty.b $12
    jsr.w QueueSmallVitals
    jsr.w WaitMenuVBlank
    lda.b #$00
    sta.b menuTextColumn
    jsr.w LoadMemberPanel
    jsr.w WaitMenuVBlank
    lda.b #$2A
    jsr.w SelectMenuString
    rep #$20
    lda.w #$12C0
    sta.w wMenuTransferB
    lda.w #$0440
    sta.w wHeroTransferLength
    lda.w #$0011
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b #$04
    sta.b menuTextColumn
    lda.b #$0E
    sta.b menuTextLine
    ldy.w #$4800
    sty.b menuTextBase
    lda.b #$0C
    sta.b menuTextWidth
    ldy.w #$0258
    sty.b menuTextValue
    stz.b menuTileCursor
    stz.b $11
    jsr.w QueueMenuText
    lda.b #$09
    sta.b menuTextColumn
    stz.b $07
    lda.b #$04
    sta.b menuTextLine
    lda.b #$0E
    sta.b $09
    jsr.w DrawLateMenuBar
    lda.b #$07
    sta.b $8E
    lda.b #$48
    sta.b heroMap
    lda.b #$13
    sta.b heroLayerMain
    sta.b heroLayerSub
    stz.b heroConfirmation
    stz.w wHeroFinalTick
DrawHeroSummaryEnd:
.ENDS

; B restores the specialty screen. The second answer
; restarts the grid. First answer falls into the shared fade.
.BANK 5 SLOT 0
.ORG $9784
.SECTION "ConfirmHeroSetup" FORCE
ConfirmHeroSetup:
    jsr.w WaitMenuVBlank
    lda.w wHeroFinalTick
    inc a
    and.b #$1F
    sta.w wHeroFinalTick
    lsr a
    lsr a
    lsr a
    sta.b menuTextBase
    sta.b $68
    ldx.w #$6000
    stx.b menuTextValue
    ldx.w #$0000
    stx.b menuTileCursor
    lda.w wHeroType
    jsr.w LoadPortraitByType
    lda.b $68
    sta.b $0B
    stz.b menuTextColumn
    stz.b menuTextBase
    lda.b #$14
    sta.b menuTextValue
    lda.b #$0C
    sta.b $0F
    stz.b $12
    jsr.w DrawFixedPortrait
    ldy.w #$0288
    sty.b menuTextValue
    ldy.w #$4800
    sty.b menuTextBase
    lda.b #$05
    sta.b menuTextColumn
    lda.b #$10
    sta.b menuTextLine
    jsr.w PollHeroConfirmation
    cmp.b #$02
    bne ConfirmHeroSetupAt70
    lda.b #$05
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    jsr.w HideMenuSprites
    lda.b heroResume
    sta.w wHeroNameLength
    lda.b #$01
    sta.b heroLayerMain
    sta.b heroLayerSub
    lda.b #$27
    sta.b $8E
    jsr.w WaitMenuVBlank
    brl RefreshHeroWeapon
ConfirmHeroSetupAt70:
    cmp.b #$01
    bne ConfirmHeroSetup
    lda.b heroConfirmation
    beq ConfirmHeroSetupAt8D
    lda.b #$05
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    lda.b #$01
    sta.b heroLayerMain
    sta.b heroLayerSub
    jsr.w WaitMenuVBlank
    stz.b heroResume
    brl RefreshHeroGrid
ConfirmHeroSetupAt8D:
    lda.b #$06
    sta.b menuTextColumn
    jsr.w RequestMenuSound
ConfirmHeroSetupEnd:
.ENDS

; Return member ID times 48 in X.
.BANK 5 SLOT 0
.ORG $9832
.SECTION "HeroTemplateIndex" FORCE
HeroTemplateIndex:
    rep #$20
    lda.w wProtagonist
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    tax
    sep #$20
    rts
HeroTemplateIndexEnd:
.ENDS

; Set or remove selection attributes on a four-cell row.
.BANK 5 SLOT 0
.ORG $9848
.SECTION "HighlightHeroWeapon" FORCE
HighlightHeroWeapon:
    php
    sep #$20
    sta.b $40
    lda.w wHeroWeaponRow
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$00E6
    sta.b menuTextValue
    sep #$20
    lda.w wHeroWeaponRow
    asl a
    clc
    adc.b #$07
    sta.b menuTextLine
    lda.b #$05
    sta.b menuTextColumn
    ldy.w #$5000
    sty.b menuTextBase
    lda.b #$04
    sta.b menuTextWidth
    lda.b $40
    bne HighlightHeroWeaponAt3D
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    bra HighlightHeroWeaponAt40
HighlightHeroWeaponAt3D:
    jsr.w QueueMenuHighlight
HighlightHeroWeaponAt40:
    plp
    rts
HighlightHeroWeaponEnd:
.ENDS

; Set or remove selection attributes on the star name.
.BANK 5 SLOT 0
.ORG $988A
.SECTION "HighlightHeroStar" FORCE
HighlightHeroStar:
    php
    sep #$20
    sta.b $40
    lda.w wHeroStarRow
    rep #$20
    and.w #$00FF
    asl a
    asl a
    sta.b $38
    asl a
    asl a
    asl a
    sec
    sbc.b $38
    clc
    adc.w #$00E6
    sta.b menuTextValue
    sep #$20
    lda.w wHeroStarRow
    asl a
    clc
    adc.b #$07
    sta.b menuTextLine
    lda.b #$04
    sta.b menuTextColumn
    ldy.w #$5000
    sty.b menuTextBase
    lda.b #$02
    sta.b menuTextWidth
    lda.b $40
    bne HighlightHeroStarAt43
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    bra HighlightHeroStarAt46
HighlightHeroStarAt43:
    jsr.w QueueMenuHighlight
HighlightHeroStarAt46:
    plp
    rts
HighlightHeroStarEnd:
.ENDS

; Highlight the current answer, toggle on horizontal
; input and return the confirm or cancel result.
.BANK 5 SLOT 0
.ORG $9D86
.SECTION "PollHeroConfirmation" FORCE
PollHeroConfirmation:
    sep #$20
    php
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b menuTextColumn
    dec a
    dec a
    asl a
    asl a
    asl a
    sta.w $2000
    lda.b menuTextLine
    asl a
    asl a
    asl a
    sec
    sbc.b #$FC
    sta.w $2001
    lda.b heroConfirmation
    bne PollHeroConfirmationAt2A
    jsr.w QueueMenuHighlight
    bra PollHeroConfirmationAt36
PollHeroConfirmationAt2A:
    lda.w $2000
    clc
    adc.b #$20
    sta.w $2000
    jsr.w QueueMenuText
PollHeroConfirmationAt36:
    lda.b menuTextColumn
    clc
    adc.b #$04
    sta.b menuTextColumn
    lda.b #$03
    sta.b menuTextWidth
    lda.b heroConfirmation
    beq PollHeroConfirmationAt4A
    jsr.w QueueMenuHighlight
    bra PollHeroConfirmationAt4D
PollHeroConfirmationAt4A:
    jsr.w QueueMenuText
PollHeroConfirmationAt4D:
    jsr.w ReadMenuHorizontal
    lda.b menuTextColumn
    beq PollHeroConfirmationAt5B
    lda.b heroConfirmation
    inc a
    and.b #$01
    sta.b heroConfirmation
PollHeroConfirmationAt5B:
    jsr.w ReadMenuButtons
    lda.b menuTextColumn
    plp
    rts
PollHeroConfirmationEnd:
.ENDS
