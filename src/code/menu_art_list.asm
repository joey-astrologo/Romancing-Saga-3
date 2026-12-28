; Optionally clear ten rows, then queue both label
; streams and place nine category icons.
.BANK 5 SLOT 0
.ORG $43BD
.SECTION "PrepareTechniquePanel" FORCE
PrepareTechniquePanel:
    php
    sep #$20
    lda.b menuResult
    beq PrepareTechniquePanelAt3F
    lda.b #$12
    sta.b menuResult
    lda.b #$02
    sta.b $08
    ldy.w #$4C00
    sty.b $0A
    ldy.w #$0000
    sty.b $0E
    sty.b menuTileCursor
    lda.b #$0A
    sta.b $40
PrepareTechniquePanelLoop1F:
    lda.b #$0C
    sta.b $0C
    jsr.w QueueMenuText
    inc.b $08
    inc.b $08
    lda.b $40
    cmp.b #$05
    bne PrepareTechniquePanelAt38
    jsr.w WaitMenuVBlank
    ldy.w #$0000
    sty.b menuTileCursor
PrepareTechniquePanelAt38:
    dec.b $40
    bne PrepareTechniquePanelLoop1F
    jsr.w WaitMenuVBlank
PrepareTechniquePanelAt3F:
    ldy.w #$4C02
    sty.b $0A
    ldy.w #$FFFF
    sty.b $0E
    ldy.w #$0000
    sty.b menuTileCursor
    ldy.w #$4360
    sty.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    jsr.w QueueMenuText
    ldy.w #$FFFF
    sty.b $0E
    ldy.w #$43A8
    sty.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    jsr.w QueueMenuHighlight
    lda.b #$16
    sta.b menuResult
    lda.b #$02
    sta.b $08
    lda.b #$06
    sta.b $0C
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    jsr.w DrawTechniqueIcons
    jsr.w WaitMenuVBlank
    plp
    rts
PrepareTechniquePanelEnd:
.ENDS

; Vertical strip starting at X=144 and Y=16.
.BANK 5 SLOT 0
.ORG $4444
.SECTION "DrawTechniqueIcons" FORCE
DrawTechniqueIcons:
    sep #$20
    ldx.w #$0000
    stz.b $40
    lda.b #$10
    sta.b $41
DrawTechniqueIconsLoop0B:
    lda.l $C543B4,x
    sta.b menuResult
    lda.b $40
    clc
    adc.b #$0A
    sta.b $07
    lda.b #$90
    sta.b $08
    lda.b $41
    sta.b $09
    jsr.w PositionPanelSprite
    inx
    lda.b $41
    clc
    adc.b #$10
    sta.b $41
    inc.b $40
    cpx.w #$0009
    bne DrawTechniqueIconsLoop0B
    rts
DrawTechniqueIconsEnd:
.ENDS

; Move all nine Y entries off the visible area.
.BANK 5 SLOT 0
.ORG $4477
.SECTION "HideTechniqueIcons" FORCE
HideTechniqueIcons:
    sep #$20
    ldx.w #$0000
    lda.b #$09
    sta.b $40
HideTechniqueIconsLoop09:
    lda.b #$E0
    sta.w $2151,x
    inx
    inx
    inx
    inx
    dec.b $40
    bne HideTechniqueIconsLoop09
    rts
HideTechniqueIconsEnd:
.ENDS

; Map the category to a counted list in FE. Require
; the MSB-first known bit and reject equipped IDs. Page
; the result eight at a time, padding with FF.
.BANK 5 SLOT 0
.ORG $448E
.SECTION "GatherKnownArts" FORCE
GatherKnownArts:
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    phb
    lda.b #$FE
    pha
    plb
    lda.l $C545F7,x
    sta.b $3E
    inc a
    sta.b $38
    ldy.w #$0000
