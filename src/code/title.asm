; Service 0B scans SRAM before the title. Restore DBR and D,
; force blank and submit mailbox commands 8F and 10.
.BANK 63 SLOT 0
.ORG $5B57
.SECTION "SelectTitleOption" FORCE
SelectTitleOption:
    lda.b #$0B
    sta.l wTitlePointer
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l NMITIMEN
WaitForTitleMailbox:
    lda.w wSoundCommand
    bne WaitForTitleMailbox
    lda.b #$8F
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundArgument
    jsl.l SubmitSoundCommand
WaitForTitleMode:
    lda.w wSoundCommand
    bne WaitForTitleMode
    lda.b #$10
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundParam10
    lda.b #$2B
    sta.w wSoundArgument
    jsl.l SubmitSoundCommand
WaitForTitleTrack:
    lda.w wSoundCommand
    bne WaitForTitleTrack
SelectTitleOptionEnd:
.ENDS

; Set up BG1..3 and the first sprite. Skip the extended
; reveal if the presentation was interrupted by the player.
.BANK 63 SLOT 0
.ORG $5BAC
.SECTION "PrepareTitle" FORCE
PrepareTitle:
    lda.b #$80
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundArgument
    lda.b #$FF
    sta.w wTitleSoundLevel
    jsl.l SubmitSoundCommand
    lda.b #$09
    sta.l BGMODE
    lda.b #$50
    sta.l BG1SC
    lda.b #$58
    sta.l BG2SC
    lda.b #$28
    sta.l BG3SC
    lda.b #$17
    sta.l TM
    lda.b #$00
    sta.l TS
    lda.b #$00
    sta.l CGWSEL
    sta.l CGADSUB
    sta.l COLDATA
    jsr.w LoadTitleLayers
    rep #$20
    lda.w #$0000
    sta.w wTitleScrollX
    sta.w wTitleScrollY
    sep #$20
    jsl.l EnableVBlankLong
    jsr.w BuildTitleSprite
    jsl.l WaitForVBlank
    lda.w wOpeningAdvance
    beq ScrollTitleIntoView
    jsr.w QueueTitleBackground
    jsr.w QueueTitleDetails
    jmp.w RunTitleSelection
PrepareTitleEnd:
.ENDS

; Wait 60 frames. Increase brightness every three scroll
; steps. Mask columns, brighten gray entry 5 and settle.
.BANK 63 SLOT 0
.ORG $5C1A
.SECTION "ScrollTitleIntoView" FORCE
ScrollTitleIntoView:
    lda.b #$3C
DelayTitleScroll:
    pha
    jsl.l WaitForVBlank
    pla
    dec a
    bne DelayTitleScroll
    rep #$20
    lda.w #$FFC4
    sta.w wTitleBG1Y
    sep #$20
    jsl.l WaitForVBlank
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$07
    sta.l TM
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$01
    sta.w wBg3ScrollPending
    jsr.w ClearTitlePatterns
    jsl.l EnableVBlankLong
    lda.b #$01
RaiseTitleLevel:
    pha
    jsr.w ScrollTitleDiagonal
    jsr.w ScrollTitleDiagonal
    jsr.w ScrollTitleDiagonal
    pla
    sta.b dpDisplayControl
    sta.l INIDISP
    inc a
    cmp.b #$10
    bne RaiseTitleLevel
    lda.b #$78
HoldTitleScroll:
    pha
    jsr.w ScrollTitleDiagonal
    pla
    dec a
    bne HoldTitleScroll
    jsl.l RevealTitleColumns
    rep #$20
    lda.w #$FFC0
    sta.w wTextScrollY
    lda.w #$FFF0
    sta.w wTextScrollX
    sep #$20
    jsl.l WaitForVBlank
    lda.b #$03
    sta.l TM
    lda.b #$00
    sta.l TS
    lda.b #$02
    sta.l CGWSEL
    lda.b #$82
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    lda.b #$05
    sta.l CGADD
    lda.b #$00
    sta.l CGDATA
    sta.l CGDATA
    jsr.w QueueTitleBackground
    jsl.l WaitForVBlank
    lda.b #$04
    sta.l TS
    lda.b #$00
