; Count down X using the interrupt latch.
.BANK 42 SLOT 0
.ORG $AF93
.SECTION "WaitSceneFrames" FORCE
WaitSceneFrames:
    sep #$20
WaitSceneFramesLoop02:
    jsr.w WaitSceneFrame
    dex
    bne WaitSceneFramesLoop02
    rts
WaitSceneFramesEnd:
.ENDS

; Install two pairs of 120-line pointers. Initialize both
; edge buffers with FF,00 so the left edge exceeds the right.
.BANK 42 SLOT 0
.ORG $AF9C
.SECTION "ResetSceneWindows" FORCE
ResetSceneWindows:
    sep #$20
    lda.b #$F8
    sta.w wEaWindow2
    ldx.w #$2EAB
    stx.w $2EA6
    lda.b #$F8
    sta.w $2EA8
    ldx.w #$2F9B
    stx.w $2EA9
    stz.w wEaBuffer2
    lda.b #$F8
    sta.w wEaWindow1
    ldx.w #$29FB
    stx.w $29F6
    lda.b #$F8
    sta.w $29F8
    ldx.w #$2AEB
    stx.w $29F9
    stz.w wEaBuffer1
    ldy.w #$0000
    ldx.w #$2EAB
    stx.b eaStream
    ldx.w #$29FB
    stx.b eaMotion
    lda.b #$7E
    sta.b eaStreamBank
    sta.b eaMotionBank
ResetSceneWindowsLoop47:
    lda.b #$FF
    sta [eaStream],y
    sta [eaMotion],y
    iny
    lda.b #$00
    sta [eaStream],y
    sta [eaMotion],y
    iny
    cpy.w #$04A6
    bne ResetSceneWindowsLoop47
    rts
ResetSceneWindowsEnd:
.ENDS

; Program indirect channels one and two for WH0..WH3.
.BANK 42 SLOT 0
.ORG $AFF7
.SECTION "EnableSceneWindows" FORCE
EnableSceneWindows:
    sep #$20
    lda.b #$41
    sta.l DMAP1
    lda.b #$26
    sta.l BBAD1
    rep #$20
    lda.w #$29F5
    sta.l A1TL1
    sep #$20
    lda.b #$7E
    sta.l DASB1
    sta.l A1B1
    lda.b #$41
    sta.l DMAP2
    lda.b #$28
    sta.l BBAD2
    rep #$20
    lda.w #$2EA5
    sta.l A1TL2
    sep #$20
    lda.b #$7E
    sta.l DASB2
    sta.l A1B2
    lda.b #$06
    sta.w wEaHdma
    rts
EnableSceneWindowsEnd:
.ENDS

; Default source is 7E:52B6. X is VRAM word, Y byte count.
.BANK 42 SLOT 0
.ORG $B041
.SECTION "SendSceneScratch" FORCE
SendSceneScratch:
    rep #$20
    lda.w #$52B6
    sta.b eaPacket
    lda.w #$007E
    sta.b eaPacketBank
    bra TransferSceneWords
SendSceneScratchEnd:
.ENDS

; Copy from the caller packet pointer through both ports.
.BANK 42 SLOT 0
.ORG $B04F
.SECTION "TransferSceneWords" FORCE
TransferSceneWords:
    sep #$20
    lda.b #$80
    sta.l VMAIN
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    txa
    sta.l VMADDL
    lda.b eaPacket
    sta.l A1TL0
    tya
    sta.l DASL0
    sep #$20
    lda.b eaPacketBank
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rts
TransferSceneWordsEnd:
.ENDS

; Use scratch as the source of low bytes.
.BANK 42 SLOT 0
.ORG $B084
.SECTION "SendSceneLowBytes" FORCE
SendSceneLowBytes:
    rep #$20
    lda.w #$52B6
    sta.b eaPacket
    lda.w #$007E
    sta.b eaPacketBank
    bra TransferSceneLow
SendSceneLowBytesEnd:
.ENDS

; Copy only the low plane, advancing after each byte.
.BANK 42 SLOT 0
.ORG $B092
.SECTION "TransferSceneLow" FORCE
TransferSceneLow:
    sep #$20
    lda.b #$00
    sta.l VMAIN
    lda.b #$00
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    txa
    sta.l VMADDL
    lda.b eaPacket
    sta.l A1TL0
    tya
    sta.l DASL0
    sep #$20
    lda.b eaPacketBank
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rts
TransferSceneLowEnd:
.ENDS

