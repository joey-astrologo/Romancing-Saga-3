; Default to the remembered slot + 1. FF wraps to row one.
; Draw the current leader, HP, LP, clock and command label.
.BANK 5 SLOT 0
.ORG $7F10
.SECTION "OpenSaveMenu" FORCE
OpenSaveMenu:
    php
    sep #$20
    lda.b #$07
    sta.w wMenuLayer
    lda.b #$01
    sta.b menuResult
    lda.b #$01
    sta.b menuResult+$4
    jsr.w LoadMenuGraphic
    lda.l sLastSlot
    inc a
    and.b #$03
    bne InitSaveCursor
    lda.b #$01
InitSaveCursor:
    sta.b saveCursor
    jsr.w HideMenuSprites
    lda.b #$03
    sta.b menuResult
    lda.b #$1E
    sta.b menuResult+1
    lda.b #$04
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$3
    jsr.w DrawEarlyMenuBar
    lda.b #$5C
    sta.b menuVideoShadow+$3
    lda.b #$01
    sta.b menuVideoShadow+$1D
    sta.b menuVideoShadow+$1E
    rep #$20
    lda.w #$0100
    sta.b menuVideoShadow+$7
    lda.l $7EF016
    sta.b menuResult+$8
    stz.b menuResult+$4
    lda.w #$5CE6
    sta.b menuResult
    sep #$20
    lda.l $7EF018
    sta.b menuResult+$C
    lda.l $7EF019
    sta.b menuResult+$D
    phx
    jsr.w QueueSmallVitals
    plx
    lda.l $7EF001
    sta.w wSaveActors
    stz.w wSaveAnimation
    ldy.w #$0023
    sty.b menuResult+$A
    jsr.w DrawLivePlayTime
    lda.b #$05
    sta.b menuResult+$2
    lda.b #$06
    sta.b menuResult
    lda.b #$08
    sta.b menuResult+$6
    ldx.w #$00E6
    stx.b menuResult+$8
    jsr.w QueueMenuText
    stz.b menuResult
    lda.b #$00
    sta.b menuResult+$4
    stz.b menuResult+$5
    lda.b #$16
    sta.b menuResult+$8
    lda.b #$24
    sta.b menuResult+$9
    stz.b menuResult+$C
    jsr.w DrawFixedPortrait
    jsr.w WaitMenuVBlank
    stz.b menuResult
    stz.b menuResult+$4
    ldy.w #$6000
    sty.b menuResult+$8
    ldy.w #$0000
    sty.b menuResult+$A
    lda.l $7EF001
    jsr.w LoadPortraitByType
    lda.l $7EF001
    sta.b menuResult
    lda.b #$80
    sta.b menuResult+$4
    ldx.w #$0000
    stx.b menuResult+$8
    jsr.w QueuePortraitPalette
    lda.b #$03
    jsr.w SelectMenuString
    rep #$20
    lda.w #$1C00
    sta.w wMenuTransferB
    lda.w #$02C0
    sta.w wMenuTransferB+$2
    stz.b menuResult+$4
    lda.w #$000B
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    lda.b #$03
    sta.b saveRowsLeft
    stz.b saveRow
OpenSaveMenuEnd:
.ENDS

; Request a checked preview for each of the three slots.
.BANK 5 SLOT 0
.ORG $8001
.SECTION "DrawSaveRows" FORCE
DrawSaveRows:
    jsr.w WaitMenuVBlank
    lda.b saveRow
    sta.b menuResult
    jsr.w DrawSaveSlot
    inc.b saveRow
    dec.b saveRowsLeft
    bne DrawSaveRows
    lda.b #$05
    sta.w $4EE6
DrawSaveRowsEnd:
.ENDS

; Wrap rows one through three. Sprite Y = 48 * cursor + 52.
; Cancel restores the old menu. A checks the selected slot.
.BANK 5 SLOT 0
.ORG $8016
.SECTION "PollSaveMenu" FORCE
PollSaveMenu:
    jsr.w WaitMenuVBlank
    lda.b #$13
    sta.b menuVideoShadow+$1D
    sta.b menuVideoShadow+$1E
    ldy.w #$0000
    sty.b menuResult+$A
    jsr.w DrawLivePlayTime
    lda.b #$07
    sta.w wMenuOam
    lda.b #$50
    sta.w wMenuOam+$2
    lda.b #$3C
    sta.w wMenuOam+$3
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne CheckNextSaveRow
MoveSaveCursorUp:
    inc.w wMenuRedraw
    dec.b saveCursor
    lda.b saveCursor
    cmp.b #$00
    bne SetPreviousSaveRow
    lda.b #$03
    sta.b saveCursor
SetPreviousSaveRow:
    lda.b saveCursor
    sta.b menuResult
    bra UpdateSaveCursor
CheckNextSaveRow:
    lda.b menuResult
    cmp.b #$02
    bne UpdateSaveCursor
    inc.w wMenuRedraw
    inc.b saveCursor
    lda.b saveCursor
    cmp.b #$04
    bne SetNextSaveRow
    lda.b #$01
    sta.b saveCursor
SetNextSaveRow:
    lda.b saveCursor
    sta.b menuResult
