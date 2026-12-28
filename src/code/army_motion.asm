; Append an eight-byte task. Select the program with side
; bit seven. Alternate the sound request by queue parity.
.BANK 3 SLOT 0
.ORG $F011
.SECTION "QueueArmyMotion" FORCE
QueueArmyMotion:
    lda.b #$00
    xba
    lda.w wArmyMotionCount
    rep #$20
    asl a
    asl a
    asl a
    tay
    lda.l $FAB06B
    sta.w wArmyMotionProgram,y
    tax
    lda.b armyCounter
    sta.w wArmyMotionTroop,y
    sep #$20
    lda.b $30
    sta.w wArmyMotionSide,y
    asl a
    bcc QueueArmyMotionAt2F
    rep #$20
    lda.l $FAB06D
    sta.w wArmyMotionProgram,y
    tax
    sep #$20
QueueArmyMotionAt2F:
    lda.b #$00
    sta.w wArmyMotionWait,y
    sta.w wArmyMotionFrame,y
    jsr.w ApplyArmyMotion
    inc.w wArmyMotionCount
    lda.b #$80
    bit.b armySoundOptions
    bne QueueArmyMotionAt75
    jsr.w WaitArmyMailbox
    lda.b #$19
    sta.l cpuMailbox
    lda.w wArmyMotionCount
    lsr a
    bcs QueueArmyMotionAt58
    lda.b #$19
    sta.l cpuMailbox
QueueArmyMotionAt58:
    lda.b #$44
    sta.l cpuMailboxArg
    lda.w wArmyMotionSide,y
    bne QueueArmyMotionAt6B
    lda.b #$FA
    sta.l cpuMailboxParam
    bra QueueArmyMotionAt71
QueueArmyMotionAt6B:
    lda.b #$02
    sta.l cpuMailboxParam
QueueArmyMotionAt71:
    jsl.l ProcessSoundCommand
QueueArmyMotionAt75:
    rts
QueueArmyMotionEnd:
.ENDS

; Use the first FA:B069 program. Reset the actor's size
; and choose a sound based on troop byte three.
.BANK 3 SLOT 0
.ORG $F087
.SECTION "QueueArmyReaction" FORCE
QueueArmyReaction:
    lda.b #$00
    xba
    lda.w wArmyMotionCount
    rep #$20
    asl a
    asl a
    asl a
    tay
    sep #$20
    rep #$20
    lda.l $FAB069
    sta.w wArmyMotionProgram,y
    tax
    lda.b armyCounter
    sta.w wArmyMotionTroop,y
    sep #$20
    lda.b $30
    sta.w wArmyMotionSide,y
    lda.b #$00
    sta.w wArmyMotionWait,y
    sta.w wArmyMotionFrame,y
    phx
    ldx.b armyCounter
    lda.b #$00
    sta.w $000A,x
    lda.w $000C,x
    and.b #$DF
    sta.w $000C,x
    lda.b #$41
    sta.l cpuMailboxArg
    lda.w $0003,x
    cmp.b #$FF
    bcs QueueArmyReactionAt4F
    lda.b #$5F
    sta.l cpuMailboxArg
QueueArmyReactionAt4F:
    plx
    jsr.w ApplyArmyMotion
    inc.w wArmyMotionCount
    lda.b #$80
    bit.b armySoundOptions
    bne QueueArmyReactionAt8A
    jsr.w WaitArmyMailbox
    lda.b #$19
    sta.l cpuMailbox
    lda.l cpuMailboxArg
    cmp.b #$41
    beq QueueArmyReactionAt73
    lda.b #$1A
    sta.l cpuMailbox
QueueArmyReactionAt73:
    lda.w wArmyMotionSide,y
    bne QueueArmyReactionAt80
    lda.b #$FA
    sta.l cpuMailboxParam
    bra QueueArmyReactionAt86
QueueArmyReactionAt80:
    lda.b #$02
    sta.l cpuMailboxParam
QueueArmyReactionAt86:
    jsl.l ProcessSoundCommand
QueueArmyReactionAt8A:
    rts
QueueArmyReactionEnd:
.ENDS

