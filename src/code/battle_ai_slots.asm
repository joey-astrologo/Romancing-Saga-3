; Roll within the rank-dependent range starting at actor byte 37.
.BANK 2 SLOT 0
.ORG $5E44
.SECTION "PickPrimaryPattern" FORCE
PickPrimaryPattern:
    jsr.w CalculateEnemyActionLimit
    stz.b battleRandomLow
    lda.b battleWorkB
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    clc
    adc.b #$37
    tay
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0047
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    rts
PickPrimaryPatternEnd:
.ENDS

; Roll within the second page, starting at actor byte 3F.
.BANK 2 SLOT 0
.ORG $5E6B
.SECTION "PickSecondaryPattern" FORCE
PickSecondaryPattern:
    jsr.w CalculateEnemyActionLimit
    stz.b battleRandomLow
    lda.b battleWorkB
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    clc
    adc.b #$3F
    tay
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0048
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    rts
PickSecondaryPatternEnd:
.ENDS

; Odd rounds choose the first page, even rounds the second.
.BANK 2 SLOT 0
.ORG $5E92
.SECTION "AlternatePatternPage" FORCE
AlternatePatternPage:
    ldx.b battleResult
    phx
    jsr.w CalculateEnemyActionLimit
    lda.b battleRound
    bit.b #$01
    beq AlternatePatternPageAt11
    ldy.w #$0037
    bra AlternatePatternPageAt14
AlternatePatternPageAt11:
    ldy.w #$003F
AlternatePatternPageAt14:
    sty.b battleResult
    stz.b battleRandomLow
    lda.b battleWorkB
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b battleRandomLow
    rep #$20
    and.w #$00FF
    clc
    adc.b battleResult
    tay
    sep #$20
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0048
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    plx
    stx.b battleResult
    rts
AlternatePatternPageEnd:
.ENDS

; Copy slot seven and reduce the actor pattern to one for later turns.
.BANK 2 SLOT 0
.ORG $5ED3
.SECTION "UseLastSecondarySlot" FORCE
UseLastSecondarySlot:
    ldy.w #$0046
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0048
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    ldy.w #$000B
    lda (battleActor),y
    and.b #$E0
    ora.b #$01
    sta (battleActor),y
    rts
UseLastSecondarySlotEnd:
.ENDS

; Choose among the final three slots and reduce the pattern to one.
.BANK 2 SLOT 0
.ORG $5EF3
.SECTION "UseLateSecondarySlot" FORCE
UseLateSecondarySlot:
    lda.b #$05
    sta.b battleRandomLow
    lda.b #$07
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    clc
    adc.b #$3F
    tay
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0048
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    ldy.w #$000B
    lda (battleActor),y
    and.b #$E0
    ora.b #$01
    sta (battleActor),y
    rts
UseLateSecondarySlotEnd:
.ENDS

; Roll one of eight primary actions with the first weapon.
.BANK 2 SLOT 0
.ORG $5F24
.SECTION "PickAnyPrimarySlot" FORCE
PickAnyPrimarySlot:
    stz.b battleRandomLow
    lda.b #$07
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    clc
    adc.b #$37
    tay
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0047
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    rts
PickAnyPrimarySlotEnd:
.ENDS

; Roll one of eight secondary actions with the second weapon.
.BANK 2 SLOT 0
.ORG $5F48
.SECTION "PickAnySecondarySlot" FORCE
PickAnySecondarySlot:
    stz.b battleRandomLow
    lda.b #$07
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    clc
    adc.b #$3F
    tay
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0048
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    rts
PickAnySecondarySlotEnd:
.ENDS

; Set action from byte 3B and clear the command type.
.BANK 2 SLOT 0
.ORG $5F6C
.SECTION "UseFifthPrimarySlot" FORCE
UseFifthPrimarySlot:
    ldy.w #$003B
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0047
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
    rts
UseFifthPrimarySlotEnd:
.ENDS

; Set action from byte 37 and clear the command type.
.BANK 2 SLOT 0
.ORG $5F88
.SECTION "UseFirstPrimarySlot" FORCE
UseFirstPrimarySlot:
    ldy.w #$0037
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0047
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    ldy.w #$0007
    lda.b #$00
    sta (battleCommand),y
    rts
