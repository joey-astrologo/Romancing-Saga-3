; Menu 05. Prepare two maps and reserve eight name rows.
; Returning from the keyboard retains the group.
.BANK 5 SLOT 0
.ORG $868F
.SECTION "OpenHeroGrid" FORCE
OpenHeroGrid:
    php
    sep #$20
    stz.b heroResume
    lda.b #$00
    sta.b heroLayerMain
    sta.b heroLayerSub
RefreshHeroGrid:
    jsr.w HideMenuSprites
    jsr.w WaitMenuVBlank
    lda.b #$44
    sta.b heroMap
    lda.b #$27
    sta.b $8E
    lda.b #$1C
    jsr.w SelectMenuString
    rep #$20
    lda.w #$25B0
    sta.w wMenuTransferB
    lda.w #$0280
    sta.w wHeroTransferLength
    lda.w #$000A
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b #$08
    sta.b $40
    lda.b #$07
    sta.b $41
    ldy.w #$4400
    sty.b menuTextBase
    ldy.w #$0000
    sty.b menuTileCursor
    ldy.w #$0258
    sty.b menuTextValue
OpenHeroGridLoop52:
    lda.b $41
    lsr a
    inc a
    and.b #$01
    clc
    adc.b #$07
    sta.b menuTextColumn
    lda.b $41
    sta.b menuTextLine
    lda.b #$08
    sta.b menuTextWidth
    jsr.w QueueMenuText
    inc.b $41
    inc.b $41
    dec.b $40
    bne OpenHeroGridLoop52
    jsr.w WaitMenuVBlank
    lda.b #$12
    sta.b menuTextColumn
    lda.b #$05
    sta.b menuTextLine
    ldy.w #$4C00
    sty.b menuTextBase
    ldy.w #$0258
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b #$07
    sta.b $68
OpenHeroGridLoop8E:
    lda.b #$05
    sta.b menuTextWidth
    jsr.w QueueMenuText
    inc.b menuTextLine
    inc.b menuTextLine
    dec.b $68
    bne OpenHeroGridLoop8E
    lda.b #$12
    sta.b menuTextColumn
    lda.b #$01
    sta.b menuTextWidth
    jsr.w QueueMenuText
    lda.b #$14
    sta.b menuTextColumn
    lda.b #$01
    sta.b menuTextWidth
    jsr.w QueueMenuText
    lda.b #$16
    sta.b menuTextColumn
    lda.b #$01
    sta.b menuTextWidth
    jsr.w QueueMenuText
    inc.b menuTextLine
    inc.b menuTextLine
    lda.b #$12
    sta.b menuTextColumn
    lda.b #$05
    sta.b menuTextWidth
    jsr.w QueueMenuText
    lda.b #$18
    sta.b menuTextColumn
    lda.b #$05
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    jsr.w QueueMenuText
    lda.b #$1A
    sta.b menuTextColumn
    lda.b #$01
    sta.b menuTextWidth
    jsr.w QueueMenuText
    lda.b #$18
    sta.b menuTextColumn
    lda.b #$07
    sta.b menuTextLine
    lda.b #$04
    sta.b menuTextWidth
    jsr.w QueueMenuText
    lda.b #$18
    sta.b menuTextColumn
    lda.b #$0B
    sta.b menuTextLine
    lda.b #$05
    sta.b menuTextWidth
    ldy.w #$0330
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$0D
    sta.b menuTextLine
    lda.b #$05
    sta.b menuTextWidth
    jsr.w QueueMenuText
    lda.b #$0F
    sta.b menuTextLine
    lda.b #$05
    sta.b menuTextWidth
    jsr.w QueueMenuText
    jsr.w WaitMenuVBlank
    lda.b #$27
    jsr.w SelectMenuString
    rep #$20
    lda.w #$2F70
    sta.w wMenuTransferB
    lda.w #$0180
    sta.w wHeroTransferLength
    lda.w #$0006
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b heroResume
    beq DrawHeroGroups
    lda.w wHeroGroup
    sta.w wHeroGroupCursor
    jsr.w DrawHeroRoster
    jsr.w WaitMenuVBlank
    lda.b #$1B
    jsr.w SelectMenuString
    rep #$20
    lda.w #$2D30
    sta.w wMenuTransferB
    lda.w #$01C0
    sta.w wHeroTransferLength
    lda.w #$0007
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    lda.b #$13
    sta.b heroLayerMain
    sta.b heroLayerSub
    jsr.w WaitMenuVBlank
    brl AcceptHeroGroup
