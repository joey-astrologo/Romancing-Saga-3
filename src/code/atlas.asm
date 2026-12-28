; Preserve service and duration. Clear 02..E1, hide 128 objects,
; select page one and apply the packed flag's horizontal bias.
.BANK 5 SLOT 0
.ORG $0036
.SECTION "ResetAtlasWorkspace" FORCE
ResetAtlasWorkspace:
    lda.b #$7E
    pha
    plb
    lda.b #$01
    sta.l MEMSEL
    ldx.w #$0000
    lda.b #$E0
    sta.w wAtlasRegion
    lda.b #$00
ResetAtlasWorkspaceLoop14:
    sta.b $02,x
    inx
    dec.w wAtlasRegion
    bne ResetAtlasWorkspaceLoop14
    ldx.w #$2000
    stx.b $75
    lda.b #$7E
    sta.b $77
    ldy.w #$0000
    lda.b #$00
ResetAtlasWorkspaceLoop2A:
    sta [$75],y
    iny
    cpy.w #$0220
    bne ResetAtlasWorkspaceLoop2A
    lda.b #$80
    sta.b $62
    lda.b #$E0
    ldx.w #$0000
ResetAtlasWorkspaceLoop3B:
    sta.w wAtlasOamY,x
    inx
    inx
    inx
    inx
    dec.b $62
    bne ResetAtlasWorkspaceLoop3B
    lda.b #$00
    sta.w wAtlasExtra
    jsr.w DetectAtlasOverlay
    lda.b #$23
    sta.w wAtlasBias
    stz.w $2B3C
    lda.w wPackedFlags
    and.b #$40
    beq ResetAtlasWorkspaceAt62
    stz.w wAtlasBias
    lda.b #$01
ResetAtlasWorkspaceAt62:
    sta.w wAtlasPage
    ldy.w #$03E8
    sty.w wAtlasClock
ResetAtlasWorkspaceEnd:
.ENDS

; DBR zero for B bus registers. Blank, configure Mode 3, upload
; D8 tiles and the F9 page to 7000. Seed a 7 by 7 Mode 7 map
; in the low lane with tile indices 1..49. Load the D9 palette
; and unpack the common D9:E000 block via 7E:3D10.
.BANK 5 SLOT 0
.ORG $00A1
.SECTION "PrepareAtlasVideo" FORCE
PrepareAtlasVideo:
    lda.b #$00
    pha
    plb
    lda.b #$8F
    sta.w INIDISP
    lda.b #$03
    sta.w OBSEL
    lda.b #$00
    sta.w OAMADDL
    lda.b #$80
    sta.w OAMADDH
    lda.b #$01
    sta.w BGMODE
    sta.b atlasBgMode
    lda.b #$00
    sta.w MOSAIC
    sta.b atlasMosaic
    lda.b #$50
    sta.w BG1SC
    lda.b #$54
    sta.w BG2SC
    sta.w BG3SC
    lda.b #$58
    sta.w BG4SC
    lda.b #$40
    sta.w BG12NBA
    lda.b #$04
    sta.w BG34NBA
    lda.b #$00
    sta.w BG1HOFS
    sta.w BG1HOFS
    sta.w BG1VOFS
    sta.w BG1VOFS
    sta.w BG2HOFS
    sta.w BG2HOFS
    sta.w BG2VOFS
    sta.w BG2VOFS
    sta.w BG3HOFS
    sta.w BG3HOFS
    sta.w BG3VOFS
    sta.w BG3VOFS
    sta.w BG4HOFS
    sta.w BG4HOFS
    sta.w BG4VOFS
    sta.w BG4VOFS
    lda.b #$80
    sta.w VMAIN
    sta.b atlasVramStep
    lda.b #$00
    sta.w VMADDL
    sta.w VMADDH
    sta.w M7SEL
    sta.w M7A
    lda.b #$01
    sta.w M7A
    lda.b #$00
    sta.w M7B
    sta.w M7B
    sta.w M7C
    sta.w M7C
    sta.w M7D
    lda.b #$01
    sta.w M7D
    lda.b #$00
    sta.w M7X
    sta.w M7X
    sta.w M7Y
    sta.w M7Y
    sta.w CGADD
    sta.w W12SEL
    sta.w W34SEL
    sta.w WOBJSEL
    sta.w WH0
    sta.w WH1
    sta.w WH2
    sta.w WH3
    sta.w WBGLOG
    sta.w WOBJLOG
    lda.b #$00
    sta.w TM
    sta.b atlasMain
    sta.w TS
    sta.b atlasSub
    lda.b #$00
    sta.w TMW
    sta.w TSW
    lda.b #$30
    sta.w CGWSEL
    sta.b atlasBlend
    lda.b #$00
    sta.w CGADSUB
    sta.b atlasColorMath
    lda.b #$E0
    sta.w COLDATA
    sta.b atlasFixed
    lda.b #$00
    sta.w SETINI
    sta.w NMITIMEN
    lda.b #$FF
    sta.w WRIO
    lda.b #$00
    sta.w WRMPYA
    sta.w WRMPYB
    sta.w WRDIVL
    sta.w WRDIVH
    sta.w WRDIVB
    sta.w HTIMEL
    sta.w HTIMEH
    sta.w VTIMEL
    sta.w VTIMEH
    sta.w MDMAEN
    sta.w HDMAEN
    lda.b #$01
    sta.w MEMSEL
    lda.b #$03
    sta.w BGMODE
    sta.b atlasBgMode
    lda.b #$63
    sta.w OBSEL
    lda.b #$00
    sta.b atlasBlend
    lda.b #$33
    sta.b atlasColorMath
    lda.b #$70
    sta.w BG1SC
    lda.b #$74
    sta.w BG2SC
    lda.b #$12
    sta.w BG12NBA
    lda.b #$80
    sta.w VMAIN
    lda.b #$00
    sta.w VMADDL
    lda.b #$20
    sta.w VMADDH
    lda.b #$01
    sta.w DMAP0
    lda.b #$18
    sta.w BBAD0
    rep #$20
    lda.w #$0000
    sta.b $75
    sta.w A1TL0
    lda.w #$8000
    sta.w DASL0
    sep #$20
    lda.b #$D8
    sta.b $77
    sta.w A1B0
    lda.b #$01
    sta.w MDMAEN
    lda.b #$00
    sta.w VMADDL
    lda.b #$70
    sta.w VMADDH
    lda.b #$01
    sta.w DMAP0
    lda.b #$18
    sta.w BBAD0
    rep #$20
    lda.w #$F000
    sta.b $38
    lda.l $7E2B3A
    and.w #$000F
    bne PrepareAtlasVideoAt1B1
    lda.w #$F800
    sta.b $38
