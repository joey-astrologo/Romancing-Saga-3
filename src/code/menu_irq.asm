; Long-call trampoline. The dispatch reads 7E:0600 as its selector.
.BANK 5 SLOT 0
.ORG $0003
.SECTION "CallMenuService" FORCE
CallMenuService:
    jml.l DispatchMenuService
CallMenuServiceEnd:
.ENDS

; Select D=0600 and DBR=7E, saving full registers and the return S.
; Short services bypass the display takeover and share the final pulls.
.BANK 5 SLOT 0
.ORG $3000
.SECTION "DispatchMenuService" FORCE
DispatchMenuService:
    clc
    xce
    phb
    php
    rep #$20
    rep #$10
    pha
    phx
    phy
    phd
    lda.w #$0600
    tcd
    sep #$20
    lda.b #$7E
    pha
    plb
    tsx
    stx.w wMenuCallerStack
    lda.b menuService
    cmp.b #$02
    bne TestMenuService03
    jsr.w SaveMemberToReserve
    brl ReturnFromMenuService
TestMenuService03:
    cmp.b #$03
    bne TestMenuService04
    jsr.w RestoreMemberFromReserve
    brl ReturnFromMenuService
TestMenuService04:
    cmp.b #$04
    bne TestMenuService0B
    jsr.w RecountReserve
    brl ReturnFromMenuService
TestMenuService0B:
    cmp.b #$0B
    bne TestMenuClockService
    jsr.w CheckAnySave
    brl ReturnFromMenuService
TestMenuClockService:
    cmp.b #$0C
    bne InstallMenuVBlank
    jsr.w TickMenuPlayClock
    brl ReturnFromMenuService
DispatchMenuServiceEnd:
.ENDS

; Force blank and mask NMI. Save just the NMI slot, replace it with
; C5:F3C5 and leave the separate IRQ slot alone.
.BANK 5 SLOT 0
.ORG $304E
.SECTION "InstallMenuVBlank" FORCE
InstallMenuVBlank:
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l NMITIMEN
    rep #$20
    lda.l wNmiTargetLong
    sta.l wSavedNmiLong
    lda.w #MenuVBlank           ; Low word first. The caller has disabled NMI.
    sta.l wNmiTargetLong
    sep #$20
    lda.l wNmiTargetLong+$02
    sta.l wSavedNmiLong+$02
    lda.b #:MenuVBlank
    sta.l wNmiTargetLong+$02
InstallMenuVBlankEnd:
.ENDS

; Clear direct-page offsets 02..BB. Seed OAM high bits and move all
; 128 sprite Y bytes to E0. Zero 2048 odd bytes starting at 2B25.
.BANK 5 SLOT 0
.ORG $307B
.SECTION "ResetMenuBuffers" FORCE
ResetMenuBuffers:
    ldx.w #$0000
    lda.b #$BA
    sta.w $4F98
    lda.b #$00
ClearMenuDirectPage:
    sta.b $02,x
    inx
    dec.w $4F98
    bne ClearMenuDirectPage
    ldx.w #wMenuOam
    stx.b menuWorkPtr
    lda.b #$7E
    sta.b menuWorkPtr+2
    ldy.w #$0200
    lda.b #$00
ClearMenuOamHigh:
    sta [menuWorkPtr],y
    iny
    cpy.w #$0220
    bne ClearMenuOamHigh
    ldy.w #$0200
    lda.b #$02
    sta [menuWorkPtr],y
    ldy.w #$0212
    lda.b #$A8
    sta [menuWorkPtr],y
    ldy.w #$0213
    lda.b #$AA
SeedMenuOamBits:
    sta [menuWorkPtr],y
    iny
    cpy.w #$0219
    bne SeedMenuOamBits
    lda.b #$80
    sta.b menuSpriteCount
    lda.b #$E0
    ldx.w #$0000
HideNextMenuSprite:
    sta.w wMenuOam+$01,x
    inx
    inx
    inx
    inx
    dec.b menuSpriteCount
    bne HideNextMenuSprite
    ldy.w #$0001
    lda.b #$08
    sta.b menuClearPages
    stz.b menuClearIndex        ; Zero wraps after 256 decrements. Repeat for eight pages.
    lda.b #$00
ClearOddMenuBytes:
    sta.w wMenuTransferB,y
    iny
    iny
    dec.b menuClearIndex
    bne ClearOddMenuBytes
    dec.b menuClearPages
    bne ClearOddMenuBytes
ResetMenuBuffersEnd:
.ENDS

