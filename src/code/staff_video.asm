; Set Mode 7, zero off-diagonal terms and scale 1/8
; around (128,112). Enable only BG1 and clear window masks.
.BANK 43 SLOT 0
.ORG $EF44
.SECTION "ConfigureStaffVideo" FORCE
ConfigureStaffVideo:
    lda.b #$03
    sta.l OBSEL
    lda.b #$00
    sta.l OAMADDL
    sta.l OAMADDH
    lda.b #$07
    sta.l BGMODE
    lda.b #$00
    sta.l MOSAIC
    sta.l BG1SC
    sta.l BG2SC
    sta.l BG3SC
    sta.l BG4SC
    sta.l BG12NBA
    sta.l BG34NBA
    sta.l BG1HOFS
    sta.l BG1HOFS
    sta.l BG1VOFS
    sta.l BG1VOFS
    sta.l BG2HOFS
    sta.l BG2HOFS
    sta.l BG2VOFS
    sta.l BG2VOFS
    sta.l BG3HOFS
    sta.l BG3HOFS
    sta.l BG3VOFS
    sta.l BG3VOFS
    sta.l BG4HOFS
    sta.l BG4HOFS
    sta.l BG4VOFS
    sta.l BG4VOFS
    ldx.w #$0000
    stx.w $1011
    stx.w $1013
    lda.b #$80
    sta.l VMAIN
    lda.b #$00
    sta.l VMADDL
    sta.l VMADDH
    sta.l M7SEL
    lda.b #$20
    sta.l M7A
    lda.b #$00
    sta.l M7A
    lda.b #$00
    sta.l M7B
    sta.l M7B
    sta.l M7C
    sta.l M7C
    lda.b #$20
    sta.l M7D
    lda.b #$00
    sta.l M7D
    lda.b #$80
    sta.l M7X
    lda.b #$00
    sta.l M7X
    lda.b #$70
    sta.l M7Y
    lda.b #$00
    sta.l M7Y
    lda.b #$00
    sta.l CGADD
    sta.l W12SEL
    sta.l W34SEL
    sta.l WOBJSEL
    sta.l WH0
    sta.l WH1
    sta.l WH2
    sta.l WH3
    sta.l WBGLOG
    sta.l WOBJLOG
    lda.b #$01
    sta.l TM
    sta.w $100A
    lda.b #$00
    sta.l TS
    sta.l TMW
    sta.l TSW
    lda.b #$30
    sta.l CGWSEL
    lda.b #$00
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    lda.b #$00
    sta.l SETINI
    lda.b #$FF
    sta.l WRIO
    lda.b #$00
    sta.l HTIMEL
    sta.l HTIMEH
    sta.l VTIMEL
    sta.l VTIMEH
    sta.l MDMAEN
    sta.l HDMAEN
    lda.b #$01
    sta.l MEMSEL
    rtl
ConfigureStaffVideoEnd:
.ENDS

; Fixed-source DMA from the zero byte immediately after
; RTL. Count FFFF leaves the last high byte untouched.
.BANK 43 SLOT 0
.ORG $F097
; Fixed-source DMA mode 1 alternates the ports for 65535 bytes.
; EB:F0D5 is a zero source, not another instruction after RTL.
.DEFINE StaffClearByte $F0D5
.SECTION "ClearStaffVram" FORCE
ClearStaffVram:
    lda.b #$00
    sta.l MDMAEN
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.w #$0000
    sta.l VMADDL
    lda.w #StaffClearByte
    sta.l A1TL0
    lda.w #$FFFF
    sta.l DASL0
    sep #$20
    lda.b #$09
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$EB
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rtl
ClearStaffVramEnd:
.ENDS

; Fill 256 colors with zero except color one. Send all
; 512 bytes to CGRAM using channel zero.
.BANK 43 SLOT 0
.ORG $F0D6
.SECTION "LoadStaffMonochrome" FORCE
LoadStaffMonochrome:
    lda.b #$00
    sta.l MDMAEN
    rep #$20
    lda.w #$0000
    tax
    ldy.w #$0100
ClearStaffColor:
    sta.w wC1Palette,x
    inx
    inx
    dey
    bne ClearStaffColor
    lda.w #$FFFF
    sta.w $CA02
    lda.w #$CA00
    sta.l A1TL0
    lda.w #$0200
    sta.l DASL0
    sep #$20
    lda.b #$00
    sta.l CGADD
    sta.l DMAP0
    lda.b #$22
    sta.l BBAD0
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rtl
LoadStaffMonochromeEnd:
.ENDS

; Static palette backup to 8200. No observed caller yet.
.BANK 43 SLOT 0
.ORG $F120
.SECTION "SaveStaffColors" FORCE
SaveStaffColors:
    rep #$20
    ldx.w #$0000
CopyStaffColor:
    lda.w wC1Palette,x
    sta.w $8200,x
    inx
    inx
    cpx.w #$0200
    bne CopyStaffColor
    sep #$20
    rtl
SaveStaffColorsEnd:
.ENDS

