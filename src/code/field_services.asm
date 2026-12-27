; 17/5F. Retire then build a window mask in FF.
.BANK 0 SLOT 0
.ORG $BAA0
.SECTION "RunWindowMaskEffect" FORCE
RunWindowMaskEffect:
    ply
    jsr.w RemoveActionAtY
    jsl.l ExpandFieldWindow
    rts
RunWindowMaskEffectEnd:
.ENDS

; 17/5E. Fade down before the fixed color ramp.
.BANK 0 SLOT 0
.ORG $BAA9
.SECTION "RunFixedColorEffect" FORCE
RunFixedColorEffect:
    ply
    jsr.w RemoveActionAtY
    jsl.l StartFieldDescent
    rts
RunFixedColorEffectEnd:
.ENDS

; 17/63. Reset both opening selectors and abandon this stack.
.BANK 0 SLOT 0
.ORG $BAB2
.SECTION "RestartFromField" FORCE
RestartFromField:
    stz.w wAlternateOpening
    jsl.l WaitForVBlank
    stz.w wOpeningAdvance
    jml.l RestartFromOpening
RestartFromFieldEnd:
.ENDS

; 17/5D. Retire then vary the Mode 7 matrix in FF.
.BANK 0 SLOT 0
.ORG $BAC0
.SECTION "RunModeSevenZoom" FORCE
RunModeSevenZoom:
    ply
    jsr.w RemoveActionAtY
    jsl.l RunFieldZoom
    rts
RunModeSevenZoomEnd:
.ENDS

; 17/12. Reject busy actors with effect 1. Otherwise save
; field state, choose a backdrop by floor and enter service 0.
.BANK 0 SLOT 0
.ORG $BC54
.SECTION "EnterFieldMenu" FORCE
EnterFieldMenu:
    ply
    jsr.w RemoveActionAtY
    jsr.w CheckActorMenuBusy
    bcs EnterFieldMenuAt4A
    jsr.w SaveActorSnapshot
    lda.b #$FF
    jsr.w SendFieldLevel
    lda.w wObjectFloorFlags
    rep #$20
    and.w #$0001
    tax
    sep #$20
    lda.w wFieldBackdrop,x
    sta.w wBattleBackdrop
    lda.b #$00
    sta.w wMenuService
    lda.b #$00
    sta.w $0601
    jsr.w FadeOutMosaic
    jsr.w InitializeDisplayAndQueues
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w InitializeDisplayAndQueues
    jsr.w ResumeMenuField
    rts
EnterFieldMenuAt4A:
    lda.b #$01
    jsr.w SendFieldCue
    rts
EnterFieldMenuEnd:
.ENDS

; 17/13. Service 1 can restart with the opening flag set.
; On zero call service 4 before restoring the field.
.BANK 0 SLOT 0
.ORG $BCA4
.SECTION "EnterMenuOne" FORCE
EnterMenuOne:
    ply
    jsr.w RemoveActionAtY
    jsr.w SaveActorSnapshot
    lda.b #$01
    sta.l $7E0600
    jsr.w InitializeDisplayAndQueues
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w InitializeDisplayAndQueues
    lda.w wMenuService
    bne EnterMenuOneAt44
    lda.b #$04
    sta.l $7E0600
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w RebuildFieldAfterMode
    rts
EnterMenuOneAt44:
    lda.b #$01
    sta.w wOpeningAdvance
    jml.l RestartFromOpening
EnterMenuOneLoop4D:
    rts
EnterMenuOneEnd:
.ENDS

; If the saved ID differs, wait for the port, issue command 10
; and cache the new ID. Map 01B6 skips the final command 80.
.BANK 0 SLOT 0
.ORG $BCF2
.SECTION "RestoreFieldSound" FORCE
RestoreFieldSound:
    lda.w wSavedSoundID
    cmp.w wActiveSoundID
    beq EnterMenuOneLoop4D
    jsr.w WaitFieldSoundPort
RestoreFieldSoundLoop0B:
    lda.w wSoundCommand
    bne RestoreFieldSoundLoop0B
    lda.b #$10
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundParam10
    lda.w wSavedSoundID
    sta.w wSoundArgument
    sta.w wActiveSoundID
    lda.b dpAlternateVramClear
    bne RestoreFieldSoundAt2D
    jsl.l SubmitSoundCommand
    bra RestoreFieldSoundAt31
RestoreFieldSoundAt2D:
    jsl.l SubmitEventMailbox
RestoreFieldSoundAt31:
    rep #$20
    lda.w wFieldMap
    cmp.w #$01B6
    beq RestoreFieldSoundAt60
    sep #$20
RestoreFieldSoundLoop3D:
    lda.w wSoundCommand
    bne RestoreFieldSoundLoop3D
    lda.b #$80
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundArgument
    lda.b #$FF
    sta.w $1C02
    lda.b dpAlternateVramClear
    bne RestoreFieldSoundAt5B
    jsl.l SubmitSoundCommand
    bra RestoreFieldSoundAt5F
RestoreFieldSoundAt5B:
    jsl.l SubmitEventMailbox
RestoreFieldSoundAt5F:
    rts
RestoreFieldSoundAt60:
    sep #$20
    rts
RestoreFieldSoundEnd:
.ENDS

; Submit 80/10/00 through the selected FF service. Wait
; for APUIO3 to read zero before returning.
.BANK 0 SLOT 0
.ORG $BD55
.SECTION "WaitFieldSoundPort" FORCE
WaitFieldSoundPort:
    lda.w wSoundCommand
    bne WaitFieldSoundPort
    lda.b #$80
    sta.w wSoundCommand
    lda.b #$10
    sta.w wSoundArgument
    lda.b #$00
    sta.w $1C02
    lda.b dpAlternateVramClear
    bne WaitFieldSoundPortAt23
    jsl.l SubmitSoundCommand
WaitFieldSoundPortLoop1C:
    lda.l APUIO3
    bne WaitFieldSoundPortLoop1C
    rts
WaitFieldSoundPortAt23:
    jsl.l SubmitEventMailbox
WaitFieldSoundPortLoop27:
    lda.l APUIO3
    bne WaitFieldSoundPortLoop27
    rts
WaitFieldSoundPortEnd:
.ENDS

; 17/14 invokes service 5 and rebuilds field state.
.BANK 0 SLOT 0
.ORG $BD83
.SECTION "EnterMenuFive" FORCE
EnterMenuFive:
    ply
    jsr.w RemoveActionAtY
    jsr.w SaveActorSnapshot
    lda.b #$05
    sta.l $7E0600
    jsr.w InitializeDisplayAndQueues
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w InitializeDisplayAndQueues
    jsr.w RebuildFieldAfterMode
    rts
EnterMenuFiveEnd:
.ENDS

; Alternate fall-in sets the skip byte before the shared
; restore body. No confirmed caller.
.BANK 0 SLOT 0
.ORG $BDAB
.SECTION "RebuildWithoutFadeIn" FORCE
RebuildWithoutFadeIn:
    lda.b #$01
    sta.w wSkipFadeIn
    bra RebuildFieldBody
RebuildWithoutFadeInEnd:
.ENDS