; DBR=00 for hardware stores. Clear scroll latches, initialize Mode 7
; identity matrix, reset window, color math, IRQ and DMA registers.
.BANK 5 SLOT 0
.ORG $30EA
.SECTION "ResetMenuRegisters" FORCE
ResetMenuRegisters:
    lda.b #$00
    pha
    plb
    lda.b #$03
    sta.w OBSEL
    lda.b #$00
    sta.w OAMADDL
    lda.b #$80
    sta.w OAMADDH
    lda.b #$01
    sta.w BGMODE
    sta.b menuVideoShadow+$01
    lda.b #$00
    sta.w MOSAIC
    sta.b menuVideoShadow+$02
    lda.b #$50
    sta.w BG1SC
    lda.b #$54
    sta.b menuVideoShadow+$03
    sta.w BG2SC
    sta.w BG3SC
    lda.b #$58
    sta.w BG4SC
    lda.b #$40
    sta.b menuVideoShadow+$04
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
    sta.b menuVideoShadow+$15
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
    sta.b menuVideoShadow+$1D
    sta.w TS
    sta.b menuVideoShadow+$1E
    lda.b #$00
    sta.w TMW
    sta.w TSW
    lda.b #$30
    sta.w CGWSEL
    sta.b menuVideoShadow+$21
    lda.b #$00
    sta.w CGADSUB
    sta.b menuVideoShadow+$22
    lda.b #$E0
    sta.w COLDATA
    sta.b menuVideoShadow+$23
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
ResetMenuRegistersEnd:
.ENDS

; Mode 5. After C4:0008, upload 2000 bytes at VRAM 7000, load a
; full palette and upload ED:A000 and ED:B500 to 6500 and 6F00.
.BANK 5 SLOT 0
.ORG $3217
.SECTION "UploadMenuVideo" FORCE
UploadMenuVideo:
    lda.b #$15
    sta.w BGMODE
    sta.b menuVideoShadow+$01
    lda.b #$03
    sta.w OBSEL
    lda.b #$30
    sta.w CGWSEL
    sta.b menuVideoShadow+$21
    lda.b #$00
    sta.w CGADSUB
    sta.b menuVideoShadow+$22
    lda.b #$40
    sta.w BG1SC
    lda.b #$44
    sta.b menuVideoShadow+$03
    sta.w BG2SC
    lda.b #$07
    sta.b menuVideoShadow+$04
    sta.w BG12NBA
    ldy.w #$8C80
    ldx.w #$8000
    lda.b #$7E
    xba
    lda.b #$ED
    jsl.l TradeServiceTwo               ; ED:8000 input and 7E:8C80 staging address.
    lda.b #$80
    sta.w VMAIN
    lda.b #$00
    sta.w VMADDL
    lda.b #$70
    sta.w VMADDH
    lda.b #$01
    sta.w DMAP0
    lda.b #$18
    sta.w BBAD0
    rep #$20
    lda.w #$8C80
    sta.w A1TL0
    lda.w #$2000
    sta.w DASL0
    sep #$20
    lda.b #$7E
    sta.w A1B0
    lda.b #$01
    sta.w MDMAEN
    lda.b #$00
    sta.w CGADD
    lda.b #$02
    sta.l DMAP0
    lda.b #$22
    sta.l BBAD0
    rep #$20
    lda.w #$9C00
    sta.l A1TL0
    lda.w #$0200
    sta.l DASL0
    sep #$20
    lda.b #$ED
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    stz.w CGDATA                ; Overwrite CGRAM entry zero after the full upload.
    stz.w CGDATA
    lda.b #$80
    sta.w VMAIN
    lda.b #$00
    sta.w VMADDL
    lda.b #$65
    sta.w VMADDH
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w #$A000
    sta.l A1TL0
    lda.w #$1500
    sta.l DASL0
    sep #$20
    lda.b #$ED
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$80
    sta.w VMAIN
    lda.b #$00
    sta.w VMADDL
    lda.b #$6F
    sta.w VMADDH
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w #$B500
    sta.l A1TL0
    lda.w #$0100
    sta.l DASL0
    sep #$20
    lda.b #$ED
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
UploadMenuVideoEnd:
.ENDS

