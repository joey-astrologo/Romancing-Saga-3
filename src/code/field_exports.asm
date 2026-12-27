; Preserve registers, D, DBR and status. Enter 6153 with
; D zero, DBR 7E, narrow A and wide index registers.
.BANK 63 SLOT 0
.ORG $0000
.SECTION "EnterTitleService" FORCE
EnterTitleService:
    php
    rep #$20
    pha
    sep #$20
    rep #$10
    phb
    phd
    phx
    phy
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsl.l StageTitleLayers
    sep #$20
    ply
    plx
    pld
    plb
    rep #$20
    pla
    plp
    rtl
EnterTitleServiceEnd:
.ENDS

; Clear DMA and mask the windows around C6:0004. Read
; RDNMI before re-enabling automatic input and NMI.
.BANK 63 SLOT 0
.ORG $0063
.SECTION "SubmitBlankedCommand" FORCE
SubmitBlankedCommand:
    stz.b dpPendingHdma
    jsl.l RunTransferFrame
    lda.b #$00
    sta.l NMITIMEN
    sta.l MDMAEN
    sta.l HDMAEN
    stz.b dpPendingHdma
    stz.b $08
    lda.b #$FF
    sta.l WH0
    sta.l WH2
    lda.b #$00
    sta.l WH1
    sta.l WH3
    jsl.l ProcessSoundCommand
    lda.l RDNMI
    lda.b #$81
    sta.l NMITIMEN
    jsl.l RunTransferFrame
    rtl
SubmitBlankedCommandEnd:
.ENDS

; Load the five selected graphics pages.
.BANK 63 SLOT 0
.ORG $0660
.SECTION "LoadFieldGraphicsLong" FORCE
LoadFieldGraphicsLong:
    jsr.w LoadFieldGraphicPages
    rtl
LoadFieldGraphicsLongEnd:
.ENDS

; Load seven rows beginning at CGRAM 10.
.BANK 63 SLOT 0
.ORG $0664
.SECTION "LoadFieldColorsLong" FORCE
LoadFieldColorsLong:
    jsr.w LoadFieldColorSet
    rtl
LoadFieldColorsLongEnd:
.ENDS

; Build the 2000 and 2200 block directories.
.BANK 63 SLOT 0
.ORG $0668
.SECTION "LoadBlockSetLong" FORCE
LoadBlockSetLong:
    jsr.w ExpandMapBlockSet
    rtl
LoadBlockSetLongEnd:
.ENDS

; Fill the plane first, then process the command stream.
.BANK 63 SLOT 0
.ORG $066C
.SECTION "DecodeLayoutLong" FORCE
DecodeLayoutLong:
    jsr.w DecodeFieldLayout
    rtl
DecodeLayoutLongEnd:
.ENDS

; Skip initialization to patch an existing plane.
.BANK 63 SLOT 0
.ORG $0670
.SECTION "PatchLayoutLong" FORCE
PatchLayoutLong:
    jsr.w PatchFieldLayout
    rtl
PatchLayoutLongEnd:
.ENDS

; Expand the flag mask and save the terrain stream.
.BANK 63 SLOT 0
.ORG $0674
.SECTION "DecodeFlagsLong" FORCE
DecodeFlagsLong:
    jsr.w DecodeFieldFlags
    rtl
DecodeFlagsLongEnd:
.ENDS

; Resume the second half of cell decoding.
.BANK 63 SLOT 0
.ORG $0678
.SECTION "DecodeTerrainLong" FORCE
DecodeTerrainLong:
    jsr.w DecodeFieldTerrain
    rtl
DecodeTerrainLongEnd:
.ENDS

; Apply chest state to map layers.
.BANK 63 SLOT 0
.ORG $0684
.SECTION "DrawChestsLong" FORCE
DrawChestsLong:
    jsr.w DrawMapChests
    rtl
DrawChestsLongEnd:
.ENDS

; Query the plane extent without drawing.
.BANK 63 SLOT 0
.ORG $0688
.SECTION "LayoutDimensionsLong" FORCE
LayoutDimensionsLong:
    jsr.w ReadLayoutDimensions
    rtl
LayoutDimensionsLongEnd:
.ENDS

; Test one of the packed F4EA bits.
.BANK 63 SLOT 0
.ORG $068C
.SECTION "ReadChestFlagLong" FORCE
ReadChestFlagLong:
    jsr.w ReadChestFlag
    rtl
ReadChestFlagLongEnd:
.ENDS

; Update a chest on the map and in the visible window.
.BANK 63 SLOT 0
.ORG $0690
.SECTION "DrawChestStageLong" FORCE
DrawChestStageLong:
    jsr.w DrawChestStage
    rtl
DrawChestStageLongEnd:
.ENDS

; Use the second tile of the selected pair.
.BANK 63 SLOT 0
.ORG $0694
.SECTION "SetActionTileLong" FORCE
SetActionTileLong:
    jsr.w SetActionTile
    rtl
SetActionTileLongEnd:
.ENDS

; Restore the first tile of the selected pair.
.BANK 63 SLOT 0
.ORG $0698
.SECTION "ResetActionTileLong" FORCE
ResetActionTileLong:
    jsr.w ResetActionTile
    rtl
ResetActionTileLongEnd:
.ENDS

; Event command clears the selected bit.
.BANK 63 SLOT 0
.ORG $069C
.SECTION "ClearChestFlagLong" FORCE
ClearChestFlagLong:
    jsr.w ClearChestFlag
    rtl
ClearChestFlagLongEnd:
.ENDS

; Event command sets the selected bit.
.BANK 63 SLOT 0
.ORG $06A0
.SECTION "SetChestFlagLong" FORCE
SetChestFlagLong:
    jsr.w SetChestFlag
    rtl
SetChestFlagLongEnd:
.ENDS

; Scan flag bit 08 for trigger coordinates.
.BANK 63 SLOT 0
.ORG $06A4
.SECTION "FindFieldTriggersLong" FORCE
FindFieldTriggersLong:
    jsr.w FindFieldTriggers
    rtl
FindFieldTriggersLongEnd:
.ENDS

; Decode the third layer word stream.
.BANK 63 SLOT 0
.ORG $06A8
.SECTION "LoadThirdGraphicsLong" FORCE
LoadThirdGraphicsLong:
    jsr.w LoadThirdGraphics
    rtl
LoadThirdGraphicsLongEnd:
.ENDS

; Load a 16-color row from EC:A000.
.BANK 63 SLOT 0
.ORG $06AC
.SECTION "LoadThirdColorsLong" FORCE
LoadThirdColorsLong:
    jsr.w LoadThirdColors
    rtl
LoadThirdColorsLongEnd:
.ENDS

; Toggle priority bits based on the cell mask.
.BANK 63 SLOT 0
.ORG $06B0
.SECTION "ApplyMapPriorityLong" FORCE
ApplyMapPriorityLong:
    jsr.w ApplyMapPriority
    rtl
ApplyMapPriorityLongEnd:
.ENDS

; Queue stamp 2E at fixed position 3206.
.BANK 63 SLOT 0
.ORG $06B8
.SECTION "DrawFixedStampLong" FORCE
DrawFixedStampLong:
    jsr.w DrawFixedStamp
    rtl
DrawFixedStampLongEnd:
.ENDS