PrepareAtlasVideoAt1B1:
    lda.b $38
    sta.w A1TL0
    lda.w #$0800
    sta.w DASL0
    sep #$20
    lda.b #$F9
    sta.w A1B0
    lda.b #$01
    sta.w MDMAEN
    stz.b $38
    lda.b #$80
    sta.w VMAIN
    lda.b #$00
    sta.w VMADDL
    lda.b #$00
    sta.w VMADDH
    lda.b #$08
    sta.w DMAP0
    lda.b #$19
    sta.w BBAD0
    rep #$20
    lda.w #$0638
    sta.w A1TL0
    lda.w #$0040
    sta.w DASL0
    sep #$20
    lda.b #$7E
    sta.w A1B0
    lda.b #$01
    sta.w MDMAEN
    lda.b #$00
    sta.w VMAIN
    lda.b #$00
    sta.w VMADDL
    lda.b #$00
    sta.w VMADDH
    lda.b #$08
    sta.w DMAP0
    lda.b #$18
    sta.w BBAD0
    rep #$20
    lda.w #$0638
    sta.w A1TL0
    lda.w #$1000
    sta.w DASL0
    sep #$20
    lda.b #$7E
    sta.w A1B0
    lda.b #$01
    sta.w MDMAEN
    ldx.w #$0000
    lda.b #$01
    sta.b $3C
    lda.b #$07
    sta.b $40
    sta.b $44
    stx.w VMADDL
PrepareAtlasVideoLoop240:
    lda.b $3C
    sta.w VMDATAL
    inc.b $3C
    dec.b $40
    bne PrepareAtlasVideoLoop240
    lda.b #$07
    sta.b $40
    rep #$20
    txa
    clc
    adc.w #$0080
    tax
    stx.w VMADDL
    sep #$20
    dec.b $44
    bne PrepareAtlasVideoLoop240
    lda.b #$00
    sta.w CGADD
    lda.b #$02
    sta.w DMAP0
    lda.b #$22
    sta.w BBAD0
    rep #$20
    lda.w #$C000
    sta.w A1TL0
    lda.w #$0200
    sta.w DASL0
    sep #$20
    lda.b #$D9
    sta.w A1B0
    lda.b #$01
    sta.w MDMAEN
    stz.w CGDATA
    stz.w CGDATA
    lda.b #$80
    sta.w VMAIN
    lda.b #$09
    sta.w DMAP0
    lda.b #$18
    sta.w BBAD0
    rep #$20
    lda.w #$0000
    sta.b $38
    lda.w #$7400
    sta.w VMADDL
    lda.w #$0638
    sta.w A1TL0
    lda.w #$1000
    sta.w DASL0
    sep #$20
    lda.b #$7E
    sta.w A1B0
    lda.b #$01
    sta.w MDMAEN
    lda.b #$00
    sta.w VMADDL
    lda.b #$10
    sta.w VMADDH
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    ldy.w #$3D10
    ldx.w #$E000
    lda.b #$7E
    xba
    lda.b #$D9
    jsl.l TradeServiceTwo
    rep #$20
    lda.w #$3D10
    sta.l A1TL0
    lda.w #$0400
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.l $7E2220
    bne UnpackExtraAtlasLayers
    brl UploadAtlasObjects
PrepareAtlasVideoEnd:
.ENDS

