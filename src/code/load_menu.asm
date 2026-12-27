; Inspect slots 2,1,0 until one passes. Return availability in
; 7E0600, then clear the reserve area.
.BANK 5 SLOT 0
.ORG $82F1
.SECTION "CheckAnySave" FORCE
CheckAnySave:
    php
    sep #$20
    lda.b #$03
    sta.b saveChoice
CheckNextSave:
    lda.b saveChoice
    dec a
    sta.b menuResult+1
    lda.b #$02
    sta.b menuResult
    jsr.w RunSlotService
    cmp.b #$00
    beq FoundSave
    dec.b saveChoice
    bne CheckNextSave
    lda.b #$00
    bra ReturnSaveAvailability
FoundSave:
    lda.b #$01
ReturnSaveAvailability:
    sta.l wRosterService
    jsr.w ClearReserveRoster
    plp
    rts
CheckAnySaveEnd:
.ENDS

; Repeat the descending check before entering the load menu.
.BANK 5 SLOT 0
.ORG $831B
.SECTION "EnsureLoadPossible" FORCE
EnsureLoadPossible:
    sep #$20
    lda.b #$03
    sta.b saveChoice
TestNextLoadSlot:
    jsr.w WaitMenuVBlank
    lda.b saveChoice
    dec a
    sta.b menuResult+1
    lda.b #$02
    sta.b menuResult
    jsr.w RunSlotService
    cmp.b #$00
    beq ReturnValidLoad
    dec.b saveChoice
    bne TestNextLoadSlot
EnsureLoadPossibleEnd:
.ENDS

; Static fallback if all slots fail. Disable rendering and DMA,
; then fall through RestoreMenuNmiOne.
.BANK 5 SLOT 0
.ORG $8338
.SECTION "AbortEmptyLoad" FORCE
AbortEmptyLoad:
    jsr.w WaitMenuVBlank
    lda.b #$80
    sta.l INIDISP
    sta.w wMenuBrightness
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$00
    sta.w wMenuHdmaMask
    sta.w wMenuDmaMask
    sta.l MDMAEN
    sta.l HDMAEN
AbortEmptyLoadEnd:
.ENDS

; Unwind the menu service and enter the reset sequence.
.BANK 5 SLOT 0
.ORG $836C
.SECTION "ResetAfterEmptyLoad" FORCE
ResetAfterEmptyLoad:
    ldx.w wMenuCallerStack
    txs
    lda.b #$05
    sta.b menuService
    rep #$20
    pld
    ply
    plx
    pla
    plp
    plb
    brl RestartFromMenu
ResetAfterEmptyLoadEnd:
.ENDS

; A valid preview allows the load menu to open.
.BANK 5 SLOT 0
.ORG $8382
.SECTION "ReturnValidLoad" FORCE
ReturnValidLoad:
    rts
ReturnValidLoadEnd:
.ENDS

; Restore the most recent cursor and set up the load screen.
; Initialize three checked previews.
.BANK 5 SLOT 0
.ORG $8383
.SECTION "OpenLoadMenu" FORCE
OpenLoadMenu:
    php
    sep #$20
    lda.b #$00
    sta.b menuVideoShadow+$1D
    sta.b menuVideoShadow+$1E
    jsr.w WaitMenuVBlank
    jsr.w EnsureLoadPossible
    lda.b #$07
    sta.w wMenuLayer
    lda.l sLastSlot
    inc a
    and.b #$03
    bne SetInitialLoadCursor
    lda.b #$01
SetInitialLoadCursor:
    sta.b saveCursor
    jsr.w HideMenuSprites
    lda.b #$5C
    sta.b menuVideoShadow+$3
    rep #$20
    lda.w #$0100
    sta.b menuVideoShadow+$7
    sep #$20
    lda.b #$FF
    sta.w wSaveActors
    stz.w wSaveAnimation
    lda.b #$05
    sta.b menuResult+$2
    lda.b #$00
    sta.b menuResult
    ldy.w #$5C00
    sty.b menuResult+$4
    lda.b #$20
    sta.b menuResult+$6
    ldy.w #$0000
    sty.b menuResult+$A
    ldy.w #$0000
    sty.b menuResult+$8
    jsr.w QueueMenuText
    lda.b #$07
    sta.b menuResult+$2
    lda.b #$00
    sta.b menuResult
    lda.b #$20
    sta.b menuResult+$6
    ldy.w #$0000
    sty.b menuResult+$8
    jsr.w QueueMenuText
    lda.b #$02
    sta.b menuResult+$2
    lda.b #$04
    sta.b menuResult
    lda.b #$03
    sta.b menuResult+$6
    ldy.w #$0000
    sty.b menuResult+$8
    jsr.w QueueMenuText
    lda.b #$04
    sta.b menuResult+$2
    lda.b #$04
    sta.b menuResult
    lda.b #$03
    sta.b menuResult+$6
    ldy.w #$03A0
    sty.b menuResult+$8
    jsr.w QueueMenuText
    lda.b #$03
    sta.b menuResult
    stz.b menuResult+1
    lda.b #$04
    sta.b menuResult+$2
    lda.b #$04
    sta.b menuResult+$3
    jsr.w DrawLateMenuBar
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
OpenLoadMenuEnd:
.ENDS

