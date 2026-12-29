; Active and reserve records take precedence over dormant development. Use the just-packed
; 41-byte records for active members. The 26 reserve rows still have their
; timestamps here, including the five spill rows that lose them on disk.
; D=1E00. Never disturb the running CRC or the prepared header.
.DEFINE Member    $ca ; long pointer
.DEFINE ProfileAt $cd ; word, offset in new tail
.DEFINE Left      $cf
.DEFINE Delta     $d0
.DEFINE Position  $d1
.DEFINE ProfileID $d2
.DEFINE Live      $d3 ; word, live party offset on join
.DEFINE RawSpell  $d5
.DEFINE Personal  $d6 ; word, index to inherited profile
.DEFINE SlotBase  $d8 ; word, current live school array
.DEFINE Former    $da ; root or latest row kind
.DEFINE Nature    $db
.DEFINE School    $dc
.DEFINE Priority  $dd ; active ahead of reserve for rotating aliases
.DEFINE BaseRank  $e0
.DEFINE TemplateAt $e1 ; word
.DEFINE StepCount $e3
.DEFINE HeroIndex $e4 ; word
.DEFINE Specialty $e6
.DEFINE Maximum   $e7
.DEFINE Total     $e8 ; word
.DEFINE StepsAt   $f33
.DEFINE RankAt    $f53
.DEFINE Units     $de
.DEFINE Picked    $df

Canonical:
    cmp.b #47
    bcs NotPlayable
    jsr.w IndexA
    lda.l $4d4600,x
    cmp.b #32
    bcs NotPlayable
    sta.b ProfileID
    jsr.w IndexA
    sec
    rts
NotPlayable:
    clc
    rts

ProfileOffset:
    txa
    rep #$20
    and.w #$ff
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b ProfileAt
    tax
    sep #$20
    rts

Develop:
    lda.w Joined
    sta.w Buffer+1167
    ldx.w #31
ClearPriority:
    stz.b Seen,x
    dex
    bpl ClearPriority
    ; A child can finish a cycle before some of the inherited members
    ; have appeared. Preserve those pending profiles without synthesizing
    ; reserves or adding a story join. Earlier equipment already went to
    ; storage. A former recruit now has the ordinary reset loadout.
    lda.w Restart
    cmp.b #2
    bne SaveActive
    jsr.w PointToProfiles
    ldx.w #0
KeepPending:
    lda.w Merged,x
    sta.w Buffer+1056,x
    bne NextPending
    phx
    jsr.w ProfileOffset
    rep #$20
    txa
    clc
    adc.w #$ae4
    tay
    sep #$20
    lda.b #24
    sta.b Left
CopyPending:
    lda [Member],y
    sta.w Buffer,x
    inx
    iny
    dec.b Left
    bne CopyPending
    plx
    phx
    stx.b SlotBase
    ldx.b ProfileAt
    lda.w Buffer+1,x
    beq NoPending
    cmp.b #5
    bne KeepKind
    lda.b #3                   ; old Herman, no current transformation
    sta.w Buffer+1,x
KeepKind:
    ldx.b SlotBase
    txa
    sta.b ProfileID
    jsr.w PendingRank
    ldx.b SlotBase
    lda.b StepCount
    sta.w Buffer+1103,x
    lda.b BaseRank
    sta.w Buffer+1135,x
    jsr.w GrowOldLevels
    jsr.w ResetGear
NoPending:
    plx
NextPending:
    inx
    cpx.w #32
    bne KeepPending
SaveActive:
    rep #$20
    lda.b Target
    clc
    adc.w #60
    sta.b Member
    sep #$20
    lda.b Target+2
    sta.b Member+2
    lda.w $f319
    sta.b Left
    lda.b #1
    sta.b Former
ActiveProfile:
    stz.b BaseRank
    stz.b Delta
    jsr.w SaveMember
    rep #$20
    lda.b Member
    clc
    adc.w #41
    sta.b Member
    sep #$20
    dec.b Left
    bne ActiveProfile

    lda.b #27
    sec
    sbc.w $f319
    sta.b Left
    lda.b #3
    sta.b Former
    rep #$20
    lda.w #$f561
    sta.b Member
    sep #$20
    lda.b #$7e
    sta.b Member+2