; Extra mode also needs the 1000 and 0800 byte planes at 1200 and 7800.
.BANK 5 SLOT 0
.ORG $03B0
.SECTION "UnpackExtraAtlasLayers" FORCE
UnpackExtraAtlasLayers:
    lda.b #$00
    sta.w VMADDL
    lda.b #$12
    sta.w VMADDH
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    ldy.w #$3D10
    ldx.w #$F000
    lda.b #$7E
    xba
    lda.b #$D9
    jsl.l TradeServiceTwo
    rep #$20
    lda.w #$3D10
    sta.l A1TL0
    lda.w #$1000
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$00
    sta.w VMADDL
    lda.b #$78
    sta.w VMADDH
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    ldy.w #$3D10
    ldx.w #$E1A0
    lda.b #$7E
    xba
    lda.b #$D9
    jsl.l TradeServiceTwo
    rep #$20
    lda.w #$3D10
    sta.l A1TL0
    lda.w #$0800
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
UnpackExtraAtlasLayersEnd:
.ENDS

; D9:C400 supplies 16A0 bytes to 6000. Switch back to bank 7E.
.BANK 5 SLOT 0
.ORG $0436
; 181 OBJ tiles include 117 blank cells. Moving the boundary to
; the last nonzero tile would leave old VRAM visible in those slots.
.DEFINE AtlasObjSource $D9C400
.DEFINE AtlasObjTileCount 181
.SECTION "UploadAtlasObjects" FORCE
UploadAtlasObjects:
    lda.b #$80
    sta.w VMAIN
    lda.b #$00
    sta.w VMADDL
    lda.b #$60
    sta.w VMADDH
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w #(AtlasObjSource & $FFFF)
    sta.l A1TL0
    lda.w #(AtlasObjTileCount * 32)
    sta.l DASL0
    sep #$20
    lda.b #$D9
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    sep #$20
    lda.b #$7E
    pha
    plb
UploadAtlasObjectsEnd:
.ENDS

; Unpack eight colors and two sets of sixteen into triples.
; The first call leaves M clear and D9 in the source bank.
.BANK 5 SLOT 0
.ORG $0475
.SECTION "ExpandAtlasPalettes" FORCE
ExpandAtlasPalettes:
    jsr.w ExpandAtlasColors
    ldx.w #$C020
    stx.b $75
    ldx.w #$0000
    ldy.w #$0000
ExpandAtlasPalettesLoop0E:
    lda [$75],y
    sta.b $06
    iny
    iny
    jsr.w SplitAtlasBgr
    lda.b $06
    sta.w wAtlasCycleColors,x
    inx
    inx
    lda.b $08
    sta.w wAtlasCycleColors,x
    inx
    cpy.w #$0020
    bne ExpandAtlasPalettesLoop0E
    ldx.w #$C1C0
    stx.b $75
    ldx.w #$0000
    ldy.w #$0000
ExpandAtlasPalettesLoop34:
    lda [$75],y
    sta.b $06
    iny
    iny
    jsr.w SplitAtlasBgr
    lda.b $06
    sta.w wAtlasSpriteColors,x
    inx
    inx
    lda.b $08
    sta.w wAtlasSpriteColors,x
    inx
    cpy.w #$0020
    bne ExpandAtlasPalettesLoop34
    sep #$20
ExpandAtlasPalettesEnd:
.ENDS

; Set up Mode 7 identity and negative BG1 scroll. Point six indirect
; runs at the repeated BG2 offsets. Start with full width windows.
.BANK 5 SLOT 0
.ORG $04C6
.SECTION "ConfigureAtlasLayers" FORCE
ConfigureAtlasLayers:
    rep #$20
    lda.w #$0100
    sta.l $7E06AF
    sta.l $7E06B5
    lda.w #$0000
    sta.l $7E06B1
    sta.l $7E06B3
    sep #$20
    lda.b #$C0
    sta.w $06AE
    lda.b #$20
    sta.b atlasBlend
    lda.b #$00
    sta.b atlasWindows12
    lda.b #$00
    sta.b atlasWindows34
    lda.b #$30
    sta.b atlasWindowsObj
    lda.b #$13
    sta.b atlasMainMask
    rep #$20
    lda.w wAtlasBias
    eor.w #$FFFF
    sec
    sbc.w #$0007
    sta.w $068F
    lda.w #$FFB6
    sta.w $0691
    sep #$20
    ldx.w #$0000
ConfigureAtlasLayersLoop4D:
    lda.b #$90
    sta.w wAtlasWaveLines,x
    inx
    rep #$20
    lda.w #$38EE
    sta.w wAtlasWaveLines,x
    inx
    inx
    sep #$20
    cpx.w #$0012
    bne ConfigureAtlasLayersLoop4D
    stz.w wAtlasWaveLines,x
    lda.b #$4E
    sta.w wAtlasBlendLines
    lda.b #$00
    sta.w $374B
    lda.b #$33
    sta.w $374C
    lda.b #$01
    sta.w $374D
    lda.b #$20
    sta.w $374E
    lda.b #$01
    sta.w $374F
    stz.w $3750
    lda.b #$F8
    sta.w wAtlasEdges
    ldx.w #$3350
    stx.w $334B
    lda.b #$F8
    sta.w $334D
    ldx.w #$3440
    stx.w $334E
    ldy.w #$0000
    ldx.w #$3350
    stx.b $75
    lda.b #$7E
    sta.b $77
    lda.b #$F0
    sta.b $62
