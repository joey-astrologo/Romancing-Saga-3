; Reset shared input, per-frame DMA lists and animation tasks.
; Initialize the 128 OAM entries and transfer the hidden sprites.
.BANK 3 SLOT 0
.ORG $008F
.SECTION "InitializeArmyScreen" FORCE
InitializeArmyScreen:
    jsr.w SetArmyVideoMode
    lda.b #$00
    sta.l $000400
    sta.b $F0
    sta.l $00045E
    sta.l $7FD959
    stz.b armyPanelFlags
    stz.b armyTextStyle
    stz.b armyPanelOpen
    stz.b armyOrderLock
    stz.b armySoundOptions
    stz.w $7F6A
    stz.b captionPaletteDirty
    stz.w $0C37
    stz.w wArmyTextCount
    stz.w wArmyExtraCount
    stz.b armyTextGrid
    lda.b #$2E
    sta.w $009D
    stz.b $F0
    ldx.w #$0000
    stx.b $2C
    stx.b $2E
    stx.b $30
    stx.b $40
    stx.b $42
    stx.b $44
    stx.b $00
    stx.b armyKeys
    stx.b armyPrevious
    stx.b $06
    stx.b $09
    stx.b $0C
    stx.b $0F
    stx.b $12
    stx.b $15
    stx.b $18
    stx.b $1B
    stx.b $1E
    stx.b $21
    stx.b $24
    stx.b $27
    stx.b armyTextY
    stx.b armyTextX
    stx.w $0080
    stx.w $8219
    stx.w $821B
    stx.w $821D
    ldx.w #$0000
    stx.b armyTextTile
    stx.b armyTextPriorTile
    ldx.w #$0000
    stx.b armyOrderListMode
    rep #$20
    ldx.w #$0000
    lda.w #$0001
InitializeArmyScreenLoop85:
    sta.w wArmyOam,x
    stz.w $3E27,x
    inx
    inx
    inx
    inx
    cpx.w #$0200
    bcc InitializeArmyScreenLoop85
    sep #$20
    stz.b armyOamIndex
    lda.b #$80
    jsr.w SetArmyLargeObjects
    jsr.w SendArmyObjects
    jsr.w ClearCaptionActors
    rts
InitializeArmyScreenEnd:
.ENDS

