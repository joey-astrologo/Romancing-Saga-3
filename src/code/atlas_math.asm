; Mix persistent words with the PPU latch and counter reads. Preserve P.
.BANK 5 SLOT 0
.ORG $1FAA
.SECTION "SampleAtlasNoise" FORCE
SampleAtlasNoise:
    php
    rep #$20
    lda.w wAtlasMixB
    adc.w wAtlasMixA
    rol a
    ror.w wAtlasMixB
    adc.w wAtlasMixB
    sta.w wAtlasMixB
    adc.l SLHV
    adc.l STAT77
    adc.l OPHCT
    sta.w wAtlasMixA
    ror.w wAtlasMixA
    rol a
    adc.w wAtlasMixA
    sta.w wAtlasRandom
    sep #$20
    lda.w wAtlasRandom
    plp
    rts
SampleAtlasNoiseEnd:
.ENDS

; Fold a 512-step turn into 128 pairs at D9:C200. Swap and negate
; by quadrant. Input 06, signed outputs 06 and 0A. Preserve X and P.
.BANK 5 SLOT 0
.ORG $1FDD
.SECTION "AtlasRotationPair" FORCE
AtlasRotationPair:
    phx
    php
    rep #$20
    lda.b $06
    and.w #$007F
    asl a
    asl a
    tax
    lda.b $06
    asl.b $06
    rol a
    xba
    and.w #$01FF
    sta.b $06
    lda.l $D9C200,x
    sta.b $0A
    lda.l $D9C202,x
    sta.b $0E
    lda.b $06
    beq AtlasRotationPairAt65
    cmp.w #$0001
    bne AtlasRotationPairAt3E
    lda.b $0A
    ldx.b $0E
    sta.b $0E
    stx.b $0A
    lda.w #$FFFF
    eor.b $0A
    inc a
    sta.b $0A
    bra AtlasRotationPairAt65
AtlasRotationPairAt3E:
    cmp.w #$0002
    bne AtlasRotationPairAt55
    lda.w #$FFFF
    eor.b $0A
    inc a
    sta.b $0A
    lda.w #$FFFF
    eor.b $0E
    inc a
    sta.b $0E
    bra AtlasRotationPairAt65
AtlasRotationPairAt55:
    lda.b $0A
    ldx.b $0E
    sta.b $0E
    stx.b $0A
    lda.w #$FFFF
    eor.b $0E
    inc a
    sta.b $0E
AtlasRotationPairAt65:
    lda.b $0A
    sta.b $06
    lda.b $0E
    sta.b $0A
    plp
    plx
    rts
AtlasRotationPairEnd:
.ENDS

; Multiply word 06 by byte 0A using two hardware products. Result 06..08.
.BANK 5 SLOT 0
.ORG $204D
.SECTION "AtlasMultiply" FORCE
AtlasMultiply:
    php
    sep #$20
    lda.b $0A
    sta.l WRMPYA
    lda.b $06
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l RDMPYL
    sta.b $06
    lda.l $004217
    sta.b $0C
    lda.b $07
    sta.l WRMPYB
    lda.b $0C
    sta.b $07
    stz.b $08
    rep #$20
    clc
    lda.l RDMPYL
    adc.b $07
    sta.b $07
    plp
    rts
AtlasMultiplyEnd:
.ENDS

; Two restoring steps per loop. Quotient in 06, remainder in 0A.
.BANK 5 SLOT 0
.ORG $2085
.SECTION "AtlasDivide16" FORCE
AtlasDivide16:
    php
    phx
    rep #$20
    lda.w #$0000
    sta.b $08
    ldx.w #$0008
AtlasDivide16Loop0C:
    asl.b $08
    asl.b $06
    rol a
    cmp.b $0A
    bcc AtlasDivide16At19
    sbc.b $0A
    inc.b $08
AtlasDivide16At19:
    asl.b $08
    asl.b $06
    rol a
    cmp.b $0A
    bcc AtlasDivide16At26
    sbc.b $0A
    inc.b $08
AtlasDivide16At26:
    dex
    bne AtlasDivide16Loop0C
    sta.b $0A
    lda.b $08
    sta.b $06
    plx
    plp
    rts
AtlasDivide16End:
.ENDS

; Divide unsigned 06..08 by 0A..0C. Preserve remainder in 3C..3F.
.BANK 5 SLOT 0
.ORG $20B7
.SECTION "AtlasDivide24" FORCE
AtlasDivide24:
    php
    sep #$20
    stz.b $09
    stz.b $0D
    rep #$20
    phx
    stz.b $38
    stz.b $3A
    stz.b $3C
    stz.b $3E
    ldx.w #$000C
AtlasDivide24Loop15:
    asl.b $38
    rol.b $3A
    asl.b $06
    sep #$20
    rol.b $08
    rep #$20
    rol.b $3C
    rol.b $3E
    sec
    lda.b $3C
    sbc.b $0A
    lda.b $3E
    sbc.b $0C
    bcc AtlasDivide24At3E
    sta.b $3E
    lda.b $3C
    sbc.b $0A
    sta.b $3C
    inc.b $38
    bne AtlasDivide24At3E
    inc.b $3A