ConfigureAtlasLayersLoopAE:
    lda.b #$00
    sta [$75],y
    iny
    lda.b #$FF
    sta [$75],y
    iny
    dec.b $62
    bne ConfigureAtlasLayersLoopAE
ConfigureAtlasLayersEnd:
.ENDS

; Channels zero and one drive fixed color, two writes WH0 and WH1,
; three handles color math. Enable BG2 motion on four for extra mode.
.BANK 5 SLOT 0
.ORG $0582
.SECTION "ConfigureAtlasHdma" FORCE
ConfigureAtlasHdma:
    jsr.w AdvanceAtlasClock
    lda.b #$43
    sta.l DMAP4
    lda.b #$0F
    sta.l BBAD4
    rep #$20
    lda.w #$38DA
    sta.l A1TL4
    sep #$20
    lda.b #$7E
    sta.l DASB4
    sta.l A1B4
    lda.b #$02
    sta.l DMAP0
    sta.w wC5ChannelSetup
    lda.b #$32
    sta.l BBAD0
    sta.w $2B3E
    rep #$20
    lda.w #$37FE
    sta.l A1TL0
    sta.w $2B3F
    sep #$20
    lda.b #$7E
    sta.l DASB0
    sta.l A1B0
    sta.w $2B41
    lda.b #$00
    sta.l DMAP1
    lda.b #$32
    sta.l BBAD1
    rep #$20
    lda.w #$3772
    sta.l A1TL1
    sep #$20
    lda.b #$7E
    sta.l DASB1
    sta.l A1B1
    lda.b #$41
    sta.l DMAP2
    lda.b #$26
    sta.l BBAD2
    rep #$20
    lda.w #$334A
    sta.l A1TL2
    sep #$20
    lda.b #$7E
    sta.l DASB2
    sta.l A1B2
    lda.b #$01
    sta.l DMAP3
    lda.b #$30
    sta.l BBAD3
    rep #$20
    lda.w #$374A
    sta.l A1TL3
    sep #$20
    lda.b #$7E
    sta.l DASB3
    sta.l A1B3
    lda.b #$0F
    sta.b $38
    lda.w wAtlasExtra
    beq BeginAtlasMode
    lda.b #$1F
    sta.b $38
ConfigureAtlasHdmaEnd:
.ENDS

; Save HDMA mask. Timed mode sets clock to 55F0, counts units of
; 30 frames and suppresses extra mode after the initial upload.
.BANK 5 SLOT 0
.ORG $0643
.SECTION "BeginAtlasMode" FORCE
BeginAtlasMode:
    lda.b $38
    sta.w $06BC
    lda.b atlasAuto
    sta.w wAtlasAuto
    cmp.b #$00
    beq PlaceAtlasPointer
    ldx.w #$55F0
    stx.w wAtlasClock
    stz.w wAtlasFrames
    lda.b atlasDuration
    sta.w wAtlasUnits
    stz.w wAtlasExtra
BeginAtlasModeEnd:
.ENDS

; Read eight-byte F9 entry indexed by the caller. Undo the
; horizontal perspective for the logical cursor. Save its event.
.BANK 5 SLOT 0
.ORG $0662
.SECTION "PlaceAtlasPointer" FORCE
PlaceAtlasPointer:
    jsr.w ClearAtlasLights
    ldx.w #AtlasShort
    lda.w wAtlasPage
    beq PlaceAtlasPointerAt0E
    ldx.w #AtlasExtended
PlaceAtlasPointerAt0E:
    stx.b $75
    lda.b #$F9
    sta.b $77
    lda.w wMapRegionReturn
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    tay
    sep #$20
    lda [$75],y
    iny
    sta.b $06
    lda [$75],y
    iny
    sta.w wAtlasY
    sta.b $0A
    jsr.w UnprojectAtlasX
    sta.w wAtlasX
    stz.w $06D3
    stz.w $06D5
    iny
    iny
    iny
    iny
    rep #$20
    lda [$75],y
    sta.w wAtlasEvent
    sep #$20
    stz.w wAtlasActorDelay
    stz.w wAtlasRegion
    stz.w wAtlasLastRegion
    jsr.w PlaceAtlasSkyTiles
    stz.b $06
    jsr.w DrawAtlasSelection
    lda.b #$22
    sta.w wAtlasSpritePhase
    stz.w $2B03
    lda.b #$FF
    sta.w $3BCA
    lda.b #$13
    sta.b atlasSub
    lda.b #$13
    sta.b atlasMain
    lda.b #$01
    sta.l INIDISP
    sta.b menuVideoShadow
    lda.b #$81
    sta.l NMITIMEN
PlaceAtlasPointerEnd:
.ENDS

; Wait for NMI and tick play time. Manual fade adds two, timed
; fade subtracts one of those steps on each pass.
.BANK 5 SLOT 0
.ORG $06DE
.SECTION "RunAtlasFrame" FORCE
RunAtlasFrame:
    jsr.w WaitAtlasBlank
    jsr.w TickAtlasPlayClock
    lda.b menuVideoShadow
    cmp.b #$0F
    beq PollAtlasTimer
    inc.b menuVideoShadow
    inc.b menuVideoShadow
    jsr.w UpdateAtlasLighting
    jsr.w AdjustTimedAtlasFade
    bra RunAtlasFrame