ReserveProfile:
    ; Never wrap a foreign timestamp through a reset rank. Catch-up
    ; is based on the old world only. The new reserve path is untouched.
    ldy.w #41
    lda [Member],y
    sta.b BaseRank
    lda.w $f532
    sec
    sbc.b BaseRank
    bcs Forward
    lda.b #0
Forward:
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b Delta
    jsr.w SaveMember
    rep #$20
    lda.b Member
    clc
    adc.w #48
    sta.b Member
    sep #$20
    dec.b Left
    bne ReserveProfile
    jsr.w SaveFormer
    jmp.w FillAbsent

SaveMember:
    ldy.w #0
    lda.b #1
    sta.b Priority
    lda.b Former
    cmp.b #1
    bne ReadForm
    inc.b Priority
ReadForm:
    lda [Member],y
    jsr.w Canonical
    bcc SkipForm
    lda.b Seen,x
    cmp.b Priority
    bcc KeepPersonal
SkipForm:
    rts
KeepPersonal:
    lda.b Priority
    sta.b Seen,x
    lda.b BaseRank
    sta.w Buffer+1135,x
    stz.w Buffer+1103,x
    jsr.w ProfileOffset
    lda.b Former
    sta.w Buffer+1,x
    ldy.w #6
    lda [Member],y
    jsr.w BoundPoints
    sta.w Buffer+14,x
    iny
    iny
    lda [Member],y
    jsr.w BoundPoints
    sta.w Buffer+15,x
    iny
    lda [Member],y
    and.b #63
    sta.w Buffer+2,x
    iny
    lda [Member],y
    and.b #63
    sta.w Buffer+3,x
    rep #$20
    lda [Member],y
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    and.w #63
    sep #$20
    sta.w Buffer+4,x
    iny
    rep #$20
    lda [Member],y
    lsr a
    lsr a
    lsr a
    lsr a
    and.w #63
    sep #$20
    sta.w Buffer+5,x
    iny
    lda [Member],y
    lsr a
    lsr a
    sta.w Buffer+6,x
    ; C5 saves one elemental and one celestial selector.
    rep #$20
    stz.w Buffer+7,x
    stz.w Buffer+9,x
    stz.w Buffer+11,x
    sep #$20
    iny
    lda [Member],y
    rol a
    rol a
    rol a
    and.b #3
    jsr.w OffsetX
    lda [Member],y
    and.b #63
    sta.w Buffer+7,x
    iny
    lda [Member],y
    and.b #$40
    beq Sun
    lda.b #1
Sun:
    jsr.w OffsetX
    lda [Member],y
    and.b #63
    sta.w Buffer+11,x
    iny
    lda [Member],y
    ldx.b ProfileAt
    and.b #63
    sta.w Buffer+13,x
    jsr.w GrowOldLevels
    jmp.w SaveBook

BoundPoints:
    cmp.b #250
    bcc PointsOK
    lda.b #250
PointsOK:
    rts

; X = start of profile + A
OffsetX:
    rep #$20
    and.w #$ff
    clc
    adc.b ProfileAt
    tax
    sep #$20
    rts

GrowOldLevels:
    ; C5:EBBA tests template bit 7. Only grow a retained school.
    stz.b Position
GrowLevel:
    rep #$20
    lda.b ProfileAt
    lsr a
    sta.b Personal
    lda.b Position
    and.w #$ff
    clc
    adc.b Personal
    tax
    sep #$20
    lda.l $4d4400,x
    sta.b Nature
    lda.b Position
    jsr.w OffsetX
    lda.w Buffer+2,x
    beq ZeroLevel
GrowIfTagged:
    pha
    lda.b Nature
    beq NoIncrease
    pla
    clc
    adc.b Delta
    bra BoundLevel
NoIncrease:
    pla
BoundLevel:
    cmp.b #50
    bcc WriteLevel
    lda.b #50
WriteLevel:
    sta.w Buffer+2,x
    inc.b Position
    lda.b Position
    cmp.b #12
    bne GrowLevel
    rts
ZeroLevel:
    lda.b Position
    cmp.b #5
    bcc ZeroWeapon
    cmp.b #11
    beq ZeroWeapon
    lda.b #0
    bra WriteLevel
ZeroWeapon:
    lda.b #0
    bra GrowIfTagged

