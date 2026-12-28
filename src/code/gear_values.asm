; Prepare eight tile pairs. First length uses 0907 divided by
; seven with rounding from remainder bit 2. Second uses seven
; eighths of summed defenses. Third doubles adjusted stat.
; Clamp at 128 pixels. Give the third at least one.
.BANK 5 SLOT 0
.ORG $5E6C
.SECTION "DrawEquipmentBars" FORCE
DrawEquipmentBars:
    php
    sep #$20
    ldx.w #$5487
    stx.w wMenuTiles
    lda.b #$08
    sta.w $3FE0
    ldx.w #$0003
    rep #$20
    lda.w #$2F70
NextBarTile:
    sta.w wMenuTiles,x
    inx
    inx
    stz.w wMenuTiles,x
    inc a
    inc a
    inx
    inx
    cpx.w #$0023
    bne NextBarTile
    sep #$20
    lda.b #$FF
    sta.w wMenuTiles,x
    rep #$20
    lda.b menuGearOffset
    asl a
    xba
    sep #$20
    sta.w wPanelSlot
    stz.w wPanelService
    jsl.l $C20003
    rep #$20
    lda.w $0907
    sta.l WRDIVL
    sep #$20
    lda.b #$07
    sta.l WRDIVB
    stz.b menuService
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda.l RDDIVL
    sta.b menuResult+$4
    lda.l RDMPYL
    lsr a
    lsr a
    clc
    adc.b menuResult+$4
    sta.b menuResult+$4
    cmp.b #$81
    bcc DefenseBarLength
    lda.b #$80
    sta.b menuResult+$4
DefenseBarLength:
    lda.w wPanelDefense
    clc
    adc.w $3D43
    rep #$20
    and.w #$00FF
    sta.b menuScratch
    asl a
    asl a
    asl a
    sec
    sbc.b menuScratch
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b menuResult+$8
    cmp.b #$81
    bcc AdjustedBarLength
    lda.b #$80
    sta.b menuResult+$8
AdjustedBarLength:
    lda.w wGearAdjustedStat
    asl a
    sta.b menuResult+$C
    cmp.b #$81
    bcc MinimumBarLength
    lda.b #$80
    sta.b menuResult+$C
MinimumBarLength:
    lda.b menuResult+$C
    bne ClearEquipmentBars
    inc.b menuResult+$C
DrawEquipmentBarsEnd:
.ENDS

; Zero the 256-byte transfer at 2B28 for VRAM word 3B80.
.BANK 5 SLOT 0
.ORG $5F16
.SECTION "ClearEquipmentBars" FORCE
ClearEquipmentBars:
    ldx.w #$3B80
    stx.w wMenuTransferB
    ldx.w #$0100
    stx.w wMenuTransferB+$2
    ldx.w #$0004
    lda.b #$40
    sta.b menuScratch
    lda.b #$00
ClearBarGroup:
    sta.w wMenuTransferB,x
    inx
    sta.w wMenuTransferB,x
    inx
    sta.w wMenuTransferB,x
    inx
    sta.w wMenuTransferB,x
    inx
    dec.b menuScratch
    bne ClearBarGroup
ClearEquipmentBarsEnd:
.ENDS

; Draw complete eight-pixel tiles then a high-bit remainder mask.
.BANK 5 SLOT 0
.ORG $5F3F
.SECTION "DrawFirstBar" FORCE
DrawFirstBar:
    ldx.w #$0000
    lda.b menuResult+$4
    and.b #$07
    sta.b menuResult+$6
    lda.b menuResult+$4
    lsr a
    lsr a
    lsr a
    sta.b menuResult+$5
    cmp.b #$00
    beq TailFirstBar
    clc
FullFirstBarTile:
    lda.b #$FF
    sta.w wMenuTransferB+$4,x
    sta.w $2B2A,x
    rep #$20
    txa
    adc.w #$0010
    tax
    sep #$20
    dec.b menuResult+$5
    bne FullFirstBarTile
TailFirstBar:
    lda.b menuResult+$6
    beq DrawDefenseBar
    lda.b #$00
ShiftFirstMask:
    sec
    ror a
    dec.b menuResult+$6
    bne ShiftFirstMask
    sta.w wMenuTransferB+$4,x
    sta.w $2B2A,x
DrawFirstBarEnd:
.ENDS

; Use bytes seven and nine of each tile for the defense bar.
.BANK 5 SLOT 0
.ORG $5F7B
.SECTION "DrawDefenseBar" FORCE
DrawDefenseBar:
    ldx.w #$0000
    lda.b menuResult+$8
    and.b #$07
    sta.b menuTileCursor
    lda.b menuResult+$8
    lsr a
    lsr a
    lsr a
    sta.b menuResult+$9
    cmp.b #$00
    beq TailDefenseBar
    clc