; Return to DBR=7E. Use a fixed zero source at 0638 to clear 0800
; bytes at VRAM 4000 and 0020 bytes each at 0000 and 2000.
.BANK 5 SLOT 0
.ORG $332D
.SECTION "ClearMenuMaps" FORCE
ClearMenuMaps:
    sep #$20
    lda.b #$7E
    pha
    plb
    lda.b #$00
    sta.l VMADDL
    lda.b #$40
    sta.l VMADDH
    stz.b menuClearIndex
    stz.b $39
    lda.b #$09
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w #wMenuFillWord
    sta.l A1TL0
    lda.w #$0800
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$FF
    sta.w wMenuTransferA
    rep #$20
    lda.w #$0000
    sta.l VMADDL
    sep #$20
    ldx.w #$0000
    stx.b menuClearIndex
    lda.b #$09
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w #wMenuFillWord
    sta.l A1TL0
    lda.w #$0020
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rep #$20                    ; Reuse the previous channel control and fixed source.
    lda.w #$2000
    sta.l VMADDL
    lda.w #$0020
    sta.l DASL0
    sep #$20
    lda.b #$01
    sta.l MDMAEN
ClearMenuMapsEnd:
.ENDS

; Two calls to DE03 fill the same WRAM staging buffer. Send 0E40 bytes
; to VRAM word 0010 and 0980 to 2010 before applying overlays.
.BANK 5 SLOT 0
.ORG $33C4
.SECTION "UploadMenuStaging" FORCE
UploadMenuStaging:
    ldx.w #$F830
    stx.b menuWorkPtr
    lda.b #$FD
    sta.b menuWorkPtr+2
    ldx.w #$0000
    stx.b $0A
    lda.b #$39
    sta.b $06
    jsr.w RenderMenuString
    sep #$20
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w #$0010
    sta.l VMADDL
    lda.w #wMenuTransferB+4
    sta.l A1TL0
    lda.w #$0E40
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    ldx.w #$F8FF
    stx.b menuWorkPtr
    lda.b #$FD
    sta.b menuWorkPtr+2
    ldx.w #$0000
    stx.b $0A
    lda.b #$26
    sta.b $06
    jsr.w RenderMenuString
    rep #$20
    lda.w #$2010
    sta.l VMADDL
    lda.w #wMenuTransferB+4
    sta.l A1TL0
    lda.w #$0980
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
UploadMenuStagingEnd:
.ENDS

; Five ED transfers. The last two replace 0300 bytes at each previous
; upload start. Finish by clearing 3800 bytes from VRAM 4400.
.BANK 5 SLOT 0
.ORG $3446
.SECTION "OverlayMenuTiles" FORCE
OverlayMenuTiles:
    rep #$20
    lda.w #$0D30
    sta.l VMADDL
    lda.w #$B8A0
    sta.l A1TL0
    lda.w #$0180
    sta.l DASL0
    sep #$20
    lda.b #$ED
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rep #$20
    lda.w #$0530
    sta.l VMADDL
    lda.w #$BA20
    sta.l A1TL0
    lda.w #$0040
    sta.l DASL0
    sep #$20
    lda.b #$ED
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rep #$20
    lda.w #$04D0
    sta.l VMADDL
    lda.w #$C300
    sta.l A1TL0
    lda.w #$00C0
    sta.l DASL0
    sep #$20
    lda.b #$ED
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rep #$20
    lda.w #$0010
    sta.l VMADDL
    lda.w #$BA40
    sta.l A1TL0
    lda.w #$0300
    sta.l DASL0
    sep #$20
    lda.b #$ED
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rep #$20
    lda.w #$2010
    sta.l VMADDL
    lda.w #$BA40
    sta.l A1TL0
    lda.w #$0300
    sta.l DASL0
    sep #$20
    lda.b #$ED
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    sep #$20
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.w #$4400
    sta.l VMADDL
    sep #$20
    ldx.w #$0000
    stx.b menuClearIndex
    lda.b #$09
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w #wMenuFillWord
    sta.l A1TL0
    lda.w #$3800
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
OverlayMenuTilesEnd:
.ENDS

; Run selector-specific setup before initializing the window and color
; register shadows. Selector 0A takes a separate HDMA table.
.BANK 5 SLOT 0
.ORG $3541
.SECTION "ConfigureMenuWindows" FORCE
ConfigureMenuWindows:
    lda.b menuService
    cmp.b #$07
    beq TestMenuSetupTen
    cmp.b #$06
    beq SetupMenuZeroOrSix
    cmp.b #$00
    bne TestMenuSetupFive
SetupMenuZeroOrSix:
    jsr.w DrawInitialMenuPages
TestMenuSetupFive:
    lda.b menuService
    cmp.b #$05
    bne TestMenuSetupTen
    jsr.w DrawMenuSecondPage
TestMenuSetupTen:
    lda.b menuService
    cmp.b #$0A
    bne InitMenuWindowShadows
    jsr.w DrawTacticsPages