; Set up mode one, BG maps 7400, 7800 and 7C00 and
; the 7F register mirrors. Return with D at 0300.
.BANK 3 SLOT 0
.ORG $0133
.SECTION "SetArmyVideoMode" FORCE
SetArmyVideoMode:
    lda.b #$20
    sta.l OBSEL
    lda.b #$00
    sta.l OAMADDL
    sta.l OAMADDH
    sta.w $0001
    sta.w $0002
    lda.b #$09
    sta.l BGMODE
    sta.w $0003
    lda.b #$00
    sta.l MOSAIC
    sta.w $0004
    lda.b #$74
    sta.l BG1SC
    sta.w $0005
    lda.b #$78
    sta.l BG2SC
    sta.w $0006
    lda.b #$7C
    sta.l BG3SC
    sta.w $0007
    lda.b #$00
    sta.l BG4SC
    lda.b #$41
    sta.l BG12NBA
    lda.b #$06
    sta.l BG34NBA
    lda.b #$00
    sta.l BG1HOFS
    sta.l BG1HOFS
    sta.w $0008
    sta.w $0009
    sta.l BG1VOFS
    sta.l BG1VOFS
    sta.w $0010
    sta.w $0011
    sta.l BG2HOFS
    sta.l BG2HOFS
    sta.w $000A
    sta.w $000B
    sta.l BG2VOFS
    sta.l BG2VOFS
    sta.w $0012
    sta.w $0013
    sta.l BG3HOFS
    sta.l BG3HOFS
    sta.w $000C
    sta.w $000D
    sta.l BG3VOFS
    sta.l BG3VOFS
    sta.w $0014
    sta.w $0015
    sta.w $0036
    sta.w $0037
    sta.l BG4HOFS
    sta.l BG4HOFS
    sta.w $000E
    sta.w $000F
    sta.l BG4VOFS
    sta.l BG4VOFS
    sta.w $0016
    sta.w $0017
    lda.b #$80
    sta.l VMAIN
    sta.w $0018
    lda.b #$00
    sta.l VMADDL
    sta.l VMADDH
    sta.l M7SEL
    sta.w $0029
    sta.l M7A
    lda.b #$01
    sta.l M7A
    sta.w $002B
    lda.b #$00
    sta.w $002A
    sta.l M7B
    sta.l M7B
    sta.w $002C
    sta.w $002D
    sta.l M7C
    sta.l M7C
    sta.w $002E
    sta.w $002F
    sta.l M7D
    sta.w $0030
    lda.b #$01
    sta.l M7D
    sta.w $0031
    lda.b #$00
    sta.l M7X
    sta.l M7X
    sta.w $0032
    sta.w $0033
    sta.l M7Y
    sta.l M7Y
    sta.w $0034
    sta.w $0035
    sta.l CGADD
    sta.l W12SEL
    sta.w $0019
    sta.l W34SEL
    sta.w $001A
    sta.l WOBJSEL
    sta.w $001B
    sta.l WH0
    sta.l WH1
    sta.l WH2
    sta.l WH3
    sta.w $001C
    sta.w $001D
    sta.w $001E
    sta.w $001F
    sta.l WBGLOG
    sta.w $0020
    sta.l WOBJLOG
    sta.w $0021
    lda.b #$13
    sta.l TM
    sta.w $0022
    lda.b #$17
    sta.l TMW
    sta.w $0024
    lda.b #$04
    sta.l TS
    sta.w $0023
    sta.l TSW
    sta.w $0025
    lda.b #$00
    sta.l CGWSEL
    sta.w $0026
    lda.b #$00
    sta.l CGADSUB
    sta.w $0027
    lda.b #$E0
    sta.l COLDATA
    sta.w $0028
    lda.b #$00
    sta.l SETINI
    lda.b #$00
    sta.l $002183
    lda.b #$01
    sta.l NMITIMEN
    lda.b #$FF
    sta.l WRIO
    lda.b #$00
    sta.l WRMPYA
    sta.l WRMPYB
    sta.l WRDIVL
    sta.l WRDIVH
    sta.l WRDIVB
    sta.l HTIMEL
    sta.l HTIMEH
    sta.l VTIMEL
    sta.l VTIMEH
    sta.l MDMAEN
    sta.w $0041
    sta.l HDMAEN
    sta.w $0042
    lda.b #$01
    sta.l MEMSEL
    rep #$20
    lda.w #$0300
    tcd
    sep #$20
    rts
SetArmyVideoModeEnd:
.ENDS