; Draw one row per frame and enable the menu layers.
.BANK 5 SLOT 0
.ORG $844C
.SECTION "DrawLoadRows" FORCE
DrawLoadRows:
    jsr.w WaitMenuVBlank
    lda.b saveRow
    sta.b menuResult
    jsr.w DrawSaveSlot
    inc.b saveRow
    dec.b saveRowsLeft
    bne DrawLoadRows
    lda.b #$05
    sta.w $4EE6
    lda.b #$13
    sta.b menuVideoShadow+$1D
    sta.b menuVideoShadow+$1E
DrawLoadRowsEnd:
.ENDS

; Fade to brightness 15. Wrap the three rows. Confirm repeats
; the preview check before the actual load.
.BANK 5 SLOT 0
.ORG $8467
.SECTION "PollLoadMenu" FORCE
PollLoadMenu:
    jsr.w WaitMenuVBlank
    lda.b menuVideoShadow
    cmp.b #$0F
    beq DrawLoadCursor
    inc.b menuVideoShadow
DrawLoadCursor:
    lda.b #$02
    sta.w $2200
    lda.b #$50
    sta.w wMenuOam+$2
    lda.b #$3C
    sta.w wMenuOam+$3
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne CheckNextLoadRow
    inc.w wMenuRedraw
    dec.b saveCursor
    lda.b saveCursor
    cmp.b #$00
    bne SetPreviousLoadRow
    lda.b #$03
    sta.b saveCursor
SetPreviousLoadRow:
    lda.b saveCursor
    sta.b menuResult
    bra UpdateLoadCursor
CheckNextLoadRow:
    lda.b menuResult
    cmp.b #$02
    bne UpdateLoadCursor
    inc.w wMenuRedraw
    inc.b saveCursor
    lda.b saveCursor
    cmp.b #$04
    bne SetNextLoadRow
    lda.b #$01
    sta.b saveCursor
SetNextLoadRow:
    lda.b saveCursor
    sta.b menuResult
UpdateLoadCursor:
    lda.b #$07
    sta.w wMenuOam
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
    bne TestLoadButton
    brl PollLoadMenu
TestLoadButton:
    cmp.b #$01
    bne CancelSelectedLoad
PollLoadMenuEnd:
.ENDS

; On rejection play sound one and go back to the selection loop.
.BANK 5 SLOT 0
.ORG $84DF
.SECTION "CheckSelectedLoad" FORCE
CheckSelectedLoad:
    jsr.w WaitMenuVBlank
    lda.b saveCursor
    dec a
    sta.b menuResult+1
    lda.b #$02
    sta.b menuResult
    jsr.w RunSlotService
    cmp.b #$00
    beq CommitSelectedLoad
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    brl PollLoadMenu
CheckSelectedLoadEnd:
.ENDS

; Request service operation zero and return 0 in the mailbox.
.BANK 5 SLOT 0
.ORG $84FF
.SECTION "CommitSelectedLoad" FORCE
CommitSelectedLoad:
    lda.b #$06
    sta.b menuResult
    jsr.w RequestMenuSound
    jsr.w WaitMenuVBlank
    lda.b saveCursor
    dec a
    sta.b menuResult+1
    lda.b #$00
    sta.b menuResult
    jsr.w RunSlotService
    jsr.w WaitMenuVBlank
    stz.b menuService
    bra CloseLoadMenu
CommitSelectedLoadEnd:
.ENDS

; Return 1 to the caller on cancellation.
.BANK 5 SLOT 0
.ORG $851C
.SECTION "CancelSelectedLoad" FORCE
CancelSelectedLoad:
    lda.b #$01
    sta.b menuService
CancelSelectedLoadEnd:
.ENDS

; Fade to black and invalidate pending menu transfers.
.BANK 5 SLOT 0
.ORG $8520
.SECTION "CloseLoadMenu" FORCE
CloseLoadMenu:
    jsr.w WaitMenuVBlank
    ldx.w #$0000
WaitLoadFade:
    inx
    cpx.w #$03E8
    bne WaitLoadFade
    dec.b menuVideoShadow
    bne CloseLoadMenu
    lda.b #$FF
    sta.w wMenuTransferB
    sta.w wMenuTransferC
    sta.w wMenuTransferA
    sta.w wMenuTiles
    sta.w wMenuColors
    plp
    rts
CloseLoadMenuEnd:
.ENDS
