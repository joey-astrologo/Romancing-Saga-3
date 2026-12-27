; A=1 accepts the current row. A=2 fades out. On return from
; a member screen the command is checked again before redisplay.
.BANK 5 SLOT 0
.ORG $37DA
.SECTION "DispatchMenuCommand" FORCE
DispatchMenuCommand:
    cmp.b #$02
    bne TestMenuLastRow
MenuExitFade:
    jsr.w WaitMenuVBlank
    ldx.w #$0000
MenuExitDelay:
    inx
    cpx.w #$03E8
    bne MenuExitDelay
    dec.b menuVideoShadow
    bne MenuExitFade
    brl RestoreFieldVBlank
TestMenuLastRow:
    lda.b menuCommand
    cmp.b #$07
    bne TestInventoryRow
    jsr.w OpenSaveMenu
    bra SelectNextCommand
TestInventoryRow:
    lda.b menuCommand
    cmp.b #$03
    bne TestRowFive
    jsr.w RunInventory
    bra SelectNextCommand
TestRowFive:
    lda.b menuCommand
    cmp.b #$05
    bne TestRowFour
    lda.w wMenuRowLock
    beq MenuRowFiveReady
    lda.b #$01
    sta.b menuResult
    jsr.w RequestMenuSound
    bra SelectNextCommand
MenuRowFiveReady:
    brl FadeToBankC2            ; Far branch stays in this bank.
TestRowFour:
    lda.b menuCommand
    cmp.b #$04
    bne TestRowSix
    jsr.w OpenJournal
    bra SelectNextCommand
TestRowSix:
    lda.b menuCommand
    cmp.b #$06
    bne SelectCommandMember
    jsr.w OpenMenuOptions
    bra SelectNextCommand
SelectCommandMember:
    jsr.w ChooseMenuMember
    cmp.b #$02
    beq SelectNextCommand
    lda.b menuCommand
    bne TestMemberRowOne
    jsr.w OpenEquipment
    bra TestInventoryRow
TestMemberRowOne:
    lda.b menuCommand
    cmp.b #$01
    bne OpenMemberRowTwo
    jsr.w OpenTechniqueMenu
    bra TestInventoryRow
OpenMemberRowTwo:
    jsr.w OpenSpellMenu
    bra TestInventoryRow
DispatchMenuCommandEnd:
.ENDS

; Result word 0 idle, 1 up, 2 down. NMI advances tick bytes.
; Down is processed after up when both bits are asserted.
.BANK 5 SLOT 0
.ORG $38D5
.SECTION "ReadMenuVertical" FORCE
ReadMenuVertical:
    php
    sep #$20
    lda.b #$00
    sta.b menuResult
    sta.b menuResult+1
    lda.b menuPadHeld+1
    and.b #$0C
    bne MenuTryUp
    stz.w wMenuTimerA
    stz.w wMenuTimerA+$1
    bra MenuVerticalDone
MenuTryUp:
    and.b #$08
    beq MenuTryDown
    lda.w wMenuTimerA
    cmp.b #$01
    bne MenuLatchUp
    lda.w wMenuTimerA+$1
    cmp.w wMenuRepeatDelay
    bcc MenuTryDown
    lda.w wMenuRepeatReload
    sta.w wMenuTimerA+$1
    bra MenuEmitUp
MenuLatchUp:
    lda.b #$01
    sta.w wMenuTimerA
MenuEmitUp:
    lda.b #$10
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.b #$01
    sta.b menuResult
MenuTryDown:
    lda.b menuPadHeld+1
    and.b #$04
    beq MenuVerticalDone
    lda.w wMenuTimerA
    cmp.b #$02
    bne MenuLatchDown
    lda.w wMenuTimerA+$1
    cmp.w wMenuRepeatDelay
    bcc MenuVerticalDone
    lda.w wMenuRepeatReload
    sta.w wMenuTimerA+$1
    bra MenuEmitDown
MenuLatchDown:
    lda.b #$02
    sta.w wMenuTimerA
MenuEmitDown:
    lda.b #$10
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.b #$02
    sta.b menuResult
MenuVerticalDone:
    plp
    rts
ReadMenuVerticalEnd:
.ENDS