; X is school index 0..5 on a transferable spell, carry clear otherwise.
SpellSchool:
    cmp.b #$aa
    bcc DenySpell
    cmp.b #$d4
    bcs DenySpell
    sec
    sbc.b #$aa
    jsr.w IndexA
    lda.l $4d4640,x
    beq DenySpell
    dec a
    jsr.w IndexA
    sec
    rts
DenySpell:
    clc
    rts

SaveBook:
    ; Compact legal spells, preserve order and reject duplicates. The
    ; ordinary eight-slot book is independent of learned weapon arts.
    ldx.b ProfileAt
    rep #$20
    lda.w #$ffff
    sta.w Buffer+16,x
    sta.w Buffer+18,x
    sta.w Buffer+20,x
    sta.w Buffer+22,x
    sep #$20
    ldy.w #25
SaveSpell:
    lda [Member],y
    sta.b RawSpell
    jsr.w SpellSchool
    bcc NextSpell
    txa
    jsr.w OffsetX
    lda.w Buffer+7,x
    beq NextSpell
    ldx.b ProfileAt
BookSlot:
    lda.w Buffer+16,x
    cmp.b RawSpell
    beq NextSpell
    cmp.b #$ff
    beq AddSpell
    inx
    bra BookSlot
AddSpell:
    lda.b RawSpell
    sta.w Buffer+16,x
NextSpell:
    iny
    cpy.w #33
    bne SaveSpell
SaveGear:
    lda.b ProfileID
    cmp.b #8
    bcs RealMember
    jsr.w IndexA
    lda.l $c4c728,x
    and.w Joined
    bne RealMember
    rts
RealMember:
    ; Compare the lock in the *same* default slot. 0 denotes empty,
    ; 1 denotes item zero. Prior pending entries never bank gear again.
    rep #$20
    lda.b ProfileAt
    lsr a
    lsr a
    sta.b Personal
    sep #$20
    stz.b Position
NextGear:
    lda [Member],y
    jsr.w IndexA
    cpy.w #37
    bcs ArmorSlot
    cpx.w #$60
    bcs WrongSlot
    bra GearID
ArmorSlot:
    cpx.w #$60
    bcc WrongSlot
GearID:
    lda.l $4d4300,x
    ldx.b Personal
    cmp.l $4d4200,x
    bne KeepEquipment
WrongSlot:
    lda.b #0
KeepEquipment:
    pha
    lda.b Position
    jsr.w OffsetX
    pla
    sta.w Buffer+24,x
    inc.b Position
    inc.b Personal
    iny
    cpy.w #41
    bne NextGear
    rts

; Entry at profile +2. Validate the developed record before either page can
; be selected. Verify the same fields when sealing our own in-memory tail.
CheckPersonal:
    stz.b Nature
    stz.b School
    stz.b Picked
    ldx.w #0
PersonalLevel:
    lda [Ptr],y
    cmp.b #51
    bcc LevelInRange
    clc
    rts
LevelInRange:
    cmp.b #0
    beq CheckNextLevel
    cpx.w #5
    bcc CheckNextLevel
    cpx.w #9
    bcc Elemental
    cpx.w #11
    bcs CheckNextLevel
    lda.b School
    bne InvalidSchools
    txa
    sec
    sbc.b #4
    sta.b School
    bra CheckNextLevel
Elemental:
    lda.b Nature
    beq NewElement
InvalidSchools:
    clc
    rts
NewElement:
    txa
    sec
    sbc.b #4
    sta.b Nature
CheckNextLevel:
    iny
    inx
    cpx.w #12
    bne PersonalLevel
    lda [Ptr],y
    cmp.b #251
    bcs RejectPersonal
    iny
    lda [Ptr],y
    cmp.b #251
    bcs RejectPersonal
    iny
    sty.b SlotBase
    lda.b #8
    sta.b Units
ValidateSpell:
    lda [Ptr],y
    cmp.b #$ff
    beq PaddingSpell
    sta.b RawSpell
    lda.b Picked
    bne RejectPersonal
    lda.b RawSpell
    jsr.w SpellSchool
    bcc RejectPersonal
    inx
    txa
    cmp.b Nature
    beq CheckRepeated
    cmp.b School
    bne RejectPersonal
CheckRepeated:
    sty.b Personal
    ldy.b SlotBase