GatherKnownArtsLoop19:
    iny
    lda.w $37FF,y
    sta.b $39
    stz.b $3A
    dec.b $38
    beq GatherKnownArtsAt30
    rep #$20
    tya
    sec
    adc.b $39
    tay
    sep #$20
    bra GatherKnownArtsLoop19
GatherKnownArtsAt30:
    ldx.w #$0000
    stz.b $40
    lda.w $37FF,y
    sta.b $38
    iny
GatherKnownArtsLoop3B:
    lda.w $37FF,y
    iny
    sta.b $3C
    sta.b $39
    lsr a
    lsr a
    lsr a
    phx
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b #$80
    sta.b $3A
    lda.b $39
    and.b #$07
    sta.b $39
    beq GatherKnownArtsAt64
    lda.b #$80
GatherKnownArtsLoop5D:
    lsr a
    dec.b $39
    bne GatherKnownArtsLoop5D
    sta.b $3A
GatherKnownArtsAt64:
    lda.l wKnownArtsLong,x
    plx
    and.b $3A
    beq GatherKnownArtsAtA2
    phx
    ldx.b menuGearOffset
    lda.b $3E
    cmp.b #$08
    bcc GatherKnownArtsAt84
    cmp.b #$0E
    beq GatherKnownArtsAt84
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    sep #$20
GatherKnownArtsAt84:
    lda.b #$08
    sta.b $3A
GatherKnownArtsLoop88:
    lda.l $7EF037,x
    inx
    cmp.b $3C
    beq GatherKnownArtsAtA1
    dec.b $3A
    bne GatherKnownArtsLoop88
    plx
    lda.b $3C
    sta.l $7E4F04,x
    inx
    inc.b $40
    bra GatherKnownArtsAtA2
GatherKnownArtsAtA1:
    plx
GatherKnownArtsAtA2:
    dec.b $38
    bne GatherKnownArtsLoop3B
    plb
    lda.b $40
    beq GatherKnownArtsAt108
    sta.b $38
    dec a
    lsr a
    lsr a
    lsr a
    inc a
    sta.b $41
    lda.b $38
    and.b #$07
    sta.b $40
    bne GatherKnownArtsAtC0
    lda.b #$08
    sta.b $40
GatherKnownArtsAtC0:
    lda.b $41
    cmp.b #$01
    beq GatherKnownArtsAt108
    ldy.w #$4C00
    sty.b $0A
    ldy.w #$FFFF
    sty.b $0E
    ldy.w #$45E9
    sty.b menuWorkPtr
    lda.b #$C5
    sta.b $77
    jsr.w QueueMenuText
    lda.b #$1B
    sta.b menuResult
    lda.b #$03
    sta.b $08
    lda.b #$01
    sta.b $0C
    lda.w wArtOther
    inc a
    sta.b $0E
    stz.b $0F
    jsr.w QueueMenuNumber
    lda.b #$1D
    sta.b menuResult
    lda.b #$03
    sta.b $08
    lda.b #$01
    sta.b $0C
    lda.b $41
    sta.b $0E
    stz.b $0F
    jsr.w QueueMenuNumber
GatherKnownArtsAt108:
    lda.b $40
    bne CopyArtPage
    lda.b #$08
    sta.b $39
    ldy.w #$0000
    bra CopyArtPageAt3B
GatherKnownArtsEnd:
.ENDS

; Copy from the selected offset toward the beginning
; of the same buffer. Shorten the final page if necessary.
.BANK 5 SLOT 0
.ORG $45A3
.SECTION "CopyArtPage" FORCE
CopyArtPage:
    ldy.w #$0000
    lda.w wArtOther
    asl a
    asl a
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b #$08
    sta.b $39
    lda.b $41
    dec a
    cmp.w wArtOther
    bne CopyArtPageAt23
    lda.b $40
    sta.b $38
    bra CopyArtPageAt29
CopyArtPageAt23:
    lda.b #$08
    sta.b $38
    sta.b $40