; Accept A or B alone once until released. Read clock each poll.
; Start+Select+L+R resets. Select in service zero unwinds all submenus.
.BANK 5 SLOT 0
.ORG $3946
.SECTION "ReadMenuButtons" FORCE
ReadMenuButtons:
    php
    sep #$20
    lda.b #$00
    sta.b menuResult
    sta.b menuResult+1
    lda.b menuPadHeld
    cmp.b #$80
    bne MenuReleaseA
    lda.b menuPadHeld+1
    bne MenuReleaseA
    lda.w wMenuAcceptHeld
    bne MenuTestB
    lda.b #$01
    sta.w wMenuAcceptHeld
    lda.b #$10
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.b #$01
    sta.b menuResult
    bra MenuTestB
MenuReleaseA:
    stz.w wMenuAcceptHeld
MenuTestB:
    lda.b menuPadHeld+1
    cmp.b #$80
    bne MenuReleaseB
    lda.b menuPadHeld
    bne MenuReleaseB
    lda.w wMenuCancelHeld
    bne MenuPollClock
    lda.b #$01
    sta.w wMenuCancelHeld
    lda.b #$02
    sta.b menuResult
    bra MenuPollClock
MenuReleaseB:
    stz.w wMenuCancelHeld
MenuPollClock:
    jsr.w TickMenuPlayClock
    rep #$20
    lda.w #$3030
    and.b menuPadHeld
    cmp.w #$3030
    bne MenuTryQuickExit
RestartFromMenu:
    sep #$20                    ; Force blank before cutting interrupts.
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$F0
    sta.l wSoundCommand
    jsl.l ProcessSoundCommand
    jml.l $00FF00
MenuTryQuickExit:
    sep #$20
    lda.b menuService
    bne MenuButtonsDone
    lda.b menuPadHeld+1
    cmp.b #$20
    bne MenuButtonsDone
MenuQuickFade:
    jsr.w WaitMenuVBlank
    dec.b menuVideoShadow
    bne MenuQuickFade
    ldx.w wMenuCallerStack      ; Discard nested calls and local saves.
    txs
    brl RestoreFieldVBlank
MenuButtonsDone:
    plp
    rts
ReadMenuButtonsEnd:
.ENDS

; Return 1 for L or Left, 2 for R or Right. Reject a combination
; spanning both pad bytes and reject both shoulders together.
.BANK 5 SLOT 0
.ORG $39D7
.SECTION "ReadMenuHorizontal" FORCE
ReadMenuHorizontal:
    php
    sep #$20
    lda.b #$00
    sta.b menuResult
    sta.b menuResult+1
    lda.b menuPadHeld
    and.b #$30
    bne CheckBothPadBytes
    lda.b menuPadHeld+1
    and.b #$03
    bne CheckBothPadBytes
    stz.w wMenuTimerB
    stz.w wMenuTimerB+$1
    bra MenuHorizontalDone
CheckBothPadBytes:
    lda.b menuPadHeld
    beq MenuTryLeftKey
    lda.b menuPadHeld+1
    beq MenuTryLeftKey
    bra MenuHorizontalDone
MenuTryLeftKey:
    lda.b menuPadHeld
    and.b #$30
    cmp.b #$30
    beq MenuHorizontalDone
    lda.b menuPadHeld
    cmp.b #$20
    beq MenuRepeatLeft
    lda.b menuPadHeld+1
    cmp.b #$02
    bne MenuTryRightKey
MenuRepeatLeft:
    lda.w wMenuTimerB
    cmp.b #$01
    bne MenuLatchLeft
    lda.w wMenuTimerB+$1
    cmp.w wMenuRepeatDelay
    bcc MenuTryRightKey
    lda.w wMenuRepeatReload
    sta.w wMenuTimerB+$1
    bra MenuEmitLeft
MenuLatchLeft:
    lda.b #$01
    sta.w wMenuTimerB
MenuEmitLeft:
    lda.b #$10
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.b #$01
    sta.b menuResult
MenuTryRightKey:
    lda.b menuPadHeld
    cmp.b #$10
    beq MenuRepeatRight
    lda.b menuPadHeld+1
    cmp.b #$01
    bne MenuHorizontalDone
MenuRepeatRight:
    lda.w wMenuTimerB
    cmp.b #$02
    bne MenuLatchRight
    lda.w wMenuTimerB+$1
    cmp.w wMenuRepeatDelay
    bcc MenuHorizontalDone
    lda.w wMenuRepeatReload
    sta.w wMenuTimerB+$1
    bra MenuEmitRight
MenuLatchRight:
    lda.b #$02
    sta.w wMenuTimerB
MenuEmitRight:
    lda.b #$10
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.b #$02
    sta.b menuResult
