; Give the leader object 55 by swapping indices.
; Use VRAM 5000 and tile attributes 2100 for the first group.
.BANK 3 SLOT 0
.ORG $7E57
.SECTION "PreparePartyArmyGraphics" FORCE
PreparePartyArmyGraphics:
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs PreparePartyArmyGraphicsAt2D
    lda.w wArmyPartyCount
    sta.b $2C
    ldx.w #$0000
PreparePartyArmyGraphicsLoop0F:
    lda.b #$55
    cmp.w wArmyPartySprite,x
    beq PreparePartyArmyGraphicsAt1F
    jsr.w NextArmyTroop
    sep #$20
    dec.b $2C
    bne PreparePartyArmyGraphicsLoop0F
PreparePartyArmyGraphicsAt1F:
    ldy.w wArmyPartyUnit
    lda.w $0009,y
    sta.w wArmyPartySprite,x
    lda.b #$55
    sta.w $0009,y
PreparePartyArmyGraphicsAt2D:
    ldx.b armyScenario
    lda.l $EFC070,x
    sta.b $2E
    stz.b $2F
    ldy.w #$2100
    sty.b $7E
    ldx.w #$5000
    stx.b $30
    ldx.w #$0000
    txy
PreparePartyArmyGraphicsEnd:
.ENDS

; Build a ten-byte upload descriptor for each troop type.
; Write the same attribute word for all units of that type.
.BANK 3 SLOT 0
.ORG $7E9C
.SECTION "SetPartyTroopTiles" FORCE
SetPartyTroopTiles:
    phx
    lda.b #$02
    sta.w wArmyPartyTileRows,y
    lda.b #$40
    sta.w wArmyPartyTileBytes,y
    lda.w $6F39,x
    cmp.b #$1E
    bcc SetPartyTroopTilesAt1C
    lda.b #$04
    sta.w wArmyPartyTileRows,y
    lda.b #$80
    sta.w wArmyPartyTileBytes,y
SetPartyTroopTilesAt1C:
    lda.b #$00
    sta.w $7E99,y
    lda.b #$00
    xba
    lda.w $6F39,x
    rep #$20
    asl a
    tax
    lda.l $EFCBB1,x
    clc
    adc.w #$A000
    sta.w wArmyPartyTileSource,y
    lda.b $30
    sta.w wArmyPartyTileAddress,y
    sep #$20
    lda.l $EFCC01,x
    sta.w wArmyPartyTileTiming,y
    lda.b $2E
    cmp.w wArmyPartyTileTiming,y
    bcc SetPartyTroopTilesAt4F
    sec
    sbc.w wArmyPartyTileTiming,y
SetPartyTroopTilesAt4F:
    sta.w wArmyPartyTileDelay,y
    lda.l $EFCC02,x
    and.b #$1F
    sta.w $7E9A,y
    lda.l $EFCC02,x
    and.b #$E0
    lsr a
    lsr a
    lsr a
    lsr a
    ora.b $7F
    sta.b $7F
    lda.b #$00
    xba
    lda.b $2F
    asl a
    rep #$20
    clc
    adc.b armyScenario
    tax
    sep #$20
    jsr.w GetArmyTypeCount
    plx
    stz.b $33
    sta.b $32
    cmp.b #$00
    beq SetPartyTroopTilesAtC2
    rep #$20
SetPartyTroopTilesLoop85:
    lda.b $7E
    sta.w $6F3C,x
    txa
    clc
    adc.w #$002A
    tax
    dec.b $32
    bne SetPartyTroopTilesLoop85
    tya
    clc
    adc.w #$000A
    tay
    lda.b $7E
    and.w #$F1FF
    inc a
    inc a
    inc a
    inc a
    bit.w #$0010
    beq SetPartyTroopTilesAtB1
    bit.w #$0040
    bne SetPartyTroopTilesAtB1
    clc
    adc.w #$0030
SetPartyTroopTilesAtB1:
    sta.b $7E
    and.w #$01FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$4000
    sta.b $30
    sep #$20
SetPartyTroopTilesAtC2:
    inc.b $2F
    dec.b $2E
    beq SetPartyLeaderTiles
    jmp.w SetPartyTroopTiles
SetPartyTroopTilesEnd:
.ENDS

; Append a separate leader descriptor when present.
.BANK 3 SLOT 0
.ORG $7F67
.SECTION "SetPartyLeaderTiles" FORCE
SetPartyLeaderTiles:
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcc SetPartyLeaderTilesAt0A
    jmp.w PositionArmyParty