RunAtlasFrameEnd:
.ENDS

; A held button interrupts the timed sequence and sets 1318.
; Otherwise advance to the fixed target when the last unit expires.
.BANK 5 SLOT 0
.ORG $06F6
.SECTION "PollAtlasTimer" FORCE
PollAtlasTimer:
    lda.w wAtlasAuto
    beq PollAtlasInput
    jsr.w UpdateAtlasLighting
    jsr.w CheckAtlasReset
    inc.w wAtlasFrames
    lda.w wAtlasFrames
    cmp.b #$1E
    bcc PollAtlasTimerAt20
    stz.w wOpeningAdvance
    stz.w wAtlasFrames
    dec.w wAtlasUnits
    beq PollAtlasTimerAt2C
PollAtlasTimerAt20:
    ldx.b menuPadHeld
    beq RunAtlasFrame
    lda.b #$01
    sta.w wOpeningAdvance
    brl CancelAtlas
PollAtlasTimerAt2C:
    brl SetTimedAtlasTarget
PollAtlasTimerEnd:
.ENDS

; Advance and project twice. B cancels. A requires a region
; and lifts the marker for sixteen frames before the transition.
.BANK 5 SLOT 0
.ORG $0725
.SECTION "PollAtlasInput" FORCE
PollAtlasInput:
    jsr.w MoveAtlasPointer
    jsr.w DrawAtlasPointer
    jsr.w RefreshAtlasRegion
    jsr.w UpdateAtlasLighting
    jsr.w CheckAtlasReset
    jsr.w FadeAtlasLights
    jsr.w StepAtlasSparks
    lda.b #$80
    bit.b $04
    beq PollAtlasInputAt1E
    brl CancelAtlas
PollAtlasInputAt1E:
    lda.b #$80
    bit.b menuPadHeld
    beq RunAtlasFrame
    lda.w wAtlasRegion
    beq RunAtlasFrame
    jsr.w WaitAtlasBlank
    lda.b #$03
    sta.b $06
    jsr.w RequestAtlasEffect
    lda.w wAtlasRegion
    dec a
    sta.w wMapRegionReturn
    sta.b $06
    stz.b $0A
    lda.b #$10
    sta.b $6E
    sta.b $70
PollAtlasInputLoop44:
    jsr.w WaitAtlasBlank
    jsr.w UpdateAtlasLighting
    jsr.w FadeAtlasLights
    jsr.w StepAtlasSparks
    lda.w wAtlasPointerY
    sec
    sbc.b $6E
    sta.w wAtlasPointerY
    bcs PollAtlasInputAt62
    lda.b #$E6
    sta.w wAtlasPointerY
    stz.b $6E
PollAtlasInputAt62:
    dec.b $70
    bne PollAtlasInputLoop44
    bra OpenAtlasTransition
PollAtlasInputEnd:
.ENDS

; Use the fixed center at 86,41 for the automatic presentation.
.BANK 5 SLOT 0
.ORG $078D
.SECTION "SetTimedAtlasTarget" FORCE
SetTimedAtlasTarget:
    lda.b #$56
    sta.w wAtlasTargetX
    lda.b #$29
    sta.w wAtlasTargetY
SetTimedAtlasTargetEnd:
.ENDS

; Convert distances from screen center to signed 8.8 deltas
; over 55 frames. Automatic mode uses 75 frames with the same divisor.
.BANK 5 SLOT 0
.ORG $0797
.SECTION "OpenAtlasTransition" FORCE
OpenAtlasTransition:
    jsr.w WaitAtlasBlank
    lda.b #$FF
    sta.w wAtlasFadeRow
    lda.b #$33
    sta.b atlasWindows12
    lda.b #$00
    sta.b atlasWindows34
    lda.b #$33
    sta.b atlasWindowsObj
    lda.b #$13
    sta.b atlasMainMask
    ldx.w #$00B4
    lda.b #$E0
    sta.w $37EA,x
    lda.b #$32
    sta.b atlasColorMath
    lda.b #$20
    sta.b atlasBlend
    lda.b #$07
    sta.w $06BC
    ldx.w #$0000
    stx.b $3C
    lda.w wAtlasTargetX
    clc
    adc.w wAtlasBias
    adc.b #$08
    sec
    sbc.b #$80
    bcs OpenAtlasTransitionAt45
    inc.b $3C
    eor.b #$FF
    inc a
OpenAtlasTransitionAt45:
    sta.w $2B1C
    stz.w wAtlasDeltaX
    lda.w wAtlasTargetY
    clc
    adc.b #$4A
    sec
    sbc.b #$70
    bcs OpenAtlasTransitionAt5B
    inc.b $3D
    eor.b #$FF
    inc a
OpenAtlasTransitionAt5B:
    sta.w $2B1E
    stz.w wAtlasDeltaY
    rep #$20
    lda.w wAtlasDeltaX
    sta.l WRDIVL
    sep #$20
    lda.b #$37
    sta.l WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    lda.l RDDIVL
    sta.w wAtlasDeltaX
    lda.w wAtlasDeltaY
    sta.l WRDIVL
    sep #$20
    lda.b #$37
    sta.l WRDIVB
    rep #$20
    lda.b $3C
    and.w #$00FF
    beq OpenAtlasTransitionAtA4
    lda.w wAtlasDeltaX
    eor.w #$FFFF
    inc a
    sta.w wAtlasDeltaX