CopyArtPageAt29:
    lda.w wArtList,x
    inx
    sta.w wArtList,y
    iny
    dec.b $39
    dec.b $38
    bne CopyArtPageAt29
    lda.b $39
    beq CopyArtPageAt45
CopyArtPageAt3B:
    lda.b #$FF
    sta.w wArtList,y
    iny
    dec.b $39
    bne CopyArtPageAt3B
CopyArtPageAt45:
    rts
CopyArtPageEnd:
.ENDS

; Render the category name, selected icon, page count
; and up to eight entries.
.BANK 5 SLOT 0
.ORG $4606
.SECTION "ShowTechniquePage" FORCE
ShowTechniquePage:
    php
    sep #$20
    jsr.w HideTechniqueIcons
    lda.b menuArtCategory
    clc
    adc.b #$30
    jsr.w SelectMenuString
    rep #$20
    lda.w #$39D0
    sta.w wMenuTransferB
    lda.w #$0100
    sta.w $2B26
    stz.b $0A
    lda.w #$0004
    sta.b menuResult
    sep #$20
    jsr.w RenderMenuString
    jsr.w WaitMenuVBlank
    lda.b menuArtCategory
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l $C543B4,x
    sta.b menuResult
    lda.b #$0A
    sta.b $07
    lda.b #$90
    sta.b $08
    lda.b #$18
    sta.b $09
    jsr.w PositionPanelSprite
    lda.b #$14
    sta.b menuResult
    lda.b #$03
    sta.b $08
    ldy.w #$4C00
    sty.b $0A
    lda.b #$04
    sta.b $0C
    ldy.w #$033A
    sty.b $0E
    ldy.w #$0000
    sty.b menuTileCursor
    jsr.w QueueMenuText
    lda.b #$14
    sta.b menuResult
    lda.b #$01
    sta.b $08
    lda.b #$04
    sta.b $0C
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    lda.b menuArtCategory
    jsr.w GatherKnownArts
    lda.b $40
    sta.w wArtRows
    lda.b $41
    sta.w wArtPages
    jsr.w WaitMenuVBlank
    ldx.w #$4C00
    stx.b menuResult
    lda.b #$01
    sta.b $0A
    jsr.w RenderArtList
    jsr.w WaitMenuVBlank
    plp
    rts
ShowTechniquePageEnd:
.ENDS

; The loop skips FE:38CF, loads D4 at 38D0, then tests up to 90 local
; bytes followed by 122 bytes in the weapon tables. FF is a matchable
; ID here. On a miss the last comparison is FE:39A4.
; Search sixteen FE groups. Use the two classification
; maps for type and icon. Read the five-bit cost from a
; fourteen-byte record, returning FF if bit six is set.
.BANK 5 SLOT 0
.ORG $46C5
.SECTION "FindArtClass" FORCE
FindArtClass:
    php
    phb
    sep #$20
    sta.b $38
    lda.b #$FE
    pha
    plb
    ldx.w #$0000
    ldy.w #$0000
FindArtClassLoop10:
    iny
    lda.w $37FF,y
    sta.b $39
    iny
FindArtClassLoop17:
    lda.w $37FF,y
    iny
    cmp.b $38
    beq FindArtClassAt2C
    dec.b $39
    bne FindArtClassLoop17
    inx
    cpx.w #$0010
    bne FindArtClassLoop10
    plb
    bra FindArtClassAt68
FindArtClassAt2C:
    plb
    lda.l $C546A5,x
    sta.b menuResult
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l $C546B5,x
    sta.b $07
    lda.b $38
    rep #$20
    and.w #$00FF
    asl a
    sta.b $39
    asl a
    asl a
    asl a
    sec
    sbc.b $39
    tax
    sep #$20
    lda.l $FE0F0D,x
    sta.b $39
    and.b #$1F
    sta.b $08
    lda.b $39
    and.b #$40
    beq FindArtClassAt68
    lda.b #$FF
    sta.b $08
