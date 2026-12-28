; Fall through from the short installer. Suppress demo interruption
; and fade before restoring the saved context.
.BANK 62 SLOT 0
.ORG $A023
.SECTION "FadeAndLeaveFeService" FORCE
FadeAndLeaveFeService:
    lda.b $22
    ora.b #$04
    sta.b $22
    jsl.l FadeBattleOut
    jml.l LeaveBattleBank
FadeAndLeaveFeServiceEnd:
.ENDS

; Called with A8. Reset D and DBR, transfer objects and colors,
; service both kinds of queued text transfer and catch the reset chord.
.BANK 62 SLOT 0
.ORG $A0C9
.SECTION "ServiceBattleVBlank" FORCE
ServiceBattleVBlank:
    sep #$20
    jsr.w CommitBattleScroll
    jsr.w UploadBattleObjects
    jsr.w UploadBattlePalette
    jsr.w UploadBattleTextPart
    jsr.w UploadBattleTextRow
    jsr.w CommitBattleChannels
    jsr.w SampleBattlePads
    jsr.w ResetFromBattle
    rts
ServiceBattleVBlankEnd:
.ENDS

; DMA 0220 bytes from 7E:CC00 to OAM address zero.
.BANK 62 SLOT 0
.ORG $A0E4
.SECTION "UploadBattleObjects" FORCE
UploadBattleObjects:
    lda.b #$00
    sta.l MDMAEN
    sta.l OAMADDL
    sta.l OAMADDH
    sta.l DMAP0
    lda.b #$04
    sta.l BBAD0
    lda.b #$7E
    sta.l A1B0
    rep #$20
    lda.w #$CC00
    sta.l A1TL0
    lda.w #$0220
    sta.l DASL0
    sep #$20
    lda.b #$01
    sta.l MDMAEN
    lda.b #$00
    sta.l MDMAEN
    rts
UploadBattleObjectsEnd:
.ENDS

; Include color zero through fifteen only when bit 08 is set.
; Otherwise start at color 16 with CA20, then consume the request.
.BANK 62 SLOT 0
.ORG $A121
.SECTION "UploadBattlePalette" FORCE
UploadBattlePalette:
    lda.b #$00
    sta.l MDMAEN
    sta.l DMAP0
    lda.b #$22
    sta.l BBAD0
    lda.b #$7E
    sta.l A1B0
    lda.b battleFlags
    bit.b #$08
    beq UploadBattlePaletteAt36
    lda.b #$00
    sta.l CGADD
    rep #$20
    lda.w #$CA00
    sta.l A1TL0
    lda.w #$0200
    sta.l DASL0
    sep #$20
    bra UploadBattlePaletteAt4E
UploadBattlePaletteAt36:
    lda.b #$10
    sta.l CGADD
    rep #$20
    lda.w #$CA20
    sta.l A1TL0
    lda.w #$01E0
    sta.l DASL0
    sep #$20
UploadBattlePaletteAt4E:
    lda.b #$01
    sta.l MDMAEN
    lda.b #$00
    sta.l MDMAEN
    lda.b battleFlags
    and.b #$F7
    sta.b battleFlags
    rts
UploadBattlePaletteEnd:
.ENDS

; Bit 04 queues a map strip and its pixels. Advance one of four
; parts per frame. Invalid or exhausted index clears the request.
.BANK 62 SLOT 0
.ORG $A182
.SECTION "UploadBattleTextPart" FORCE
UploadBattleTextPart:
    lda.b feUploadPart
    cmp.b #$04
    bcs UploadBattleTextPartAt1A
    lda.b battleFlags
    bit.b #$04
    beq UploadBattleTextPartAt22
    jsr.w UploadBattleMapStrip
    jsr.w UploadBattlePixelStrip
    inc.b feUploadPart
    lda.b feUploadPart
    cmp.b #$04
    bcc UploadBattleTextPartAt22
UploadBattleTextPartAt1A:
    lda.b battleFlags
    and.b #$FB
    sta.b battleFlags
    stz.b feUploadPart
UploadBattleTextPartAt22:
    rts
UploadBattleTextPartEnd:
.ENDS

; C200 + 01C0*i to VRAM word 1800 + 00E0*i.
.BANK 62 SLOT 0
.ORG $A1A5
.SECTION "UploadBattleMapStrip" FORCE
UploadBattleMapStrip:
    lda.b #$00
    sta.l MDMAEN
    lda.b #$80
    sta.l VMAIN
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$7E
    sta.l A1B0
    lda.b feUploadPart
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l BattleMapStrips,x
    sta.l DASL0
    lda.l BattleMapStrips+8,x
    sta.l VMADDL
    lda.l BattleMapStrips+16,x
    sta.l A1TL0
    sep #$20
    lda.b #$01
    sta.l MDMAEN
    lda.b #$00
    sta.l MDMAEN
    rts
UploadBattleMapStripEnd:
.ENDS

; 8200 + 0E00*i to VRAM word 2000 + 0700*i.
.BANK 62 SLOT 0
.ORG $A20B
.SECTION "UploadBattlePixelStrip" FORCE
UploadBattlePixelStrip:
    lda.b #$00
    sta.l MDMAEN
    lda.b #$80
    sta.l VMAIN
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$7E
    sta.l A1B0
    lda.b feUploadPart
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l BattlePixelStrips,x
    sta.l DASL0
    lda.l BattlePixelStrips+8,x
    sta.l VMADDL
    lda.l BattlePixelStrips+16,x
    sta.l A1TL0
    sep #$20
    lda.b #$01
    sta.l MDMAEN
    lda.b #$00
    sta.l MDMAEN
    rts