OpenAtlasTransitionAtA4:
    nop
    nop
    nop
    nop
    lda.l RDDIVL
    sta.w wAtlasDeltaY
    lda.w #$8000
    sta.w wAtlasAccumX
    lda.w #$7000
    sta.w wAtlasAccumY
    lda.b $3D
    and.w #$00FF
    beq OpenAtlasTransitionAtCC
    lda.w wAtlasDeltaY
    eor.w #$FFFF
    inc a
    sta.w wAtlasDeltaY
OpenAtlasTransitionAtCC:
    sep #$20
    lda.w wAtlasTargetX
    sec
    sbc.b #$1C
    sta.b $06
    lda.w wAtlasTargetY
    sec
    sbc.b #$1C
    sta.b $0A
    jsr.w SetAtlasZoomOrigin
    lda.b #$96
    sta.b $6C
    rep #$20
    lda.w #$01F8
    and.w #$01FF
    sta.b $6E
    stz.b $20
    sep #$20
    lda.b #$37
    sta.b $70
    lda.w wAtlasAuto
    beq OpenAtlasTransitionAt100
    lda.b #$4B
    sta.b $70
OpenAtlasTransitionAt100:
    lda.b #$04
    sta.w wAtlasVertices
OpenAtlasTransitionEnd:
.ENDS

; Four quarter-turns form a closed outline for the scan converter.
; Cycle twelve trail sprites. Upload one Mode 7 tile per final tick.
.BANK 5 SLOT 0
.ORG $089C
.SECTION "RotateAtlasWindow" FORCE
RotateAtlasWindow:
    jsr.w WaitAtlasBlank
    ldx.w #$0000
    rep #$20
    lda.w #$0004
    sta.b $12
    lda.b $6E
    sta.b $16
RotateAtlasWindowLoop11:
    lda.b $16
    sta.b $06
    jsr.w AtlasRotationPair
    lda.b $06
    sta.b $44
    lda.b $0A
    sta.b $46
    stz.b $3C
    lda.b $06
    bpl RotateAtlasWindowAt2C
    inc.b $3C
    eor.w #$FFFF
    inc a
RotateAtlasWindowAt2C:
    lsr a
    sep #$20
    sta.l WRMPYA
    lda.b $6C
    sta.l WRMPYB
    rep #$20
    stz.b $3E
    lda.b $0A
    bpl RotateAtlasWindowAt47
    inc.b $3E
    eor.w #$FFFF
    inc a
RotateAtlasWindowAt47:
    lsr a
    sta.b $0A
    sep #$20
    lda.l RDMPYH
    sta.b $06
    lda.b $0A
    sta.l WRMPYA
    lda.b $6C
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l RDMPYH
    sta.b $0A
    stz.b $07
    stz.b $0B
    rep #$20
    lda.b $3C
    beq RotateAtlasWindowAt7F
    lda.w $2B20
    and.w #$00FF
    sec
    sbc.b $06
    sta.b $06
    bra RotateAtlasWindowAt8A
RotateAtlasWindowAt7F:
    lda.w $2B20
    and.w #$00FF
    clc
    adc.b $06
    sta.b $06
RotateAtlasWindowAt8A:
    lda.b $3E
    beq RotateAtlasWindowAt9B
    lda.w $2B22
    and.w #$00FF
    sec
    sbc.b $0A
    sta.b $0A
    bra RotateAtlasWindowAtA6
RotateAtlasWindowAt9B:
    lda.w $2B22
    and.w #$00FF
    clc
    adc.b $0A
    sta.b $0A
RotateAtlasWindowAtA6:
    lda.w wAtlasAuto
    and.w #$0001
    bne RotateAtlasWindowAtFC
    ldy.b $20
    lda.b $44
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b $44
    lda.b $06
    sec
    sbc.b $44
    sbc.b #$08
    sta.w wAtlasOam,y
    rep #$20
    lda.b $46
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b $46
    lda.b $0A
    sec
    sbc.b $46
    sbc.b #$08
    sta.w wAtlasOamY,y
    lda.b $70
    adc.b #$05
    lsr a
    lsr a
    lsr a
    rep #$20
    and.w #$00FE
    clc
    adc.w #$1E28
    sta.w $2002,y
    iny
    iny
    iny
    iny
    cpy.w #$0030
    bne RotateAtlasWindowAtF8
    ldy.w #$0000
RotateAtlasWindowAtF8:
    sty.b $20
    bra RotateAtlasWindowAt10A
RotateAtlasWindowAtFC:
    lda.b menuPadHeld
    beq RotateAtlasWindowAt10A
    sep #$20
    lda.b #$01
    sta.w wOpeningAdvance
    brl CancelAtlas
RotateAtlasWindowAt10A:
    lda.b $12                   ; Both incoming edges use a 16-bit accumulator.
    cmp.w #$0004
    beq RotateAtlasWindowAt11B
    lda.b $06
    sta.w $3D0D,x
    lda.b $0A
    sta.w $3D0F,x
