; Set 224 left/right pairs to FF,00.
.BANK 42 SLOT 0
.ORG $AAD0
.SECTION "CloseSceneWindow" FORCE
CloseSceneWindow:
    sep #$20
    phx
    lda.b #$70
    sta.b $38
CloseSceneWindowLoop07:
    lda.b #$FF
    sta.w $0000,x
    inx
    stz.w $0000,x
    inx
    lda.b #$FF
    sta.w $0000,x
    inx
    stz.w $0000,x
    inx
    dec.b $38
    bne CloseSceneWindowLoop07
    plx
    rts
CloseSceneWindowEnd:
.ENDS

; Make three connected edges from the base point,
; a forward vector and its two perpendicular offsets.
.BANK 42 SLOT 0
.ORG $AAF1
.SECTION "DrawSceneTriangle" FORCE
DrawSceneTriangle:
    php
    rep #$20
    pha
    lda.b $06
    and.w #$00FF
    sta.w $52B7
    sta.w $52CB
    lda.b $07
    and.w #$00FF
    sta.w $52B9
    sta.w $52CD
    pla
    asl a
    sta.b $3E
    sta.b $06
    lda.b $0C
    sta.b $44
    lda.b $0B
    pha
    lda.b $0A
    jsr.w ScaleSceneVector
    lda.w $52B7
    clc
    adc.b $06
    sta.b $40
    lda.w $52B9
    clc
    adc.b $0A
    sta.b $42
    lda.b $3E
    clc
    adc.w #$0080
    sta.b $06
    pla
    jsr.w ScaleSceneVector
    lda.b $40
    clc
    adc.b $06
    sta.w $52BB
    sta.w $52BF
    lda.b $42
    clc
    adc.b $0A
    sta.w $52BD
    sta.w $52C1
    lda.b $40
    sec
    sbc.b $06
    sta.w $52C3
    sta.w $52C7
    lda.b $42
    sec
    sbc.b $0A
    sta.w $52C5
    sta.w $52C9
    lda.w #$52B6
    sta.b $06
    sep #$20
    lda.b #$03
    sta.w wEaScratch
    lda.b $44
    jsr.w SelectSceneWindow
    jsr.w RasterizeScenePolygon
    plp
    rts
DrawSceneTriangleEnd:
.ENDS

; Scale the radii, then project four vertices, rotating
; the angle by 128 of 512 units between each pair.
.BANK 42 SLOT 0
.ORG $AB7B
.SECTION "DrawSceneDiamond" FORCE
DrawSceneDiamond:
    php
    sep #$20
    sta.b $40
    xba
    sta.b $41
    lda.b #$04
    sta.w wEaScratch
    lda.b $0C
    sta.l WRMPYA
    lda.b $0A
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.b $42
    lda.b $0B
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.b $43
    rep #$20
    lda.b $06
    and.w #$00FF
    sta.b $44
    lda.b $07
    and.w #$00FF
    sta.b $46
    lda.b $40
    sta.b $06
    lda.b $42
    jsr.w ScaleSceneVector
    lda.b $44
    clc
    adc.b $06
    sta.w $52B7
    sta.w $52D3
    lda.b $46
    clc
    adc.b $0A
    sta.w $52B9
    sta.w $52D5
    lda.b $40
    clc
    adc.w #$0080
    sta.b $06
    lda.b $43
    jsr.w ScaleSceneVector
    lda.b $44
    clc
    adc.b $06
    sta.w $52BB
    sta.w $52BF
    lda.b $46
    clc
    adc.b $0A
    sta.w $52BD
    sta.w $52C1
    lda.b $40
    clc
    adc.w #$0100
    sta.b $06
    lda.b $42
    jsr.w ScaleSceneVector
    lda.b $44
    clc
    adc.b $06
    sta.w $52C3
    sta.w $52C7
    lda.b $46
    clc
    adc.b $0A
    sta.w $52C5
    sta.w $52C9
    lda.b $40
    clc
    adc.w #$0180
    sta.b $06
    lda.b $43
    jsr.w ScaleSceneVector
    lda.b $44
    clc
    adc.b $06
    sta.w $52CB
    sta.w $52CF
    lda.b $46
    clc
    adc.b $0A
    sta.w $52CD
    sta.w $52D1
    lda.w #$52B6
    sta.b $06
    sep #$20
    lda.b #$00
    jsr.w SelectSceneWindow
    jsr.w RasterizeScenePolygon
    plp
    rts
DrawSceneDiamondEnd:
.ENDS