SetPartyLeaderTilesAt0A:
    inc.w wArmyPartyGraphics
    lda.b #$02
    sta.w wArmyPartyTileRows,y
    lda.b #$40
    sta.w wArmyPartyTileBytes,y
    lda.w $6F0D
    cmp.b #$1E
    bcc SetPartyLeaderTilesAt28
    lda.b #$04
    sta.w wArmyPartyTileRows,y
    lda.b #$80
    sta.w wArmyPartyTileBytes,y
SetPartyLeaderTilesAt28:
    lda.b #$00
    sta.w $7E99,y
    lda.b #$00
    sta.w wArmyPartyTileDelay,y
    xba
    lda.w $6F0D
    rep #$20
    asl a
    tax
    lda.l $EFCBB1,x
    clc
    adc.w #$A000
    sta.w wArmyPartyTileSource,y
    lda.b $30
    sta.w wArmyPartyTileAddress,y
    sep #$20
    lda.l $EFCC01,x
    sta.w wArmyPartyTileTiming,y
    lda.l $EFCC02,x
    and.b #$1F
    sta.w $7E9A,y
    lda.b $7F
    and.b #$F1
    sta.b $7F
    lda.l $EFCC02,x
    and.b #$E0
    lsr a
    lsr a
    lsr a
    lsr a
    ora.b $7F
    sta.b $7F
    rep #$20
    ldx.w wArmyPartyUnit
    lda.b $7E
    sta.w $000B,x
    sep #$20
    lda.b #$00
    sta.w $000A,x
    lda.w $6F0D
    sta.w $0008,x
    cmp.b #$1E
    bcc PositionArmyParty
    lda.b #$02
    sta.w $000A,x
SetPartyLeaderTilesEnd:
.ENDS

; Compute fractional steps between endpoints from (128,72).
; Apply negative horizontal jitter and raise large objects.
.BANK 3 SLOT 0
.ORG $7FF7
.SECTION "PositionArmyParty" FORCE
PositionArmyParty:
    lda.w wArmyPartySquadCount
    sta.b $2E
    ldy.w #$0000
PositionArmyPartyLoop08:
    phy
    lda.w wArmyPartyListCount,y
    bne PositionArmyPartyAt11
    jmp.w PositionArmyPartyAtF7
PositionArmyPartyAt11:
    dec a
    sta.b $30
    lda.w wArmyPartyStartX,y
    clc
    adc.b #$80
    sta.b $33
    stz.b $32
    sta.b $3B
    stz.b $3A
    lda.w wArmyPartyEndX,y
    clc
    adc.b #$80
    sta.b $3D
    stz.b $3C
    jsr.w ArmySignedStep
    ldx.b armyQuotient
    stx.b $34
    lda.w wArmyPartyStartY,y
    clc
    adc.b #$48
    sta.b $37
    stz.b $36
    sta.b $3B
    stz.b $3A
    lda.w wArmyPartyEndY,y
    clc
    adc.b #$48
    sta.b $3D
    stz.b $3C
    jsr.w ArmySignedStep
    ldx.b armyQuotient
    stx.b $38
    rep #$20
    lda.w wArmyPartyListStart,y
    tay
    sep #$20
    lsr.b $3B
    lsr.b $3B
    lsr.b $3B
    inc.b $30
PositionArmyPartyLoop62:
    lda.w wArmyPartyRoster,y
    sta.b armyFactor
    lda.b #$2A
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    phy
    ldy.b armyProduct
    lda.b $3B
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b $33
    sec
    sbc.b armyScale
    sta.w wArmyPartyTroopX,y
    lda.b #$00
    sta.w $6F3F,y
    rep #$20
    lda.b $32
    clc
    adc.b $34
    sta.b $32
    sep #$20
    lda.b $37
    sta.w wArmyPartyTroopY,y
    sta.w $6F43,y
    sta.w $6F46,y
    rep #$20
    lda.b $36
    clc
    adc.b $38
    sta.b $36
    sep #$20
    lda.w wArmyPartySize,y
    beq PositionArmyPartyAtBA
    lda.w wArmyPartyTroopY,y
    sec
    sbc.b #$10
    sta.w wArmyPartyTroopY,y
    sta.w $6F43,y
    sta.w $6F46,y