; Decrement delays. Advance four-byte frames until the FF
; sentinel, then retire the sprite and slide remaining entries down.
.BANK 3 SLOT 0
.ORG $F112
.SECTION "TickArmyMotions" FORCE
TickArmyMotions:
    lda.w wArmyMotionCount
    bne TickArmyMotionsAt06
    rts
TickArmyMotionsAt06:
    sta.b armyTemp
    ldx.w #$0000
TickArmyMotionEntry:
    lda.w wArmyMotionWait,x
    beq ReadArmyMotionFrame
    dec a
    sta.w wArmyMotionWait,x
    jmp.w TickArmyMotionsAt87
ReadArmyMotionFrame:
    lda.b #$00
    xba
    lda.w wArmyMotionFrame,x
    inc.w wArmyMotionFrame,x
    rep #$20
    asl a
    asl a
    clc
    adc.w wArmyMotionProgram,x
    phx
    inc a
    inc a
    inc a
    inc a
    tax
    ply
    sep #$20
    lda.l $FAB06F,x
    cmp.b #$FF
    beq RetireArmyMotion
    jsr.w ApplyArmyMotion
    tyx
    bra TickArmyMotionsAt87
RetireArmyMotion:
    tyx
    ldy.w wArmyMotionTroop,x
    lda.w $0009,y
    jsr.w HideArmyObject
    stx.b $30
    lda.b armyTemp
    dec a
    sta.b armyCounter
    beq TickArmyMotionsAt80
CompactArmyMotions:
    lda.w $7F73,x
    sta.w wArmyMotionSide,x
    lda.w $7F74,x
    sta.w wArmyMotionWait,x
    lda.w $7F76,x
    sta.w wArmyMotionFrame,x
    rep #$20
    lda.w $7F77,x
    sta.w wArmyMotionProgram,x
    lda.w $7F79,x
    sta.w wArmyMotionTroop,x
    sep #$20
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    dec.b armyCounter
    bne CompactArmyMotions
TickArmyMotionsAt80:
    ldx.b $30
    dec.w wArmyMotionCount
    bra TickArmyMotionsAt8F
TickArmyMotionsAt87:
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
TickArmyMotionsAt8F:
    dec.b armyTemp
    beq TickArmyMotionsAt96
    jmp.w TickArmyMotionEntry
TickArmyMotionsAt96:
    rts
TickArmyMotionsEnd:
.ENDS

; FF00 means delay. Otherwise apply signed X with optional
; reflection, byte Y, tile, palette and both flip bits.
.BANK 3 SLOT 0
.ORG $F1A9
.SECTION "ApplyArmyMotion" FORCE
ApplyArmyMotion:
    phx
    phy
    rep #$20
    lda.l $FAB06F,x
    sta.b armyCounter
    xba
    sta.b $30
    cmp.w #$00FF
    bne MoveArmySprite
    lda.l $FAB071,x
    sta.w wArmyMotionWait,y
    sep #$20
    jmp.w ApplyArmyMotionAtD9
MoveArmySprite:
    lda.l $FAB071,x
    sta.b $7E
    sep #$20
    stz.b $2F
    lda.b armyCounter
    asl a
    bcc ApplyArmyMotionAt31
    lda.b #$FF
    sta.b $2F
ApplyArmyMotionAt31:
    lda.w wArmyMotionSide,y
    sta.b $32
    asl a
    rep #$20
    bcc ApplyArmyMotionAt43
    lda.w #$0000
    sec
    sbc.b armyCounter
    sta.b armyCounter
ApplyArmyMotionAt43:
    ldx.w wArmyMotionTroop,y
    lda.w $000D,x
    clc
    adc.b armyCounter
    sta.b armyCounter
    sta.w $000D,x
    sep #$20
    lda.w $000F,x
    clc
    adc.b $30
    sta.b $30
    sta.w $000F,x
    lda.w $000A,x
    sta.b $7D
    lda.b #$00
    xba
    lda.w $0009,x
    sta.b $7C
    rep #$20
    asl a
    asl a
    tay
    sep #$20
    lda.b armyCounter
    sta.w $3E25,y
    lda.b $30
    sta.w $3E26,y
    lda.b $7E
    beq ApplyArmyMotionAt92
    sta.w $3E27,y
    lda.b #$00
    sta.b $7D
    sta.w $000A,x
    lda.w $3E28,y
    and.b #$FE
    sta.w $3E28,y
