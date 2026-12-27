; Select the party attack modifier.
.BANK 3 SLOT 0
.ORG $6B77
.SECTION "ModifyPartyAttack" FORCE
ModifyPartyAttack:
    sta.b $50
    lda.w wArmyPartyAttackMod
    jsr.w ApplyArmyModifier
    rts
ModifyPartyAttackEnd:
.ENDS

; Select the party defense modifier.
.BANK 3 SLOT 0
.ORG $6B80
.SECTION "ModifyPartyDefense" FORCE
ModifyPartyDefense:
    sta.b $50
    lda.w wArmyPartyDefenseMod
    jsr.w ApplyArmyModifier
    rts
ModifyPartyDefenseEnd:
.ENDS

; Select the party speed modifier.
.BANK 3 SLOT 0
.ORG $6B89
.SECTION "ModifyPartySpeed" FORCE
ModifyPartySpeed:
    sta.b $50
    lda.w wArmyPartySpeedMod
    jsr.w ApplyArmyModifier
    rts
ModifyPartySpeedEnd:
.ENDS

; Select the party resolve modifier.
.BANK 3 SLOT 0
.ORG $6B92
.SECTION "ModifyPartyResolve" FORCE
ModifyPartyResolve:
    sta.b $50
    lda.w wArmyPartyResolveMod
    jsr.w ApplyArmyModifier
    rts
ModifyPartyResolveEnd:
.ENDS

; Select the enemy attack modifier.
.BANK 3 SLOT 0
.ORG $6B9B
.SECTION "ModifyEnemyAttack" FORCE
ModifyEnemyAttack:
    sta.b $50
    lda.w wArmyEnemyAttackMod
    jsr.w ApplyArmyModifier
    rts
ModifyEnemyAttackEnd:
.ENDS

; Select the enemy defense modifier.
.BANK 3 SLOT 0
.ORG $6BA4
.SECTION "ModifyEnemyDefense" FORCE
ModifyEnemyDefense:
    sta.b $50
    lda.w wArmyEnemyDefenseMod
    jsr.w ApplyArmyModifier
    rts
ModifyEnemyDefenseEnd:
.ENDS

; Select the enemy speed modifier.
.BANK 3 SLOT 0
.ORG $6BAD
.SECTION "ModifyEnemySpeed" FORCE
ModifyEnemySpeed:
    sta.b $50
    lda.w wArmyEnemySpeedMod
    jsr.w ApplyArmyModifier
    rts
ModifyEnemySpeedEnd:
.ENDS

; Select the enemy resolve modifier.
.BANK 3 SLOT 0
.ORG $6BB6
.SECTION "ModifyEnemyResolve" FORCE
ModifyEnemyResolve:
    sta.b $50
    lda.w wArmyEnemyResolveMod
    jsr.w ApplyArmyModifier
    rts
ModifyEnemyResolveEnd:
.ENDS

; Apply a sign-magnitude byte to the saved value at 50.
; Clamp the signed word sum to an unsigned byte.
.BANK 3 SLOT 0
.ORG $6BBF
.SECTION "ApplyArmyModifier" FORCE
ApplyArmyModifier:
    sta.b $52
    stz.b $53
    stz.b $51
    lda.b #$80
    trb.b $52
    beq ApplyArmyModifierAt18
    rep #$20
    lda.w #$0000
    sec
    sbc.b $52
    sta.b $52
    sep #$20
ApplyArmyModifierAt18:
    rep #$20
    lda.b $50
    clc
    adc.b $52
    cmp.w #$0100
    bcc ApplyArmyModifierAt31
    bit.w #$8000
    beq ApplyArmyModifierAt2E
    lda.w #$0000
    bra ApplyArmyModifierAt31
ApplyArmyModifierAt2E:
    lda.w #$00FF
ApplyArmyModifierAt31:
    sep #$20
    rts
ApplyArmyModifierEnd:
.ENDS

; Decrement both lock timers unless a panel is open. Clear
; the restriction and optionally speak a message at expiry.
.BANK 3 SLOT 0
.ORG $6BF3
.SECTION "TickArmyLocks" FORCE
TickArmyLocks:
    ldx.b armyOrderListMode
    cpx.w #$0001
    bcs TickArmyLocksAt6F
    ldx.w $81F5
    beq TickArmyLocksAt3B
    dex
    stx.w $81F5
    bne TickArmyLocksAt3B
    lda.b #$10
    trb.b armyOrderLock
    lda.b #$01
    trb.b armyOrderLock
    stz.w $0093
    lda.b #$9F
    sta.w $0028
    lda.b #$03
    sta.w $0092
    ldx.w $8201
    cpx.w #$FFFF
    beq TickArmyLocksAt3B
    stx.w $0080
    ldx.w #$B273
    jsr.w RunArmyPanel
    jsr.w WaitStrategyFrame