AtlasDivide24At3E:
    asl.b $38
    rol.b $3A
    asl.b $06
    sep #$20
    rol.b $08
    rep #$20
    rol.b $3C
    rol.b $3E
    sec
    lda.b $3C
    sbc.b $0A
    lda.b $3E
    sbc.b $0C
    bcc AtlasDivide24At67
    sta.b $3E
    lda.b $3C
    sbc.b $0A
    sta.b $3C
    inc.b $38
    bne AtlasDivide24At67
    inc.b $3A
AtlasDivide24At67:
    dex
    bne AtlasDivide24Loop15
    lda.b $38
    sta.b $06
    lda.b $3A
    sta.b $08
    plx
    plp
    rts
AtlasDivide24End:
.ENDS

; Static full-width variant. Note the absolute 060A read of the low
; divisor half. Requires the service direct page and a WRAM mirror.
.BANK 5 SLOT 0
.ORG $212C
.SECTION "AtlasDivide32" FORCE
AtlasDivide32:
    php
    rep #$20
    phx
    stz.b $38
    stz.b $3A
    stz.b $3C
    stz.b $3E
    ldx.w #$0020
AtlasDivide32Loop0F:
    asl.b $38
    rol.b $3A
    asl.b $06
    rol.b $08
    rol.b $3C
    rol.b $3E
    sec
    lda.b $3C
    sbc.w $060A
    lda.b $3E
    sbc.b $0C
    bcc AtlasDivide32At35
    sta.b $3E
    lda.b $3C
    sbc.b $0A
    sta.b $3C
    inc.b $38
    bne AtlasDivide32At35
    inc.b $3A
AtlasDivide32At35:
    dex
    bne AtlasDivide32Loop0F
    lda.b $38
    sta.b $06
    lda.b $3A
    sta.b $08
    plx
    plp
    rts
AtlasDivide32End:
.ENDS

; Copy the video shadows including all Mode 7 two-write ports.
.BANK 5 SLOT 0
.ORG $216F
.SECTION "WriteAtlasRegisters" FORCE
WriteAtlasRegisters:
    phb
    lda.b #$7E
    pha
    plb
    lda.b menuVideoShadow
    sta.l INIDISP
    lda.b atlasBgMode
    sta.l BGMODE
    lda.b atlasMosaic
    sta.l MOSAIC
    lda.b atlasMap2
    sta.l BG2SC
    lda.b atlasScrollX
    sta.l BG1HOFS
    lda.b $90
    sta.l BG1HOFS
    lda.b atlasScrollY
    sta.l BG1VOFS
    lda.b $92
    sta.l BG1VOFS
    lda.b $93
    sta.l BG2HOFS
    lda.b $94
    sta.l BG2HOFS
    lda.b $95
    sta.l BG2VOFS
    lda.b $96
    sta.l BG2VOFS
    lda.b $97
    sta.l BG3HOFS
    lda.b $98
    sta.l BG3HOFS
    lda.b $99
    sta.l BG3VOFS
    lda.b $9A
    sta.l BG3VOFS
    lda.b $9B
    sta.l BG4HOFS
    lda.b $9C
    sta.l BG4HOFS
    lda.b $9D
    sta.l BG4VOFS
    lda.b $9E
    sta.l BG4VOFS
    lda.b atlasVramStep
    sta.l VMAIN
    lda.b atlasWindows12
    sta.l W12SEL
    lda.b atlasWindows34
    sta.l W34SEL
    lda.b atlasWindowsObj
    sta.l WOBJSEL
    lda.b atlasLeft
    sta.l WH0
    lda.b atlasRight
    sta.l WH1
    lda.b atlasBgLogic
    sta.l WBGLOG
    lda.b atlasObjLogic
    sta.l WOBJLOG
    lda.b atlasMain
    sta.l TM
    lda.b atlasSub
    sta.l TS
    lda.b atlasMainMask
    sta.l TMW
    lda.b atlasSubMask
    sta.l TSW
    lda.b atlasBlend
    sta.l CGWSEL
    lda.b atlasColorMath
    sta.l CGADSUB
    lda.b atlasFixed
    sta.l COLDATA
    lda.b atlasM7Select
    sta.l M7SEL
    lda.b atlasM7A
    sta.l M7A
    lda.b $B0
    sta.l M7A
    lda.b atlasM7B
    sta.l M7B
    lda.b $B2
    sta.l M7B
    lda.b atlasM7C
    sta.l M7C
    lda.b $B4
    sta.l M7C
    lda.b atlasM7D
    sta.l M7D
    lda.b $B6
    sta.l M7D
    lda.b atlasCenterX
    sta.l M7X
    lda.b $B8
    sta.l M7X
    lda.b atlasCenterY
    sta.l M7Y
    lda.b $BA
    sta.l M7Y
    plb
    rts
WriteAtlasRegistersEnd:
.ENDS

; Spin until the packet handler posts 05, then consume it.
.BANK 5 SLOT 0
.ORG $2296
.SECTION "WaitAtlasBlank" FORCE
WaitAtlasBlank:
    lda.b menuFrameBlank
    beq WaitAtlasBlank
    stz.b menuFrameBlank
    rts
WaitAtlasBlankEnd:
.ENDS