ApplyArmyMotionAt92:
    lda.b $7F
    and.b #$0E
    beq ApplyArmyMotionAtA4
    sta.b $30
    lda.w $3E28,y
    and.b #$F1
    ora.b $30
    sta.w $3E28,y
ApplyArmyMotionAtA4:
    lda.w $3E28,y
    sta.b $30
    lda.b $7F
    and.b #$80
    beq ApplyArmyMotionAtB9
    bit.b $30
    bne ApplyArmyMotionAtB7
    tsb.b $30
    bra ApplyArmyMotionAtB9
ApplyArmyMotionAtB7:
    trb.b $30
ApplyArmyMotionAtB9:
    lda.b $7F
    and.b #$40
    beq ApplyArmyMotionAtC9
    bit.b $30
    bne ApplyArmyMotionAtC7
    tsb.b $30
    bra ApplyArmyMotionAtC9
ApplyArmyMotionAtC7:
    trb.b $30
ApplyArmyMotionAtC9:
    lda.b $30
    sta.w $3E28,y
    lda.b $2F
    and.b #$01
    ora.b $7D
    sta.b $7D
    jsr.w SetArmyObjectBits
ApplyArmyMotionAtD9:
    ply
    plx
    rts
ApplyArmyMotionEnd:
.ENDS

; Test bit five. Service map uploads, motion and
; the secondary caption array.
.BANK 3 SLOT 0
.ORG $F285
.SECTION "TickArmyEffects" FORCE
TickArmyEffects:
    lda.b $A8
    bit.b #$20
    beq TickArmyEffectsAt17
    phy
    ldx.b armyCounter
    phx
    jsr.w AnimateArmyTiles
    jsr.w TickArmyMotions
    jsr.w TickSecondaryCaption
    plx
    stx.b armyCounter
    ply
TickArmyEffectsAt17:
    rts
TickArmyEffectsEnd:
.ENDS

; Move two colors by one green and blue step per frame.
; Reverse at red and white.
.BANK 3 SLOT 0
.ORG $F29E
.SECTION "PulseArmyColors" FORCE
PulseArmyColors:
    lda.b #$01
    bit.b $EB
    beq PulseArmyColorsAt46
    lda.b #$02
    bit.b $EB
    bne PulseArmyColorsAt28
    rep #$20
    lda.w $360B
    sec
    sbc.w #$0420
    sta.w $360B
    sta.w $361B
    cmp.w #$001F
    bne PulseArmyColorsAt42
    sep #$20
    lda.b #$02
    tsb.b $EB
    bra PulseArmyColorsAt42
PulseArmyColorsAt28:
    rep #$20
    lda.w $360B
    clc
    adc.w #$0420
    sta.w $360B
    sta.w $361B
    cmp.w #$7FFF
    bne PulseArmyColorsAt42
    sep #$20
    lda.b #$02
    trb.b $EB
PulseArmyColorsAt42:
    sep #$20
    inc.b captionPaletteDirty
PulseArmyColorsAt46:
    rts
PulseArmyColorsEnd:
.ENDS

; Alternate the 7E91 and 7ECE lists. Each ten-byte
; entry advances on its interval, selecting EE rows for
; the nine-byte transfer records at 08D7.
.BANK 3 SLOT 0
.ORG $F2E5
.SECTION "AnimateArmyTiles" FORCE
AnimateArmyTiles:
    lda.b $AB
    bit.b #$02
    beq AnimateArmyTilesAt09
    jmp.w AnimateArmyTilesAt100
AnimateArmyTilesAt09:
    lda.w $7E90
    sta.b armyCounter
    ldx.w #$7E91
    lda.b $AB
    bit.b #$01
    beq AnimateArmyTilesAt1F
    lda.w $7ECD
    sta.b armyCounter
    ldx.w #$7ECE
