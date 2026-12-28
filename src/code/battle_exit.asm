; Stop DMA and release audio mode. Continue through vector restore.
.BANK 62 SLOT 0
.ORG $EE58
.SECTION "LeaveBattleBank" FORCE
LeaveBattleBank:
    jsl.l BlankBattleDisplay
    stz.w wBattlePaceChanged
    lda.b #$00
    sta.b feAudioMode
    jsl.l SetBattleAudioMode
LeaveBattleBankEnd:
.ENDS

; Restore caller direct page and data bank. Load saved SP through
; the long WRAM mirror, discarding any intervening return addresses.
.BANK 62 SLOT 0
.ORG $EE7F
.SECTION "RestoreBattleCaller" FORCE
RestoreBattleCaller:
    ldx.w wFeSavedD
    phx
    pld
    lda.w wFeSavedDB
    pha
    plb
    rep #$20
    lda.l wBattleSavedSP
    tcs
    sep #$20
    rtl
RestoreBattleCallerEnd:
.ENDS

; Disable both transfer types, blank display and turn NMI off.
.BANK 62 SLOT 0
.ORG $EE93
.SECTION "BlankBattleDisplay" FORCE
BlankBattleDisplay:
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l NMITIMEN
    rtl
BlankBattleDisplayEnd:
.ENDS

; Hold reset inhibition during port requests. Bit 08 suppresses
; the ID change. Compare F4A4 with port three before submitting.
.BANK 62 SLOT 0
.ORG $EEAA
.SECTION "RequestBattleAudio" FORCE
RequestBattleAudio:
    lda.b feVideoFlags
    ora.b #$40
    sta.b feVideoFlags
    lda.w wBattleRequest
    bit.b #$08
    bne RequestBattleAudioAt18
    lda.b #$01
    sta.b feAudioMode
    jsl.l SetBattleAudioMode
    jsr.w WaitBattleAudioPort
RequestBattleAudioAt18:
    lda.b #$80
    sta.w wSoundCommand
    stz.w wSoundArgument
    lda.b #$FF
    sta.w $1C02
    jsl.l ProcessSoundCommand
    lda.w $F4A4
    cmp.l APUIO3
    beq RequestBattleAudioAt4B
    lda.w wBattleRequest
    bit.b #$08
    bne RequestBattleAudioAt4B
    jsr.w WaitBattleAudioPort
    lda.b #$14
    sta.w wSoundCommand
    lda.w $F4A4
    sta.w wSoundArgument
    jsl.l ProcessSoundCommand
RequestBattleAudioAt4B:
    lda.b feVideoFlags
    and.b #$BF
    sta.b feVideoFlags
    rtl
RequestBattleAudioEnd:
.ENDS

; Compare the saved ID with port three. Request 10 only on change.
.BANK 62 SLOT 0
.ORG $EEFC
.SECTION "RestoreBattleAudio" FORCE
RestoreBattleAudio:
    lda.b feVideoFlags
    ora.b #$40
    sta.b feVideoFlags
    lda.b feAudioId
    cmp.l APUIO3
    beq RestoreBattleAudioAt1F
    jsr.w WaitBattleAudioPort
    lda.b #$10
    sta.w wSoundCommand
    lda.b feAudioId
    sta.w wSoundArgument
    jsl.l ProcessSoundCommand
RestoreBattleAudioAt1F:
    lda.b feVideoFlags
    and.b #$BF
    sta.b feVideoFlags
    rtl
RestoreBattleAudioEnd:
.ENDS

; Skip busy mailbox. Otherwise submit 18 with the effect byte
; and parameter 7F before re-enabling the reset check.
.BANK 62 SLOT 0
.ORG $EF22
.SECTION "TryBattleSound" FORCE
TryBattleSound:
    lda.b feVideoFlags
    ora.b #$40
    sta.b feVideoFlags
    lda.w wSoundCommand
    bne TryBattleSoundAt1E
    lda.b #$18
    sta.w wSoundCommand
    lda.b battleSound
    sta.w wSoundArgument
    lda.b #$7F
    sta.w $1C02
    jsl.l ProcessSoundCommand
TryBattleSoundAt1E:
    lda.b feVideoFlags
    and.b #$BF
    sta.b feVideoFlags
    rtl
TryBattleSoundEnd:
.ENDS

; Wait until the mailbox clears and issue command 70 with 41.
.BANK 62 SLOT 0
.ORG $EF47
.SECTION "SetBattleAudioMode" FORCE
SetBattleAudioMode:
    jsr.w WaitBattleAudioPort
    lda.b #$70
    sta.w wSoundCommand
    lda.b feAudioMode
    sta.w wSoundArgument
    jsl.l ProcessSoundCommand
    rtl
SetBattleAudioModeEnd:
.ENDS

; Poll the command byte until accepted.
.BANK 62 SLOT 0
.ORG $EF59
.SECTION "WaitBattleAudioPort" FORCE
WaitBattleAudioPort:
    lda.w wSoundCommand
    bne WaitBattleAudioPort
    rts
WaitBattleAudioPortEnd:
.ENDS
