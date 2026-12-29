; 8F2. Keep F6..F9 as actual item numbers in the bag, equipment,
; reserves and storage. Only these four extend the 60..DF armor class.
.DEFINE NewArmorOffset $0546 ; (F6 - 60) * 9
.DEFINE AccessoryRows $441000
ArmorIndex:
    cmp.b #$60
    bcc InvalidArmor
    cmp.b #$e0
    bcc ArmorOffset
    cmp.b #$f6
    bcc InvalidArmor
    cmp.b #$fa
    bcs InvalidArmor
ArmorOffset:
    sec
    sbc.b #$60
    clc
    rtl
InvalidArmor:
    sec
    rtl

; +7 is the normal MSB-first stat mask. Bonuses accumulate per piece.
; In the menu, the caller has pushed the incremented member/slot index.
MenuBonus:
    cpx.w #NewArmorOffset
    bne ReadStatFlags
    rep #$20
    lda.b $04,s
    and.w #$ff80
    tax
    sep #$20
    lda.l $7ef000,x
    ldx.w #NewArmorOffset
    bra IsKhalid
CombatBonus:
    cpx.w #NewArmorOffset
    bne ReadStatFlags
    ldy.w #0
    lda ($b8),y
IsKhalid:
    cmp.b #4
    bne ReadStatFlags
    lda.b #6                      ; will + charm
    rtl
ReadStatFlags:
    lda.l AccessoryRows+7,x
    rtl
MenuAmount:
    and.b #1
    inc a
    jsr.w BonusAmount
    clc
    rtl
CombatAmount:
    jsr.w BonusAmount
    sta.b $84
    ldy.w #$001e
    rtl
BonusAmount:
    cpx.w #NewArmorOffset
    bcc KeepBonus
    lda.b #5
KeepBonus:
    rts

; Camp lists show base cost rather than individual battle discounts.
; Keep the pool flags and full-pool marker used by FindArtClass.
CampCost:
    lda.l $fe0f0d,x
    bit.b #$40
    bne CampReturn
    pha
    phx
    ldx.b $22
    cpx.w #$0300
    bcs OriginalCampCost
    bit.b #$20
    beq CampExpert
    lda.b #$f7
    bra CampGear
CampExpert:
    lda.b #$f8
CampGear:
    cmp.l $7ef04b,x
    beq HalfCampCost
    cmp.l $7ef04c,x
    beq HalfCampCost
    cmp.l $7ef04d,x
    beq HalfCampCost
    cmp.l $7ef04e,x
    bne OriginalCampCost
HalfCampCost:
    plx
    pla
    sta.b $39
    and.b #$1f
    lsr a
    pha
    lda.b $39
    and.b #$e0
    ora.b $01,s
    sta.b $01,s
    pla
    rtl
OriginalCampCost:
    plx
    pla
CampReturn:
    rtl

; Battle D=0900. Called only for a positive, fixed personal cost, after
; the waiver check. Halve once, before the native -1 and double effects.
; A zero bypasses the subtractors. Commands draining the full pool bypass
; this entry entirely. No cache or captured equip flag survives unequipping.
HalfCost:
    ldy.w #0
    lda ($9e),y
    bmi OriginalDiscount
    ldy.w #$000d
    lda [$b0],y
    bit.b #$20
    beq TestExpert
    lda.b #$f7
    bra FindCostRing
TestExpert:
    lda.b #$f8
FindCostRing:
    ldy.w #$004b
NextCostRing:
    cmp ($b8),y
    beq HalvePoints
    iny
    cpy.w #$004f
    bne NextCostRing
OriginalDiscount:
    jml $fee6be
HalvePoints:
    lsr.b $3b
    bne OriginalDiscount
    lda.b #0
    rtl

; Both the personal command and the successful evasion have supplied
; their learning slot in $49 and floor(7*cost/4) in $48. Respect the
; original queue, 4-result cap and RNG draw. C2 compares (roll + 1)
; with the limit, so add one for the remaster's inclusive comparison.
MasteryEligible:
    lda.b $42
    cmp.b #$e6
    beq CheckExcluded
    cmp.b #$a9
    bcc CheckQueue
    cmp.b #$dc
    bcs CheckQueue
CheckExcluded:
    jsr.w WearingMaster
    bcs SkipQueue
CheckQueue:
    lda.b $47
    cmp.b #4
    rtl
SkipQueue:
    lda.b #0                      ; Z set, no roll for an ineligible ID
    rtl
; 5432 rejects player attackers before 5442 checks the ATTACKER'S
; flag, even though the target is credited for the evasion. The
; defender's Master Ring therefore never improves evasion mastery.
WearingMaster:
    phy
    ldy.w #0
    lda ($9e),y
    cmp.b #6
    bcs NoMasterRing
    lda.b #$f9
    ldy.w #$004b
ScanForMaster:
    cmp ($b8),y
    beq WithMaster
    iny
    cpy.w #$004f
    bne ScanForMaster
NoMasterRing:
    ply
    clc
    rts
WithMaster:
    ply
    sec
    rts