FullDefenseTile:
    lda.b #$FF
    sta.w $2B2F,x
    sta.w $2B31,x
    rep #$20
    txa
    adc.w #$0010
    tax
    sep #$20
    dec.b menuResult+$9
    bne FullDefenseTile
TailDefenseBar:
    lda.b menuTileCursor
    beq DrawAdjustedBar
    lda.b #$00
ShiftDefenseMask:
    sec
    ror a
    dec.b menuTileCursor
    bne ShiftDefenseMask
    sta.w $2B2F,x
    sta.w $2B31,x
DrawDefenseBarEnd:
.ENDS

; Four consecutive rows per tile for the third length.
.BANK 5 SLOT 0
.ORG $5FB7
.SECTION "DrawAdjustedBar" FORCE
DrawAdjustedBar:
    ldx.w #$0000
    lda.b menuResult+$C
    and.b #$07
    sta.b menuResult+$E
    lda.b menuResult+$C
    lsr a
    lsr a
    lsr a
    sta.b menuResult+$D
    cmp.b #$00
    beq TailAdjustedBar
    clc
FullAdjustedTile:
    lda.b #$FF
    sta.w $2B34,x
    sta.w $2B35,x
    sta.w $2B36,x
    sta.w $2B37,x
    rep #$20
    txa
    adc.w #$0010
    tax
    sep #$20
    dec.b menuResult+$D
    bne FullAdjustedTile
TailAdjustedBar:
    lda.b menuResult+$E
    beq TransferEquipmentBars
    lda.b #$00
ShiftAdjustedMask:
    sec
    ror a
    dec.b menuResult+$E
    bne ShiftAdjustedMask
    sta.w $2B34,x
    sta.w $2B35,x
    sta.w $2B36,x
    sta.w $2B37,x
DrawAdjustedBarEnd:
.ENDS

; Wait for transfer then clear alternating staging bytes.
.BANK 5 SLOT 0
.ORG $5FFF
.SECTION "TransferEquipmentBars" FORCE
TransferEquipmentBars:
    jsr.w WaitMenuVBlank
    ldx.w #$0004
    lda.b #$40
    sta.b menuScratch
    lda.b #$00
ClearBarHighBytes:
    inx
    sta.w wMenuTransferB,x
    inx
    inx
    sta.w wMenuTransferB,x
    inx
    dec.b menuScratch
    bne ClearBarHighBytes
    plp
    rts
TransferEquipmentBarsEnd:
.ENDS

; Page * 8 + row indexes a filtered pair. Row eight, a zero count
; or an out-of-range index means unequip. Reject empty-to-empty.
; Result A = 0 for success, byte 06 = selected ID.
.BANK 5 SLOT 0
.ORG $601B
.SECTION "ResolveEquipmentChoice" FORCE
ResolveEquipmentChoice:
    php
    phx
    sep #$20
    lda.b menuResult+$5
    cmp.b #$08
    beq ChooseUnequip
    lda.b menuResult+$4
    asl a
    asl a
    asl a
    clc
    adc.b menuResult+$5
    cmp.w wBagSize
    bcs ChooseUnequip
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.w wBagViewCount,x
    bne ChooseReplacement
ChooseUnequip:
    lda.b menuResult
    cmp.b #$FF
    beq RejectUnequip
    lda.b #$FF
    sta.b menuResult
    lda.b #$00
    bra EndGearSelection
RejectUnequip:
    lda.b #$FF
    sta.b menuResult
    lda.b #$01
    bra EndGearSelection
ChooseReplacement:
    lda.w wBagView,x
    sta.b menuResult
    lda.b #$00
EndGearSelection:
    plx
    plp
    rts
ResolveEquipmentChoiceEnd:
.ENDS

; Read current item. For slot zero optionally require the
; template weapon class. X walks 32 bag pairs. Y starts at one.
.BANK 5 SLOT 0
.ORG $654D
.SECTION "ListGearCandidates" FORCE
ListGearCandidates:
    php
    rep #$20
    lda.b gearSlot
    and.w #$00FF
    clc
    adc.b menuGearOffset
    tax
    sep #$20
    lda.w wEquipment,x
    sta.b $40
    ldx.w #$0000
    ldy.w #$0001
    lda.b gearSlot
    cmp.b #$04
    bcc BeginWeaponFilter
    brl ListArmorCandidates
BeginWeaponFilter:
    lda.b #$20
    sta.b $3C
CheckBagWeapon:
    lda.w wBagCount,x
    beq NextBagWeapon
    lda.b gearSlot
    bne AddWeaponCandidate
    lda.w wBagItem,x
    phx
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    plx
    sta.b menuScratch
    lda.w wGearWeaponClass
    cmp.b #$FF
    beq AddWeaponCandidate
    lda.b menuScratch
    and.b #$F8
    cmp.w wGearWeaponClass
    bne NextBagWeapon
