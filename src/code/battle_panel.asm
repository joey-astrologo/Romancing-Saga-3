; Save the field stack and bank, switch to combat D and dispatch request 05.
; Bit seven of 21 is live only during the calculation.
.BANK 2 SLOT 0
.ORG $0064
.SECTION "RunBattlePanel" FORCE
RunBattlePanel:
    rep #$20
    tsc
    sta.l wBattleSavedSP
    sep #$20
    phx
    phy
    jsl.l EnterBattleBank
    jsl.l ResetBattleState
    lda.b feRowFlags
    ora.b #$80
    sta.b feRowFlags
    lda.b panelOperation
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jsr (PanelOperations,x)
    lda.b feRowFlags
    and.b #$7F
    sta.b feRowFlags
    ldx.w wFeSavedD
    phx
    pld
    lda.w wFeSavedDB
    pha
    plb
    ply
    plx
    rep #$20
    lda.l wBattleSavedSP
    tcs
    sep #$20
    rtl
RunBattlePanelEnd:
.ENDS

; Copy one member, seed the seven base stats and apply armor.
; Action zero contributes one sample even with no qualifying weapon.
.BANK 2 SLOT 0
.ORG $00AB
.SECTION "AveragePanelPower" FORCE
AveragePanelPower:
    stz.b battleDefense
    stz.b panelRating
    stz.b $08
    stz.b panelSamples
    lda.b panelMember
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex128
    clc
    adc.w #$F000
    sta.b battleTarget
    sep #$20
    ldx.w #$2280
    stx.b battleActor
    jsl.l CopyBattleActor
    jsr.w LocateBattleTemplate
    ldy.w #$0006
    sty.b battleRangeStart
    ldy.w #$001E
    sty.b battleRangeEnd
AveragePanelPowerLoop30:
    ldy.b battleRangeStart
    lda [battleNamePtr],y
    and.b #$7F
    iny
    sty.b battleRangeStart
    ldy.b battleRangeEnd
    sta (battleActor),y
    iny
    sty.b battleRangeEnd
    cpy.w #$0025
    bne AveragePanelPowerLoop30
    jsl.l ResetBattleActor
    jsr.w ApplyBattleArmor
    ldx.w #$153D
    stx.b battleCommand
    ldy.w #$0000
    lda.b #$00
    sta (battleCommand),y
    jsr.w AddPanelWeapons
    lda.b #$00
    sta.b battleActionID
    jsr.w EstimatePanelPower
    rep #$20
    lda.b battleBasePower
    clc
    adc.b panelRating
    sta.b panelRating
    sep #$20
    inc.b panelSamples
    ldx.b panelRating
    stx.b battleDividend
    lda.b panelSamples
    sta.b battleRandomLow
    jsr.w DivideBattleByByte
    ldx.b battleDivisor
    stx.b panelRating
    rts
AveragePanelPowerEnd:
.ENDS

; Try four equipped IDs. Skip empty slots and five excluded classes.
; FE:379F supplies the action at three bytes per weapon group.
.BANK 2 SLOT 0
.ORG $012A
.SECTION "AddPanelWeapons" FORCE
AddPanelWeapons:
    ldy.w #$0047
AddPanelWeaponsLoop03:
    phy
    lda (battleActor),y
    cmp.b #$FF
    beq AddPanelWeaponsAt5A
    sta.b battleWeapon
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    cmp.b #$48
    beq AddPanelWeaponsAt5A
    cmp.b #$50
    beq AddPanelWeaponsAt5A
    cmp.b #$58
    beq AddPanelWeaponsAt5A
    cmp.b #$68
    beq AddPanelWeaponsAt5A
    cmp.b #$C0
    beq AddPanelWeaponsAt5A
    jsr.w ShiftBattleRightThree
    sta.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w MultiplyBattleBytes
    sep #$20
    ldx.b battleDividend
    lda.l romWeaponActions,x
    cmp.b #$FF
    beq AddPanelWeaponsAt5A
    sta.b battleActionID
    jsr.w EstimatePanelPower
    rep #$20
    lda.b battleBasePower
    clc
    adc.b panelRating
    sta.b panelRating
    sep #$20
    inc.b panelSamples