OpenHeroGridEnd:
.ENDS

; Select the first four heroes. Draw both group labels,
; help text, window frames and brightness ramp.
.BANK 5 SLOT 0
.ORG $880F
.SECTION "DrawHeroGroups" FORCE
DrawHeroGroups:
    lda.b #$00
    sta.w wHeroGroupCursor
    jsr.w DrawHeroRoster
RefreshHeroGroupLabels:
    lda.b #$1B
    jsr.w SelectMenuString
    rep #$20
    lda.w #$2D30
    sta.w wMenuTransferB
    lda.w #$01C0
    sta.w wHeroTransferLength
    lda.w #$0007
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    lda.b #$05
    sta.b menuTextColumn
    lda.b #$03
    sta.b menuTextLine
    ldy.w #$4400
    sty.b menuTextBase
    lda.b #$07
    sta.b menuTextWidth
    ldy.w #$01A6
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$12
    sta.b menuTextColumn
    lda.b #$05
    sta.b menuTextLine
    lda.b #$02
    sta.b menuTextWidth
    ldy.w #$00C6
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$15
    sta.b menuTextColumn
    lda.b #$05
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$002A
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$18
    sta.b menuTextColumn
    lda.b #$05
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$00B6
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$18
    sta.b menuTextColumn
    lda.b #$07
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$00BA
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b #$1D
    jsr.w SelectMenuString
    rep #$20
    lda.w #$0440
    sta.w wHeroTransferLength
    lda.w #$000A
    sta.b menuTextColumn
    lda.w #$01C0
    sta.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    lda.b #$12
    sta.b menuTextColumn
    lda.b #$14
    sta.b menuTextLine
    ldy.w #$4400
    sty.b menuTextBase
    lda.b #$0A
    sta.b menuTextWidth
    ldy.w #$01C2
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
    lda.b #$08
    sta.b menuTextColumn
    lda.b #$19
    sta.b $07
    lda.b #$04
    sta.b menuTextLine
    lda.b #$03
    sta.b $09
    jsr.w DrawEarlyMenuBar
    lda.b #$13
    sta.b heroLayerMain
    sta.b heroLayerSub
BrightenHeroGrid:
    jsr.w WaitMenuVBlank
    lda.b heroBrightness
    cmp.b #$0F
    beq PollHeroGroup
    inc.b heroBrightness
    bra BrightenHeroGrid
DrawHeroGroupsEnd:
.ENDS

; Toggle the two groups using vertical input. B takes
; the load menu's shared nonzero exit at 851C.
.BANK 5 SLOT 0
.ORG $8913
.SECTION "PollHeroGroup" FORCE
PollHeroGroup:
    ldy.w #$28B0
    sty.b menuTextColumn
    lda.w wHeroGroupCursor
    jsr.w PositionMenuCursor
    jsr.w ReadMenuVertical
    lda.b menuTextColumn
    cmp.b #$01
    bne PollHeroGroupAt22
    dec.w wHeroGroupCursor
    lda.w wHeroGroupCursor
    and.b #$01
    sta.w wHeroGroupCursor
    jsr.w DrawHeroRoster
PollHeroGroupAt22:
    cmp.b #$02
    bne PollHeroGroupAt34
    inc.w wHeroGroupCursor
    lda.w wHeroGroupCursor
    and.b #$01
    sta.w wHeroGroupCursor
    jsr.w DrawHeroRoster