RaiseTitleGray:
    pha
    jsl.l WaitForVBlank
    jsl.l WaitForVBlank
    jsl.l WaitForVBlank
    pla
    pha
    sta.b dpTitleColor
    stz.b dpTitleHigh
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.b dpTitleColor
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.b dpTitleColor
    sta.b dpTitleColor
    sep #$20
    lda.b #$05
    sta.l CGADD
    lda.b dpTitleColor
    sta.l CGDATA
    lda.b dpTitleHigh
    sta.l CGDATA
    pla
    inc a
    cmp.b #$06
    bne RaiseTitleGray
    lda.b #$30
SettleTitle:
    pha
    jsr.w SettleTitleLayers
    pla
    dec a
    bne SettleTitle
    jsr.w SplitTitlePalette
    jsl.l BiasObjectPalettes
    jsr.w QueueTitleColors
    jsr.w QueueTitleDetails
    jsl.l WaitForVBlank
    lda.b #$13
    sta.l TM
    stz.w wBg3ScrollPending
    lda.b #$20
AdvanceTitleFade:
    pha
    jsl.l WaitForVBlank
    jsl.l WaitForVBlank
    jsr.w StepTitlePalette
    jsl.l WaitForVBlank
    pla
    dec a
    bne AdvanceTitleFade
ScrollTitleIntoViewEnd:
.ENDS

; Seed the cursor from service 0B. Count down from 600.
; Accept A, B or Start. Toggle only with a valid save.
.BANK 63 SLOT 0
.ORG $5D46
.SECTION "RunTitleSelection" FORCE
RunTitleSelection:
    jsl.l WaitForVBlank
    lda.b #$0F
    sta.b dpDisplayControl
    lda.b #$13
    sta.l TM
    lda.b #$04
    sta.l TS
    lda.b #$02
    sta.l CGWSEL
    lda.b #$82
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    jsr.w QueueTitleChoices
    lda.l wTitlePointer
    sta.w wTitleChoice
    ldx.w #$0258
CheckTitleTimeout:
    dex
    beq ExpireTitleSelection
    phx
    jsr.w PlaceTitleCursor
    jsl.l WaitForVBlank
    plx
    lda.w wPadRepeat
    bit.b #$80
    bne AcceptTitleSelection
    lda.w wTitleRepeatHi
    bit.b #$90
    bne AcceptTitleSelection
    and.b #$CF
    beq CheckTitleTimeout
    lda.l wTitlePointer
    beq ResumeTitleInput
    lda.w wTitleChoice
    eor.b #$01
    sta.w wTitleChoice
    phx
    jsr.w PlaceTitleCursor
    plx
ResumeTitleInput:
    bra CheckTitleTimeout
RunTitleSelectionEnd:
.ENDS

; Fade and return with the advance byte set and
; D58E selecting new game or load.
.BANK 63 SLOT 0
.ORG $5DAC
.SECTION "AcceptTitleSelection" FORCE
AcceptTitleSelection:
    lda.b #$0F
FadeOutTitle:
    pha
    jsl.l WaitForVBlank
    pla
    sta.l INIDISP
    sta.b dpDisplayControl
    dec a
    bne FadeOutTitle
    lda.b #$51
    sta.l BG1SC
    lda.b #$01
    sta.w wOpeningAdvance
    rep #$20
    lda.w #$0000
    sta.l wLayerScroll
    sta.l $7ED941
    sta.l wScrollOffsetX
    sta.l wScrollOffsetY
    sep #$20
    rtl
AcceptTitleSelectionEnd:
.ENDS

; Automatic timeout. Blank after the fade, wait for
; port 3 to clear and send the opening back to FF:3423.
.BANK 63 SLOT 0
.ORG $5DE0
.SECTION "ExpireTitleSelection" FORCE
ExpireTitleSelection:
    lda.w wSoundCommand
    bne ExpireTitleSelection
    lda.b #$80
    sta.w wSoundCommand
    lda.b #$10
    sta.w wSoundArgument
    lda.b #$00
    sta.w wTitleSoundLevel
    jsl.l SubmitSoundCommand
    lda.b #$0F