FindArtClassAt68:
    plp
    rts
FindArtClassEnd:
.ENDS

; Mode zero uses F037, one the temporary list and two
; F03F. Render eight 10-cell names in batches of 3,3,2.
.BANK 5 SLOT 0
.ORG $472F
.SECTION "RenderArtList" FORCE
RenderArtList:
    php
    sep #$20
    ldx.w #$25D0
    stx.b $1C
    stx.w wMenuTransferB
    ldx.w #$0000
    stx.b $1E
    ldx.w #$0000
    stx.b menuTileCursor
    ldx.w #$00BA
    stx.b $0E
    lda.b #$38
    sta.b $63
    lda.b #$03
    sta.b $21
    lda.b $0A
    sta.b $20
    cmp.b #$01
    bne RenderArtListAt3F
    ldx.w #$2FD0
    stx.b $1C
    stx.w wMenuTransferB
    ldx.w #$01FA
    stx.b $0E
    lda.b #$28
    sta.b $63
    lda.b #$12
    sta.b $21
RenderArtListAt3F:
    lda.b $20
    cmp.b #$02
    bne RenderArtListAt52
    lda.b $0B
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b $63
    sbc.b #$07
    sta.b $63
RenderArtListAt52:
    ldx.b menuResult
    stx.b $1A
    lda.b #$00
    sta.b $64
    lda.b #$08
    sta.b $62
    ldx.b menuGearOffset
    lda.b $20
    beq RenderArtListAt77
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    sep #$20
    lda.b $20
    cmp.b #$02
    beq RenderArtListAt77
    ldx.w #$0000
RenderArtListAt77:
    lda.b $20
    cmp.b #$01
    beq RenderArtListAt82
    lda.w wMemberTechs,x
    bra RenderArtListAt85
RenderArtListAt82:
    lda.w wArtList,x
RenderArtListAt85:
    inx
    phx
    sta.b $42
    sta.b menuResult
    ldx.b $1E
    stx.b $0A
    jsr.w RenderMenuTenByteName
    rep #$20
    lda.w #$0280
    clc
    adc.b $1E
    sta.b $1E
    sep #$20
    lda.b $42
    cmp.b #$FF
    bne DrawArtCost
    lda.b $21
    sta.b menuResult
    lda.b $63
    lsr a
    lsr a
    lsr a
    sta.b $08
    ldy.b $1A
    sty.b $0A
    lda.b #$0A
    sta.b $0C
    lda.b $20
    cmp.b #$01
    bne RenderArtListAtD4
    lda.w wMenuLayer
    cmp.b #$29
    bne RenderArtListAtD4
    ldy.b $0E
    phy
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    ply
    sty.b $0E
    bra RenderArtListAtD7
RenderArtListAtD4:
    jsr.w QueueMenuText
RenderArtListAtD7:
    lda.b $21
    clc
    adc.b #$0A
    sta.b menuResult
    lda.b #$02
    sta.b $0C
    ldy.b $0E
    phy
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    ply
    sty.b $0E
    lda.b $20
    cmp.b #$01
    beq RenderArtListAt107
    lda.b $64
    asl a
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b #$E0
    sta.w $2129,x
RenderArtListAt107:
    brl DrawArtCostAtC4
RenderArtListEnd:
.ENDS

; Use the known bit to select the name color. Handle
; the special class and missing cost separately.
.BANK 5 SLOT 0
.ORG $4839
.SECTION "DrawArtCost" FORCE
DrawArtCost:
    jsr.w FindArtClass
    stz.b $40
    lda.b menuResult
    cmp.b #$08
    bne DrawArtCostAt0D
    inc.b $40
DrawArtCostAt0D:
    lda.b $08
    sta.b $41
    lda.b $20
    cmp.b #$01
    beq DrawArtCostAt2A
    lda.b $07
    sta.b menuResult
    lda.b $64
    sta.b $07
    lda.b #$08
    sta.b $08
    lda.b $63
    sta.b $09
    jsr.w PositionPanelSprite