; Toggle the chosen window buffer and return its
; write pointer in X and direct word 0A.
.BANK 42 SLOT 0
.ORG $AC57
.SECTION "SelectSceneWindow" FORCE
SelectSceneWindow:
    sep #$20
    cmp.b #$00
    bne SelectSceneWindowAt1E
    inc.w wEaBuffer1
    lda.w wEaBuffer1
    and.b #$01
    beq SelectSceneWindowAt17
    ldx.w #$2C53
    stx.b $0A
    bra SelectSceneWindowAt34
SelectSceneWindowAt17:
    ldx.w #$29FB
    stx.b $0A
    bra SelectSceneWindowAt34
SelectSceneWindowAt1E:
    inc.w wEaBuffer2
    lda.w wEaBuffer2
    and.b #$01
    beq SelectSceneWindowAt2F
    ldx.w #$3103
    stx.b $0A
    bra SelectSceneWindowAt34
SelectSceneWindowAt2F:
    ldx.w #$2EAB
    stx.b $0A
SelectSceneWindowAt34:
    rts
SelectSceneWindowEnd:
.ENDS

; Input angle at 06 and distance in A. Multiply absolute
; components by distance, then restore each sign.
.BANK 42 SLOT 0
.ORG $AC8C
.SECTION "ScaleSceneVector" FORCE
ScaleSceneVector:
    php
    rep #$20
    sta.b $38
    lda.b $06
    and.w #$01FF
    sta.b $06
    jsr.w SceneUnitVector
    stz.b $3A
    lda.b $06
    bit.w #$8000
    beq ScaleSceneVectorAt1E
    inc.b $3A
    eor.w #$FFFF
    inc a
ScaleSceneVectorAt1E:
    lsr a
    sta.b $06
    lda.b $0A
    bit.w #$8000
    beq ScaleSceneVectorAt2E
    inc.b $3B
    eor.w #$FFFF
    inc a
ScaleSceneVectorAt2E:
    lsr a
    sta.b $0A
    sep #$20
    lda.b $38
    sta.l WRMPYA
    lda.b $06
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.b $06
    lda.b $0A
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.b $0A
    rep #$20
    lda.b $3A
    and.w #$0001
    beq ScaleSceneVectorAt6A
    lda.b $06
    eor.w #$FFFF
    inc a
    sta.b $06
ScaleSceneVectorAt6A:
    lda.b $3B
    and.w #$0001
    beq ScaleSceneVectorAt79
    lda.b $0A
    eor.w #$FFFF
    inc a
    sta.b $0A
ScaleSceneVectorAt79:
    plp
    rts
ScaleSceneVectorEnd:
.ENDS

; Divide using 12 pairs of restoring steps on the
; three-byte dividend. Return the quotient at 06.
.BANK 42 SLOT 0
.ORG $B5BA
.SECTION "DivideSceneLong24" FORCE
DivideSceneLong24:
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
DivideSceneLong24Loop15:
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
    bcc DivideSceneLong24At3E
    sta.b $3E
    lda.b $3C
    sbc.b $0A
    sta.b $3C
    inc.b $38
    bne DivideSceneLong24At3E
    inc.b $3A
DivideSceneLong24At3E:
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
    bcc DivideSceneLong24At67
    sta.b $3E
    lda.b $3C
    sbc.b $0A
    sta.b $3C
    inc.b $38
    bne DivideSceneLong24At67
    inc.b $3A
DivideSceneLong24At67:
    dex
    bne DivideSceneLong24Loop15
    lda.b $38
    sta.b $06
    lda.b $3A
    sta.b $08
    plx
    plp
    rts
DivideSceneLong24End:
.ENDS

; Full 32-step variant. The first subtraction reads
; absolute 060A. Later subtraction uses direct 0A.
.BANK 42 SLOT 0
.ORG $B62F
.SECTION "DivideSceneLong32" FORCE
DivideSceneLong32:
    php
    rep #$20
    phx
    stz.b $38
    stz.b $3A
    stz.b $3C
    stz.b $3E
    ldx.w #$0020
DivideSceneLong32Loop0F:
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
    bcc DivideSceneLong32At35
    sta.b $3E
    lda.b $3C
    sbc.b $0A
    sta.b $3C
    inc.b $38
    bne DivideSceneLong32At35
    inc.b $3A
DivideSceneLong32At35:
    dex
    bne DivideSceneLong32Loop0F
    lda.b $38
    sta.b $06
    lda.b $3A
    sta.b $08
    plx
    plp
    rts
DivideSceneLong32End:
.ENDS