FadeAttractTitle:
    pha
    jsl.l WaitForVBlank
    pla
    sta.l INIDISP
    sta.b dpDisplayControl
    dec a
    bne FadeAttractTitle
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l NMITIMEN
WaitForTitlePort:
    lda.l APUIO3
    bne WaitForTitlePort
    stz.w wOpeningAdvance
    rtl
ExpireTitleSelectionEnd:
.ENDS

; Use OAM sprite zero. Y=98 for new game and A8 for load.
.BANK 63 SLOT 0
.ORG $5E21
.SECTION "PlaceTitleCursor" FORCE
PlaceTitleCursor:
    lda.w wTitleChoice
    beq PlaceNewGameCursor
    rep #$20
    lda.w #$A858
    sta.w wOamShadow
    lda.w #$3406
    sta.w wTitleCursorAttribute
    sep #$20
    rts
PlaceNewGameCursor:
    rep #$20
    lda.w #$9858
    sta.w wOamShadow
    lda.w #$3406
    sta.w wTitleCursorAttribute
    sep #$20
    rts
PlaceTitleCursorEnd:
.ENDS

; Advance sixteen components and queue the results.
.BANK 63 SLOT 0
.ORG $5E48
.SECTION "StepTitlePalette" FORCE
StepTitlePalette:
    ldx.w #$0000
    ldy.w #$0000
    stz.b $8F
    lda.b #$10
    sta.b dpLegendColorCount
    jsr.w DecreaseLegendChannels
    jsr.w QueueTitleColors
    rts
StepTitlePaletteEnd:
.ENDS

; Draw layout 0D at (104,72), skipping cursor slot zero.
.BANK 63 SLOT 0
.ORG $5E5B
.SECTION "BuildTitleSprite" FORCE
BuildTitleSprite:
    rep #$20
    lda.w #$0068
    sta.b dpLegendObjectX
    lda.w #$0048
    sta.b dpLegendObjectY
    lda.w #$2600
    sta.b dpLegendObjectFlags
    lda.w #$0004
    sta.b dpLegendObjectCursor
    sep #$20
    lda.b #$0D
    jsr.w BuildLegendObjects
    rts
BuildTitleSpriteEnd:
.ENDS

; Blank VRAM words 09D0..11FF before the reveal.
.BANK 63 SLOT 0
.ORG $5E79
.SECTION "ClearTitlePatterns" FORCE
ClearTitlePatterns:
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.w #$09D0
    sta.l VMADDL
    ldx.w #$0830
    lda.w #$0000
BlankTitlePattern:
    sta.l VMDATAL
    dex
    bne BlankTitlePattern
    sep #$20
    rts
ClearTitlePatternsEnd:
.ENDS

; Three descriptors draw both options and the lower row.
.BANK 63 SLOT 0
.ORG $5E98
.SECTION "QueueTitleChoices" FORCE
QueueTitleChoices:
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    sta.b $08,x
    sta.b $10,x
    stz.b $18,x
    lda.b #$FF
    sta.b $05,x
    sta.b $0D,x
    sta.b $15,x
    rep #$20
    lda.w #$526C
    sta.b $01,x
    lda.w #$532A
    sta.b $09,x
    lda.w #$52AC
    sta.b $11,x
    lda.w #$6321
    sta.b $03,x
    lda.w #$6341
    sta.b $0B,x
    lda.w #$6331
    sta.b $13,x
    lda.w #$0010
    sta.b $06,x
    lda.w #$0016
    sta.b $0E,x
    lda.w #$0010
    sta.b $16,x
    txa
    clc
    adc.w #$0018
    sta.b dpQueue0100Cursor
    sep #$20
    rts
QueueTitleChoicesEnd:
.ENDS