AnimateArmyTilesAt1F:
    lda.b armyCounter
    bne AdvanceArmyTile
    jmp.w AnimateArmyTilesAtF4
AdvanceArmyTile:
    inc.w $0008,x
    lda.w $0008,x
    cmp.w $0009,x
    bcs AnimateArmyTilesAt34
    jmp.w AnimateArmyTilesAtE3
AnimateArmyTilesAt34:
    stz.w $0008,x
    lda.w $0002,x
    inc a
    cmp.w $0003,x
    bcc AnimateArmyTilesAt42
    lda.b #$00
AnimateArmyTilesAt42:
    sta.w $0002,x
    sta.b armyFactor
    lda.b #$00
    xba
    lda.w $0001,x
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    rep #$20
    lda.b armyProduct
    sta.b $72
    sep #$20
    lda.w $0000,x
    sta.b armyFactor
    jsr.w MultiplyArmyWordByte
    rep #$20
    lda.b $74
    clc
    adc.w $0004,x
    sta.b $30
    lda.w $0006,x
    sta.b $32
    sep #$20
    lda.w $0000,x
    sta.b $34
    stz.b $35
    lda.w $0001,x
    sta.b $36
    stz.b $37
    lda.b #$80
    tsb.w $08D6
    phx
    lda.w $08D6
    and.b #$7F
    sta.b armyFactor
    cmp.b #$18
    bcs AnimateArmyTilesAtDB
    lda.b #$09
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    rep #$20
QueueArmyTileRow:
    lda.b $32
    sta.w $08D7,x
    lda.b $30
    sta.w $08DB,x
    lda.b $36
    sta.w $08DE,x
    sep #$20
    lda.b #$01
    sta.w $08D9,x
    lda.b #$18
    sta.w $08DA,x
    lda.b #$EE
    sta.w $08DD,x
    inc.w $08D6
    rep #$20
    lda.b $30
    clc
    adc.b $36
    sta.b $30
    lda.b $32
    clc
    adc.w #$0100
    sta.b $32
    txa
    clc
    adc.w #$0009
    tax
    dec.b $34
    bne QueueArmyTileRow
AnimateArmyTilesAtDB:
    sep #$20
    lda.b #$80
    trb.w $08D6
    plx
AnimateArmyTilesAtE3:
    rep #$20
    txa
    clc
    adc.w #$000A
    tax
    sep #$20
    dec.b armyCounter
    beq AnimateArmyTilesAtF4
    jmp.w AdvanceArmyTile
AnimateArmyTilesAtF4:
    lda.b #$01
    bit.b $AB
    bne AnimateArmyTilesAtFE
    tsb.b $AB
    bra AnimateArmyTilesAt100
AnimateArmyTilesAtFE:
    trb.b $AB
AnimateArmyTilesAt100:
    rts
AnimateArmyTilesEnd:
.ENDS

; Save X. Select one of two parameter triples from EF
; and double the word index again for the side pair.
.BANK 3 SLOT 0
.ORG $F3E6
.SECTION "DispatchArmyEffect" FORCE
DispatchArmyEffect:
    phx
    xba
    lda.b armyMessageMode
    bit.b #$02
    bne DispatchArmyEffectAt1C
    lda.l $EFC903,x
    sta.b armyTemp
    lda.l $EFC904,x
    sta.b armyCounter
    lda.l $EFC905,x
    sta.b $30
    bra DispatchArmyEffectAt2E
DispatchArmyEffectAt1C:
    lda.l $EFC90E,x
    sta.b armyTemp
    lda.l $EFC90F,x
    sta.b armyCounter
    lda.l $EFC910,x
    sta.b $30
DispatchArmyEffectAt2E:
    lda.b #$00
    xba
    rep #$20
    asl a
    asl a
    tax
    sep #$20
    lda.b armyMessageMode
    bit.b #$01
    bne DispatchArmyEffectAt43
    jsr (ArmyEffectHandlers,x)
    bra DispatchArmyEffectAt46
DispatchArmyEffectAt43:
    jsr (ArmyEffectHandlers+2,x)
DispatchArmyEffectAt46:
    plx
    rts
DispatchArmyEffectEnd:
.ENDS