PositionArmyPartyAtBA:
    lda.w $6F3F,y
    and.b #$01
    ora.w wArmyPartySize,y
    sta.b armyOamBits
    lda.b #$00
    xba
    lda.w wArmyPartySprite,y
    sta.b armyOamIndex
    rep #$20
    asl a
    asl a
    tax
    sep #$20
    lda.w wArmyPartyTroopX,y
    sta.w wArmyOam,x
    lda.w wArmyPartyTroopY,y
    sta.w $3E26,x
    lda.w $6F3C,y
    sta.w $3E27,x
    lda.w wArmyPartyColors,y
    sta.w $3E28,x
    jsr.w SetArmyObjectBits
    ply
    iny
    dec.b $30
    beq PositionArmyPartyAtF7
    jmp.w PositionArmyPartyLoop62
PositionArmyPartyAtF7:
    ply
    rep #$20
    tya
    clc
    adc.w #$0008
    tay
    sep #$20
    dec.b $2E
    beq PositionArmyPartyAt109
    jmp.w PositionArmyPartyLoop08
PositionArmyPartyAt109:
    rts
PositionArmyPartyEnd:
.ENDS

; Swap the leader to object 2D. Start at VRAM 5800
; with horizontally flipped attributes 6180.
.BANK 3 SLOT 0
.ORG $8101
.SECTION "PrepareEnemyArmyGraphics" FORCE
PrepareEnemyArmyGraphics:
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    beq PrepareEnemyArmyGraphicsAt2D
    lda.w wArmyEnemyCount
    sta.b $2C
    ldx.w #$0000
PrepareEnemyArmyGraphicsLoop0F:
    lda.b #$2D
    cmp.w wArmyEnemySprite,x
    beq PrepareEnemyArmyGraphicsAt1F
    jsr.w NextArmyTroop
    sep #$20
    dec.b $2C
    bne PrepareEnemyArmyGraphicsLoop0F
PrepareEnemyArmyGraphicsAt1F:
    ldy.w wArmyEnemyUnit
    lda.w $0009,y
    sta.w wArmyEnemySprite,x
    lda.b #$2D
    sta.w $0009,y
PrepareEnemyArmyGraphicsAt2D:
    ldx.b $56
    lda.l $EFC070,x
    sta.b $2E
    stz.b $2F
    ldy.w #$6180
    sty.b $7E
    ldx.w #$5800
    stx.b $30
    ldx.w #$0000
    txy
PrepareEnemyArmyGraphicsEnd:
.ENDS

; Resolve each graphic via EF:CBB1 and EF:CC01 and assign
; tile words to the matching troop range.
.BANK 3 SLOT 0
.ORG $8146
.SECTION "SetEnemyTroopTiles" FORCE
SetEnemyTroopTiles:
    phx
    lda.b #$02
    sta.w wArmyEnemyTileRows,y
    lda.b #$40
    sta.w wArmyEnemyTileBytes,y
    lda.w $75C9,x
    cmp.b #$1E
    bcc SetEnemyTroopTilesAt1C
    lda.b #$04
    sta.w wArmyEnemyTileRows,y
    lda.b #$80
    sta.w wArmyEnemyTileBytes,y
SetEnemyTroopTilesAt1C:
    lda.b #$00
    sta.w $7ED6,y
    lda.b #$00
    xba
    lda.w $75C9,x
    rep #$20
    asl a
    tax
    lda.l $EFCBB1,x
    clc
    adc.w #$A000
    sta.w wArmyEnemyTileSource,y
    lda.b $30
    sta.w wArmyEnemyTileAddress,y
    sep #$20
    lda.l $EFCC01,x
    sta.w wArmyEnemyTileTiming,y
    lda.b $2E
    cmp.w wArmyEnemyTileTiming,y
    bcc SetEnemyTroopTilesAt4F
    sec
    sbc.w wArmyEnemyTileTiming,y
SetEnemyTroopTilesAt4F:
    sta.w wArmyEnemyTileDelay,y
    lda.l $EFCC02,x
    and.b #$1F
    sta.w $7ED7,y
    lda.l $EFCC02,x
    and.b #$E0
    lsr a
    lsr a
    lsr a
    lsr a
    ora.b $7F
    sta.b $7F
    lda.b #$00
    xba
    lda.b $2F
    asl a
    rep #$20
    clc
    adc.b $56
    tax
    sep #$20
    jsr.w GetArmyTypeCount
    stz.b $33
    plx
    sta.b $32
    cmp.b #$00
    beq SetEnemyTroopTilesAtC2
    rep #$20