; Expand each BGR555 entry into one red byte and two
; words for masked green and blue.
.BANK 63 SLOT 0
.ORG $5EE5
.SECTION "SplitTitlePalette" FORCE
SplitTitlePalette:
    rep #$20
    lda.w #$BB25
    sta.b dpTitleComponents
    sep #$20
    phx
    ldy.w #$0000
    ldx.w #$0000
    lda.b #$10
    sta.b dpTitleRemaining
SplitTitleColor:
    rep #$20
    lda.l $EB0660,x
    sta.b dpTitleSourceWord
    sep #$20
    inx
    inx
    lda.b dpTitleSourceWord
    and.b #$1F
    sta (dpTitleComponents),y
    iny
    rep #$20
    lda.b dpTitleSourceWord
    and.w #$03E0
    sta (dpTitleComponents),y
    iny
    iny
    lda.b dpTitleSourceHi
    and.w #$007C
    sta (dpTitleComponents),y
    sep #$20
    iny
    iny
    dec.b dpTitleRemaining
    bne SplitTitleColor
    plx
    lda.b #$01
    sta.w wTitlePaletteActive
    rts
SplitTitlePaletteEnd:
.ENDS

; Queue 16 colors at CGRAM index B0.
.BANK 63 SLOT 0
.ORG $5F2D
.SECTION "QueueTitleColors" FORCE
QueueTitleColors:
    ldx.b dpQueue0100Cursor
    lda.b #$7E
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$B0
    sta.b $01,x
    rep #$20
    lda.w #$C125
    sta.b $03,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    rts
QueueTitleColorsEnd:
.ENDS

; Keep a second copy of the reveal graphics at 7F:8000
; and initialize scroll positions to -12.
.BANK 63 SLOT 0
.ORG $5F53
.SECTION "LoadTitleLayers" FORCE
LoadTitleLayers:
    rep #$20
    lda.w #$B0EF
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    jsr.w UnpackFourPlanes
    rep #$20
    ldx.w #$0000
CopyTitleSource:
    lda.l $7F13A0,x
    sta.l $7F8000,x
    inx
    inx
    cpx.w #$1060
    bne CopyTitleSource
    sep #$20
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.w #$FFF4
    sta.w wScrollPositions
    sta.w wTitleBG1Y
    sta.w $D943
    sta.w wTitleBG3Y
    sta.w wTextScrollX
    sta.w wTextScrollY
    lda.w #$0000
    sta.l VMADDL
    ldx.w #$0000
WriteTitleTile:
    lda.l $7F0000,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$2400
    bne WriteTitleTile
LoadTitleLayersEnd:
.ENDS

; Reorder five masks from EB:A9FC and add a sixth with
; all bits visible. Upload the source to two VRAM ranges.
.BANK 63 SLOT 0
.ORG $5FAF
.SECTION "PrepareTitleMasks" FORCE
PrepareTitleMasks:
    lda.w #$A9FC
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    jsr.w UnpackFourPlanes
    rep #$20
    ldx.w #$0000
CopyTitleMaskOne:
    lda.l $7F0040,x
    sta.l $7FA000,x
    inx
    inx
    cpx.w #$0020
    bne CopyTitleMaskOne
    ldx.w #$0000
CopyTitleMaskTwo:
    lda.l $7F0080,x
    sta.l $7FA020,x
    inx
    inx
    cpx.w #$0020
    bne CopyTitleMaskTwo
    ldx.w #$0000
CopyTitleMaskThree:
    lda.l $7F0020,x
    sta.l $7FA040,x
    inx
    inx
    cpx.w #$0020
    bne CopyTitleMaskThree
    ldx.w #$0000
CopyTitleMaskFour:
    lda.l $7F0060,x
    sta.l $7FA060,x
    inx
    inx
    cpx.w #$0020
    bne CopyTitleMaskFour
    ldx.w #$0000
CopyTitleMaskFive:
    lda.l $7F0000,x
    sta.l $7FA080,x
    inx
    inx
    cpx.w #$0020
    bne CopyTitleMaskFive
    ldx.w #$0000
FillTitleMask:
    lda.w #$FFFF
    sta.l $7FA0A0,x
    inx
    inx
    cpx.w #$0020
    bne FillTitleMask
    lda.w #$1200
    sta.l VMADDL
    ldx.w #$0000
