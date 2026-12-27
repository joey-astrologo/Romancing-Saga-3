; Clear direct bytes 02..E1 and the full OAM shadow.
; Keep the incoming selector at 52B4.
.BANK 42 SLOT 0
.ORG $802F
.SECTION "ClearSceneState" FORCE
ClearSceneState:
    lda.b #$7E
    pha
    plb
    lda.b #$01
    sta.l MEMSEL
    ldx.w #$0000
    lda.b #$E0
    sta.w $0603
    lda.b #$00
ClearSceneStateLoop14:
    sta.b $02,x
    inx
    dec.w $0603
    bne ClearSceneStateLoop14
    ldx.w #$2000
    stx.b eaStream
    lda.b #$7E
    sta.b eaStreamBank
    ldy.w #$0000
    lda.b #$00
ClearSceneStateLoop2A:
    sta [eaStream],y
    iny
    cpy.w #$0220
    bne ClearSceneStateLoop2A
    lda.b #$80
    sta.b $62
    lda.b #$E0
    ldx.w #$0000
ClearSceneStateLoop3B:
    sta.w wEaObjectY,x
    inx
    inx
    inx
    inx
    dec.b $62
    bne ClearSceneStateLoop3B
    lda.b eaRequest
    sta.w wEaSequence
ClearSceneStateEnd:
.ENDS

; Switch DBR to zero. Reset graphics and CPU ports,
; mirroring fields needed by subsequent VBlanks.
.BANK 42 SLOT 0
.ORG $807A
.SECTION "SetSceneRegisters" FORCE
SetSceneRegisters:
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
    sta.b eaMode
    lda.b #$00
    sta.w MOSAIC
    sta.b eaMosaic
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
    sta.b eaIncrement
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
    sta.b eaMain
    sta.w TS
    sta.b eaSub
    lda.b #$00
    sta.w TMW
    sta.w TSW
    lda.b #$30
    sta.w CGWSEL
    sta.b eaBlend
    lda.b #$00
    sta.w CGADSUB
    sta.b eaMath
    lda.b #$E0
    sta.w COLDATA
    sta.b eaFixedColor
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
SetSceneRegistersEnd:
.ENDS

; Initialize the affine matrix and upload sentinels.
; Play two sequences, plus a third for selector zero.
.BANK 42 SLOT 0
.ORG $81A8
.SECTION "PlayClosingScenes" FORCE
PlayClosingScenes:
    sep #$20
    lda.b #$7E
    pha
    plb
    lda.b #$FF
    sta.w wEaExtraTarget
    sta.w wEaVramWord
    stz.w wEaBlockReady
    rep #$20
    lda.w #$0100
    sta.l $7E06B0
    sta.l $7E06B6
    lda.w #$0000
    sta.l $7E06B2
    sta.l $7E06B4
    sep #$20
    lda.b #$C0
    sta.w $06AF
    jsr.w LoadFirstScene
    jsr.w LoadSecondScene
    lda.w wEaSequence
    bne PlayClosingScenesAt3E
    jsr.w LoadThirdScene
PlayClosingScenesAt3E:
    brl BlankAfterScenes
PlayClosingScenesEnd:
.ENDS

; Blank before restoring field VBlank vectors.
.BANK 42 SLOT 0
.ORG $A998
.SECTION "BlankAfterScenes" FORCE
BlankAfterScenes:
    lda.b #$80
    sta.l INIDISP
BlankAfterScenesEnd:
.ENDS

; Pull the original direct page, registers and caller flags.
.BANK 42 SLOT 0
.ORG $A9BE
.SECTION "LeaveClosingScenes" FORCE
LeaveClosingScenes:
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
LeaveClosingScenesEnd:
.ENDS

; Secondary transfer entry after the unconditional BRA.
; FF skips the variable-sized upload from 7E:380B.
.BANK 42 SLOT 0
.ORG $B42F
.SECTION "UploadExtraSceneBlock" FORCE
UploadExtraSceneBlock:
    lda.w wEaExtraTarget
    cmp.b #$FF
    beq FinishEaFrame
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    rep #$20
    lda.w wEaExtraTarget
    sta.l VMADDL
    lda.w #$380B
    sta.l A1TL0
    lda.w wEaExtraSize
    sta.l DASL0
    sep #$20
    lda.b #$7E
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    lda.b #$FF
    sta.w wEaExtraTarget
UploadExtraSceneBlockEnd:
.ENDS