SetEnemyTroopTilesLoop85:
    lda.b $7E
    sta.w $75CC,x
    txa
    clc
    adc.w #$002A
    tax
    dec.b $32
    bne SetEnemyTroopTilesLoop85
    tya
    clc
    adc.w #$000A
    tay
    lda.b $7E
    and.w #$F1FF
    inc a
    inc a
    inc a
    inc a
    bit.w #$0010
    beq SetEnemyTroopTilesAtB1
    bit.w #$0040
    bne SetEnemyTroopTilesAtB1
    clc
    adc.w #$0030
SetEnemyTroopTilesAtB1:
    sta.b $7E
    and.w #$01FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$4000
    sta.b $30
    sep #$20
SetEnemyTroopTilesAtC2:
    inc.b $2F
    dec.b $2E
    beq SetEnemyLeaderTiles
    jmp.w SetEnemyTroopTiles
SetEnemyTroopTilesEnd:
.ENDS

; Append the opposing leader tile data.
.BANK 3 SLOT 0
.ORG $8211
.SECTION "SetEnemyLeaderTiles" FORCE
SetEnemyLeaderTiles:
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcc SetEnemyLeaderTilesAt0A
    jmp.w PositionArmyEnemy
SetEnemyLeaderTilesAt0A:
    inc.w wArmyEnemyGraphics
    lda.b #$02
    sta.w wArmyEnemyTileRows,y
    lda.b #$40
    sta.w wArmyEnemyTileBytes,y
    lda.w $7C62
    cmp.b #$1E
    bcc SetEnemyLeaderTilesAt28
    lda.b #$04
    sta.w wArmyEnemyTileRows,y
    lda.b #$80
    sta.w wArmyEnemyTileBytes,y
SetEnemyLeaderTilesAt28:
    lda.b #$00
    sta.w $7ED6,y
    lda.b #$00
    sta.w wArmyEnemyTileDelay,y
    xba
    lda.w $7C62
    rep #$20
    asl a
    tax
    lda.l $EFCBB1,x
    clc
    adc.w #$A000
    sta.w wArmyEnemyTileSource,y
    lda.b $30
    sta.w wArmyEnemyTileAddress,y
    sep #$20
    lda.l $EFCC01,x
    sta.w wArmyEnemyTileTiming,y
    lda.l $EFCC02,x
    and.b #$1F
    sta.w $7ED7,y
    lda.b $7F
    and.b #$F1
    sta.b $7F
    lda.l $EFCC02,x
    and.b #$E0
    lsr a
    lsr a
    lsr a
    lsr a
    ora.b $7F
    sta.b $7F
    rep #$20
    ldx.w wArmyEnemyUnit
    lda.b $7E
    sta.w $000B,x
    sep #$20
    lda.b #$00
    sta.w $000A,x
    lda.w $7C62
    sta.w $0008,x
    cmp.b #$1E
    bcc PositionArmyEnemy
    lda.b #$02
    sta.w $000A,x
SetEnemyLeaderTilesEnd:
.ENDS

; Mirror X about 112 and apply positive jitter.
; Copy coordinates, attributes and size bits into OAM.
.BANK 3 SLOT 0
.ORG $82A1
.SECTION "PositionArmyEnemy" FORCE
PositionArmyEnemy:
    lda.w wArmyEnemySquadCount
    sta.b $2E
    ldy.w #$0000
PositionArmyEnemyLoop08:
    phy
    lda.w wArmyEnemyListCount,y
    bne PositionArmyEnemyAt11
    jmp.w PositionArmyEnemyAtF9
PositionArmyEnemyAt11:
    dec a
    sta.b $30
    lda.b #$70
    sec
    sbc.w wArmyEnemyStartX,y
    sta.b $33
    stz.b $32
    sta.b $3B
    stz.b $3A
    lda.b #$70
    sec
    sbc.w wArmyEnemyEndX,y
    sta.b $3D
    stz.b $3C
    jsr.w ArmySignedStep
    ldx.b armyQuotient
    stx.b $34
    lda.w wArmyEnemyStartY,y
    clc
    adc.b #$48
    sta.b $37
    stz.b $36
    sta.b $3B
    stz.b $3A
    lda.w wArmyEnemyEndY,y
    clc
    adc.b #$48
    sta.b $3D
    stz.b $3C
    jsr.w ArmySignedStep
    ldx.b armyQuotient
    stx.b $38
    rep #$20
    lda.w wArmyEnemyListStart,y
    tay
    sep #$20
    lsr.b $3B
    lsr.b $3B
    lsr.b $3B
    inc.b $30