UpdateSaveCursor:
    lda.b saveCursor
    asl a
    asl a
    asl a
    asl a
    sta.b saveScratch
    asl a
    clc
    adc.b saveScratch
    adc.b #$34
    sta.w wMenuOam+$1
    jsr.w CycleSaveActors
    jsr.w ReadMenuButtons
    lda.b menuResult
    bne TestSaveButton
    brl PollSaveMenu
TestSaveButton:
    cmp.b #$01
    beq ConfirmSaveSlot
    brl CloseSaveMenu
PollSaveMenuEnd:
.ENDS

; Draw an overwrite question only for a valid preview.
; An empty or damaged slot goes directly to save.
.BANK 5 SLOT 0
.ORG $8092
.SECTION "ConfirmSaveSlot" FORCE
ConfirmSaveSlot:
    jsr.w WaitMenuVBlank
    lda.b saveCursor
    asl a
    sta.b saveScratch
    asl a
    clc
    adc.b saveScratch
    adc.b #$05
    sta.b savePromptRow
    lda.b saveCursor
    dec a
    sta.b menuResult+1
    lda.b #$02
    sta.b menuResult
    jsr.w RunSlotService
    cmp.b #$00
    beq DrawSaveQuestion
    brl CommitSelectedSave
DrawSaveQuestion:
    lda.b #$3D
    jsr.w SelectMenuString
    rep #$20
    lda.w #$1D60
    sta.w wMenuTransferB
    lda.w #$0500
    sta.w wMenuTransferB+$2
    stz.b menuResult+$4
    lda.w #$0014
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b savePromptRow
    sta.b menuResult+$2
    lda.b #$12
    sta.b menuResult
    ldy.w #$5C00
    sty.b menuResult+$4
    lda.b #$0C
    sta.b menuResult+$6
    ldy.w #$0000
    sty.b menuResult+$A
    ldy.w #$03B8
    sty.b menuResult+$8
    jsr.w QueueMenuText
    lda.b #$10
    sta.b menuResult
    lda.b #$02
    sta.b menuResult+$6
    ldx.w #$0000
    stx.b menuResult+$8
    jsr.w QueueMenuText
    inc.b menuResult+$2
    inc.b menuResult+$2
    lda.b #$0E
    sta.b menuResult+$6
    ldx.w #$0000
    stx.b menuResult+$8
    jsr.w QueueMenuText
    lda.b #$0C
    sta.b menuResult
    stz.b menuResult+1
    lda.b #$12
    sta.b menuResult+$2
    lda.b savePromptRow
    sta.b menuResult+$3
    jsr.w DrawLateMenuBar
    stz.b saveChoice
ConfirmSaveSlotEnd:
.ENDS

; Cancel or a nonzero answer leaves SRAM intact.
.BANK 5 SLOT 0
.ORG $8128
.SECTION "PollOverwriteChoice" FORCE
PollOverwriteChoice:
    jsr.w WaitMenuVBlank
    jsr.w CycleSaveActors
    ldy.w #$03E8
    sty.b menuResult+$8
    ldy.w #$5C00
    sty.b menuResult+$4
    lda.b #$13
    sta.b menuResult
    lda.b savePromptRow
    inc a
    inc a
    sta.b menuResult+$2
    jsr.w PollHeroConfirmation
    stz.b saveWritten
    cmp.b #$00
    beq PollOverwriteChoice
    cmp.b #$02
    beq FinishSavePrompt
    lda.b saveChoice
    bne FinishSavePrompt
PollOverwriteChoiceEnd:
.ENDS

; Request sound 6, pass service operation one and remember
; that the menu should display a successful write.
.BANK 5 SLOT 0
.ORG $8153
.SECTION "CommitSelectedSave" FORCE
CommitSelectedSave:
    inc.b saveWritten
    lda.b #$06
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    lda.b saveCursor
    dec a
    sta.b menuResult+1
    lda.b #$01
    sta.b menuResult
    jsr.w RunSlotService
    jsr.w WaitMenuVBlank
    bra FinishSavePrompt
CommitSelectedSaveEnd:
.ENDS

; Erase two menu text spans.
.BANK 5 SLOT 0
.ORG $8170
.SECTION "ClearSavePrompt" FORCE
ClearSavePrompt:
    lda.b savePromptRow
    sta.b menuResult+$2
    lda.b #$0F
    sta.b menuResult
    ldy.w #$5C00
    sty.b menuResult+$4
    lda.b #$0F
    sta.b menuResult+$6
    ldy.w #$0000
    sty.b menuResult+$A
    ldx.w #$0000
    stx.b menuResult+$8
    jsr.w QueueMenuText
    inc.b menuResult+$2
    inc.b menuResult+$2
    lda.b #$0F
    sta.b menuResult+$6
    jsr.w QueueMenuText
    jsr.w WaitMenuVBlank
    rts
ClearSavePromptEnd:
.ENDS

; Redraw the chosen row. A committed write replaces the prompt
; with a notice, otherwise return to slot navigation.
.BANK 5 SLOT 0
.ORG $819D
.SECTION "FinishSavePrompt" FORCE
FinishSavePrompt:
    jsr.w ClearSavePrompt
    jsr.w HideLateMenuSprites
    lda.b saveWritten
    bne ShowSavedRow
    brl RedrawCancelledSave