ListGearCandidatesEnd:
.ENDS

; Exclude the current ID and IDs from 60 up. Exclude 50..5F
; when another such slot is already in use.
.BANK 5 SLOT 0
.ORG $65A1
.SECTION "AddWeaponCandidate" FORCE
AddWeaponCandidate:
    lda.w wBagItem,x
    cmp.b $40
    beq NextBagWeapon
    cmp.b #$60
    bcs NextBagWeapon
    cmp.b #$50
    bcs TestSpecialWeapon
    sta.w wBagSize,y
    iny
    lda.w wBagCount,x
    sta.w wBagSize,y
    iny
    bra NextBagWeapon
TestSpecialWeapon:
    lda.w wGearRestricted
    bne NextBagWeapon
    lda.w wBagItem,x
    sta.w wBagSize,y
    iny
    lda.w wBagCount,x
    sta.w wBagSize,y
    iny
NextBagWeapon:
    inx
    inx
    dec.b $3C
    bne CheckBagWeapon
    brl FinishGearCandidates
AddWeaponCandidateEnd:
.ENDS

; Only 60..DF. Check first-slot class and reject any collision
; with the aggregate mask of the other three armor slots.
.BANK 5 SLOT 0
.ORG $65D9
.SECTION "ListArmorCandidates" FORCE
ListArmorCandidates:
    lda.b #$20
    sta.b $3C
CheckBagArmor:
    lda.w wBagCount,x
    beq NextBagArmor
    lda.w wBagItem,x
    cmp.b $40
    beq NextBagArmor
    sec
    sbc.b #$60
    bcc NextBagArmor
    cmp.b #$80
    bcs NextBagArmor
    phx
    rep #$20
    and.w #$00FF
    sta.b menuScratch
    asl a
    asl a
    asl a
    clc
    adc.b menuScratch
    tax
    sep #$20
    lda.l romArmor+$5,x
    sta.b $39
    plx
    lda.b gearSlot
    cmp.b #$04
    bne CheckArmorConflict
    lda.w wGearArmorClass
    cmp.b #$FF
    beq CheckArmorConflict
    lda.b $39
    and.b #$F8
    cmp.w wGearArmorClass
    bne NextBagArmor
CheckArmorConflict:
    lda.b $39
    and.w wGearArmorMask
    bne NextBagArmor
    lda.w wBagItem,x
    sta.w wBagSize,y
    iny
    lda.w wBagCount,x
    sta.w wBagSize,y
    iny
NextBagArmor:
    inx
    inx
    dec.b $3C
    bne CheckBagArmor
ListArmorCandidatesEnd:
.ENDS

; Convert the final byte index into a pair count at 4F04.
.BANK 5 SLOT 0
.ORG $663B
.SECTION "FinishGearCandidates" FORCE
FinishGearCandidates:
    dey
    tya
    lsr a
    sta.w wBagSize
    plp
    rts
FinishGearCandidatesEnd:
.ENDS

; Render the four upper item names and icons beginning at Y=30.
; An extra marker represents a first-slot class requirement.
.BANK 5 SLOT 0
.ORG $6643
.SECTION "QueueWeaponList" FORCE
QueueWeaponList:
    php
    sep #$20
    ldx.w #$25D0
    stx.w wMenuTransferB
    ldx.w #$0800
    stx.w wMenuTransferB+$2
    lda.b #$00
    sta.b $64
    lda.b #$30
    sta.b $63
    lda.b #$04
    sta.b $62
    ldx.b menuGearOffset
QueueNextWeapon:
    lda.w wEquipment,x
    inx
    pha
    sta.b menuResult
    jsr.w RenderMenuItemName
    rep #$20
    lda.w #$0200
    clc
    adc.b menuResult+$4
    sta.b menuResult+$4
    sep #$20
    pla
    sta.b menuResult
    lda.b $64
    sta.b menuResult+1
    lda.b #$28
    sta.b menuResult+$2
    lda.b $63
    sta.b menuResult+$3
    jsr.w DrawEquipmentIcon
    inc.b $64
    lda.b $63
    clc
    adc.b #$10
    sta.b $63
    dec.b $62
    bne QueueNextWeapon
    lda.w wGearWeaponClass
    cmp.b #$FF
    beq EndWeaponList
    sta.b menuResult
    stz.b menuResult+1
    lda.b #$28
    sta.b menuResult+$2
    lda.b #$30
    sta.b menuResult+$3
    jsr.w LookupClassIcon
    lda.b #$23
    sta.b menuResult
    lda.b #$14
    sta.b menuResult+1
    lda.b #$28
    sta.b menuResult+$2
    lda.b #$30
    sta.b menuResult+$3
    jsr.w PositionPanelSprite