; Write the PPU mirrors during VBlank. M7B high and M7C high
; both use 002F. Set HDMA before restoring the screen level.
.BANK 3 SLOT 0
.ORG $0351
.SECTION "CommitArmyRegisters" FORCE
CommitArmyRegisters:
    lda.w $0003
    sta.l BGMODE
    lda.w $0004
    sta.l MOSAIC
    lda.w $0005
    sta.l BG1SC
    lda.w $0008
    sta.l BG1HOFS
    lda.w $0009
    sta.l BG1HOFS
    lda.w $0010
    sta.l BG1VOFS
    lda.w $0011
    sta.l BG1VOFS
    lda.w $000A
    sta.l BG2HOFS
    lda.w $000B
    sta.l BG2HOFS
    lda.w $0012
    sta.l BG2VOFS
    lda.w $0013
    sta.l BG2VOFS
    lda.w $000C
    sta.l BG3HOFS
    lda.w $000D
    sta.l BG3HOFS
    lda.w $0014
    sta.l BG3VOFS
    lda.w $0015
    sta.l BG3VOFS
    lda.w $000E
    sta.l BG4HOFS
    lda.w $000F
    sta.l BG4HOFS
    lda.w $0016
    sta.l BG4VOFS
    lda.w $0017
    sta.l BG4VOFS
    lda.w $0029
    sta.l M7SEL
    lda.w $002A
    sta.l M7A
    lda.w $002B
    sta.l M7A
    lda.w $002C
    sta.l M7B
    lda.w $002F
    sta.l M7B
    lda.w $002E
    sta.l M7C
    lda.w $002F
    sta.l M7C
    lda.w $0030
    sta.l M7D
    lda.w $0031
    sta.l M7D
    lda.w $0032
    sta.l M7X
    lda.w $0033
    sta.l M7X
    lda.w $0034
    sta.l M7Y
    lda.w $0035
    sta.l M7Y
    lda.w $0019
    sta.l W12SEL
    lda.w $001A
    sta.l W34SEL
    lda.w $001B
    sta.l WOBJSEL
    lda.w $001C
    sta.l WH0
    lda.w $001D
    sta.l WH1
    lda.w $001E
    sta.l WH2
    lda.w $001F
    sta.l WH3
    lda.w $0020
    sta.l WBGLOG
    lda.w $0021
    sta.l WOBJLOG
    lda.w $0022
    sta.l TM
    lda.w $0023
    sta.l TS
    lda.w $0024
    sta.l TMW
    lda.w $0025
    sta.l TSW
    lda.w $0026
    sta.l CGWSEL
    lda.w $0027
    sta.l CGADSUB
    lda.w $0028
    sta.l COLDATA
    lda.w $0042
    sta.l HDMAEN
    lda.w $0000
    sta.l INIDISP
    rts
CommitArmyRegistersEnd:
.ENDS

; Save 256 colors, 54 register bytes and the XY words of
; the first fifteen objects. Skip tile attributes.
.BANK 3 SLOT 0
.ORG $04B0
.SECTION "SnapshotArmyScreen" FORCE
SnapshotArmyScreen:
    rep #$20
    ldx.w #$0000
SnapshotArmyScreenLoop05:
    lda.w wCaptionPalette,x
    sta.w wCaptionBaseColors,x
    inx
    inx
    cpx.w #$0200
    bcc SnapshotArmyScreenLoop05
    lda.w #$0036
    sec
    sbc.w #$0000
    sta.b $2C
    sep #$20
    ldx.w #$0000
SnapshotArmyScreenLoop20:
    lda.w $0000,x
    sta.w $0044,x
    inx
    dec.b $2C
    bne SnapshotArmyScreenLoop20
    rep #$20
    ldx.w #$000F
    stx.b $2C
    ldx.w #$0000
SnapshotArmyScreenLoop35:
    lda.w wArmyOam,x
    sta.w $4045,x
    inx
    inx
    inx
    inx
    dec.b $2C
    bne SnapshotArmyScreenLoop35
    sep #$20
    rts
SnapshotArmyScreenEnd:
.ENDS

; Use the saved 37FD palette for both buffers and queue CGRAM.
; Restore register state and object positions.
.BANK 3 SLOT 0
.ORG $04F6
.SECTION "RestoreArmyScreen" FORCE
RestoreArmyScreen:
    rep #$20
    ldx.w #$0000
RestoreArmyScreenLoop05:
    lda.w wCaptionSavedColors,x
    sta.w wCaptionBaseColors,x
    sta.w wCaptionPalette,x
    inx
    inx
    cpx.w #$0200
    bcc RestoreArmyScreenLoop05
    lda.w #$0036
    sec
    sbc.w #$0000
    sta.b $2C
    sep #$20
    ldx.w #$0000
RestoreArmyScreenLoop23:
    lda.w $0044,x
    sta.w $0000,x
    inx
    dec.b $2C
    bne RestoreArmyScreenLoop23
    rep #$20
    ldx.w #$000F
    stx.b $2C
    ldx.w #$0000