MenuHorizontalDone:
    plp
    rts
ReadMenuHorizontalEnd:
.ENDS

; L and R only. R uses a fixed 12 tick threshold and reload of 8.
.BANK 5 SLOT 0
.ORG $3A6E
.SECTION "ReadMenuShoulders" FORCE
ReadMenuShoulders:
    php
    sep #$20
    lda.b #$00
    sta.b menuResult
    sta.b menuResult+1
    lda.b menuPadHeld
    and.b #$30
    bne CheckBothShoulders
ClearMenuShoulders:
    stz.w wMenuTimerC
    stz.w wMenuTimerC+$1
    bra MenuShouldersDone
CheckBothShoulders:
    cmp.b #$30
    beq ClearMenuShoulders
    cmp.b #$20
    bne MenuTryR
    lda.w wMenuTimerC
    cmp.b #$01
    bne MenuLatchL
    lda.w wMenuTimerC+$1
    cmp.w wMenuRepeatDelay
    bcc MenuTryR
    lda.w wMenuRepeatReload
    sta.w wMenuTimerC+$1
    bra MenuEmitL
MenuLatchL:
    lda.b #$01
    sta.w wMenuTimerC
MenuEmitL:
    lda.b #$10
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.b #$01
    sta.b menuResult
MenuTryR:
    lda.b menuPadHeld
    cmp.b #$10
    bne MenuShouldersDone
    lda.w wMenuTimerC
    cmp.b #$02
    bne MenuLatchR
    lda.w wMenuTimerC+$1
    cmp.b #$0C
    bcc MenuShouldersDone
    lda.b #$08
    sta.w wMenuTimerC+$1
    bra MenuEmitR
MenuLatchR:
    lda.b #$02
    sta.w wMenuTimerC
MenuEmitR:
    lda.b #$10
    sta.b menuResult
    jsr.w RequestMenuSound
    lda.b #$02
    sta.b menuResult
MenuShouldersDone:
    plp
    rts
ReadMenuShouldersEnd:
.ENDS

; Build the menu and cursor, then wait for A or B. The hidden-row
; flag controls both the extra drawing request and the cursor limit.
.BANK 5 SLOT 0
.ORG $3AE1
.SECTION "ChooseMenuCommand" FORCE
ChooseMenuCommand:
    php
    sep #$20
    stz.w wMenuRowLock
    lda.b #$01
    sta.w wMenuLayer
    jsr.w RenderCommandLabels
    lda.b #$FF
    sta.b menuVideoShadow+$1A
    jsr.w WaitMenuVBlank
    jsr.w HideMenuSprites
    jsr.w DrawMenuParty
    lda.b #$44
    sta.b menuVideoShadow+$3
    jsr.w QueuePartyPortraits
    jsr.w WaitMenuVBlank
    lda.b #$2F
    jsr.w SelectMenuString
    rep #$20
    lda.w #$1280
    sta.w wMenuTransferB
    lda.w #$0100
    sta.w wMenuTransferB+$2
    stz.b menuResult+$4
    lda.w #$0004
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    lda.b #$12
    sta.b menuResult
    lda.b #$0B
    sta.b menuResult+$2
    ldy.w #$4400
    sty.b menuResult+$4
    lda.b #$04
    sta.b menuResult+$6
    ldy.w #$0250
    sty.b menuResult+$8
    ldy.w #$0000
    sty.b menuResult+$A
    jsr.w QueueMenuText
    lda.w wMenuHideLast
    beq ShowMenuCommands
    lda.b #$12
    sta.b menuResult
    lda.b #$11
    sta.b menuResult+$2
    lda.b #$04
    sta.b menuResult+$6
    ldy.w #$0000
    sty.b menuResult+$8
    jsr.w QueueMenuText
ShowMenuCommands:
    sep #$20
    stz.b menuVideoShadow+$1A
    lda.b #$13
    sta.b menuVideoShadow+$1D
    sta.b menuVideoShadow+$1E
MenuCommandFrame:
    jsr.w WaitMenuVBlank
    lda.b menuVideoShadow
    cmp.b #$0F
    beq MoveMenuCommand
    inc.b menuVideoShadow
    lda.b #$0F
    sec
    sbc.b menuVideoShadow
    asl a
    asl a
    asl a
    asl a
    ora.b #$01
    sta.b menuVideoShadow+$2
    stz.w wMenuTimerA           ; Suppress vertical repeat during the fade.
    stz.w wMenuTimerA+$1
    bra MenuCommandFrame
