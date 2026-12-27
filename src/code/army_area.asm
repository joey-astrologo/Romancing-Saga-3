; Traverse squads from Y. Apply a field operation to each
; active troop's base plus the word at 32.
.BANK 3 SLOT 0
.ORG $FA73
.SECTION "UpdatePartyGroups" FORCE
UpdatePartyGroups:
    phy
    lda.w $6CFA,y
    sta.b $36
UpdatePartyGroupsLoop06:
    phy
    lda.w $6CFD,y
    jsr.w IndexArmySquad
    lda.w $6E2D,x
    sta.b $38
    beq UpdatePartyGroupsAt49
    rep #$20
    lda.w $6E2B,x
    tay
    sep #$20
UpdatePartyGroupsLoop1C:
    phy
    lda.w $6EAB,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne UpdatePartyGroupsAt43
    dec.b $38
    bit.b #$60
    bne UpdatePartyGroupsAt43
    rep #$20
    txa
    clc
    adc.w #$6F31
    clc
    adc.b $32
    sta.b $3A
    sep #$20
    ldx.b $3E
    jsr (TroopFieldHandlers,x)
UpdatePartyGroupsAt43:
    ply
    iny
    lda.b $38
    bne UpdatePartyGroupsLoop1C
UpdatePartyGroupsAt49:
    ply
    iny
    dec.b $36
    bne UpdatePartyGroupsLoop06
    ply
    jsr.w NextArmyGroup
    dec.b $3C
    bne UpdatePartyGroups
    rts
UpdatePartyGroupsEnd:
.ENDS

; Traverse the parallel enemy arrays.
.BANK 3 SLOT 0
.ORG $FACB
.SECTION "UpdateEnemyGroups" FORCE
UpdateEnemyGroups:
    phy
    lda.w $7C87,y
    sta.b $36
UpdateEnemyGroupsLoop06:
    phy
    lda.w $7C8A,y
    jsr.w IndexArmySquad
    lda.w $7DBA,x
    sta.b $38
    beq UpdateEnemyGroupsAt49
    rep #$20
    lda.w $7DB8,x
    tay
    sep #$20
UpdateEnemyGroupsLoop1C:
    phy
    lda.w $7E38,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne UpdateEnemyGroupsAt43
    dec.b $38
    bit.b #$60
    bne UpdateEnemyGroupsAt43
    rep #$20
    txa
    clc
    adc.w #$75C1
    clc
    adc.b $32
    sta.b $3A
    sep #$20
    ldx.b $3E
    jsr (TroopFieldHandlers,x)
UpdateEnemyGroupsAt43:
    ply
    iny
    lda.b $38
    bne UpdateEnemyGroupsLoop1C
UpdateEnemyGroupsAt49:
    ply
    iny
    dec.b $36
    bne UpdateEnemyGroupsLoop06
    ply
    jsr.w NextArmyGroup
    dec.b $3C
    bne UpdateEnemyGroups
    rts
UpdateEnemyGroupsEnd:
.ENDS

; Clamp the sum to the adjacent maximum byte.
.BANK 3 SLOT 0
.ORG $FB23
.SECTION "IncreaseTroopField" FORCE
IncreaseTroopField:
    ldx.b $3A
    lda.w $0001,x
    sta.b $34
    stz.b $35
    lda.b #$00
    xba
    lda.w $0000,x
    rep #$20
    clc
    adc.b armyEffectA
    cmp.b $34
    sep #$20
    bcc IncreaseTroopFieldAt1D
    lda.w $0001,x
IncreaseTroopFieldAt1D:
    sta.w $0000,x
    rts
IncreaseTroopFieldEnd:
.ENDS

; Subtract parameter B, minimum zero.
.BANK 3 SLOT 0
.ORG $FB44
.SECTION "ReduceTroopField" FORCE
ReduceTroopField:
    ldx.b $3A
    lda.w $0000,x
    sec
    sbc.b armyEffectB
    bcs ReduceTroopFieldAt0C
    lda.b #$00
ReduceTroopFieldAt0C:
    sta.w $0000,x
    rts
ReduceTroopFieldEnd:
.ENDS

; Add a scaled roll to A and subtract the low byte.
.BANK 3 SLOT 0
.ORG $FB54
.SECTION "DrainTroopField" FORCE
DrainTroopField:
    lda.b armyEffectB
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b armyScale
    clc
    adc.b armyEffectA
    sta.b armyScale
    ldx.b $3A
    lda.w $0000,x
    sec
    sbc.b armyScale
    bcs DrainTroopFieldAt1A
    lda.b #$00
DrainTroopFieldAt1A:
    sta.w $0000,x
    rts
DrainTroopFieldEnd:
.ENDS

; Walk 42-byte troops. Exclude flags E0 and require the
; trait mask in byte four. Test half-open X and Y ranges
; before choosing a side and operation.
.BANK 3 SLOT 0
.ORG $FB72
.SECTION "ScanArmyArea" FORCE
ScanArmyArea:
    phx
ScanArmyAreaLoop01:
    lda.w $0000,y
    bit.b #$80
    bne ScanArmyAreaAt42
    dec.b armyAreaCount
    bit.b #$60
    bne ScanArmyAreaAt42
    lda.w $0004,y
    bit.b armyEffectB
    beq ScanArmyAreaAt42
    lda.w $000F,y
    cmp.b armyAreaTop
    bcc ScanArmyAreaAt42
    cmp.b armyAreaBottom
    bcs ScanArmyAreaAt42
    rep #$20
    lda.w $000D,y
    bit.w #$8000
    bne ScanArmyAreaAt42
    cmp.b armyAreaLeft
    bcc ScanArmyAreaAt42
    cmp.b armyAreaRight
    bcs ScanArmyAreaAt42
    sep #$20
    ldx.b armyAreaMode
    lda.b armyAreaSide
    bne ScanArmyAreaAt3F
    jsr (ArmyAreaHandlers,x)
    bra ScanArmyAreaAt42
ScanArmyAreaAt3F:
    jsr (ArmyAreaHandlers+2,x)
ScanArmyAreaAt42:
    rep #$20
    tya
    clc
    adc.w #$002A
    tay
    sep #$20
    lda.b armyAreaCount
    bne ScanArmyAreaLoop01
    plx
    rts
ScanArmyAreaEnd:
.ENDS

; Subtract parameter C from troop byte 16, minimum zero.
.BANK 3 SLOT 0
.ORG $FBCC
.SECTION "ReduceAreaGauge" FORCE
ReduceAreaGauge:
    lda.w $0016,y
    sec
    sbc.b armyEffectC
    bcs ReduceAreaGaugeAt0A
    lda.b #$00
ReduceAreaGaugeAt0A:
    sta.w $0016,y
    rts
ReduceAreaGaugeEnd:
.ENDS

; Scale C, discount by EF:D7FE if bit zero of byte one
; is set and subtract from the gauge.
.BANK 3 SLOT 0
.ORG $FBDA
.SECTION "RollAreaGauge" FORCE
RollAreaGauge:
    lda.b armyEffectC
    sta.b armyScale
    jsr.w RollArmyScale
    lda.w $0001,y
    bit.b #$01
    beq RollAreaGaugeAt1B
    lda.b armyScale
    sec
    sbc.l $EFD7FE
    sta.b armyScale
    bcs RollAreaGaugeAt1B
    stz.b armyScale
RollAreaGaugeAt1B:
    lda.w $0016,y
    sec
    sbc.b armyScale
    bcs RollAreaGaugeAt25
    lda.b #$00
RollAreaGaugeAt25:
    sta.w $0016,y
    rts
RollAreaGaugeEnd:
.ENDS