InitMenuWindowShadows:
    lda.b #$20
    sta.b menuVideoShadow+$16
    stz.b menuVideoShadow+$17
    lda.b #$82
    sta.b menuVideoShadow+$18
    lda.b #$80
    sta.b menuVideoShadow+$19
    lda.b #$00
    sta.b menuVideoShadow+$1A
    lda.b #$00
    sta.l WH2
    sta.l WH3
    lda.b #$13
    sta.b menuVideoShadow+$1F
    sta.b menuVideoShadow+$20
    lda.b #$8F
    sta.b menuVideoShadow+$23
    lda.b #$30
    sta.b menuVideoShadow+$21
    lda.b #$01
    sta.b menuVideoShadow+$22
    rep #$20
    lda.w #$0000
    sta.b menuVideoShadow+$05
    lda.w #$0000
    sta.b menuVideoShadow+$07
    lda.w #$0000
    sta.b menuVideoShadow+$09
    lda.w #$0000
    sta.b menuVideoShadow+$0B
    sep #$20
    lda.b menuService
    cmp.b #$0A
    bne ChooseWideWindow
ConfigureMenuWindowsEnd:
.ENDS

; Build direct WH2/WH3 line runs. Mode 05 uses the 216-line form.
; Mode 08 and 0A are static. Set channel 2 in the pending HDMA mask.
.BANK 5 SLOT 0
.ORG $35B0
.SECTION "PrepareMenuWindowHdma" FORCE
PrepareMenuWindowHdma:
    lda.b #$19                  ; Selector 0A, shorter line spans.
    sta.w wMenuWindowTable
    ldx.w #$00FF
    stx.w wMenuWindowTable+$01
    lda.b #$0E
    sta.w wMenuWindowTable+$03
    stx.w wMenuWindowTable+$04
    lda.b #$84
    sta.w wMenuWindowTable+$06
    ldx.w #$B447
    stx.w wMenuWindowTable+$07
    ldx.w #$B645
    stx.w wMenuWindowTable+$09
    ldx.w #$B744
    stx.w wMenuWindowTable+$0B
    stx.w wMenuWindowTable+$0D
    lda.b #$18
    sta.w wMenuWindowTable+$0F
    ldx.w #$B843
    stx.w wMenuWindowTable+$10
    lda.b #$85
    sta.w wMenuWindowTable+$12
    ldx.w #$B744
    stx.w wMenuWindowTable+$13
    stx.w wMenuWindowTable+$15
    ldx.w #$B645
    stx.w wMenuWindowTable+$17
    ldx.w #$B447
    stx.w wMenuWindowTable+$19
    ldx.w #$00FF
    stx.w wMenuWindowTable+$1B
    stz.w wMenuWindowTable+$1D
    brl SetWindowDmaChannel
ChooseWideWindow:
    lda.b menuService
    cmp.b #$08
    beq BuildLeftWindow
    ldx.w #$1511
    stx.w $3D3F
    lda.b #$43                  ; Runs of 67, 100, 4, 40 and 5 lines.
    sta.w wMenuWindowTable
    ldx.w #$00FF
    stx.w wMenuWindowTable+$01
    lda.b #$64
    sta.w wMenuWindowTable+$03
    stx.w wMenuWindowTable+$04
    lda.b #$84
    sta.w wMenuWindowTable+$06
    ldx.w #$EC88
    stx.w wMenuWindowTable+$07
    ldx.w #$EE86
    stx.w wMenuWindowTable+$09
    ldx.w #$EF85
    stx.w wMenuWindowTable+$0B
    stx.w wMenuWindowTable+$0D
    lda.b #$28
    sta.w wMenuWindowTable+$0F
    ldx.w #$F084
    stx.w wMenuWindowTable+$10
    lda.b #$85
    sta.w wMenuWindowTable+$12
    ldx.w #$EF85
    stx.w wMenuWindowTable+$13
    stx.w wMenuWindowTable+$15
    ldx.w #$EE86
    stx.w wMenuWindowTable+$17
    ldx.w #$EC88
    stx.w wMenuWindowTable+$19
    ldx.w #$00FF
    stx.w wMenuWindowTable+$1B
    stz.w wMenuWindowTable+$1D
    bra SetWindowDmaChannel