MoveMenuCommand:
    jsr.w ReadMenuVertical
    lda.b menuResult
    cmp.b #$01
    bne CommandTryDown
    dec.b menuCommand
    lda.b menuCommand
    cmp.b #$FF
    bne CommandTryDown
    lda.b #$07
    sec
    sbc.w wMenuHideLast
    sta.b menuCommand
CommandTryDown:
    lda.b menuResult
    cmp.b #$02
    bne PositionCommandCursor
    inc.b menuCommand
    lda.b menuCommand
    clc
    adc.w wMenuHideLast
    cmp.b #$08
    bne PositionCommandCursor
    lda.b #$00
    sta.b menuCommand
PositionCommandCursor:
    ldy.w #$1880
    sty.b menuResult
    lda.b menuCommand
    jsr.w PositionMenuCursor
    jsr.w DrawMenuParty
    jsr.w StepPortraitAnimation
    jsr.w ReadMenuButtons
    lda.b menuResult
    bne ClearCommandQueues
    brl MenuCommandFrame
ClearCommandQueues:
    pha
    lda.b #$FF
    sta.w wMenuTransferB
    sta.w wMenuTransferA
    sta.w wMenuTiles
    sta.w wMenuColors
    lda.b #$E0
    sta.w wMenuOam+$1
    jsr.w WaitMenuVBlank
    pla
    plp
    rts
ChooseMenuCommandEnd:
.ENDS

; Clamp and redraw the selected member on entry. Up or L goes to the
; previous party slot, Down or R to the next. A or B returns in A.
.BANK 5 SLOT 0
.ORG $3BE9
.SECTION "ChooseMenuMember" FORCE
ChooseMenuMember:
    php
    sep #$20
    lda.b #$02
    sta.w wMenuLayer
    jsr.w WaitMenuVBlank
    lda.b menuMember
    cmp.l wPartyCountLong
    bcc LoadMenuMember
    stz.b menuMember
LoadMenuMember:
    lda.b #$FF
    sta.b menuVideoShadow+$1A
    lda.b menuMember
    sta.b menuResult
    jsr.w LoadMemberPanel
    lda.b #$48
    sta.b menuVideoShadow+$3
    lda.b menuVideoShadow
    cmp.b #$0F
    beq ShowMenuMember
    jsr.w WaitMenuVBlank
    jsr.w DrawMenuParty
    jsr.w QueuePartyPortraits
ShowMenuMember:
    stz.b menuVideoShadow+$1A
    lda.b #$13
    sta.b menuVideoShadow+$1D
    sta.b menuVideoShadow+$1E
MenuMemberFrame:
    jsr.w WaitMenuVBlank
    lda.b menuVideoShadow
    cmp.b #$0F
    beq MoveMenuMember
    inc.b menuVideoShadow
    lda.b #$0F
    sec
    sbc.b menuVideoShadow
    asl a
    asl a
    asl a
    asl a
    ora.b #$01
    sta.b menuVideoShadow+$2
    bra MenuMemberFrame
MoveMenuMember:
    stz.w wMenuRedraw
    jsr.w ReadMemberDirection
    lda.b menuResult
    cmp.b #$01
    bne MemberTryDown
    dec.b menuMember
    lda.b menuMember
    cmp.b #$FF
    bne MemberMovedUp
    lda.l wPartyCountLong
    dec a
    sta.b menuMember
MemberMovedUp:
    bra RedrawMenuMember
MemberTryDown:
    lda.b menuResult
    cmp.b #$02
    bne UpdateMemberPointer
    inc.b menuMember
    lda.b menuMember
    cmp.l wPartyCountLong
    bne RedrawMenuMember
    lda.b #$00
    sta.b menuMember
RedrawMenuMember:
    inc.w wMenuRedraw           ; Skip the extra update for this frame.
    lda.b menuMember
    sta.b menuResult
    jsr.w LoadMemberPanel
    jsr.w WaitMenuVBlank
UpdateMemberPointer:
    ldy.w #$1803
    sty.b menuResult
    lda.b menuMember
    jsr.w PositionMemberCursor
    jsr.w DrawMenuParty
    lda.w wMenuRedraw
    bne TestMemberButtons
    jsr.w StepPortraitAnimation
TestMemberButtons:
    jsr.w ReadMenuButtons
    lda.b menuResult
    bne ClearMemberQueues
    brl MenuMemberFrame