PollHeroGroupAt34:
    lda.b #$00
    jsr.w AnimateHeroGrid
    jsr.w ReadMenuButtons
    lda.b menuTextColumn
    cmp.b #$01
    beq AcceptHeroGroup
    cmp.b #$02
    bne PollHeroGroupAt49
    brl CancelSelectedLoad
PollHeroGroupAt49:
    brl BrightenHeroGrid
PollHeroGroupEnd:
.ENDS

; Save the group separately. Set the four-row prompt.
.BANK 5 SLOT 0
.ORG $895F
.SECTION "AcceptHeroGroup" FORCE
AcceptHeroGroup:
    lda.w wHeroGroupCursor
    sta.w wHeroGroup
    lda.b #$0A
    sta.b menuTextColumn
    stz.b $07
    lda.b #$12
    sta.b menuTextLine
    lda.b #$14
    sta.b $09
    jsr.w DrawLateMenuBar
    lda.b #$08
    sta.b menuTextColumn
    lda.b #$19
    sta.b $07
    lda.b #$04
    sta.b menuTextLine
    lda.b #$03
    sta.b $09
    jsr.w DrawEarlyMenuBar
    lda.b #$1E
    jsr.w SelectMenuString
    rep #$20
    lda.w #$2E10
    sta.w wMenuTransferB
    lda.w #$0280
    sta.w wHeroTransferLength
    lda.w #$000A
    sta.b menuTextColumn
    stz.b menuTextBase
    sep #$20
    jsr.w RenderMenuString
    lda.b #$18
    sta.b menuTextColumn
    lda.b #$07
    sta.b menuTextLine
    ldy.w #$4400
    sty.b menuTextBase
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTextValue
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.w wHeroGroupCursor
    beq PollHeroRow
    lda.b #$18
    sta.b menuTextColumn
    lda.b #$05
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$00BA
    sty.b menuTextValue
    jsr.w QueueMenuText
AcceptHeroGroupEnd:
.ENDS

; Wrap vertically, animate previews and allow B to go back.
.BANK 5 SLOT 0
.ORG $89DF
.SECTION "PollHeroRow" FORCE
PollHeroRow:
    stz.w wHeroRow
TickHeroRow:
    jsr.w WaitMenuVBlank
    jsr.w ReadMenuVertical
    lda.b menuTextColumn
    cmp.b #$02
    bne PollHeroRowAt1C
    inc.w wHeroRow
    lda.w wHeroRow
    cmp.b #$04
    bne PollHeroRowAt2F
    stz.w wHeroRow
PollHeroRowAt1C:
    cmp.b #$01
    bne PollHeroRowAt2F
    dec.w wHeroRow
    lda.w wHeroRow
    cmp.b #$FF
    bne PollHeroRowAt2F
    lda.b #$03
    sta.w wHeroRow
PollHeroRowAt2F:
    ldy.w #$3807
    sty.b menuTextColumn
    lda.w wHeroRow
    jsr.w PositionMemberCursor
    lda.b #$01
    jsr.w AnimateHeroGrid
    jsr.w ReadMenuButtons
    lda.b menuTextColumn
    bne PollHeroRowAt49
    brl TickHeroRow
PollHeroRowAt49:
    cmp.b #$01
    beq LoadHeroScratch
    lda.b #$05
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    brl RefreshHeroGroupLabels
PollHeroRowEnd:
.ENDS

; Copy 34 bytes from EF:8000 + 34 * grid index.
.BANK 5 SLOT 0
.ORG $8A39
.SECTION "LoadHeroScratch" FORCE
LoadHeroScratch:
    lda.w wHeroGroup
    asl a
    asl a
    clc
    adc.w wHeroRow
    rep #$20
    and.w #$00FF
    asl a
    sta.b $38
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b $38
    tax
    sep #$20
    ldy.w #$0000
CopyHeroScratch:
    lda.l $EF8000,x
    inx
    sta.w wHeroScratch,y
    iny
    cpy.w #$0022
    bne CopyHeroScratch
    lda.b #$06
    sta.b menuTextColumn
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
LoadHeroScratchEnd:
.ENDS

