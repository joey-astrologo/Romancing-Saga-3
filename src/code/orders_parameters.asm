; Add a random leader contribution unless slowed. Adjust speed
; by the order and scale the result.
.BANK 3 SLOT 0
.ORG $B062
.SECTION "RollPartyStep" FORCE
RollPartyStep:
    stz.b armyScale
    lda.w wArmyPartyTroop,x
    bit.b #$08
    bne RollPartyStepAt11
    lda.w $6F0B
    sta.b armyScale
    jsr.w RollArmyScale
RollPartyStepAt11:
    lda.b armyScale
    clc
    adc.w wArmyPartySpeed,x
    jsr.w ModifyPartySpeed
    jsr.w ScalePartyStep
    rts
RollPartyStepEnd:
.ENDS

; Add a second roll bounded by the modified speed.
.BANK 3 SLOT 0
.ORG $B080
.SECTION "RollPartyExchangeStep" FORCE
RollPartyExchangeStep:
    stz.b armyScale
    lda.w wArmyPartyTroop,x
    bit.b #$08
    bne RollPartyExchangeStepAt11
    lda.w $6F0B
    sta.b armyScale
    jsr.w RollArmyScale
RollPartyExchangeStepAt11:
    lda.b armyScale
    clc
    adc.w wArmyPartySpeed,x
    jsr.w ModifyPartySpeed
    sta.b $34
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b armyScale
    clc
    adc.b $34
    jsr.w ScalePartyStep
    rts
RollPartyExchangeStepEnd:
.ENDS

; Scale the input by a variable percentage from the formation.
.BANK 3 SLOT 0
.ORG $B0AA
.SECTION "ScalePartyStep" FORCE
ScalePartyStep:
    sta.b $71
    stz.b armyDividend
    lda.b #$64
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    pha
    lda.b $75
    pha
    lda.w $6F2B
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b armyScale
    clc
    adc.w $6F2C
    sta.b armyFactor
    pla
    sta.b $73
    pla
    sta.b armyDivisor
    jsr.w MultiplyArmyWordByte
    lda.b $75
    rts
ScalePartyStepEnd:
.ENDS

; Add a leader contribution unless slowed and modify speed.
.BANK 3 SLOT 0
.ORG $B0D7
.SECTION "RollEnemyStep" FORCE
RollEnemyStep:
    stz.b armyScale
    lda.w wArmyEnemyTroop,x
    bit.b #$08
    bne RollEnemyStepAt11
    lda.w $7C60
    sta.b armyScale
    jsr.w RollArmyScale
RollEnemyStepAt11:
    lda.b armyScale
    clc
    adc.w wArmyEnemySpeed,x
    jsr.w ModifyEnemySpeed
    jsr.w ScaleEnemyStep
    rts
RollEnemyStepEnd:
.ENDS

; Use the extra roll for the opposing exchange.
.BANK 3 SLOT 0
.ORG $B0F5
.SECTION "RollEnemyExchangeStep" FORCE
RollEnemyExchangeStep:
    stz.b armyScale
    lda.w wArmyEnemyTroop,x
    bit.b #$08
    bne RollEnemyExchangeStepAt11
    lda.w $7C60
    sta.b armyScale
    jsr.w RollArmyScale
RollEnemyExchangeStepAt11:
    lda.b armyScale
    clc
    adc.w wArmyEnemySpeed,x
    jsr.w ModifyEnemySpeed
    sta.b $34
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b armyScale
    clc
    adc.b $34
    jsr.w ScaleEnemyStep
    rts
RollEnemyExchangeStepEnd:
.ENDS

; Use the enemy formation's base and random percentage.
.BANK 3 SLOT 0
.ORG $B11F
.SECTION "ScaleEnemyStep" FORCE
ScaleEnemyStep:
    sta.b $71
    stz.b armyDividend
    lda.b #$64
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    pha
    lda.b $75
    pha
    lda.w $7C80
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b armyScale
    clc
    adc.w $7C81
    sta.b armyFactor
    pla
    sta.b $73
    pla
    sta.b armyDivisor
    jsr.w MultiplyArmyWordByte
    lda.b $75
    rts
ScaleEnemyStepEnd:
.ENDS

; Distinguish guard, ordinary and reversed behavior with
; palette bits 1..3 in the object attributes.
.BANK 3 SLOT 0
.ORG $B14C
.SECTION "ColorPartyOrder" FORCE
ColorPartyOrder:
    lda.b armyMessageMode
    bit.b #$20
    bne ColorPartyOrderAt55
    lda.w wArmyPartyCount
    sta.b $2C
    ldx.w #$0000
ColorPartyOrderLoop0E:
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne ColorPartyOrderAt4C
    dec.b $2C
    bit.b #$60
    bne ColorPartyOrderAt4C
    lda.w wArmyPartyBehavior,x
    bit.b #$02
    beq ColorPartyOrderAt29
    lda.w wArmyPartyColors,x
    and.b #$0E
    bra ColorPartyOrderAt33
