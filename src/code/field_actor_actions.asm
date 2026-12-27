; 17/2D ignores FF. Otherwise release the contact slot
; and clear its active byte.
.BANK 0 SLOT 0
.ORG $D68F
.SECTION "RemoveEncounterActor" FORCE
RemoveEncounterActor:
    lda.w wBattleContactSlot
    cmp.b #$FF
    beq RemoveEncounterActorAt1A
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tay
    sep #$20
    jsr.w EraseFootprint
    lda.b #$00
    sta.w wFieldObjects,y
RemoveEncounterActorAt1A:
    jmp.w RemoveFieldAction
RemoveEncounterActorEnd:
.ENDS

; 17/2F. Resolve EF00 and then copy EF01 over EF00 and
; resolve it. Turn the latter toward the former along the
; greater distance. Ties choose Y. Mark facing edits dirty.
.BANK 0 SLOT 0
.ORG $D6AC
.SECTION "FaceActorTowardActor" FORCE
FaceActorTowardActor:
    lda.w wEventScratch
    jsr.w ResolveFieldActor
    cpx.w #$FFFF
    beq FaceActorTowardActorAt7E
    rep #$20
    lda.w wObjectX,x
    sta.b $90
    lda.w wObjectY,x
    sta.b $93
    sep #$20
    lda.w wFieldScratchArg
    sta.w wEventScratch
    jsr.w ResolveFieldActor
    cpx.w #$FFFF
    beq FaceActorTowardActorAt7E
    rep #$20
    lda.w wObjectX,x
    sec
    sbc.b $90
    sta.b $99
    bcs FaceActorTowardActorAt37
    eor.w #$FFFF
    inc a
FaceActorTowardActorAt37:
    sta.b $90
    lda.w wObjectY,x
    sec
    sbc.b $93
    sta.b $9C
    bcs FaceActorTowardActorAt47
    eor.w #$FFFF
    inc a
FaceActorTowardActorAt47:
    cmp.b $90
    bcs FaceActorTowardActorAt59
    lda.b $99
    bmi FaceActorTowardActorAt54
    lda.w #$0002
    bra FaceActorTowardActorAt67
FaceActorTowardActorAt54:
    lda.w #$0003
    bra FaceActorTowardActorAt67
FaceActorTowardActorAt59:
    lda.b $9C
    bmi FaceActorTowardActorAt62
    lda.w #$0000
    bra FaceActorTowardActorAt67
FaceActorTowardActorAt62:
    lda.w #$0001
    bra FaceActorTowardActorAt67
FaceActorTowardActorAt67:
    sep #$20
    cmp.w wObjectFacing,x
    beq FaceActorTowardActorAt79
    sta.w wObjectFacing,x
    lda.w wObjectAttr,x
    ora.b #$80
    sta.w wObjectAttr,x
FaceActorTowardActorAt79:
    lda.b #$01
    sta.w wObjectMode,x
FaceActorTowardActorAt7E:
    jmp.w RemoveFieldAction
FaceActorTowardActorEnd:
.ENDS

; 17/2E. Scan all 32 slots. If full, just retire the packet.
.BANK 0 SLOT 0
.ORG $D72D
.SECTION "SpawnActorGraphic" FORCE
SpawnActorGraphic:
    lda.b #$20
    sta.b $8D
    ldx.w #$0000
SpawnActorGraphicLoop07:
    lda.w wFieldObjects,x
    beq InitSpawnedGraphic
    rep #$20
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    dec.b $8D
    bne SpawnActorGraphicLoop07
    jmp.w RemoveFieldAction
SpawnActorGraphicEnd:
.ENDS

; Copy the lead, scale EF01 and EF02 to pixel words, load
; the EF00 graphic and set the pose from EF03. Initialize
; script zero, link 80 and the two terrain words.
.BANK 0 SLOT 0
.ORG $D74A
.SECTION "InitSpawnedGraphic" FORCE
InitSpawnedGraphic:
    phy
    phx
    ldy.w #$0000
InitSpawnedGraphicLoop05:
    lda.w wFieldObjects,y
    sta.w wFieldObjects,x
    iny
    inx
    cpy.w #$0040
    bne InitSpawnedGraphicLoop05
    plx
    rep #$20
    lda.w wFieldScratchArg
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectX,x
    lda.w wFieldScratchNext
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.w wObjectY,x
    lda.w #$0020
    sta.w wObjectEvent,x
    sep #$20
    lda.b #$01
    sta.w wFieldObjects,x
    lda.w wEventScratch
    sta.w wObjectKind,x
    txy
    jsr.w LoadActorGraphics
    lda.b #$00
    sta.w wObjectTask,y
    rep #$20
    lda.w #$0000
    sta.w wObjectCursor,y
    sta.w wObjectSequence,y
    lda.l $F80000
    sta.w wObjectScript,y
    sep #$20
    lda.b #$04
    sta.w wObjectFacing,y
    lda.w $EF03
    and.b #$7F
    sta.w wObjectAnim,y
    lda.w $EF03
    bit.b #$80
    beq InitSpawnedGraphicAt79
    lda.w wObjectFlags,y
    ora.b #$10
    sta.w wObjectFlags,y