; Initialize C1 command 1B, set up layers, upload graphics
; and prepare 31 sprites before restoring NMI.
.BANK 43 SLOT 0
.ORG $F135
.SECTION "LoadEndScreen" FORCE
LoadEndScreen:
    jsl.l BlankBattleDisplay
    jsl.l EnterTitleService
    sep #$20
    rep #$10
    jsl.l ClearBattlePacket
    lda.b #$33
    sta.w wBattleBackdrop
    ldx.w #$0800
    stx.b staffSceneMode
    lda.b #$1B
    sta.w wBattleMessage
    jsl.l PresentBattle
    jsr.w ConfigureEndScreen
    jsr.w SetEndColors
    jsr.w TransferEndGraphics
    jsr.w CopyEndSprites
    lda.b battleFlags
    ora.b #$08
    sta.b battleFlags
    lda.l RDNMI
    lda.b #$81
    sta.l NMITIMEN
    lda.b #$01
    sta.b staffLight
    jsl.l FadeBattleIn
    rtl
LoadEndScreenEnd:
.ENDS

; Mode 1. BG1, BG3 and OBJ main, BG1 sub.
; Apply color math to BG3 and sprites.
.BANK 43 SLOT 0
.ORG $F17D
.SECTION "ConfigureEndScreen" FORCE
ConfigureEndScreen:
    lda.b #$09
    sta.l BGMODE
    lda.b #$02
    sta.l OBSEL
    lda.b #$71
    sta.l BG1SC
    lda.b #$78
    sta.l BG2SC
    lda.b #$24
    sta.l BG3SC
    sta.w $191F
    lda.b #$06
    sta.l BG12NBA
    lda.b #$03
    sta.l BG34NBA
    ldx.w #$FFE0
    stx.w $1017
    stx.w $191D
    ldx.w #$0006
    stx.w $191B
    lda.w $1015
    sta.l BG2VOFS
    lda.w $1016
    sta.l BG2VOFS
    lda.w $191B
    sta.l BG3HOFS
    lda.w $191B
    sta.l BG3HOFS
    lda.w $191D
    sta.l BG3VOFS
    lda.w $191D
    sta.l BG3VOFS
    lda.b #$15
    sta.l TM
    sta.w $100A
    lda.b #$01
    sta.l TS
    lda.b #$02
    sta.l CGWSEL
    lda.b #$94
    sta.l CGADSUB
    rts
ConfigureEndScreenEnd:
.ENDS

; Repeat palette entry 5F in the second half of two
; rows, preserving slot 8. Force the backdrop black.
.BANK 43 SLOT 0
.ORG $F1FF
.SECTION "SetEndColors" FORCE
SetEndColors:
    rep #$20
    ldx.w #$0012
CopyEndColor:
    lda.w $CABE
    sta.w $CAA0,x
    sta.w $CAC0,x
    inx
    inx
    cpx.w #$0020
    bne CopyEndColor
    stz.w wC1Palette
    sep #$20
    rts
SetEndColorsEnd:
.ENDS

; Read five six-byte records in D7. Copy from bank 7F
; to VRAM with paired low and high writes.
.BANK 43 SLOT 0
.ORG $F21A
.SECTION "TransferEndGraphics" FORCE
TransferEndGraphics:
    jsr.w BlankEndTile
    ldx.w #$EC7E
    stx.b staffSource
    lda.b #$D7
    sta.b staffSourceBank
    lda.b #$05
NextEndTransfer:
    pha
    lda.b #$00
    sta.l MDMAEN
    lda.b #$80
    sta.l VMAIN
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$7F
    sta.l A1B0
    rep #$20
    ldy.w #$0000
    lda [staffSource],y
    sta.l DASL0
    ldy.w #$0002
    lda [staffSource],y
    sta.l A1TL0
    ldy.w #$0004
    lda [staffSource],y
    sta.l VMADDL
    sep #$20
    lda.b #$01
    sta.l MDMAEN
    rep #$20
    lda.b staffSource
    clc
    adc.w #$0006
    sta.b staffSource
    sep #$20
    pla
    dec a
    bne NextEndTransfer
    rts
TransferEndGraphicsEnd:
.ENDS

; Clear the first 32 source bytes at 7F:4000.
.BANK 43 SLOT 0
.ORG $F27D
.SECTION "BlankEndTile" FORCE
BlankEndTile:
    rep #$20
    lda.w #$0000
    tax
ZeroEndTile:
    sta.l $7F4000,x
    inx
    inx
    cpx.w #$0020
    bne ZeroEndTile
    sep #$20
    rts
BlankEndTileEnd:
.ENDS

; Clear 544 bytes at CC00, then copy 31 four-byte
; OAM entries from D7:EC9C. High bits remain clear.
.BANK 43 SLOT 0
.ORG $F291
.SECTION "CopyEndSprites" FORCE
CopyEndSprites:
    rep #$20
    lda.w #$0000
    tax
ZeroEndOam:
    sta.w $CC00,x
    inx
    inx
    cpx.w #$0220
    bne ZeroEndOam
    sep #$20
    ldx.w #$CC00
    stx.b staffObjectPtr
    ldx.w #$EC9C
    stx.b staffSource
    lda.b #$D7
    sta.b staffSourceBank
    lda.b #$1F
NextEndSprite:
    pha
    ldy.w #$0000
    lda [staffSource],y
    ldy.w #$0000
    sta (staffObjectPtr),y
    ldy.w #$0001
    lda [staffSource],y
    ldy.w #$0001
    sta (staffObjectPtr),y
    rep #$20
    ldy.w #$0002
    lda [staffSource],y
    ldy.w #$0002
    sta (staffObjectPtr),y
    lda.b staffObjectPtr
    clc
    adc.w #$0004
    sta.b staffObjectPtr
    lda.b staffSource
    clc
    adc.w #$0004
    sta.b staffSource
    sep #$20
    pla
    dec a
    bne NextEndSprite
    rts
CopyEndSpritesEnd:
.ENDS