Earlier:
    cpy.b Personal
    beq AdvanceBook
    lda [Ptr],y
    cmp.b RawSpell
    beq RejectPersonal
    iny
    bra Earlier
PaddingSpell:
    inc.b Picked
AdvanceBook:
    iny
    dec.b Units
    bne ValidateSpell
    lda.b #8
    sta.b Units
VerifyGear:
    lda [Ptr],y
    beq VerifiedSlot
    lda.b Former
    cmp.b #4
    beq RejectPersonal
    lda [Ptr],y
    pha
    lda.b Units
    cmp.b #5
    pla
    bcc CheckArmorID
    cmp.b #$61
    bcs RejectPersonal
    bra VerifyMask
CheckArmorID:
    cmp.b #$61
    bcc RejectPersonal
VerifyMask:
    dec a
    jsr.w IndexA
    lda.l $4d4300,x
    cmp [Ptr],y
    bne RejectPersonal
VerifiedSlot:
    iny
    dec.b Units
    bne VerifyGear
    sec
    rts
RejectPersonal:
    clc
    rts

; Pre-restart PartyWork calls outside growth for each absent character.
; Keep the former dismissal rank. Accrue only new 16-point increments on
; repeated saves, and start a new count when confirming a new cycle.
PendingRank:
    phy
    rep #$20
    lda.b ProfileID
    and.w #$ff
    clc
    adc.w #RankAt
    tay
    sep #$20
    lda [Member],y
    sta.b BaseRank
    lda.w $f532
    sec
    sbc.b BaseRank
    bcs HaveProgress
    lda.b #0
HaveProgress:
    sta.b Units
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b StepCount
    sta.b Delta
    lda.w Borrowed
    bne NoPreviousGrowth
    rep #$20
    tya
    sec
    sbc.w #32
    tay
    sep #$20
    lda.b Delta
    sec
    sbc [Member],y
    bcs OnlyNewGrowth
    lda.b #0
OnlyNewGrowth:
    sta.b Delta
NoPreviousGrowth:
    ply
    rts

; An absent, never-recruited character also has an initialized PlayerWork
; in the reference. Transport only its development. No gear or join flag.
FillAbsent:
    stz.b TemplateAt
    stz.b TemplateAt+1
    stz.b ProfileID
FillNext:
    lda.b ProfileID
    cmp.b #27
    beq AdvanceTemplate
    jsr.w IndexA
    jsr.w ProfileOffset
    lda.w Buffer+1,x
    bne AdvanceTemplate
    lda.b #24
    sta.b Left
CopyInitial:
    phx
    ldx.b TemplateAt
    lda.l $4d3f00,x
    plx
    sta.w Buffer,x
    inc.b TemplateAt
    bne TemplateByte
    inc.b TemplateAt+1
TemplateByte:
    inx
    dec.b Left
    bne CopyInitial
    lda.w $f532
    beq NextDefault
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b Delta
    jsr.w GrowOldLevels
    ldx.b ProfileAt
    inx
    inx
    lda.b #5
    jsr.w PoolSize
    ldx.b ProfileAt
    sta.w Buffer+14,x
    rep #$20
    txa
    clc
    adc.w #7
    tax
    sep #$20
    lda.b #6
    jsr.w PoolSize
    ldx.b ProfileAt
    sta.w Buffer+15,x
    bra NextDefault
AdvanceTemplate:
    rep #$20
    lda.b TemplateAt
    clc
    adc.w #24
    sta.b TemplateAt
    sep #$20
NextDefault:
    inc.b ProfileID
    lda.b ProfileID
    cmp.b #32
    beq AllDefaults
    jmp.w FillNext
AllDefaults:
    rts

PoolSize:
    sta.b Position
    stz.b Maximum
    stz.b Total
    stz.b Total+1
PoolNext:
    lda.w Buffer,x
    cmp.b Maximum
    bcc AccumulateLevel
    sta.b Maximum
AccumulateLevel:
    clc
    adc.b Total
    sta.b Total
    bcc PoolNoCarry
    inc.b Total+1
PoolNoCarry:
    inx
    dec.b Position
    bne PoolNext
    lda.b Total+1
    bne PoolLimit
    lda.b Maximum
    asl a
    clc
    adc.b Total
    bcs PoolLimit
    jmp.w BoundPoints
PoolLimit:
    lda.b #250
    rts