; Four bytes per slot. Store sprite type and member ID,
; then prepare the title at FD:1C80 + 10 * title.
.BANK 5 SLOT 0
.ORG $8A6F
.SECTION "SelectHeroRecord" FORCE
SelectHeroRecord:
    lda.w wHeroGroupCursor
    sta.w wHeroPortraitTick
    asl a
    asl a
    clc
    adc.w wHeroRow
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l HeroRoster,x
    sta.w wHeroGroupCursor
    sta.w wMemberType
    lda.l HeroRoster+1,x
    sta.w wHeroRow
    sta.w wProtagonist
    lda.l HeroRoster+2,x
    sta.b heroLabel
    lda.b #$FD
    sta.b heroTextBank
    rep #$20
    lda.l HeroRoster+3,x
    and.w #$00FF
    asl a
    sta.b $38
    asl a
    asl a
    clc
    adc.b $38
    adc.w #$1C80
    sta.b menuWorkPtr
    stz.b menuTextBase
    lda.w #$3D70
    sta.w wMenuTransferB
    lda.w #$0300
    sta.w wHeroTransferLength
    sep #$20
    lda.b #$0A
    sta.b menuTextColumn
    jsr.w RenderMenuField
    stz.b heroResume
SelectHeroRecordEnd:
.ENDS

; Four portraits share a six-tick schedule. When selecting
; a row, use pose 12 for part of the cycle.
.BANK 5 SLOT 0
.ORG $9B54
.SECTION "AnimateHeroGrid" FORCE
AnimateHeroGrid:
    php
    sep #$20
    sta.b heroConfirmation
    lda.w wHeroPortraitTick
    inc a
    cmp.b #$06
    bcc AnimateHeroGridAt0F
    lda.b #$00
AnimateHeroGridAt0F:
    sta.w wHeroPortraitTick
    cmp.b #$04
    bcc AnimateHeroGridAt19
    brl AnimateHeroGridAtA8
AnimateHeroGridAt19:
    sta.b $68
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wHeroPhases,x
    inc a
    and.b #$07
    sta.w wHeroPhases,x
    lda.w wHeroPhases,x
    lsr a
    sta.b menuTextBase
    lda.b heroConfirmation
    beq AnimateHeroGridAt4F
    lda.b menuTextBase
    clc
    adc.b #$04
    sta.b menuTextBase
    lda.w wHeroPortraitTick
    cmp.w wHeroRow
    bne AnimateHeroGridAt4F
    lda.b menuTextBase
    cmp.b #$06
    bcc AnimateHeroGridAt4F
    lda.b #$12
    sta.b menuTextBase
AnimateHeroGridAt4F:
    lda.b menuTextBase
    sta.b $69
    lda.b $68
    sta.b menuTextColumn
    rep #$20
    lda.b $68
    and.w #$00FF
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$6000
    sta.b menuTextValue
    sep #$20
    ldy.w #$0000
    sty.b menuTileCursor
    lda.w wHeroTypes,x
    jsr.w LoadPortraitByType
    lda.b $69
    sta.b $0B
    lda.b $68
    sta.b menuTextColumn
    stz.b menuTextBase
    lda.b #$16
    sta.b menuTextValue
    lda.b $68
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b #$35
    sta.b $0F
    lda.b $68
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    sta.b $12
    stz.b $13
    jsr.w DrawFixedPortrait
AnimateHeroGridAtA8:
    plp
    rts
AnimateHeroGridEnd:
.ENDS

; Fetch four records at FE:961B or FE:962B. Pair each
; fixed name with a title, sprite and animation buffer.
.BANK 5 SLOT 0
.ORG $9BFE
.SECTION "DrawHeroRoster" FORCE
DrawHeroRoster:
    php
    sep #$20
    lda.b #$04
    sta.b menuTextColumn
    lda.b #$03
    sta.b menuTextLine
    ldy.w #$4400
    sty.b menuTextBase
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$0000
    sty.b menuTileCursor
    ldy.w #$00B6
    sty.b menuTextValue
    lda.w wHeroGroupCursor
    beq DrawHeroRosterAt28
    ldy.w #$00BA
    sty.b menuTextValue