ClearMemberQueues:
    pha
    jsr.w ResetMemberSprites
    lda.b #$FF
    sta.w wMenuTransferB
    sta.w wMenuTransferA
    sta.w wMenuTiles
    sta.w wMenuColors
    jsr.w WaitMenuVBlank
    jsr.w HideMenuSprites
    pla
    plp
    rts
ChooseMenuMemberEnd:
.ENDS

; A held direction also suppresses shoulder input between repeat ticks.
.BANK 5 SLOT 0
.ORG $3CB6
.SECTION "ReadMemberDirection" FORCE
ReadMemberDirection:
    jsr.w ReadMenuVertical
    lda.b menuResult
    bne MemberDirectionDone
    lda.b menuPadHeld+1
    and.b #$0C
    bne MemberDirectionDone
    jsr.w ReadMenuShoulders
MemberDirectionDone:
    rts
ReadMemberDirectionEnd:
.ENDS

; Unlocked row five. Fade and disable video transfers before the
; existing saved NMI pointer restoration at 8588.
.BANK 5 SLOT 0
.ORG $8543
.SECTION "FadeToBankC2" FORCE
FadeToBankC2:
    lda.b #$33
    sta.b menuVideoShadow+$16
    lda.b #$03
    sta.b menuVideoShadow+$18
    stz.b menuVideoShadow+$19
    lda.b #$FF
    sta.b menuVideoShadow+$1A
FadeBankC2Frame:
    jsr.w WaitMenuVBlank
    lda.b menuVideoShadow+$19
    clc
    adc.b #$08
    sta.b menuVideoShadow+$19
    lda.b menuVideoShadow+$1A
    sec
    sbc.b #$08
    sta.b menuVideoShadow+$1A
    dec.b menuVideoShadow
    bne FadeBankC2Frame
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
FadeToBankC2End:
.ENDS

; Return from the C2 mode by unwinding the menu frame and entering
; the service again with selector zero. Separate from service 08 shop.
.BANK 5 SLOT 0
.ORG $859A
.SECTION "EnterMenuBankC2" FORCE
EnterMenuBankC2:
    lda.b #$E0
    sta.b menuCommand
    lda.b #$08
    sta.l $7EF4A2
    jsl.l BattleServices
    rep #$20
    rep #$10
    pld
    ply
    plx
    pla
    plp
    plb
    php
    sep #$20
    lda.l $7EF4A2
    and.b #$F7
    sta.l $7EF4A2
    lda.b #$00
    sta.l $7E0600
    plp
    jmp.w DispatchMenuService
EnterMenuBankC2End:
.ENDS

; If the CPU command latch is free, send F2 with argument 1 then
; 18 with the requested effect number and parameter 7F.
.BANK 5 SLOT 0
.ORG $F360
.SECTION "RequestMenuSound" FORCE
RequestMenuSound:
    php
    sep #$20
    lda.l wSoundCommand
    bne MenuSoundBusy
    lda.b #$F2
    sta.l wSoundCommand
    lda.b #$01
    sta.l wSoundArgument
    jsl.l ProcessSoundCommand
    lda.b #$18
    sta.l wSoundCommand
    lda.b menuResult
    sta.l wSoundArgument
    lda.b #$7F
    sta.l wSoundArgument+$1
    jsl.l ProcessSoundCommand
MenuSoundBusy:
    plp
    rts
RequestMenuSoundEnd:
.ENDS

; Wait for the latch, clear both arguments and dispatch 80.
.BANK 5 SLOT 0
.ORG $F391
.SECTION "SendMenuCommand80" FORCE
SendMenuCommand80:
    php
    sep #$20
WaitMenuCommand80:
    lda.l wSoundCommand
    bne WaitMenuCommand80
    lda.b #$80
    sta.l wSoundCommand
    lda.b #$00
    sta.l wSoundArgument
    sta.l wSoundArgument+$1
    jsl.l ProcessSoundCommand
    plp
    rts
SendMenuCommand80End:
.ENDS

; Wait for the latch and dispatch F0. No argument writes.
.BANK 5 SLOT 0
.ORG $F3B0
.SECTION "SendMenuCommandF0" FORCE
SendMenuCommandF0:
    php
    sep #$20
WaitMenuCommandF0:
    lda.l wSoundCommand
    bne WaitMenuCommandF0
    lda.b #$F0
    sta.l wSoundCommand
    jsl.l ProcessSoundCommand
    plp
    rts
SendMenuCommandF0End:
.ENDS