ColorPartyOrderAt29:
    bit.b #$01
    beq ColorPartyOrderAt31
    lda.b #$0E
    bra ColorPartyOrderAt33
ColorPartyOrderAt31:
    lda.b #$0C
ColorPartyOrderAt33:
    sta.b $7E
    lda.b #$00
    xba
    lda.w wArmyPartySprite,x
    rep #$20
    asl a
    asl a
    tay
    sep #$20
    lda.w $3E28,y
    and.b #$F1
    ora.b $7E
    sta.w $3E28,y
ColorPartyOrderAt4C:
    jsr.w NextArmyTroop
    sep #$20
    lda.b $2C
    bne ColorPartyOrderLoop0E
ColorPartyOrderAt55:
    rts
ColorPartyOrderEnd:
.ENDS

; Fall back to the first order if A exceeds group count.
.BANK 3 SLOT 0
.ORG $B1A2
.SECTION "RequirePartyGroups" FORCE
RequirePartyGroups:
    cmp.w wArmyPartyGroups
    bcc RequirePartyGroupsAt21
    beq RequirePartyGroupsAt21
    lda.b #$00
    xba
    lda.w wArmyPartyOrders
    sta.w wArmyOrder
    rep #$20
    asl a
    asl a
    tax
    sta.w wArmyOrderOffset
    sep #$20
    jsr (ArmyOrderStarts,x)
    lda.b #$01
    bra RequirePartyGroupsAt23
RequirePartyGroupsAt21:
    lda.b #$00
RequirePartyGroupsAt23:
    rts
RequirePartyGroupsEnd:
.ENDS

; Perform the same fallback using the opposing order list.
.BANK 3 SLOT 0
.ORG $B1C6
.SECTION "RequireEnemyGroups" FORCE
RequireEnemyGroups:
    cmp.w wArmyEnemyGroups
    bcc RequireEnemyGroupsAt21
    beq RequireEnemyGroupsAt21
    lda.b #$00
    xba
    lda.w wArmyEnemyOrders
    sta.w wArmyOrder
    rep #$20
    asl a
    asl a
    tax
    sta.w wArmyOrderOffset
    sep #$20
    jsr (ArmyOrderStarts+2,x)
    lda.b #$01
    bra RequireEnemyGroupsAt23
RequireEnemyGroupsAt21:
    lda.b #$00
RequireEnemyGroupsAt23:
    rts
RequireEnemyGroupsEnd:
.ENDS

; Copy the three order parameters to the attack, defense
; and speed modifier slots.
.BANK 3 SLOT 0
.ORG $B1EA
.SECTION "LoadPartyModifiers" FORCE
LoadPartyModifiers:
    lda.b #$01
    sta.b $2C
    ldy.w #$002A
    jsr.w SetPartyModifier
    lda.b #$02
    sta.b $2C
    ldy.w #$002B
    jsr.w SetPartyModifier
    lda.b #$03
    sta.b $2C
    ldy.w #$002C
    jsr.w SetPartyModifier
    rts
LoadPartyModifiersEnd:
.ENDS

; Copy the opposing order parameters.
.BANK 3 SLOT 0
.ORG $B209
.SECTION "LoadEnemyModifiers" FORCE
LoadEnemyModifiers:
    lda.b #$01
    sta.b $2C
    ldy.w #$002A
    jsr.w SetEnemyModifier
    lda.b #$02
    sta.b $2C
    ldy.w #$002B
    jsr.w SetEnemyModifier
    lda.b #$03
    sta.b $2C
    ldy.w #$002C
    jsr.w SetEnemyModifier
    rts
LoadEnemyModifiersEnd:
.ENDS

; Read EF:D471 plus the order stride and offset 2C.
; Store at leader base plus Y.
.BANK 3 SLOT 0
.ORG $B228
.SECTION "SetPartyModifier" FORCE
SetPartyModifier:
    lda.b #$00
    sta.b $2D
    xba
    lda.w wArmyPartyOrder
    rep #$20
    asl a
    asl a
    clc
    adc.b $2C
    tax
    sep #$20
    lda.l $EFD471,x
    sta.w wArmyPartyLeader,y
    rts
SetPartyModifierEnd:
.ENDS

; Copy one parameter to the corresponding enemy field.
.BANK 3 SLOT 0
.ORG $B242
.SECTION "SetEnemyModifier" FORCE
SetEnemyModifier:
    lda.b #$00
    sta.b $2D
    xba
    lda.w wArmyEnemyOrder
    rep #$20
    asl a
    asl a
    clc
    adc.b $2C
    tax
    sep #$20
    lda.l $EFD471,x
    sta.w wArmyEnemyLeader,y
    rts
SetEnemyModifierEnd:
.ENDS

; Return four times the active party order in X.
.BANK 3 SLOT 0
.ORG $B25C
.SECTION "IndexPartyOrder" FORCE
IndexPartyOrder:
    lda.b #$00
    xba
    lda.w wArmyPartyOrder
    rep #$20
    asl a
    asl a
    clc
    tax
    sep #$20
    rts