; Zero the low plane with fixed DMA from 7E:0638.
.BANK 42 SLOT 0
.ORG $B0C7
.SECTION "ClearSceneLow" FORCE
ClearSceneLow:
    sep #$20
    lda.b #$00
    sta.l VMAIN
    stz.b $38
    lda.b #$08
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    txa
    sta.l VMADDL
    lda.w #$0638
    sta.l A1TL0
    tya
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rts
ClearSceneLowEnd:
.ENDS

; Use scratch as the source of high bytes.
.BANK 42 SLOT 0
.ORG $B0FF
.SECTION "SendSceneHighBytes" FORCE
SendSceneHighBytes:
    rep #$20
    lda.w #$52B6
    sta.b eaPacket
    lda.w #$007E
    sta.b eaPacketBank
    bra TransferSceneHigh
SendSceneHighBytesEnd:
.ENDS

; Copy only the high plane, advancing after each byte.
.BANK 42 SLOT 0
.ORG $B10D
.SECTION "TransferSceneHigh" FORCE
TransferSceneHigh:
    sep #$20
    lda.b #$80
    sta.l VMAIN
    lda.b #$00
    sta.l DMAP0
    lda.b #$19
    sta.l BBAD0
    rep #$20
    txa
    sta.l VMADDL
    lda.b eaPacket
    sta.l A1TL0
    tya
    sta.l DASL0
    sep #$20
    lda.b eaPacketBank
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rts
TransferSceneHighEnd:
.ENDS

; Repeat one byte from 7E:0606 over both VRAM ports.
.BANK 42 SLOT 0
.ORG $B142
.SECTION "FillSceneWords" FORCE
FillSceneWords:
    sep #$20
    lda.b #$80
    sta.l VMAIN
    lda.b #$09
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    txa
    sta.l VMADDL
    lda.w #$0606
    sta.l A1TL0
    tya
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rts
FillSceneWordsEnd:
.ENDS

; Copy A colors from the packet pointer starting at
; index B (hidden accumulator high byte).
.BANK 42 SLOT 0
.ORG $B178
.SECTION "LoadSceneColors" FORCE
LoadSceneColors:
    sep #$20
    sta.b $38
    xba
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    ldy.w #$0000
LoadSceneColorsLoop11:
    lda [eaPacket],y
    iny
    sta.w wEaPalette,x
    inx
    lda [eaPacket],y
    iny
    sta.w wEaPalette,x
    inx
    dec.b $38
    bne LoadSceneColorsLoop11
    rts
LoadSceneColorsEnd:
.ENDS

; Set all 128 Y positions to E0 in pairs.
.BANK 42 SLOT 0
.ORG $B19C
.SECTION "HideSceneObjects" FORCE
HideSceneObjects:
    php
    sep #$20
    ldx.w #$0000
    lda.b #$40
    sta.b $38
    lda.b #$E0
HideSceneObjectsLoop0C:
    sta.w wEaObjectY,x
    inx
    inx
    inx
    inx
    sta.w wEaObjectY,x
    inx
    inx
    inx
    inx
    dec.b $38
    bne HideSceneObjectsLoop0C
    plp
    rts
HideSceneObjectsEnd:
.ENDS

; Wait for an empty mailbox, synchronize and pass A
; through service 10.
.BANK 42 SLOT 0
.ORG $B1BC
.SECTION "RequestSceneTrack" FORCE
RequestSceneTrack:
    php
    sep #$20
    sta.b $38
RequestSceneTrackLoop05:
    lda.l cpuMailbox
    bne RequestSceneTrackLoop05
    jsr.w WaitSceneFrame
    lda.b #$10
    sta.l cpuMailbox
    lda.b $38
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    plp
    rts
RequestSceneTrackEnd:
.ENDS

; If idle, send F2 then 18 with accumulator pair parameters.
; Busy drops the request.
.BANK 42 SLOT 0
.ORG $B1DC
.SECTION "RequestSceneEffect" FORCE
RequestSceneEffect:
    php
    sep #$20
    sta.b $38
    lda.l cpuMailbox
    bne RequestSceneEffectAt30
    lda.b #$F2
    sta.l cpuMailbox
    lda.b #$01
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    lda.b #$18
    sta.l cpuMailbox
    lda.b $38
    sta.l cpuMailboxArg
    xba
    sta.l cpuMailboxParam
    jsl.l ProcessSoundCommand
RequestSceneEffectAt30:
    plp
    rts
RequestSceneEffectEnd:
.ENDS