AddPanelWeaponsAt5A:
    ply
    iny
    cpy.w #$004B
    bne AddPanelWeaponsLoop03
    rts
AddPanelWeaponsEnd:
.ENDS

; Save the alternate pointer and command slot across the stat rebuild.
; Set one hit and use paired stat and power calls for effects zero through three.
.BANK 2 SLOT 0
.ORG $018C
.SECTION "EstimatePanelPower" FORCE
EstimatePanelPower:
    ldx.b battleAlternate
    phx
    lda.b battleAlternateBank
    pha
    ldx.b battleSlot
    phx
    ldx.b battleCommand
    stx.b battleSlot
    jsr.w LocateAlternateAction
    ldx.b battleAlternate
    stx.b battleData
    lda.b battleAlternateBank
    sta.b battleDataBank
    jsr.w ReadActionParameters
    jsr.w ReadActionProficiency
    jsr.w BuildCombatStats
    lda.b #$01
    sta.b battleHits
    stz.b battleBasePower
    stz.b $EC
    ldy.w #$000A
    lda [battleData],y
    cmp.b #$09
    beq EstimatePanelPowerAt49
    cmp.b #$04
    bcs EstimatePanelPowerAt4F
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    phx
    jsr (PanelStatHandlers,x)
    plx
    jsr (PanelPowerHandlers,x)
    bra EstimatePanelPowerAt4F
EstimatePanelPowerAt49:
    jsr.w UseFlatWill
    jsr.w ComputeWillPower
EstimatePanelPowerAt4F:
    plx
    stx.b battleSlot
    pla
    sta.b battleAlternateBank
    plx
    stx.b battleAlternate
    rts
EstimatePanelPowerEnd:
.ENDS

; Copy the requested actor into slot zero. Return one for the first
; successful predicate, two for the second, zero otherwise.
.BANK 2 SLOT 0
.ORG $01F5
.SECTION "ReadPanelBadge" FORCE
ReadPanelBadge:
    lda.b panelMember
    rep #$20
    and.w #$00FF
    jsr.w ScaleBattleIndex128
    clc
    adc.w #$F000
    sta.b battleTarget
    sep #$20
    ldx.w #$2280
    stx.b battleActor
    jsl.l CopyBattleActor
    jsr.w IsWeaponSpecialist
    bne ReadPanelBadgeAt24
    lda.b #$01
    bra ReadPanelBadgeAt2F
ReadPanelBadgeAt24:
    jsr.w IsSpellSpecialist
    bne ReadPanelBadgeAt2D
    lda.b #$02
    bra ReadPanelBadgeAt2F
ReadPanelBadgeAt2D:
    lda.b #$00
ReadPanelBadgeAt2F:
    sta.b panelBadge
    rts
ReadPanelBadgeEnd:
.ENDS

; Add BF divided by eight to the long pointer and set one MSB-first bit.
; B3 is advanced, so the next call must supply a fresh base.
.BANK 2 SLOT 0
.ORG $02CE
.SECTION "SetBattleBit" FORCE
SetBattleBit:
    sep #$20
    ldx.b battleBits
    phx
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    pha
    and.w #$FFF8
    jsr.w ShiftBattleRightThree
    sta.b battleDividend
    pla
    and.w #$0007
    sta.b battleDivisor
    pla
    clc
    adc.b battleDividend
    sta.b battleBits
    lda.b battleDivisor
    tax
    sep #$20
    lda [battleBits]
    ora.l BattleBitMasks,x
    sta [battleBits]
    rts
SetBattleBitEnd:
.ENDS

; Same addressing as SetBattleBit. Return Z set for a clear bit.
.BANK 2 SLOT 0
.ORG $02FD
.SECTION "TestBattleBit" FORCE
TestBattleBit:
    sep #$20
    ldx.b battleBits
    phx
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    pha
    and.w #$FFF8
    jsr.w ShiftBattleRightThree
    sta.b battleDividend
    pla
    and.w #$0007
    sta.b battleDivisor
    pla
    clc
    adc.b battleDividend
    sta.b battleBits
    lda.b battleDivisor
    tax
    sep #$20
    lda.l BattleBitMasks,x
    sta.b battleRandomHigh
    lda [battleBits]
    bit.b battleRandomHigh
    rts
TestBattleBitEnd:
.ENDS