UploadBattlePixelStripEnd:
.ENDS

; Live drawing mode. Each two-row update starts at byte 8200
; plus 512 times the text row. Transfer 0400 bytes.
.BANK 62 SLOT 0
.ORG $A271
.SECTION "UploadBattleTextRow" FORCE
UploadBattleTextRow:
    lda.b feRowFlags
    bit.b #$10
    beq UploadBattleTextRowAt5C
    lda.b #$00
    sta.l MDMAEN
    lda.b #$80
    sta.l VMAIN
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$7E
    sta.l A1B0
    lda.b feTextY
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    pha
    clc
    adc.w #$8200
    sta.l A1TL0
    pla
    lsr a
    clc
    adc.w #$2000
    sta.l VMADDL
    lda.w #$0400
    sta.l DASL0
    sep #$20
    lda.b #$01
    sta.l MDMAEN
    lda.b #$00
    sta.l MDMAEN
UploadBattleTextRowAt5C:
    rts
UploadBattleTextRowEnd:
.ENDS

; D=0900, DBR=7E. Write three pairs of scroll latches and BG3SC.
; Advance frame counter. Bit 20 mirrors scale into both diagonal terms.
.BANK 62 SLOT 0
.ORG $A2CE
.SECTION "CommitBattleScroll" FORCE
CommitBattleScroll:
    sep #$20
    rep #$10
    ldx.w #$0900
    phx
    pld
    lda.b #$7E
    pha
    plb
    lda.w wFeLayerOneX
    sta.l BG1HOFS
    lda.w $1012
    sta.l BG1HOFS
    lda.w wFeLayerOneY
    sta.l BG1VOFS
    lda.w $1014
    sta.l BG1VOFS
    lda.w wFeLayerTwoX
    sta.l BG2HOFS
    lda.w $1016
    sta.l BG2HOFS
    lda.w wFeLayerTwoY
    sta.l BG2VOFS
    lda.w $1018
    sta.l BG2VOFS
    lda.w wFeLayerThreeX
    sta.l BG3HOFS
    lda.w $191C
    sta.l BG3HOFS
    lda.w wFeLayerThreeY
    sta.l BG3VOFS
    lda.w $191E
    sta.l BG3VOFS
    lda.w wFeLayerThreeMap
    sta.l BG3SC
    ldx.w wFeFrames
    inx
    stx.w wFeFrames
    lda.b feVideoFlags
    bit.b #$20
    beq CommitBattleScrollAt91
    lda.w wFeScale
    sta.l M7A
    lda.w $14A4
    sta.l M7A
    lda.w wFeScale
    sta.l M7D
    lda.w $14A4
    sta.l M7D
CommitBattleScrollAt91:
    rts
CommitBattleScrollEnd:
.ENDS

; Visit channels zero and one. Six bytes each give control, port,
; 24-bit source and indirect bank. Skip inactive channels.
.BANK 62 SLOT 0
.ORG $A360
.SECTION "CommitBattleChannels" FORCE
CommitBattleChannels:
    lda.b feHdmaMask
    sta.b feChannelBits
    ldx.w #$1922
    stx.b feChannelPtr
    ldx.w #$0000
    lda.b #$02
CommitBattleChannelsLoop0E:
    pha
    lsr.b feChannelBits
    bcc CommitBattleChannelsAt44
    ldy.w #$0000
    lda (feChannelPtr),y
    sta.l $004300,x
    ldy.w #$0001
    lda (feChannelPtr),y
    sta.l $004301,x
    rep #$20
    ldy.w #$0002
    lda (feChannelPtr),y
    sta.l $004302,x
    sep #$20
    ldy.w #$0004
    lda (feChannelPtr),y
    sta.l $004304,x
    ldy.w #$0005
    lda (feChannelPtr),y
    sta.l $004307,x
CommitBattleChannelsAt44:
    rep #$20
    lda.b feChannelPtr
    clc
    adc.w #$0006
    sta.b feChannelPtr
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    pla
    dec a
    bne CommitBattleChannelsLoop0E
    rts
CommitBattleChannelsEnd:
.ENDS

; Wait for the automatic reader and take two full controller words.
.BANK 62 SLOT 0
.ORG $A3BB
.SECTION "SampleBattlePads" FORCE
SampleBattlePads:
    lda.l HVBJOY
    and.b #$01
    bne SampleBattlePads
    rep #$20
    lda.l JOY1L
    sta.b battleConfirm
    lda.l JOY2L
    sta.b feSecondPad
    sep #$20
    rts
SampleBattlePadsEnd:
.ENDS

; Require exactly 3030 and both inhibition bits clear.
; Disable transfers, blank and reset after the port request.
.BANK 62 SLOT 0
.ORG $A3D4
.SECTION "ResetFromBattle" FORCE
ResetFromBattle:
    lda.b feVideoFlags
    bit.b #$40
    bne ResetFromBattleAt3F
    lda.w wBattleRequest
    bit.b #$20
    bne ResetFromBattleAt3F
    ldx.b battleConfirm
    cpx.w #$3030
    bne ResetFromBattleAt3F
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$FF
    sta.w wSoundCommand
    lda.b #$F0
    sta.w wSoundArgument
    sta.w $1C02
    jsl.l ProcessSoundCommand
    jml.l $00FF00
ResetFromBattleAt3F:
    rts
ResetFromBattleEnd:
.ENDS