RotateAtlasWindowAt11B:
    lda.b $06
    sta.w $3D11,x
    lda.b $0A
    sta.w $3D13,x
    txa
    clc
    adc.w #$0008
    tax
    lda.b $16
    adc.w #$0080
    and.w #$01FF
    sta.b $16
    dec.b $12
    beq RotateAtlasWindowAt13C
    brl RotateAtlasWindowLoop11
RotateAtlasWindowAt13C:
    lda.w $3D11
    sta.w $3D0D,x
    lda.w $3D13
    sta.w $3D0F,x
    lda.b $6E
    sec
    sbc.w #$0008
    and.w #$01FF
    sta.b $6E
    sep #$20
    ldx.w #$3350
    stx.b $0A
    ldx.w #$3D10
    stx.b $06
    jsr.w BuildAtlasWindows
    rep #$20
    lda.w wAtlasDeltaX
    clc
    adc.w wAtlasAccumX
    sta.w wAtlasAccumX
    lda.w wAtlasDeltaY
    clc
    adc.w wAtlasAccumY
    sta.w wAtlasAccumY
    sep #$20
    dec.b $6C
    dec.b $6C
    lda.b $70
    cmp.b #$32
    bcs RotateAtlasWindowAt197
    jsr.w BuildAtlasZoomTile
    inc.w wAtlasTileX
    lda.w wAtlasTileX
    cmp.b #$07
    bne RotateAtlasWindowAt197
    stz.w wAtlasTileX
    inc.w wAtlasTileY
RotateAtlasWindowAt197:
    dec.b $70
    beq StartAtlasZoom
    brl RotateAtlasWindow
RotateAtlasWindowEnd:
.ENDS

; Timed mode leaves here. Manual mode switches to Mode 7
; centered at 28,28 within the new 56-pixel square.
.BANK 5 SLOT 0
.ORG $0A3A
.SECTION "StartAtlasZoom" FORCE
StartAtlasZoom:
    lda.w wAtlasAuto
    beq StartAtlasZoomAt08
    brl FinishAtlas
StartAtlasZoomAt08:
    rep #$20
    lda.w wAtlasTargetX
    and.w #$00FF
    clc
    adc.w wAtlasBias
    sec
    sbc.w #$001C
    eor.w #$FFFF
    inc a
    sec
    sbc.w #$0008
    sta.b atlasScrollX
    lda.w wAtlasTargetY
    and.w #$00FF
    sec
    sbc.w #$001C
    sta.b $0A
    eor.w #$FFFF
    inc a
    sec
    sbc.w #$004A
    sta.b atlasScrollY
    lda.w #$001C
    sta.b atlasCenterX
    sta.b atlasCenterY
    sep #$20
    lda.b #$00
    sta.b menuHdmaMask
    jsr.w HideAtlasSprites
    lda.b #$E0
    sta.b atlasFixed
    lda.b #$13
    sta.b atlasMain
    lda.b #$07
    sta.b atlasBgMode
    lda.b #$00
    sta.b atlasWindows12
    sta.b atlasWindows34
    sta.b atlasWindowsObj
    sta.b atlasMainMask
    jsr.w WaitAtlasBlank
    lda.b #$80
    sta.b atlasFixed
    lda.b #$21
    sta.b atlasColorMath
    jsr.w WaitAtlasBlank
    lda.b #$70
    sta.b $06
    jsr.w RequestAtlasEffect
    stz.b $50
    stz.b $51
    stz.b $54
    stz.b $55
    lda.w wAtlasTargetX
    clc
    adc.w wAtlasBias
    adc.b #$08
    sta.b $38
    lda.b #$80
    sec
    sbc.b $38
    bcs StartAtlasZoomAt92
    inc.b $50
    eor.b #$FF
    inc a
StartAtlasZoomAt92:
    sta.w $2B1C
    stz.w wAtlasDeltaX
    lda.w wAtlasTargetY
    clc
    adc.b #$4A
    sta.b $38
    lda.b #$70
    sec
    sbc.b $38
    bcs StartAtlasZoomAtAC
    inc.b $54
    eor.b #$FF
    inc a
StartAtlasZoomAtAC:
    sta.w $2B1E
    stz.w wAtlasDeltaY
    rep #$20
    lda.w wAtlasDeltaX
    sta.l WRDIVL
    sep #$20
    lda.b #$25
    sta.l WRDIVB
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    rep #$20
    lda.l RDDIVL
    sta.w wAtlasDeltaX
    lda.w wAtlasDeltaY
    sta.l WRDIVL
    sep #$20
    lda.b #$25
    sta.l WRDIVB
    rep #$20
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda.l RDDIVL
    sta.w wAtlasDeltaY
    lda.b atlasScrollX
    stz.w wAtlasAccumX
    stz.w wAtlasAccumY
    sta.w $2B20
    lda.b atlasScrollY
    stz.w $2B23
    stz.w $2B25
    sta.w $2B24
    lda.w #$0025
    sta.b $68
    stz.b $64
    lda.w #$00FF
    sta.b $66
    lda.w #$0001
    sta.b $6C
    ldx.w #$0000
    stx.b $20