WriteTitleLower:
    lda.l $7F0000,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0800
    bne WriteTitleLower
    lda.w #$6000
    sta.l VMADDL
    ldx.w #$0000
WriteTitleObjects:
    lda.l $7F0000,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0800
    bne WriteTitleObjects
PrepareTitleMasksEnd:
.ENDS

; Stash the first map at 7F:B000 for the reveal.
; Force priority in the 2800 map. Repeat EB:0600 twice.
.BANK 63 SLOT 0
.ORG $605C
.SECTION "LoadTitleMaps" FORCE
LoadTitleMaps:
    lda.w #$D8C8
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    jsr.w UnpackFourPlanes
    rep #$20
    ldx.w #$0000
CopyTitleMap:
    lda.l $7F0000,x
    sta.l $7FB000,x
    inx
    inx
    cpx.w #$0800
    bne CopyTitleMap
    lda.w #$5000
    sta.l VMADDL
    ldx.w #$0000
WriteTitleMapOne:
    lda.l $7F0000,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0800
    bne WriteTitleMapOne
    lda.w #$DA3A
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    jsr.w UnpackFourPlanes
    rep #$20
    lda.w #$5800
    sta.l VMADDL
    ldx.w #$0000
WriteTitleMapTwo:
    lda.l $7F0000,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0800
    bne WriteTitleMapTwo
    lda.w #$DE56
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    jsr.w UnpackFourPlanes
    rep #$20
    lda.w #$2800
    sta.l VMADDL
    ldx.w #$0000
WriteTitlePriorityMap:
    lda.l $7F0000,x
    and.w #$0003
    ora.w #$2000
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0800
    bne WriteTitlePriorityMap
    lda.w #$D484
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    jsr.w UnpackFourPlanes
    rep #$20
    lda.w #$3000
    sta.l VMADDL
    ldx.w #$0000
WriteTitleMapPatterns:
    lda.l $7F0000,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0A00
    bne WriteTitleMapPatterns
    sep #$20
    lda.b #$00
    sta.l CGADD
    ldx.w #$0000
LoadTitleColors:
    lda.l $EB0600,x
    sta.l CGDATA
    inx
    cpx.w #$0100
    bne LoadTitleColors
    ldx.w #$0000
RepeatTitleColors:
    lda.l $EB0600,x
    sta.l CGDATA
    inx
    cpx.w #$0100
    bne RepeatTitleColors
    rep #$20
    lda.w #$E0F8
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    jsr.w UnpackFourPlanes
    rts
LoadTitleMapsEnd:
.ENDS

; Alternate loader. Leave each block in bank 7F.
; Return long with the first palette half at 7F:0000.
.BANK 63 SLOT 0
.ORG $6153
.SECTION "StageTitleLayers" FORCE
StageTitleLayers:
    rep #$20
    lda.w #$B0EF
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    jsr.w UnpackFourPlanes
    rep #$20
    ldx.w #$0000
StageTitleBase:
    lda.l $7F0000,x
    sta.l $7F8000,x
    inx
    inx
    cpx.w #$2400
    bne StageTitleBase
    lda.w #$A9FC
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    jsr.w UnpackFourPlanes
    rep #$20
    ldx.w #$0000
StageTitleMasks:
    lda.l $7F0000,x
    sta.l $7F4000,x
    inx
    inx
    cpx.w #$0800
    bne StageTitleMasks
    lda.w #$D8C8
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    jsr.w UnpackFourPlanes
    rep #$20
    ldx.w #$0000
StageTitleMapOne:
    lda.l $7F0000,x
    sta.l $7F2000,x
    inx
    inx
    cpx.w #$0800
    bne StageTitleMapOne
    lda.w #$DA3A
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    jsr.w UnpackFourPlanes
    rep #$20
    ldx.w #$0000
StageTitleMapTwo:
    lda.l $7F0000,x
    sta.l $7F1000,x
    inx
    inx
    cpx.w #$0800
    bne StageTitleMapTwo
    lda.w #$D484
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    jsr.w UnpackFourPlanes
    rep #$20
    ldx.w #$0000