ShowSavedRow:
    lda.b savePromptRow
    pha
    lda.b saveCursor
    dec a
    sta.b menuResult
    jsr.w DrawSaveSlot
    jsr.w WaitMenuVBlank
    pla
    sta.b savePromptRow
    jsr.w ClearSavePrompt
    lda.b #$45
    jsr.w SelectMenuString
    rep #$20
    lda.w #$1D60
    sta.w wMenuTransferB
    lda.w #$0240
    sta.w wMenuTransferB+$2
    stz.b menuResult+$4
    lda.w #$0009
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    lda.b savePromptRow
    inc a
    sta.b menuResult+$2
    lda.b #$13
    sta.b menuResult
    ldy.w #$5C00
    sty.b menuResult+$4
    lda.b #$09
    sta.b menuResult+$6
    ldy.w #$0000
    sty.b menuResult+$A
    ldy.w #$03AC
    sty.b menuResult+$8
    jsr.w QueueMenuHighlight
    lda.b #$7E
    sta.b menuResult
    lda.b menuResult+$2
    asl a
    asl a
    asl a
    sta.b menuResult+1
    lda.b #$00
    jsr.w PositionMenuCursor
    lda.b #$09
    sta.b menuResult
    stz.b menuResult+1
    lda.b #$13
    sta.b menuResult+$2
    lda.b savePromptRow
    inc a
    sta.b menuResult+$3
    jsr.w DrawLateMenuBar
FinishSavePromptEnd:
.ENDS

; Wait for a button before dismissing the confirmation.
.BANK 5 SLOT 0
.ORG $821E
.SECTION "WaitSaveNotice" FORCE
WaitSaveNotice:
    jsr.w WaitMenuVBlank
    jsr.w CycleSaveActors
    jsr.w ReadMenuButtons
    lda.b menuResult
    beq WaitSaveNotice
    jsr.w ClearSavePrompt
    jsr.w HideLateMenuSprites
    jsr.w WaitMenuVBlank
    bra CloseSaveMenu
WaitSaveNoticeEnd:
.ENDS

; Restore the original slot display without leaving this menu.
.BANK 5 SLOT 0
.ORG $8236
.SECTION "RedrawCancelledSave" FORCE
RedrawCancelledSave:
    lda.b saveCursor
    dec a
    sta.b menuResult
    jsr.w DrawSaveSlot
    brl PollSaveMenu
RedrawCancelledSaveEnd:
.ENDS

; Restore the six party sprite entries in descending order.
; Invalidate stale transfers and restore status.
.BANK 5 SLOT 0
.ORG $8241
.SECTION "CloseSaveMenu" FORCE
CloseSaveMenu:
    lda.b #$01
    sta.b menuVideoShadow+$1D
    sta.b menuVideoShadow+$1E
    jsr.w WaitMenuVBlank
    rep #$20
    lda.w #$0000
    sta.b menuVideoShadow+$7
    lda.w #$00A0
    sta.b menuResult+$8
    sep #$20
    lda.b #$06
    sta.b $68
    lda.b #$80
    sta.b menuResult+$4
    ldx.w #$0280
RestoreSaveActor:
    phx
    lda.l $7EF001,x
    sta.b menuResult
    jsr.w QueuePortraitPalette
    plx
    rep #$20
    txa
    sec
    sbc.w #$0080
    tax
    lda.b menuResult+$8
    sec
    sbc.w #$0020
    sta.b menuResult+$8
    sep #$20
    dec.b $68
    bne RestoreSaveActor
    lda.b #$60
    sta.w $3DDF
    jsr.w WaitMenuVBlank
    lda.b #$FF
    sta.w wMenuTransferB
    sta.w wMenuTransferC
    sta.w wMenuTransferA
    sta.w wMenuTiles
    sta.w wMenuColors
    plp
    rts
CloseSaveMenuEnd:
.ENDS

; Two digits per field. Blink the separator according to the
; unsaved frame counter at F30D.
.BANK 5 SLOT 0
.ORG $829F
.SECTION "DrawLivePlayTime" FORCE
DrawLivePlayTime:
    sep #$20
    lda.b #$1A
    sta.b menuResult
    lda.b #$05
    sta.b menuResult+$2
    ldy.w #$5C00
    sty.b menuResult+$4
    lda.b #$02
    sta.b menuResult+$6
    lda.w wPlayMinutes
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.b #$17
    sta.b menuResult
    lda.b #$05
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    lda.w wPlayHours
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.b #$19
    sta.b menuResult
    lda.b #$05
    sta.b menuResult+$2
    lda.b #$01
    sta.b menuResult+$6
    lda.b #$2A
    sta.b menuResult+$8
    lda.w wPlayFrames
    cmp.b #$1E
    bcc DrawClockSeparator
    stz.b menuResult+$8
DrawClockSeparator:
    stz.b menuResult+$9
    jsr.w QueueMenuText
    rts
DrawLivePlayTimeEnd:
.ENDS