BuildLeftWindow:
    ldx.w #$1401
    stx.w $3D3F
    lda.b #$3B                  ; Selector 08, alternate left and right boundaries.
    sta.w wMenuWindowTable
    ldx.w #$00FF
    stx.w wMenuWindowTable+$01
    lda.b #$64
    sta.w wMenuWindowTable+$03
    stx.w wMenuWindowTable+$04
    lda.b #$84
    sta.w wMenuWindowTable+$06
    ldx.w #$6C08
    stx.w wMenuWindowTable+$07
    ldx.w #$6E06
    stx.w wMenuWindowTable+$09
    ldx.w #$6F05
    stx.w wMenuWindowTable+$0B
    stx.w wMenuWindowTable+$0D
    lda.b #$28
    sta.w wMenuWindowTable+$0F
    ldx.w #$7004
    stx.w wMenuWindowTable+$10
    lda.b #$85
    sta.w wMenuWindowTable+$12
    ldx.w #$6F05
    stx.w wMenuWindowTable+$13
    stx.w wMenuWindowTable+$15
    ldx.w #$6E06
    stx.w wMenuWindowTable+$17
    ldx.w #$6C08
    stx.w wMenuWindowTable+$19
    ldx.w #$00FF
    stx.w wMenuWindowTable+$1B
    stz.w wMenuWindowTable+$1D
SetWindowDmaChannel:
    lda.b #$01
    sta.l DMAP2
    lda.b #$28
    sta.l BBAD2
    rep #$20
    lda.w #wMenuWindowTable
    sta.l A1TL2
    sep #$20
    lda.b #$7E
    sta.l DASB2
    sta.l A1B2
    lda.b #$04
    sta.w wMenuHdmaMask
PrepareMenuWindowHdmaEnd:
.ENDS

; Mark the three DMA buffers and two CPU queues empty. Set brightness
; to one, enable NMI plus automatic input, then call DF49 twice.
.BANK 5 SLOT 0
.ORG $3750
.SECTION "EnableMenuVBlank" FORCE
EnableMenuVBlank:
    lda.b #$FF
    sta.w wMenuTransferB
    lda.b #$FF
    sta.w wMenuTransferC
    lda.b #$FF
    sta.w wMenuTransferA
    lda.b #$FF
    sta.w wMenuTiles
    lda.b #$FF
    sta.w wMenuColors
    lda.b #$00
    sta.b menuVideoShadow+$1E
    sta.b menuVideoShadow+$1D
    lda.b #$01
    sta.b menuVideoShadow
    sta.l INIDISP
    lda.b #$81
    sta.l NMITIMEN
    stz.b $06
    stz.b $0A
    jsr.w LoadMenuGraphic
    lda.b #$01
    sta.b $06
    lda.b #$01
    sta.b $0A
    jsr.w LoadMenuGraphic
EnableMenuVBlankEnd:
.ENDS

; Selector 05 enters the protagonist setup at 868F. The other targets
; are static. Mode 09 transfers control without pushing a return.
.BANK 5 SLOT 0
.ORG $378F
.SECTION "SelectMenuScreen" FORCE
SelectMenuScreen:
    lda.b menuService
    cmp.b #$01
    bne TestScreenCreation
    jsr.w OpenLoadMenu
    brl RestoreFieldVBlank
TestScreenCreation:
    cmp.b #$05
    bne TestScreenSix
    jsr.w OpenHeroGrid
    brl RestoreFieldVBlank
TestScreenSix:
    cmp.b #$06
    bne TestScreenWarehouse
    jsr.w EnterSpellService
    brl RestoreFieldVBlank
TestScreenWarehouse:
    cmp.b #$07
    bne TestScreenEight
    jsr.w OpenWarehouse                 ; Warehouse entry identified in the sibling Sage notes.
    brl RestoreFieldVBlank
TestScreenEight:
    cmp.b #$08
    bne TestScreenNine
    jsr.w RunShop
    brl RestoreFieldVBlank
TestScreenNine:
    cmp.b #$09
    bne TestScreenTen
    brl BeginMenuModeNine-$10000  ; Signed PC-relative displacement wraps within C5.
TestScreenTen:
    cmp.b #$0A
    bne BeginMenuSelectionLoop
    jsr.w OpenBattlePrep
    brl RestoreFieldVBlank
SelectMenuScreenEnd:
.ENDS

; Static default. Wait on the frame marker and query the menu selection.
.BANK 5 SLOT 0
.ORG $37D4
.SECTION "BeginMenuSelectionLoop" FORCE
BeginMenuSelectionLoop:
    jsr.w WaitMenuVBlank
SelectNextCommand:
    jsr.w ChooseMenuCommand
BeginMenuSelectionLoopEnd:
.ENDS

; Static BRL target for mode 09. Disable main and sub screen shadows.
.BANK 5 SLOT 0
.ORG $C075
.SECTION "BeginMenuModeNine" FORCE
BeginMenuModeNine:
    sep #$20
    lda.b #$00
    sta.b menuVideoShadow+$1D
    sta.b menuVideoShadow+$1E
    jsr.w HideMenuSprites