InitSpawnedGraphicAt79:
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.b #$FF
    sta.w wObjectSprite,y
    lda.b #$80
    sta.w $D9D9,y
    rep #$20
    lda.w wObjectX,y
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileX
    rep #$20
    lda.w wObjectY,y
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileY
    lda.w wObjectLayer,y
    jsr.w ReadTerrainCell
    rep #$20
    lda.w wTerrain
    sta.w wObjectTerrain,y
    lda.w wTerrainFlags
    sta.w wObjectSlope,y
    sep #$20
    ply
    jmp.w RemoveFieldAction
InitSpawnedGraphicEnd:
.ENDS

; 17/70. Wait for idle then poll APUIO0 for the echo and
; release it by writing zero.
.BANK 0 SLOT 0
.ORG $D807
.SECTION "SendFieldCommand8D" FORCE
SendFieldCommand8D:
    ply
    jsr.w RemoveActionAtY
SendFieldCommand8DLoop04:
    lda.w wSoundCommand
    bne SendFieldCommand8DLoop04
    lda.b #$8D
    sta.l APUIO0
SendFieldCommand8DLoop0F:
    cmp.l APUIO0
    bne SendFieldCommand8DLoop0F
    lda.b #$00
    sta.l APUIO0
    rts
SendFieldCommand8DEnd:
.ENDS

; 17/76 sets the high bit of the line mode.
.BANK 0 SLOT 0
.ORG $D823
.SECTION "SkipLinePostprocess" FORCE
SkipLinePostprocess:
    ply
    jsr.w RemoveActionAtY
    lda.w wFieldLineMode
    ora.b #$80
    sta.w wFieldLineMode
    rts
SkipLinePostprocessEnd:
.ENDS

; 17/6F. Send F5 with zero followed by 80/00/FF. Both
; commands wait for an echo before proceeding.
.BANK 0 SLOT 0
.ORG $D830
.SECTION "ResetFieldPorts" FORCE
ResetFieldPorts:
    ply
    jsr.w RemoveActionAtY
ResetFieldPortsLoop04:
    lda.w wSoundCommand
    bne ResetFieldPortsLoop04
    lda.b #$00
    sta.l APUIO1
    lda.b #$F5
    sta.l APUIO0
ResetFieldPortsLoop15:
    cmp.l APUIO0
    bne ResetFieldPortsLoop15
ResetFieldPortsLoop1B:
    lda.w wSoundCommand
    bne ResetFieldPortsLoop1B
    lda.b #$00
    sta.l APUIO1
    lda.b #$FF
    sta.l APUIO2
    lda.b #$80
    sta.l APUIO0
ResetFieldPortsLoop32:
    cmp.l APUIO0
    bne ResetFieldPortsLoop32
    lda.b #$00
    sta.l APUIO0
    rts
ResetFieldPortsEnd:
.ENDS

; 17/6E sets map 0308 and palette 5D, refreshes the line
; effect and reads the slot count from the E45C pointer.
.BANK 0 SLOT 0
.ORG $D86F
.SECTION "LoadTimedFieldSlots" FORCE
LoadTimedFieldSlots:
    ply
    jsr.w RemoveActionAtY
    rep #$20
    lda.w #$0308
    sta.w wFieldMap
    sta.w wSavedFieldMap
    sep #$20
    lda.b #$5D
    sta.w wFieldColorSet
    jsl.l TickConditionalScroll
    jsl.l WaitForVBlank
    inc.b dpAlternateVramClear
    rep #$20
    lda.w wTimedSlotSource
    sta.b $B7
    sep #$20
    lda.w wTimedSlotBank
    sta.b $B9
    ldy.w #$0000
    lda [$B7],y
    iny
    and.b #$7F
    sta.w wTimedSlotLimit
    sta.w wTimedSlotCount
    jsl.l LoadTimedJobs
    stz.b dpAlternateVramClear
    rts
LoadTimedFieldSlotsEnd:
.ENDS