DrawHeroRosterAt28:
    jsr.w QueueMenuText
    lda.b #$00
    sta.b $68
    lda.b #$04
    sta.b $69
    lda.b #$07
    sta.b $6A
    ldy.w #$0000
    ldx.w #$0000
    lda.w wHeroGroupCursor
    beq NextHeroRecord
    ldx.w #$0010
NextHeroRecord:
    lda.l HeroRoster,x
    sta.b $44
    sta.w wHeroTypes,y
    lda.l HeroRoster+3,x
    sta.b $45
    sta.w wHeroTitles,y
    iny
    lda.l HeroRoster+1,x
    sta.b $47
    phy
    phx
    lda.b #$0C
    sta.b menuTextColumn
    lda.b $6A
    sta.b menuTextLine
    ldy.w #$4400
    sty.b menuTextBase
    lda.b #$02
    sta.b menuTextWidth
    lda.l HeroRoster+2,x
    sta.b menuTextValue
    stz.b $0F
    jsr.w QueueMenuNumber
    lda.b #$0E
    sta.b menuTextColumn
    lda.b $6A
    sta.b menuTextLine
    lda.b #$01
    sta.b menuTextWidth
    ldy.w #$01F6
    sty.b menuTextValue
    jsr.w QueueMenuText
    lda.b $6A
    clc
    adc.b #$04
    sta.b $6A
    lda.b #$FD
    sta.b heroTextBank
    rep #$20
    lda.b $47
    and.w #$00FF
    asl a
    asl a
    asl a
    adc.w #$1480
    sta.b menuWorkPtr
    stz.b menuTextBase
    lda.w #$0008
    sta.b menuTextColumn
    jsr.w RenderMenuField
    sep #$20
    lda.b #$FD
    sta.b heroTextBank
    rep #$20
    lda.b $45
    and.w #$00FF
    asl a
    sta.b $38
    asl a
    asl a
    clc
    adc.b $38
    adc.w #$1C80
    sta.b menuWorkPtr
    lda.w #$000A
    sta.b menuTextColumn
    lda.w #$0200
    sta.b menuTextBase
    jsr.w RenderMenuField
    lda.b $68
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0258
    asl a
    asl a
    asl a
    clc
    adc.w #$2000
    sta.w wMenuTransferB
    lda.w #$0400
    sta.w wHeroTransferLength
    sep #$20
    lda.b $44
    sta.b menuTextColumn
    lda.b $68
    clc
    adc.b #$08
    asl a
    asl a
    asl a
    asl a
    sta.b menuTextBase
    stz.b menuTextValue
    stz.b $0F
    jsr.w QueuePortraitPalette
    lda.b $68
    sta.b menuTextColumn
    lda.b #$00
    sta.b menuTextBase
    stz.b $0B
    lda.b #$16
    sta.b menuTextValue
    lda.b $68
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b #$35
    sta.b $0F
    lda.b $68
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    sta.b $12
    stz.b $13
    jsr.w DrawFixedPortrait
    stz.b menuTextBase
    lda.b $68
    sta.b menuTextColumn
    rep #$20
    lda.b $68
    and.w #$00FF
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$6000
    sta.b menuTextValue
    sep #$20
    ldy.w #$0000
    sty.b menuTileCursor
    lda.b $44
    jsr.w LoadPortraitByType
    plx
    ply
    inx
    inx
    inx
    inx
    jsr.w WaitMenuVBlank
    inc.b $68
    dec.b $69
    beq DrawHeroRosterAt17A
    brl NextHeroRecord
DrawHeroRosterAt17A:
    ldx.w #$0306
    stx.w wHeroPhases
    ldx.w #$0401
    sta.w $3D95
    plp
    rts
DrawHeroRosterEnd:
.ENDS