BeginMenuModeNineEnd:
.ENDS

; Wait for the blank display shadow to commit, disable interrupts,
; clear pending mask bytes, then restore the previous bank before the word.
.BANK 5 SLOT 0
.ORG $3854
.SECTION "RestoreFieldVBlank" FORCE
RestoreFieldVBlank:
    jsr.w WaitMenuVBlank
    jsr.w ConsolidateBag
    jsr.w WaitMenuVBlank
    lda.b #$80
    sta.l INIDISP
    sta.w wMenuBrightness
    jsr.w WaitMenuVBlank
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$00
    sta.w wMenuHdmaMask
    sta.w wMenuDmaMask
    sta.l MDMAEN
    sta.l HDMAEN
    lda.w wSavedNmiTarget+$02
    sta.l wNmiTargetLong+$02
    rep #$20
    lda.w wSavedNmiTarget
    sta.l wNmiTargetLong
    sep #$20
RestoreFieldVBlankEnd:
.ENDS

; Restore D, Y, X, A, P and DBR. PLB updates N and Z before RTL.
.BANK 5 SLOT 0
.ORG $3891
.SECTION "ReturnFromMenuService" FORCE
ReturnFromMenuService:
    rep #$20
    rep #$10
    pld
    ply
    plx
    pla
    plp
    plb
    rtl
ReturnFromMenuServiceEnd:
.ENDS

; Three flag and tick byte pairs. Increment only while the flag is set.
.BANK 5 SLOT 0
.ORG $38BA
.SECTION "TickMenuTimers" FORCE
TickMenuTimers:
    sep #$20
    lda.w wMenuTimerA
    beq TestSecondMenuTimer
    inc.w wMenuTimerA+$01
TestSecondMenuTimer:
    lda.w wMenuTimerB
    beq TestThirdMenuTimer
    inc.w wMenuTimerB+$01
TestThirdMenuTimer:
    lda.w wMenuTimerC
    beq MenuTimersDone
    inc.w wMenuTimerC+$01
MenuTimersDone:
    rts
TickMenuTimersEnd:
.ENDS

; Records at 3FDE contain address16, count8 and interleaved pairs of
; tile words. Write all first words, then all second words one row below.
.BANK 5 SLOT 0
.ORG $CC4E
.SECTION "DrainMenuTileRows" FORCE
DrainMenuTileRows:
    sep #$20
    lda.w wMenuTiles
    cmp.b #$FF
    beq MenuRowsDone
    ldy.w #$0000
ReadMenuRowAddress:
    lda.w wMenuTiles,y
    cmp.b #$FF
    beq InvalidateMenuRows
    rep #$20
    lda.w wMenuTiles,y
    sta.l VMADDL
    adc.w #$0020                ; Carry is clear from the non-FF compare.
    sta.b menuNextRow
    iny
    iny
    sep #$20
    lda.w wMenuTiles,y
    iny
    sta.b menuRowCount
    sta.b menuSecondRowCount
    tyx                         ; X walks the second word of each pair.
WriteUpperTile:
    lda.w wMenuTiles,y
    iny
    sta.l VMDATAL
    lda.w wMenuTiles,y
    iny
    iny
    iny
    sta.l VMDATAH
    dec.b menuRowCount
    bne WriteUpperTile
    rep #$20
    lda.b menuNextRow
    sta.l VMADDL
    sep #$20
WriteLowerTile:
    lda.w wMenuTiles+$02,x
    inx
    sta.l VMDATAL
    lda.w wMenuTiles+$02,x
    inx
    inx
    inx
    sta.l VMDATAH
    dec.b menuSecondRowCount
    bne WriteLowerTile
    bra ReadMenuRowAddress
InvalidateMenuRows:
    lda.b #$FF
    sta.w wMenuTiles
MenuRowsDone:
    rts
DrainMenuTileRowsEnd:
.ENDS

; Records at 3DDE contain CGRAM index, color count and pairs of bytes.
; An FF index ends the stream. Reset the first index to FF after use.
.BANK 5 SLOT 0
.ORG $CCBA
.SECTION "DrainMenuColors" FORCE
DrainMenuColors:
    sep #$20
    lda.w wMenuColors
    cmp.b #$FF
    beq MenuColorsDone
    ldy.w #$0000
ReadMenuColorIndex:
    lda.w wMenuColors,y
    cmp.b #$FF
    beq InvalidateMenuColors
    lda.w wMenuColors,y
    sta.l CGADD
    iny
    lda.w wMenuColors,y
    iny
    sta.b menuRowCount