; 17/6D retires first. Find an empty slot and resolve the
; source by EF00. Return cleanly on either failure.
.BANK 0 SLOT 0
.ORG $D8B2
.SECTION "SpawnLinkedEffect" FORCE
SpawnLinkedEffect:
    ply
    jsr.w RemoveActionAtY
    lda.b #$20
    sta.b $8D
    ldx.w #$0000
SpawnLinkedEffectLoop0B:
    lda.w wFieldObjects,x
    beq SpawnLinkedEffectAt21
    rep #$20
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    dec.b $8D
    bne SpawnLinkedEffectLoop0B
    rts
SpawnLinkedEffectLoop1F:
    plx
    rts
SpawnLinkedEffectAt21:
    phx
    lda.w wEventScratch
    jsr.w ResolveFieldActor
    cpx.w #$FFFF
    beq SpawnLinkedEffectLoop1F
    phx
    rep #$20
    txa
    asl a
    asl a
    xba
    sep #$20
    sta.b $8D
    plx
    ply
    phy
    lda.b #$40
    sta.b $8E
SpawnLinkedEffectEnd:
.ENDS

; Copy 64 bytes from source, send A8, store the link
; and use task 40 with special graphic pointers. Advance
; Y by one pixel and mark the slot 99.
.BANK 0 SLOT 0
.ORG $D8F1
.SECTION "InitLinkedEffect" FORCE
InitLinkedEffect:
    lda.w wFieldObjects,x
    sta.w wFieldObjects,y
    iny
    inx
    dec.b $8E
    bne InitLinkedEffect
    plx
    lda.b #$A8
    jsr.w SendFieldCue19
    lda.b $8D
    sta.w wObjectLink,x
    rep #$20
    lda.w #$0020
    sta.w wObjectEvent,x
    sep #$20
    lda.b #$FF
    sta.w wObjectSprite,x
    lda.b #$40
    sta.w wObjectTask,x
    lda.b #$00
    sta.w wObjectMode,x
    rep #$20
    lda.w #$0000
    sta.w wObjectSequence,x
    sta.w wObjectCursor,x
    lda.l $F80000
    sta.w wObjectScript,x
    inc.w wObjectY,x
    sep #$20
    lda.w wObjectAttr,x
    ora.b #$80
    sta.w wObjectAttr,x
    lda.b #$99
    sta.w wFieldObjects,x
    rep #$20
    lda.w #$5224
    sta.w wObjectGraphics,x
    lda.w #$5781
    sta.w wObjectPattern,x
    sep #$20
    lda.w wObjectLayer,x
    and.b #$CF
    sta.w wObjectLayer,x
    lda.b #$E1
    sta.w wObjectPatternBank,x
    lda.b #$00
    sta.w wObjectInput,x
    sta.w wObjectAnim,x
    sta.w wObjectFacing,x
    lda.b #$06
    sta.w wObjectInterval,x
    sta.w wObjectTimer,x
    rts
InitLinkedEffectEnd:
.ENDS

; 17/2C. Copy the lead into a free slot. Fetch the graphic
; from F001 plus EF00 times 128, set script zero and force
; the sprite to refresh.
.BANK 0 SLOT 0
.ORG $D976
.SECTION "SpawnPartyActor" FORCE
SpawnPartyActor:
    lda.b #$20
    sta.b $8D
    ldx.w #$0000
SpawnPartyActorLoop07:
    lda.w wFieldObjects,x
    beq SpawnPartyActorAt1D
    rep #$20
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    dec.b $8D
    bne SpawnPartyActorLoop07
    jmp.w RemoveFieldAction
SpawnPartyActorAt1D:
    phy
    phx
    ldy.w #$0000
SpawnPartyActorLoop22:
    lda.w wFieldObjects,y
    sta.w wFieldObjects,x
    iny
    inx
    cpy.w #$0040
    bne SpawnPartyActorLoop22
    plx
    lda.w wEventScratch
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tay
    lda.w #$0020
    sta.w wObjectEvent,x
    sep #$20
    lda.w $F001,y
    sta.w wObjectKind,x
    txy
    jsr.w LoadActorGraphics
    lda.b #$FF
    sta.w wObjectSprite,y
    lda.b #$00
    sta.w wObjectTask,y
    rep #$20
    lda.w #$0000
    sta.w wObjectSequence,y
    sta.w wObjectCursor,y
    lda.l $F80000
    sta.w wObjectScript,y
    sep #$20
    lda.w wObjectAttr,y
    ora.b #$80
    sta.w wObjectAttr,y
    lda.b #$01
    sta.w wFieldObjects,y
    lda.b #$80
    sta.w wObjectLink,y
    ply
    jmp.w RemoveFieldAction
SpawnPartyActorEnd:
.ENDS