; Emit the shadow in PPU latch order, including each
; low/high pair at the same port. Preserve DBR.
.BANK 42 SLOT 0
.ORG $B672
.SECTION "ApplySceneRegisters" FORCE
ApplySceneRegisters:
    phb
    lda.b #$7E
    pha
    plb
    lda.b eaBrightness
    sta.l INIDISP
    lda.b eaMode
    sta.l BGMODE
    lda.b eaMosaic
    sta.l MOSAIC
    lda.b eaMap1
    sta.l BG1SC
    lda.b eaMap2
    sta.l BG2SC
    lda.b eaX1
    sta.l BG1HOFS
    lda.b eaX1High
    sta.l BG1HOFS
    lda.b eaY1
    sta.l BG1VOFS
    lda.b eaY1High
    sta.l BG1VOFS
    lda.b eaX2
    sta.l BG2HOFS
    lda.b eaX2High
    sta.l BG2HOFS
    lda.b eaY2
    sta.l BG2VOFS
    lda.b eaY2High
    sta.l BG2VOFS
    lda.b eaX3
    sta.l BG3HOFS
    lda.b eaX3High
    sta.l BG3HOFS
    lda.b eaY3
    sta.l BG3VOFS
    lda.b eaY3High
    sta.l BG3VOFS
    lda.b eaIncrement
    sta.l VMAIN
    lda.b eaLayers12
    sta.l W12SEL
    lda.b eaLayers34
    sta.l W34SEL
    lda.b eaObjWindow
    sta.l WOBJSEL
    lda.b eaLeftEdge
    sta.l WH0
    lda.b eaRightEdge
    sta.l WH1
    lda.b eaWindowLogic
    sta.l WBGLOG
    lda.b eaObjLogic
    sta.l WOBJLOG
    lda.b eaMain
    sta.l TM
    lda.b eaSub
    sta.l TS
    lda.b eaMainWindow
    sta.l TMW
    lda.b eaSubWindow
    sta.l TSW
    lda.b eaBlend
    sta.l CGWSEL
    lda.b eaMath
    sta.l CGADSUB
    lda.b eaFixedColor
    sta.l COLDATA
    lda.b eaTransform
    sta.l M7SEL
    lda.b eaScaleX
    sta.l M7A
    lda.b eaScaleXHigh
    sta.l M7A
    lda.b eaShearX
    sta.l M7B
    lda.b eaShearXHigh
    sta.l M7B
    lda.b eaShearY
    sta.l M7C
    lda.b eaShearYHigh
    sta.l M7C
    lda.b eaScaleY
    sta.l M7D
    lda.b eaScaleYHigh
    sta.l M7D
    lda.b eaCenterX
    sta.l M7X
    lda.b eaCenterXHigh
    sta.l M7X
    lda.b eaCenterY
    sta.l M7Y
    lda.b eaCenterYHigh
    sta.l M7Y
    plb
    rts
ApplySceneRegistersEnd:
.ENDS

; Wait for the interrupt latch and consume one frame.
.BANK 42 SLOT 0
.ORG $B787
.SECTION "WaitSceneFrame" FORCE
WaitSceneFrame:
    lda.b eaFrameReady
    beq WaitSceneFrame
    stz.b eaFrameReady
    rts
WaitSceneFrameEnd:
.ENDS

; Generate symmetric pairs around an X,Y center.
; Scale the EB:E800 curve using the hardware multiplier.
; Clamp each edge and blank the uncovered lines.
.BANK 42 SLOT 0
.ORG $B78E
.SECTION "DrawSceneWindow" FORCE
DrawSceneWindow:
    php
    phx
    phy
    sep #$20
    stx.b $48
    stz.b $50
    lda.b #$FF
    sta.b $51
    stz.b $44
    stz.b $45
    lda.b $09
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.b $48
    sta.b $54
    sta.b $56
    sep #$20
    lda.b eaPacket
    sta.l WRMPYA
    ldx.w #$0000
DrawSceneWindowLoop2B:
    lda.l $EBE800,x
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.b $4A
    clc
    adc.b eaPacketBank
    bcc DrawSceneWindowAt44
    lda.b #$FF
DrawSceneWindowAt44:
    sta.b $4D
    lda.b eaPacketBank
    sec
    sbc.b $4A
    bcs DrawSceneWindowAt4F
    lda.b #$00
DrawSceneWindowAt4F:
    sta.b $4C
    lda.b $09
    clc
    adc.b $44
    bcs DrawSceneWindowAt6A
    sta.b $51
    ldy.b $56
    lda.b $4C
    sta.w $0000,y
    lda.b $4D
    sta.w $0001,y
    iny
    iny
    sty.b $56
DrawSceneWindowAt6A:
    lda.b $09
    sec
    sbc.b $44
    bcc DrawSceneWindowAt83
    sta.b $50
    ldy.b $54
    lda.b $4C
    sta.w $0000,y
    lda.b $4D
    sta.w $0001,y
    dey
    dey
    sty.b $54
DrawSceneWindowAt83:
    inc.b $44
    lda.b $45
DrawSceneWindowLoop87:
    inx
    cpx.w #$0100
    beq DrawSceneWindowAt97
    clc
    adc.b $07
    bcc DrawSceneWindowLoop87
    sta.b $45
    jmp.w DrawSceneWindowLoop2B
DrawSceneWindowAt97:
    inc.b $50
    ldx.b $48
    lda.b #$FF
DrawSceneWindowLoop9D:
    dec.b $50
    beq DrawSceneWindowAtAB
    sta.w $0000,x
    inx
    stz.w $0000,x
    inx
    bra DrawSceneWindowLoop9D
DrawSceneWindowAtAB:
    lda.b $51
    eor.b #$FF
    inc a
    sta.b $51
    ldx.b $48
    lda.b #$FF
DrawSceneWindowLoopB6:
    dec.b $51
    beq DrawSceneWindowAtC4
    sta.w $01FE,x
    dex
    stz.w $01FE,x
    dex
    bra DrawSceneWindowLoopB6
DrawSceneWindowAtC4:
    ply
    plx
    plp
    rts
DrawSceneWindowEnd:
.ENDS