EndWeaponList:
    plp
    rts
QueueWeaponListEnd:
.ENDS

; Queue four lower slots and advance Y by sixteen pixels per row.
.BANK 5 SLOT 0
.ORG $66C0
.SECTION "QueueArmorList" FORCE
QueueArmorList:
    php
    sep #$20
    ldx.w #$29D0
    stx.w wMenuTransferB
    ldx.w #$0800
    stx.w wMenuTransferB+$2
    lda.b #$04
    sta.b $64
    lda.b #$70
    sta.b $63
    lda.b #$04
    sta.b $62
    ldx.b menuGearOffset
QueueNextArmor:
    lda.w wEquippedArmor,x
    inx
    pha
    sta.b menuResult
    jsr.w RenderMenuItemName
    rep #$20
    lda.w #$0200
    clc
    adc.b menuResult+$4
    sta.b menuResult+$4
    sep #$20
    pla
    sta.b menuResult
    lda.b $64
    sta.b menuResult+1
    lda.b #$28
    sta.b menuResult+$2
    lda.b $63
    sta.b menuResult+$3
    jsr.w DrawEquipmentIcon
    inc.b $64
    lda.b $63
    clc
    adc.b #$10
    sta.b $63
    dec.b $62
    bne QueueNextArmor
    plp
    rts
QueueArmorListEnd:
.ENDS

; Ignore the selected slot. Check for other specialty weapons
; and combine armor byte five masked by 5F.
.BANK 5 SLOT 0
.ORG $713D
.SECTION "GatherEquipmentMasks" FORCE
GatherEquipmentMasks:
    php
    phx
    txy
    sep #$20
    stz.w wGearRestricted
    lda.b #$04
    sta.b menuScratch
    stz.b $39
CheckEquippedWeapon:
    lda.w wEquipment,y
    iny
    cmp.b #$FF
    beq AdvanceWeaponMask
    cmp.b #$50
    bcc AdvanceWeaponMask
    lda.b gearSlot
    cmp.b $39
    beq AdvanceWeaponMask
    lda.b #$01
    sta.w wGearRestricted
AdvanceWeaponMask:
    inc.b $39
    dec.b menuScratch
    bne CheckEquippedWeapon
    stz.w wGearArmorMask
    lda.b #$04
    sta.b $3C
    sta.b $3D
CheckEquippedArmor:
    lda.w wEquipment,y
    iny
    cmp.b #$FF
    beq AdvanceArmorMask
    sec
    sbc.b #$60
    rep #$20
    and.w #$00FF
    sta.b menuScratch
    asl a
    asl a
    asl a
    clc
    adc.b menuScratch
    tax
    sep #$20
    lda.b gearSlot
    cmp.b $3D
    beq AdvanceArmorMask
    lda.l romArmor+$5,x
    and.b #$5F
    ora.w wGearArmorMask
    sta.w wGearArmorMask
AdvanceArmorMask:
    inc.b $3D
    dec.b $3C
    bne CheckEquippedArmor
    plx
    plp
    rts
GatherEquipmentMasksEnd:
.ENDS

; When the transfer buffer is available, derive the portrait
; phase from the blink timer. Picker mode uses a slower cycle.
.BANK 5 SLOT 0
.ORG $71A7
.SECTION "AnimateGearPortrait" FORCE
AnimateGearPortrait:
    php
    sep #$20
    lda.w wMenuTransferB
    cmp.b #$FF
    bne EndGearPortrait
    inc.w wGearBlink
    lda.b menuResult
    bne PickerPortraitPhase
    lda.w wGearBlink
    and.b #$1F
    lsr a
    lsr a
    lsr a
    sta.b menuScratch
    bra DrawGearPortrait
PickerPortraitPhase:
    lda.b #$04
    sta.b menuScratch
    lda.w wGearBlink
    and.b #$1F
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    bne DrawGearPortrait
    lda.b #$12
    sta.b menuScratch
DrawGearPortrait:
    lda.b menuMember
    sta.b menuResult
    lda.b menuScratch
    sta.b $68
    sta.b menuResult+$4
    ldx.w #$6000
    stx.b menuResult+$8
    ldx.w #$0000
    stx.b menuTileCursor
    jsr.w LoadPortraitBySlot
    lda.b $68
    sta.b menuResult+$5
    stz.b menuResult
    stz.b menuResult+$4
    lda.b #$14
    sta.b menuResult+$8
    lda.b #$0B
    sta.b menuResult+$9
    stz.b menuResult+$C
    jsr.w DrawFixedPortrait
EndGearPortrait:
    plp
    rts
AnimateGearPortraitEnd:
.ENDS