IndexPartyOrderEnd:
.ENDS

; Return four times the active enemy order in X.
.BANK 3 SLOT 0
.ORG $B26B
.SECTION "IndexEnemyOrder" FORCE
IndexEnemyOrder:
    lda.b #$00
    xba
    lda.w wArmyEnemyOrder
    rep #$20
    asl a
    asl a
    clc
    tax
    sep #$20
    rts
IndexEnemyOrderEnd:
.ENDS

; Read byte one, preserving X.
.BANK 3 SLOT 0
.ORG $B27A
.SECTION "PartyOrderParameterOne" FORCE
PartyOrderParameterOne:
    phx
    jsr.w IndexPartyOrder
    lda.l $EFD472,x
    plx
    rts
PartyOrderParameterOneEnd:
.ENDS

; Read byte two.
.BANK 3 SLOT 0
.ORG $B284
.SECTION "PartyOrderParameterTwo" FORCE
PartyOrderParameterTwo:
    phx
    jsr.w IndexPartyOrder
    lda.l $EFD473,x
    plx
    rts
PartyOrderParameterTwoEnd:
.ENDS

; Read byte three.
.BANK 3 SLOT 0
.ORG $B28E
.SECTION "PartyOrderParameterThree" FORCE
PartyOrderParameterThree:
    phx
    jsr.w IndexPartyOrder
    lda.l $EFD474,x
    plx
    rts
PartyOrderParameterThreeEnd:
.ENDS

; Read opposing byte one.
.BANK 3 SLOT 0
.ORG $B298
.SECTION "EnemyOrderParameterOne" FORCE
EnemyOrderParameterOne:
    phx
    jsr.w IndexEnemyOrder
    lda.l $EFD472,x
    plx
    rts
EnemyOrderParameterOneEnd:
.ENDS

; Read opposing byte two.
.BANK 3 SLOT 0
.ORG $B2A2
.SECTION "EnemyOrderParameterTwo" FORCE
EnemyOrderParameterTwo:
    phx
    jsr.w IndexEnemyOrder
    lda.l $EFD473,x
    plx
    rts
EnemyOrderParameterTwoEnd:
.ENDS

; Read opposing byte three.
.BANK 3 SLOT 0
.ORG $B2AC
.SECTION "EnemyOrderParameterThree" FORCE
EnemyOrderParameterThree:
    phx
    jsr.w IndexEnemyOrder
    lda.l $EFD474,x
    plx
    rts
EnemyOrderParameterThreeEnd:
.ENDS

; Use EF:C89A pairs to spend, then recover resolve.
.BANK 3 SLOT 0
.ORG $B2B6
.SECTION "TickPartyResolve" FORCE
TickPartyResolve:
    phy
    txy
    lda.b #$00
    xba
    lda.w wArmyPartyOrder
    asl a
    tax
    phx
    lda.l $EFC89A,x
    tyx
    jsr.w SpendPartyResolve
    plx
    lda.l $EFC89B,x
    tyx
    jsr.w RecoverPartyResolve
    tyx
    ply
    rts
TickPartyResolveEnd:
.ENDS

; Apply the enemy order's resolve pair.
.BANK 3 SLOT 0
.ORG $B2D5
.SECTION "TickEnemyResolve" FORCE
TickEnemyResolve:
    phy
    txy
    lda.b #$00
    xba
    lda.w wArmyEnemyOrder
    asl a
    tax
    phx
    lda.l $EFC89A,x
    tyx
    jsr.w SpendEnemyResolve
    plx
    lda.l $EFC89B,x
    tyx
    jsr.w RecoverEnemyResolve
    tyx
    ply
    rts
TickEnemyResolveEnd:
.ENDS

; Open message 16 with party styling.
.BANK 3 SLOT 0
.ORG $B2F4
.SECTION "AnnouncePartyTest" FORCE
AnnouncePartyTest:
    lda.b #$01
    sta.w $0093
    lda.b #$9F
    sta.w $0028
    lda.b #$03
    sta.w $0092
    lda.b #$01
    trb.b armyOrderLock
    ldx.w #$0016
    stx.w $0080
    ldx.w #$B273
    jsr.w RunArmyPanel
    rts
AnnouncePartyTestEnd:
.ENDS

; Open message 16 with enemy styling.
.BANK 3 SLOT 0
.ORG $B314
.SECTION "AnnounceEnemyTest" FORCE
AnnounceEnemyTest:
    lda.b #$02
    sta.w $0093
    lda.b #$30
    sta.w $0028
    lda.b #$03
    sta.w $0092
    lda.b #$01
    tsb.b armyOrderLock
    ldx.w #$0016
    stx.w $0080
    ldx.w #$B273
    jsr.w RunArmyPanel
    rts
AnnounceEnemyTestEnd:
.ENDS