MasteryLimit:
    jsr.w WearingMaster
    bcs BoostLimit
PlainLimit:
    lda.l $fe3176
    sec
    sbc.b $48
    bcc NoMastery
    beq NoMastery
    bra SetLimit
BoostLimit:
    lda.l $fe3176
    sec
    sbc.b $48
    bcc NoMastery
    sta.b $8a
    lsr a
    clc
    adc.b $8a
    inc a
SetLimit:
    sta.b $8a
    stz.b $8b
    sec
    rtl
NoMastery:
    clc
    rtl

; C5:6AC5. C=1 delegates IDs below E0. C=0, A16 returns either the
; existing FE description number or a signed private row selector.
HelpSelector:
    cmp.b #$e0
    bcc OrdinaryHelp
    cmp.b #$f6
    bcc FieldHelp
    cmp.b #$fa
    bcs FieldHelp
    sec
    sbc.b #$f6
    rep #$20
    and.w #255
    ora.w #$8000
    clc
    rtl
FieldHelp:
    sec
    sbc.b #$e0
    rep #$20
    and.w #255
    tax
    lda.l $fe9778,x
    and.w #255
    clc
    rtl
OrdinaryHelp:
    sec
    rtl
BeginHelp:
    and.w #3
    asl a
    asl a
    clc
    adc.w #$4240
    sta.b $75
    sep #$20
    lda.b #$5a
    sta.b $77
    lda.b #3
    sta.b $38
    rtl

; Same staged 64 bytes per cell as the English item renderer. Save
; and restore DBR around the long call. Only new rows source bank 44.
CopyItemRow:
    lda.l $5a4302,x
    tax
    lda.b $4a
    and.w #$ff
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    dec a
    cpx.w #$4000
    bcc NewHelpTiles
    mvn $5a,$7e
    rtl
NewHelpTiles:
    mvn $44,$7e
    rtl

; Restore the old line height when leaving a two-line item. In the
; bag the current row is authoritative, elsewhere $75 follows the text.
ItemHeight:
    lda.b $75
    cmp.b #6
    beq ThreeLines
    cmp.b #$16
    beq ThreeLines
    cmp.b #$24
    beq TwoLines
    cmp.b #$34
    beq TwoLines
    cmp.b #$44
    bcc NoHeight
    cmp.b #$51
    bcc TwoLines
NoHeight:
    lda.b #0
    rtl
BagHeight:
    cmp.b #3
    bcc NoHeight
    cmp.b #5
    bcc ThreeLines
    cmp.b #8
    bcc TwoLines
    cmp.b #$f0
    beq TwoLines
    cmp.b #$f6
    bcc NoHeight
    cmp.b #$fa
    bcs NoHeight
TwoLines:
    lda.b #8
    rtl
ThreeLines:
    lda.b #$18
    rtl

; Native bag and warehouse entry points use separate limits. Preserve
; prior Enhanced behavior for every other item, including E0..F5 and FE.
StorageClass:
    cmp.b #$e0
    bcc SmallStorage
    cmp.b #$ff
    beq SmallStorage
    jsr.w IsAccessory
    rtl
SmallStorage:
    sec
    rtl
IsAccessory:
    cmp.b #$f6
    bcc ManyCopies
    cmp.b #$fa
    bcs ManyCopies
NineCopies:
    sec
    rts
ManyCopies:
    clc
    rts

BagLimit:
    lda.l $7ef32a,x
    jsr.w IsAccessory
    lda.l $7ef32b,x
    bcc BagNinetyNine
    cmp.b #9
    bcc BagOK
    lda.b #9                       ; Battle checks equality before carry.
    cmp.b #9
BagOK:
    rtl
BagNinetyNine:
    cmp.b #99
    rtl

NormalizeCount:
    pha
    lda.w $f32a,x
    jsr.w IsAccessory
    pla
    bcs ClampNine
    cmp.b #100
    bcc Normalized
    lda.b #99
Normalized:
    rtl
ClampNine:
    cmp.b #10
    bcc Normalized
    lda.b #9
    rtl

StorageByte:
    bcc LimitDeposit
    lda.b #255
LimitDeposit:
    cpx.w #$f6
    bcc Normalized
    cpx.w #$fa
    bcc ClampNine
    rtl
StoryDeposit:
    cpx.w #$f6
    bcc SaveDeposit
    cpx.w #$fa
    bcs SaveDeposit
    cmp.b #10
    bcc SaveDeposit
    lda.b #9
SaveDeposit:
    sta.l $7ef36a,x
    rtl

TakeBagCopy:
    lda.l $7ef32a,x
    jsr.w IsAccessory
    lda.l $7ef32b,x
    bcc AddStoredCopy
    cmp.b #9
    bcs CopyFull
AddStoredCopy:
    inc a
    sta.l $7ef32b,x
    clc
CopyFull:
    rtl
MemberCopy:
    lda.w $f32a,y
    jsr.w IsAccessory
    lda.w $f32b,y
    bcc AddUnequipped
    cmp.b #9
    bcs CopyFull
AddUnequipped:
    inc a
    sta.w $f32b,y
    clc
    rtl