UseFirstPrimarySlotEnd:
.ENDS

; Record the selected slot MSB first at 0A4D.
.BANK 2 SLOT 0
.ORG $5FA4
.SECTION "MarkPrimarySlot" FORCE
MarkPrimarySlot:
    stz.b battleRandomLow
    lda.b #$07
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    tax
    lda.l BattleBitMasks,x
    ora.w wBattleUsedOptions
    sta.w wBattleUsedOptions
    lda.b battleRandomLow
    clc
    adc.b #$37
    tay
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0047
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    rts
MarkPrimarySlotEnd:
.ENDS

; Scan the marked bits high to low and use the corresponding secondary action.
.BANK 2 SLOT 0
.ORG $5FD5
.SECTION "RepeatMarkedSlot" FORCE
RepeatMarkedSlot:
    ldy.w #$003F
    lda.w wBattleUsedOptions
    beq RepeatMarkedSlotAt0E
RepeatMarkedSlotLoop08:
    asl a
    bcs RepeatMarkedSlotAt0E
    iny
    bra RepeatMarkedSlotLoop08
RepeatMarkedSlotAt0E:
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0048
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    rts
RepeatMarkedSlotEnd:
.ENDS

; Retry secondary slots until a clear bit is drawn.
.BANK 2 SLOT 0
.ORG $5FF5
.SECTION "AvoidMarkedSlot" FORCE
AvoidMarkedSlot:
    stz.b battleRandomLow
    lda.b #$07
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    tax
    lda.l BattleBitMasks,x
    bit.w wBattleUsedOptions
    bne AvoidMarkedSlot
    lda.b battleRandomLow
    clc
    adc.b #$3F
    tay
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0048
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    rts
AvoidMarkedSlotEnd:
.ENDS

; Choose among the first four primary actions with weapon two.
.BANK 2 SLOT 0
.ORG $6025
.SECTION "UseFirstPrimaryHalf" FORCE
UseFirstPrimaryHalf:
    stz.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    clc
    adc.b #$37
    tay
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0048
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    rts
UseFirstPrimaryHalfEnd:
.ENDS

; STZ clears the low bound regardless of the preceding immediate four.
.BANK 2 SLOT 0
.ORG $6049
.SECTION "PickPrimaryWithSecondWeapon" FORCE
PickPrimaryWithSecondWeapon:
    lda.b #$04
    stz.b battleRandomLow
    lda.b #$07
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    clc
    adc.b #$37
    tay
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0048
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    rts
PickPrimaryWithSecondWeaponEnd:
.ENDS

; Choose among the first four secondary actions.
.BANK 2 SLOT 0
.ORG $606F
.SECTION "UseFirstSecondaryHalf" FORCE
UseFirstSecondaryHalf:
    stz.b battleRandomLow
    lda.b #$03
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    clc
    adc.b #$3F
    tay
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0048
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    rts
UseFirstSecondaryHalfEnd:
.ENDS

; The load of four is followed by STZ, so the range is zero through seven.
.BANK 2 SLOT 0
.ORG $6093
.SECTION "PickFullSecondaryRange" FORCE
PickFullSecondaryRange:
    lda.b #$04
    stz.b battleRandomLow
    lda.b #$07
    sta.b battleRandomHigh
    jsr.w RollBattleRange
    lda.b #$00
    xba
    lda.b battleRandomLow
    clc
    adc.b #$3F
    tay
    lda (battleActor),y
    ldy.w #$0008
    sta (battleCommand),y
    ldy.w #$0048
    lda (battleActor),y
    ldy.w #$000A
    sta (battleCommand),y
    rts
PickFullSecondaryRangeEnd:
.ENDS

; Set target 0D and mark the actor inactive.
.BANK 2 SLOT 0
.ORG $60B9
.SECTION "SkipPatternCommand" FORCE
SkipPatternCommand:
    ldy.w #$0005
    lda.b #$0D
    sta (battleCommand),y
    ldy.w #$0005
    lda (battleActor),y
    ora.b #$01
    sta (battleActor),y
    rts
SkipPatternCommandEnd:
.ENDS