DrawArtCostAt2A:
    lda.b $21
    sta.b menuResult
    lda.b $63
    lsr a
    lsr a
    lsr a
    sta.b $08
    ldy.b $1A
    sty.b $0A
    lda.b #$0A
    sta.b $0C
    lda.b $42
    jsr.w TestKnownArt
    cmp.b #$00
    beq DrawArtCostAt4B
    jsr.w QueueMenuText
    bra DrawArtCostAt4E
DrawArtCostAt4B:
    jsr.w QueueMenuAlternate
DrawArtCostAt4E:
    lda.b $40
    bne DrawArtCostAt9D
    lda.b $41
    cmp.b #$FF
    bne DrawArtCostAt81
    lda.b $21
    clc
    adc.b #$0B
    sta.b menuResult
    lda.b #$01
    sta.b $0C
    ldy.b $0E
    phy
    ldy.w #$034E
    sty.b $0E
    jsr.w QueueMenuText
    dec.b menuResult
    lda.b #$01
    sta.b $0C
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    ply
    sty.b $0E
    bra DrawArtCostAtC4
DrawArtCostAt81:
    lda.b $21
    clc
    adc.b #$0A
    sta.b menuResult
    lda.b #$02
    sta.b $0C
    ldy.b $0E
    phy
    lda.b $41
    sta.b $0E
    stz.b $0F
    jsr.w QueueMenuNumber
    ply
    sty.b $0E
    bra DrawArtCostAtC4
DrawArtCostAt9D:
    lda.b $21
    clc
    adc.b #$0B
    sta.b menuResult
    lda.b #$01
    sta.b $0C
    ldy.b $0E
    phy
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuHighlight
    dec.b menuResult
    lda.b #$01
    sta.b $0C
    ldy.w #$0000
    sty.b $0E
    jsr.w QueueMenuText
    ply
    sty.b $0E
DrawArtCostAtC4:
    plx
    inc.b $64
    lda.b $63
    clc
    adc.b #$10
    sta.b $63
    lda.b $62
    cmp.b #$06
    beq DrawArtCostAtD8
    cmp.b #$03
    bne DrawArtCostAt10C
DrawArtCostAtD8:
    ldy.w #$0780
    sty.w $2B26
    jsr.w WaitMenuVBlank
    rep #$20
    lda.b $1C
    clc
    adc.w #$03C0
    sta.w wMenuTransferB
    sta.b $1C
    stz.b $1E
    stz.b menuTileCursor
    sep #$20
    lda.b $20
    cmp.b #$01
    bne DrawArtCostAt10C
    lda.w wMenuLayer
    cmp.b #$29
    bne DrawArtCostAt10C
    lda.b $62
    cmp.b #$03
    bne DrawArtCostAt10C
    lda.b #$FF
    sta.w wMenuTransferB
DrawArtCostAt10C:
    dec.b $62
    beq DrawArtCostAt113
    brl RenderArtListAt77
DrawArtCostAt113:
    ldy.w #$0500
    sty.w $2B26
    jsr.w WaitMenuVBlank
    plp
    rts
DrawArtCostEnd:
.ENDS

; Test bit 80 shifted right by the low three bits in
; F50A plus ID divided by eight. Restore X and flags.
.BANK 5 SLOT 0
.ORG $4957
.SECTION "TestKnownArt" FORCE
TestKnownArt:
    php
    phx
    sta.b $38
    rep #$20
    and.w #$00FF
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b #$80
    sta.b $39
    lda.b $38
    and.b #$07
    beq TestKnownArtAt1E
TestKnownArtLoop19:
    lsr.b $39
    dec a
    bne TestKnownArtLoop19
TestKnownArtAt1E:
    lda.b $39
    and.w wKnownArts,x
    plx
    plp
    rts
TestKnownArtEnd:
.ENDS