StartAtlasZoomEnd:
.ENDS

; Multiply the rotation by a diminishing scale. Here the scroll
; accumulators are four bytes each. Advance angle by 17, scale by -7.
.BANK 5 SLOT 0
.ORG $0B59
.SECTION "StepAtlasZoom" FORCE
StepAtlasZoom:
    sep #$20
    jsr.w WaitAtlasBlank
    rep #$20
    lda.b $64
    and.w #$01FF
    sta.b $06
    jsr.w AtlasRotationPair
    lda.b $0A
    sta.b $14
    lda.b $06
    sta.b $12
    stz.b $1A
    lda.b $12
    bpl StepAtlasZoomAt25
    eor.w #$FFFF
    inc a
    inc.b $1A
StepAtlasZoomAt25:
    lsr a
    sta.b $06
    lda.b $66
    sta.b $0A
    jsr.w AtlasMultiply
    lda.b $07
    sta.b $12
    stz.b $1E
    lda.b $14
    bpl StepAtlasZoomAt3F
    eor.w #$FFFF
    inc a
    inc.b $1E
StepAtlasZoomAt3F:
    lsr a
    sta.b $06
    lda.b $66
    sta.b $0A
    jsr.w AtlasMultiply
    lda.b $07
    sta.b $14
    lda.b $1A
    beq StepAtlasZoomAt59
    lda.b $12
    eor.w #$FFFF
    inc a
    sta.b $12
StepAtlasZoomAt59:
    lda.b $1E
    beq StepAtlasZoomAt65
    lda.b $14
    eor.w #$FFFF
    inc a
    sta.b $14
StepAtlasZoomAt65:
    lda.b $14
    eor.w #$FFFF
    inc a
    sta.b $16
    lda.b $12
    sta.b atlasM7A
    lda.b $12
    sta.b atlasM7D
    lda.b $14
    sta.b atlasM7B
    lda.b $16
    sta.b atlasM7C
    lda.b $50
    beq StepAtlasZoomAt96
    lda.w wAtlasAccumX
    clc
    adc.w wAtlasDeltaX
    sta.w wAtlasAccumX
    lda.w wAtlasAccumY
    adc.w #$0000
    sta.w wAtlasAccumY
    bra StepAtlasZoomAtA9
StepAtlasZoomAt96:
    lda.w wAtlasAccumX
    sec
    sbc.w wAtlasDeltaX
    sta.w wAtlasAccumX
    lda.w wAtlasAccumY
    sbc.w #$0000
    sta.w wAtlasAccumY
StepAtlasZoomAtA9:
    lda.b $54
    beq StepAtlasZoomAtC2
    lda.w $2B23
    clc
    adc.w wAtlasDeltaY
    sta.w $2B23
    lda.w $2B25
    adc.w #$0000
    sta.w $2B25
    bra StepAtlasZoomAtD5
StepAtlasZoomAtC2:
    lda.w $2B23
    sec
    sbc.w wAtlasDeltaY
    sta.w $2B23
    lda.w $2B25
    sbc.w #$0000
    sta.w $2B25
StepAtlasZoomAtD5:
    lda.w $2B20
    sta.b atlasScrollX
    lda.w $2B24
    sta.b atlasScrollY
    sep #$20
    lda.b $68
    cmp.b #$08
    bcs StepAtlasZoomAtEB
    dec.b menuVideoShadow
    dec.b menuVideoShadow
StepAtlasZoomAtEB:
    rep #$20
    lda.b $64
    clc
    adc.w #$0011
    sta.b $64
    lda.b $66
    sec
    sbc.w #$0007
    sta.b $66
    dec.b $68
    beq StepAtlasZoomAt104
    brl StepAtlasZoom
StepAtlasZoomAt104:
    sep #$20
    jsr.w WaitAtlasBlank
    bra FinishAtlas
StepAtlasZoomEnd:
.ENDS

; Fade over fourteen frames and set bit 7 on the existing ID.
.BANK 5 SLOT 0
.ORG $0C64
.SECTION "CancelAtlas" FORCE
CancelAtlas:
    lda.b #$0E
    sta.b $40
CancelAtlasLoop04:
    jsr.w WaitAtlasBlank
    dec.b menuVideoShadow
    dec.b $40
    bne CancelAtlasLoop04
    lda.w wMapRegionReturn
    ora.b #$80
    sta.w wMapRegionReturn
CancelAtlasEnd:
.ENDS

; Check the time gate before blanking and restoring the caller's NMI.
.BANK 5 SLOT 0
.ORG $0C79
.SECTION "FinishAtlas" FORCE
FinishAtlas:
    jsr.w ConsumeAtlasOverlay
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l NMITIMEN
FinishAtlasEnd:
.ENDS

; Copy the event word even on cancel. Unwind D, registers, P and DBR.
.BANK 5 SLOT 0
.ORG $0CA2
.SECTION "ReturnAtlasEvent" FORCE
ReturnAtlasEvent:
    lda.w wAtlasEvent
    sta.w wMapEvent
    sep #$20
    rep #$20
    rep #$10
    pld
    ply
    plx
    pla
    plp
    plb
    rtl
ReturnAtlasEventEnd:
.ENDS