WriteMenuColor:
    lda.w wMenuColors,y
    iny
    sta.l CGDATA
    lda.w wMenuColors,y
    iny
    sta.l CGDATA
    dec.b menuRowCount
    bne WriteMenuColor
    bra ReadMenuColorIndex
InvalidateMenuColors:
    lda.b #$FF
    sta.w wMenuColors
MenuColorsDone:
    rts
DrainMenuColorsEnd:
.ENDS

; Called by the foreground, including C5:3990. Increment at 60 ticks per
; second. Clamp only the hours field. This is separate from FieldVBlank.
.BANK 5 SLOT 0
.ORG $F327
.SECTION "TickMenuPlayClock" FORCE
TickMenuPlayClock:
    sep #$20
    inc.w wPlayFrames
    lda.w wPlayFrames
    cmp.b #$3C
    bcc MenuClockDone
    stz.w wPlayFrames
    inc.w wPlaySeconds
    lda.w wPlaySeconds
    cmp.b #$3C
    bcc MenuClockDone
    stz.w wPlaySeconds
    inc.w wPlayMinutes
    lda.w wPlayMinutes
    cmp.b #$3C
    bcc MenuClockDone
    stz.w wPlayMinutes
    inc.w wPlayHours
    lda.w wPlayHours
    cmp.b #$64
    bcc MenuClockDone
    lda.b #$63
    sta.w wPlayHours
MenuClockDone:
    rts
TickMenuPlayClockEnd:
.ENDS

; Save P and full registers. Set D=0600 even if interrupted at D=1200.
; Acknowledge RDNMI, force blank, signal the foreground and reset DMA.
; Upload OAM only when the second VRAM buffer is idle.
.BANK 5 SLOT 0
.ORG $F3C5
.SECTION "MenuVBlank" FORCE
MenuVBlank:
    php
    rep #$20
    pha
    rep #$10
    phx
    phy
    phb
    phd
    lda.w #$0600
    tcd
    sep #$20
    lda.b #$7E
    pha
    plb
    cmp.l RDNMI                 ; Explicit bank zero. No branch uses the comparison.
    lda.b #$80
    sta.l INIDISP
    sta.b menuFrameBlank
    lda.b #$00
    sta.l MDMAEN
    sta.l HDMAEN
    lda.w wMenuTransferB        ; OAM and buffer B share the frame budget.
    cmp.b #$FF
    bne DrainMenuVram
    lda.b #$00
    sta.l OAMADDL
    sta.l OAMADDH
    sta.l DMAP0
    lda.b #$04
    sta.l BBAD0
    rep #$20
    lda.w #wMenuOam
    sta.l A1TL0
    lda.w #$0220
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
MenuVBlankEnd:
.ENDS

; Each header has a VRAM word address and byte length before its data.
; Only the low address byte is tested and invalidated with FF.
.BANK 5 SLOT 0
.ORG $F428
.SECTION "DrainMenuVram" FORCE
DrainMenuVram:
    lda.b #$80
    sta.l VMAIN
    lda.w wMenuTransferA
    cmp.b #$FF
    beq TestMenuBufferB
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w wMenuTransferA
    sta.l VMADDL
    lda.w #wMenuTransferA+4
    sta.l A1TL0
    lda.w wMenuTransferA+$02
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$FF
    sta.w wMenuTransferA
TestMenuBufferB:
    lda.w wMenuTransferB
    cmp.b #$FF
    beq TestMenuBufferC
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w wMenuTransferB
    sta.l VMADDL
    lda.w #wMenuTransferB+4
    sta.l A1TL0
    lda.w wMenuTransferB+$02
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$FF
    sta.w wMenuTransferB
TestMenuBufferC:
    lda.w wMenuTransferC
    cmp.b #$FF
    beq FinishMenuVBlank
    lda.b #$01                  ; The opening leaves buffer C empty.
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w wMenuTransferC
    sta.l VMADDL
    lda.w #wMenuTransferC+4
    sta.l A1TL0
    lda.w wMenuTransferC+$02
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$FF
    sta.w wMenuTransferC
DrainMenuVramEnd:
.ENDS

; Trigger queued channel masks, CPU tile and palette updates, register
; shadows and timers. Sample pad one at 0603 and restore the native frame.
.BANK 5 SLOT 0
.ORG $F4E5
.SECTION "FinishMenuVBlank" FORCE
FinishMenuVBlank:
    lda.b menuDmaMask
    sta.l MDMAEN
    lda.b menuHdmaMask
    sta.l HDMAEN
    jsr.w DrainMenuTileRows
    jsr.w DrainMenuColors
    jsr.w CommitMenuVideo
    jsr.w TickMenuTimers
    rep #$20
    lda.l JOY1L                 ; Unlike the field path, there is no HVBJOY wait here.
    sta.b menuPadHeld
    sep #$20
    pld
    plb
    ply
    plx
    rep #$20
    pla
    plp
    rti