TickArmyLocksAt3B:
    ldx.w $81F7
    beq TickArmyLocksAt6F
    dex
    stx.w $81F7
    bne TickArmyLocksAt6F
    lda.b #$20
    trb.b armyOrderLock
    lda.b #$01
    tsb.b armyOrderLock
    stz.w $0093
    lda.b #$30
    sta.w $0028
    lda.b #$03
    sta.w $0092
    ldx.w $8203
    cpx.w #$FFFF
    beq TickArmyLocksAt6F
    stx.w $0080
    ldx.w #$B273
    jsr.w RunArmyPanel
    jsr.w WaitStrategyFrame
TickArmyLocksAt6F:
    rts
TickArmyLocksEnd:
.ENDS

; Copy the left sixteen cells across sixteen rows to the right
; half and write the full map to VRAM 7400.
.BANK 3 SLOT 0
.ORG $6C63
.SECTION "MirrorArmyLayer" FORCE
MirrorArmyLayer:
    lda.b #$7F
    sta.b captionSourceBank
    sta.b captionSecondBank
    ldy.w #$4265
    sty.b captionSource
    ldy.w #$4285
    sty.b captionSecondPtr
    lda.b #$10
    sta.b $2C
MirrorArmyLayerLoop14:
    ldy.w #$0000
MirrorArmyLayerLoop17:
    lda [captionSource],y
    sta [captionSecondPtr],y
    iny
    cpy.w #$0020
    bcc MirrorArmyLayerLoop17
    rep #$20
    lda.b captionSource
    clc
    adc.w #$0040
    sta.b captionSource
    lda.b captionSecondPtr
    clc
    adc.w #$0040
    sta.b captionSecondPtr
    sep #$20
    dec.b $2C
    bne MirrorArmyLayerLoop14
    lda.b #$7F
    sta.b captionSourceBank
    ldy.w #$4265
    sty.b captionSource
    ldy.w #$0000
    rep #$20
    lda.w #$7400
    sta.l VMADDL
    sep #$20
MirrorArmyLayerLoop50:
    lda [captionSource],y
    sta.l VMDATAL
    iny
    lda [captionSource],y
    sta.l VMDATAH
    iny
    cpy.w #$0800
    bcc MirrorArmyLayerLoop50
    rts
MirrorArmyLayerEnd:
.ENDS

; Check the controlled leader, inventory and four equipment
; slots for 2C. Change regular troop strength and two leader scales.
.BANK 3 SLOT 0
.ORG $6CC7
.SECTION "ApplyArmyItemBonus" FORCE
ApplyArmyItemBonus:
    ldx.w #$0000
    lda.l $7EF000,x
    cmp.w wArmyPartyLeaderID
    bne ApplyArmyItemBonusAt7A
    ldx.w #$0000
ApplyArmyItemBonusLoop0F:
    lda.l $7EF32A,x
    cmp.b #$2C
    beq ApplyArmyItemBonusAt32
    inx
    inx
    cpx.w #$0040
    bcc ApplyArmyItemBonusLoop0F
    ldy.w #$0004
    ldx.w #$0047
ApplyArmyItemBonusLoop24:
    lda.l $7EF000,x
    cmp.b #$2C
    beq ApplyArmyItemBonusAt38
    inx
    dey
    bne ApplyArmyItemBonusLoop24
    bra ApplyArmyItemBonusAt7A
ApplyArmyItemBonusAt32:
    lda.l $7EF32B,x
    beq ApplyArmyItemBonusAt7A
ApplyArmyItemBonusAt38:
    ldx.w #$002A
    lda.w wArmyPartyCount
    dec a
    sta.b $2C
    beq ApplyArmyItemBonusAt56
ApplyArmyItemBonusLoop43:
    lda.l $EFD7FD
    sta.w wArmyPartyStrength,x
    sta.w wArmyPartyMaxStrength,x
    jsr.w NextArmyTroop
    sep #$20
    dec.b $2C
    bne ApplyArmyItemBonusLoop43
ApplyArmyItemBonusAt56:
    lda.l $EFD7FB
    clc
    adc.w wArmyPartyAttackScale
    sta.w wArmyPartyAttackScale
    bcc ApplyArmyItemBonusAt68
    lda.b #$FF
    sta.w wArmyPartyAttackScale
ApplyArmyItemBonusAt68:
    lda.l $EFD7FC
    clc
    adc.w wArmyPartyDefenseScale
    sta.w wArmyPartyDefenseScale
    bcc ApplyArmyItemBonusAt7A
    lda.b #$FF
    sta.w wArmyPartyDefenseScale
ApplyArmyItemBonusAt7A:
    rts
ApplyArmyItemBonusEnd:
.ENDS