RestoreArmyScreenLoop38:
    lda.w $4045,x
    sta.w wArmyOam,x
    inx
    inx
    inx
    inx
    dec.b $2C
    bne RestoreArmyScreenLoop38
    sep #$20
    inc.b captionPaletteDirty
    rts
RestoreArmyScreenEnd:
.ENDS

; Copy eight blocks of 56 scanline bytes for each dirty channel.
; Clear the two pending bits independently.
.BANK 3 SLOT 0
.ORG $0541
.SECTION "PublishArmyBands" FORCE
PublishArmyBands:
    lda.b #$02
    bit.b armyPanelFlags
    beq PublishArmyBandsAt48
    ldx.w #$0000
    rep #$20
PublishArmyBandsLoop0B:
    lda.w $B959,x
    sta.w wArmyPanelEdges,x
    lda.w $B991,x
    sta.w $0F05,x
    lda.w $B9C9,x
    sta.w $0F3D,x
    lda.w $BA01,x
    sta.w $0F75,x
    lda.w $BA39,x
    sta.w $0FAD,x
    lda.w $BA71,x
    sta.w $0FE5,x
    lda.w $BAA9,x
    sta.w $101D,x
    lda.w $BAE1,x
    sta.w $1055,x
    inx
    inx
    cpx.w #$0038
    bcc PublishArmyBandsLoop0B
    sep #$20
    lda.b #$02
    trb.b armyPanelFlags
PublishArmyBandsAt48:
    lda.b #$04
    bit.b armyPanelFlags
    beq PublishArmyBandsAt90
    ldx.w #$0000
    rep #$20
PublishArmyBandsLoop53:
    lda.w $BB59,x
    sta.w wArmyPanelColors,x
    lda.w $BB91,x
    sta.w $111A,x
    lda.w $BBC9,x
    sta.w $1152,x
    lda.w $BC01,x
    sta.w $118A,x
    lda.w $BC39,x
    sta.w $11C2,x
    lda.w $BC71,x
    sta.w $11FA,x
    lda.w $BCA9,x
    sta.w $1232,x
    lda.w $BCE1,x
    sta.w $126A,x
    inx
    inx
    cpx.w #$0038
    bcc PublishArmyBandsLoop53
    sep #$20
    lda.b #$04
    trb.b armyPanelFlags
PublishArmyBandsAt90:
    rts
PublishArmyBandsEnd:
.ENDS

; Transfer all 512 palette bytes on channel zero if dirty.
.BANK 3 SLOT 0
.ORG $05D2
.SECTION "UploadArmyColors" FORCE
UploadArmyColors:
    lda.b captionPaletteDirty
    beq UploadArmyColorsAt34
    stz.b captionPaletteDirty
    rep #$20
    lda.w #$35FD
    sta.l A1TL0
    lda.w #$0200
    sta.l DASL0
    sep #$20
    lda.b #$00
    sta.l CGADD
    sta.l DMAP0
    lda.b #$22
    sta.l BBAD0
    lda.b #$7F
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
UploadArmyColorsAt34:
    rts
UploadArmyColorsEnd:
.ENDS

; Defer while the sound mailbox is busy. Send F0 and disable
; interrupts and DMA before jumping to the reset mirror.
.BANK 3 SLOT 0
.ORG $0607
.SECTION "RequestArmyReset" FORCE
RequestArmyReset:
    sep #$20
    lda.l cpuMailbox
    bne RequestArmyResetAt24
    lda.b #$F0
    sta.l cpuMailbox
    jsl.l ProcessSoundCommand
    lda.b #$00
    sta.l NMITIMEN
    sta.l MDMAEN
    sta.l HDMAEN
    jml.l $00FF00
RequestArmyResetAt24:
    rts
RequestArmyResetEnd:
.ENDS