PositionArmyEnemyLoop62:
    lda.w wArmyEnemyRoster,y
    sta.b armyFactor
    lda.b #$2A
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    phy
    ldy.b armyProduct
    lda.b $3B
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b $33
    clc
    adc.b armyScale
    sta.w wArmyEnemyTroopX,y
    lda.b #$00
    sta.w $75CF,y
    rep #$20
    lda.b $32
    clc
    adc.b $34
    sta.b $32
    sep #$20
    lda.b $37
    sta.w wArmyEnemyTroopY,y
    sta.w $75D3,y
    sta.w $75D6,y
    rep #$20
    lda.b $36
    clc
    adc.b $38
    sta.b $36
    sep #$20
    lda.w wArmyEnemySize,y
    beq PositionArmyEnemyAtBC
    sep #$20
    lda.w wArmyEnemyTroopY,y
    sec
    sbc.b #$10
    sta.w wArmyEnemyTroopY,y
    sta.w $75D3,y
    sta.w $75D6,y
PositionArmyEnemyAtBC:
    lda.w $75CF,y
    and.b #$01
    ora.w wArmyEnemySize,y
    sta.b armyOamBits
    lda.b #$00
    xba
    lda.w wArmyEnemySprite,y
    sta.b armyOamIndex
    rep #$20
    asl a
    asl a
    tax
    sep #$20
    lda.w wArmyEnemyTroopX,y
    sta.w wArmyOam,x
    lda.w wArmyEnemyTroopY,y
    sta.w $3E26,x
    lda.w $75CC,y
    sta.w $3E27,x
    lda.w wArmyEnemyColors,y
    sta.w $3E28,x
    jsr.w SetArmyObjectBits
    ply
    iny
    dec.b $30
    beq PositionArmyEnemyAtF9
    jmp.w PositionArmyEnemyLoop62
PositionArmyEnemyAtF9:
    ply
    rep #$20
    tya
    clc
    adc.w #$0008
    tay
    sep #$20
    dec.b $2E
    beq PositionArmyEnemyAt10B
    jmp.w PositionArmyEnemyLoop08
PositionArmyEnemyAt10B:
    rts
PositionArmyEnemyEnd:
.ENDS

; Refresh XY and size for active troops. Clear contact and
; terrain mark bits. Skip absent records without consuming count.
.BANK 3 SLOT 0
.ORG $83AD
.SECTION "UpdateArmyObjects" FORCE
UpdateArmyObjects:
    lda.w $0000,x
    sta.b $2E
    bit.b #$80
    bne UpdateArmyObjectsAt43
    dec.b $2C
    bit.b #$60
    bne UpdateArmyObjectsAt43
    lda.b #$11
    trb.b $2E
    lda.b $2E
    sta.w $0000,x
    lda.b #$00
    xba
    lda.w $0009,x
    sta.b armyOamIndex
    rep #$20
    asl a
    asl a
    tay
    sep #$20
    lda.w $000F,x
    sta.w $3E26,y
    lda.w $000D,x
    sta.w wArmyOam,y
    lda.w $000E,x
    clc
    rol a
    rol a
    and.b #$01
    ora.w $000A,x
    sta.b armyOamBits
    jsr.w SetArmyObjectBits
UpdateArmyObjectsAt43:
    jsr.w NextArmyTroop
    sep #$20
    lda.b $2C
    bne UpdateArmyObjects
    rts
UpdateArmyObjectsEnd:
.ENDS

; Set both high bits and move the selected object to 80,E0.
.BANK 3 SLOT 0
.ORG $83FA
.SECTION "HideArmyObject" FORCE
HideArmyObject:
    phx
    sta.b armyOamIndex
    lda.b #$03
    sta.b armyOamBits
    jsr.w SetArmyObjectBits
    lda.b #$00
    xba
    lda.b armyOamIndex
    rep #$20
    asl a
    asl a
    tax
    lda.w #$E080
    sta.w wArmyOam,x
    sep #$20
    plx
    rts
HideArmyObjectEnd:
.ENDS