StageTitleMapTiles:
    lda.l $7F0000,x
    sta.l $7F2800,x
    inx
    inx
    cpx.w #$0A00
    bne StageTitleMapTiles
    lda.w #$E0F8
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b dpPlaneStream+2
    jsr.w UnpackFourPlanes
    rep #$20
    ldx.w #$0000
StageTitleMapThree:
    lda.l $7F0000,x
    sta.l $7F1800,x
    inx
    inx
    cpx.w #$0800
    bne StageTitleMapThree
    sep #$20
    ldx.w #$0000
StageTitlePalette:
    lda.l $EB0600,x
    sta.l $7F0000,x
    inx
    cpx.w #$0100
    bne StageTitlePalette
    rtl
StageTitleLayersEnd:
.ENDS

; Wait one frame and subtract four from both axes.
.BANK 63 SLOT 0
.ORG $6235
.SECTION "ScrollTitleDiagonal" FORCE
ScrollTitleDiagonal:
    jsl.l WaitForVBlank
    rep #$20
    lda.w wTextScrollX
    sec
    sbc.w #$0004
    sta.w wTextScrollX
    lda.w wTextScrollY
    sec
    sbc.w #$0004
    sta.w wTextScrollY
    sep #$20
    rts
ScrollTitleDiagonalEnd:
.ENDS

; Move two vertical offsets one pixel per frame.
.BANK 63 SLOT 0
.ORG $6252
.SECTION "SettleTitleLayers" FORCE
SettleTitleLayers:
    jsl.l WaitForVBlank
    rep #$20
    inc.w wTitleBG1Y
    inc.w wTextScrollY
    sep #$20
    rts
SettleTitleLayersEnd:
.ENDS

; Upload the last unpacked map to word 2800.
.BANK 63 SLOT 0
.ORG $6261
.SECTION "QueueTitleBackground" FORCE
QueueTitleBackground:
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7F
    sta.b $05,x
    rep #$20
    lda.w #$2800
    sta.b $01,x
    lda.w #$0000
    sta.b $03,x
    lda.w #$0800
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    rts
QueueTitleBackgroundEnd:
.ENDS

; Scatter seven short runs to the same map.
.BANK 63 SLOT 0
.ORG $6288
.SECTION "QueueTitleDetails" FORCE
QueueTitleDetails:
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    sta.b $08,x
    sta.b $10,x
    sta.b $18,x
    sta.b $20,x
    sta.b $28,x
    sta.b $30,x
    stz.b $38,x
    lda.b #$FF
    sta.b $05,x
    sta.b $0D,x
    sta.b $15,x
    sta.b $1D,x
    sta.b $25,x
    sta.b $2D,x
    sta.b $35,x
    rep #$20
    lda.w #$294F
    sta.b $01,x
    lda.w #$296E
    sta.b $09,x
    lda.w #$298F
    sta.b $11,x
    lda.w #$29AE
    sta.b $19,x
    lda.w #$29CE
    sta.b $21,x
    lda.w #$29EF
    sta.b $29,x
    lda.w #$2A0F
    sta.b $31,x
    lda.w #$6357
    sta.b $03,x
    lda.w #$635F
    sta.b $0B,x
    lda.w #$6369
    sta.b $13,x
    lda.w #$6373
    sta.b $1B,x
    lda.w #$637F
    sta.b $23,x
    lda.w #$638B
    sta.b $2B,x
    lda.w #$6395
    sta.b $33,x
    lda.w #$0008
    sta.b $06,x
    lda.w #$000A
    sta.b $0E,x
    lda.w #$000A
    sta.b $16,x
    lda.w #$000C
    sta.b $1E,x
    lda.w #$000C
    sta.b $26,x
    lda.w #$000A
    sta.b $2E,x
    lda.w #$0008
    sta.b $36,x
    txa
    clc
    adc.w #$0038
    sta.b dpQueue0100Cursor
    sep #$20
    rts
QueueTitleDetailsEnd:
.ENDS