FinishMenuVBlankEnd:
.ENDS

; D=0600. Write display, background, scroll, window, color and Mode 7
; shadows. The scroll and matrix pairs share a latch address per word.
.BANK 5 SLOT 0
.ORG $F82E
.SECTION "CommitMenuVideo" FORCE
CommitMenuVideo:
    lda.b menuVideoShadow
    sta.l INIDISP
    lda.b menuVideoShadow+$01
    sta.l BGMODE
    lda.b menuVideoShadow+$02
    sta.l MOSAIC
    lda.b menuVideoShadow+$05
    sta.l BG1HOFS
    lda.b menuVideoShadow+$06
    sta.l BG1HOFS
    lda.b menuVideoShadow+$07
    sta.l BG1VOFS
    lda.b menuVideoShadow+$08
    sta.l BG1VOFS
    lda.b menuVideoShadow+$09
    sta.l BG2HOFS
    lda.b menuVideoShadow+$0A
    sta.l BG2HOFS
    lda.b menuVideoShadow+$0B
    sta.l BG2VOFS
    lda.b menuVideoShadow+$0C
    sta.l BG2VOFS
    lda.b menuVideoShadow+$0D
    sta.l BG3HOFS
    lda.b menuVideoShadow+$0E
    sta.l BG3HOFS
    lda.b menuVideoShadow+$0F
    sta.l BG3VOFS
    lda.b menuVideoShadow+$10
    sta.l BG3VOFS
    lda.b menuVideoShadow+$11
    sta.l BG4HOFS
    lda.b menuVideoShadow+$12
    sta.l BG4HOFS
    lda.b menuVideoShadow+$13
    sta.l BG4VOFS
    lda.b menuVideoShadow+$14
    sta.l BG4VOFS
    lda.b menuVideoShadow+$15
    sta.l VMAIN
    lda.b menuVideoShadow+$16
    sta.l W12SEL
    lda.b menuVideoShadow+$17
    sta.l W34SEL
    lda.b menuVideoShadow+$18
    sta.l WOBJSEL
    lda.b menuVideoShadow+$19
    sta.l WH0
    lda.b menuVideoShadow+$1A
    sta.l WH1
    lda.b menuVideoShadow+$1B
    sta.l WBGLOG
    lda.b menuVideoShadow+$1C
    sta.l WOBJLOG
    lda.b menuVideoShadow+$1D
    sta.l TM
    lda.b menuVideoShadow+$1E
    sta.l TS
    lda.b menuVideoShadow+$1F
    sta.l TMW
    lda.b menuVideoShadow+$20
    sta.l TSW
    lda.b menuVideoShadow+$21
    sta.l CGWSEL
    lda.b menuVideoShadow+$22
    sta.l CGADSUB
    lda.b menuVideoShadow+$23
    sta.l COLDATA
    lda.b menuVideoShadow+$24
    sta.l M7SEL
    lda.b menuVideoShadow+$25
    sta.l M7A
    lda.b menuVideoShadow+$26
    sta.l M7A
    lda.b menuVideoShadow+$27
    sta.l M7B
    lda.b menuVideoShadow+$28
    sta.l M7B
    lda.b menuVideoShadow+$29
    sta.l M7C
    lda.b menuVideoShadow+$2A
    sta.l M7C
    lda.b menuVideoShadow+$2B
    sta.l M7D
    lda.b menuVideoShadow+$2C
    sta.l M7D
    lda.b menuVideoShadow+$2D
    sta.l M7X
    lda.b menuVideoShadow+$2E
    sta.l M7X
    lda.b menuVideoShadow+$2F
    sta.l M7Y
    lda.b menuVideoShadow+$30
    sta.l M7Y
    lda.b menuVideoShadow+$03
    sta.l BG2SC
    lda.b menuVideoShadow+$04
    sta.l BG12NBA
    rts
CommitMenuVideoEnd:
.ENDS

; A8, D=0600. Consume the 80 marker left by MenuVBlank at 0605.
.BANK 5 SLOT 0
.ORG $F955
.SECTION "WaitMenuVBlank" FORCE
WaitMenuVBlank:
    lda.b menuFrameBlank
    beq WaitMenuVBlank
    stz.b menuFrameBlank
    rts
WaitMenuVBlankEnd:
.ENDS
