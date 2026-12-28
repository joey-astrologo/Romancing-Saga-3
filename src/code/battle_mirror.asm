; Walk field pointers at stride 80. Use F323 placement for
; the destination relative to 2280. Skip FF slots.
.BANK 62 SLOT 0
.ORG $C824
.SECTION "CopyPartyToBattle" FORCE
CopyPartyToBattle:
    ldx.w #$F000
    stx.b battleTarget
    lda.w wPartyCount
    ldx.w #$0000
CopyPartyToBattleLoop0B:
    pha
    phx
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq CopyPartyToBattleAt2C
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #wBattleParty
    sta.b battleActor
    sep #$20
    jsl.l CopyBattleActor
CopyPartyToBattleAt2C:
    rep #$20
    lda.b battleTarget
    clc
    adc.w #$0080
    sta.b battleTarget
    sep #$20
    plx
    inx
    pla
    dec a
    bne CopyPartyToBattleLoop0B
    rtl
CopyPartyToBattleEnd:
.ENDS

; Unpack global low then high nibble at 1400. Write the six
; member pairs starting at 1402 in battle placement order.
; Consume one packed byte per non-FF placement.
.BANK 62 SLOT 0
.ORG $C863
.SECTION "UnpackBattleOptions" FORCE
UnpackBattleOptions:
    lda.w $F553
    pha
    and.b #$0F
    sta.w wBattleOptionLo
    pla
    and.b #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w wBattleOptionHi
    lda.w $F55A
    sta.b $3A
    ldx.w #$F554
    stx.b battleCommand
    ldx.w #$0000
UnpackBattleOptionsLoop20:
    phx
    lda.w wBattlePlacement,x
    cmp.b #$FF
    beq UnpackBattleOptionsAt4C
    rep #$20
    and.w #$00FF
    asl a
    clc
    adc.w #$1402
    sta.b battleResult
    sep #$20
    lda (battleCommand)
    pha
    and.b #$0F
    ldy.w #$0000
    sta (battleResult),y
    pla
    and.b #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    ldy.w #$0001
    sta (battleResult),y
UnpackBattleOptionsAt4C:
    ldx.b battleCommand
    inx
    stx.b battleCommand
    plx
    inx
    cpx.w #$0006
    bne UnpackBattleOptionsLoop20
    rtl
UnpackBattleOptionsEnd:
.ENDS

; Copy 128 bytes from B6 to B8 with DBR=7E.
.BANK 62 SLOT 0
.ORG $C8BC
.SECTION "CopyBattleActor" FORCE
CopyBattleActor:
    ldy.w #$0000
CopyBattleActorLoop03:
    lda (battleTarget),y
    sta (battleActor),y
    iny
    cpy.w #$0080
    bne CopyBattleActorLoop03
    rtl
CopyBattleActorEnd:
.ENDS

; Read the indexed setting and store its halves at offset A0.
.BANK 62 SLOT 0
.ORG $C8CA
.SECTION "UnpackSingleBattleOption" FORCE
UnpackSingleBattleOption:
    lda.w $F553
    pha
    and.b #$0F
    sta.w wBattleOptionLo
    pla
    and.b #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w wBattleOptionHi
    lda.w $F55A
    sta.b $3A
    ldx.b battleCommand
    lda.w $F554,x
    pha
    ldx.b battleResult
    and.b #$0F
    sta.w wBattleActorOptions,x
    pla
    and.b #$F0
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w $1403,x
    rtl
UnpackSingleBattleOptionEnd:
.ENDS

; Static path. Save roster and force two active slots with
; slot one special, formation 0E.
.BANK 62 SLOT 0
.ORG $C8FA
.SECTION "ForceBattlePair" FORCE
ForceBattlePair:
    jsr.w PreserveBattleRoster
    lda.b #$01
    sta.w wBattleGuestSlot
    lda.b #$02
    sta.w wPartyCount
    sta.b battlePartySize
    sta.b battlePartyEligible
    sta.b battlePartyInitial
    lda.b #$0E
    sta.w wBattleSetupFormation
    sta.b battleFormation
    rtl
ForceBattlePairEnd:
.ENDS

; Limit regular party to three, append one special slot and
; force formation 0C.
.BANK 62 SLOT 0
.ORG $C915
.SECTION "AppendBattleGuest" FORCE
AppendBattleGuest:
    jsr.w PreserveBattleRoster
    lda.w wPartyCount
    cmp.b #$03
    beq AppendBattleGuestAt0E
    bcc AppendBattleGuestAt0E
    lda.b #$03
AppendBattleGuestAt0E:
    sta.w wBattleGuestSlot
    inc a
    sta.w wPartyCount
    sta.b battlePartySize
    sta.b battlePartyEligible
    sta.b battlePartyInitial
    lda.b #$0C
    sta.w wBattleSetupFormation
    sta.b battleFormation
    rtl
AppendBattleGuestEnd:
.ENDS

; Limit to one and set backdrop 45 with formation 1F.
.BANK 62 SLOT 0
.ORG $C938
.SECTION "ForceSingleBattle" FORCE
ForceSingleBattle:
    jsr.w PreserveBattleRoster
    lda.b #$45
    sta.w wBattleBackdrop
    lda.b #$01
    sta.w wPartyCount
    sta.b battlePartySize
    sta.b battlePartyEligible
    sta.b battlePartyInitial
    lda.b #$1F
    sta.w wBattleSetupFormation
    sta.b battleFormation
    rtl
ForceSingleBattleEnd:
.ENDS

; Alternate setup clears size and the current count before selecting 1F.
.BANK 62 SLOT 0
.ORG $C953
.SECTION "ClearBattlePartySize" FORCE
ClearBattlePartySize:
    jsr.w PreserveBattleRoster
    stz.w wPartyCount
    stz.b battlePartySize
    stz.b battlePartyEligible
    lda.b #$1F
    sta.w wBattleSetupFormation
    sta.b battleFormation
    stz.b $F7
    rtl
ClearBattlePartySizeEnd:
.ENDS

; Save original count and formation, mark no reserve and set F329.
.BANK 62 SLOT 0
.ORG $C967
.SECTION "PreserveBattleRoster" FORCE
PreserveBattleRoster:
    lda.w wPartyCount
    sta.w wBattleFormerCount
    lda.w wBattleSetupFormation
    sta.w wBattleFormerFormation
    lda.b battleFlags
    ora.b #$40
    sta.b battleFlags
    lda.b #$01
    sta.w wBattleFormation
    rts
PreserveBattleRosterEnd:
.ENDS

; For four mask pairs, OR actor +58 over three members.
; Set the corresponding F543 bit when every required bit is present.
.BANK 62 SLOT 0
.ORG $C97F
.SECTION "CombineBattleSchools" FORCE
CombineBattleSchools:
    stz.w wBattleSchoolMask
    ldx.w #$0000
    lda.b #$04
CombineBattleSchoolsLoop08:
    pha
    phx
    lda.l romCombinedMasks,x
    sta.b battleWorkA
    ldx.w wBattleGroupFirst
    stx.b battleActor
    stz.b battleWorkB
    lda.b #$03
CombineBattleSchoolsLoop19:
    pha
    ldy.w #$0058
    lda (battleActor),y
    and.b battleWorkA
    ora.b battleWorkB
    sta.b battleWorkB
    rep #$20
    lda.b battleActor
    cmp.w wBattleGroupFirst
    beq CombineBattleSchoolsAt34
    clc
    adc.w #$0080
    bra CombineBattleSchoolsAt37
CombineBattleSchoolsAt34:
    lda.w wBattleGroupSecond
CombineBattleSchoolsAt37:
    sta.b battleActor
    sep #$20
    pla
    dec a
    bne CombineBattleSchoolsLoop19
    lda.b battleWorkB
    cmp.b battleWorkA
    bne CombineBattleSchoolsAt58
    plx
    inx
    lda.l romCombinedMasks,x
    sta.b battleWorkA
    lda.w wBattleSchoolMask
    ora.b battleWorkA
    sta.w wBattleSchoolMask
    inx
    bra CombineBattleSchoolsAt5B
CombineBattleSchoolsAt58:
    plx
    inx
    inx
CombineBattleSchoolsAt5B:
    pla
    dec a
    bne CombineBattleSchoolsLoop08
    rtl
CombineBattleSchoolsEnd:
.ENDS

; Star at actor +51 selects an eight-byte adjustment record.
.BANK 62 SLOT 0
.ORG $C9DF
.SECTION "AddBattleStarStats" FORCE
AddBattleStarStats:
    ldy.w #$0051
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w #$9649
    sta.b $AD
    sep #$20
    lda.b #$FE
    sta.b $AF
    jsr.w ApplyBattleStatDeltas
    rtl
AddBattleStarStatsEnd:
.ENDS

; Specialty at +53 selects the second adjustment table.
.BANK 62 SLOT 0
.ORG $C9FC
.SECTION "AddBattleSpecialtyStats" FORCE
AddBattleSpecialtyStats:
    ldy.w #$0053
    lda (battleActor),y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w #$9679
    sta.b $AD
    sep #$20
    lda.b #$FE
    sta.b $AF
    jsr.w ApplyBattleStatDeltas
    rtl
AddBattleSpecialtyStatsEnd:
.ENDS

; Apply seven sign-magnitude deltas to 1E..24. Clamp additions
; at 99, subtractions at zero.
.BANK 62 SLOT 0
.ORG $CA19
.SECTION "ApplyBattleStatDeltas" FORCE
ApplyBattleStatDeltas:
    ldy.w #$001E
ApplyBattleStatDeltasLoop03:
    lda [$AD]
    bit.b #$80
    bne ApplyBattleStatDeltasAt18
    sta.b battleWorkA
    lda (battleActor),y
    clc
    adc.b battleWorkA
    cmp.b #$63
    bcc ApplyBattleStatDeltasAt29
    lda.b #$63
    bra ApplyBattleStatDeltasAt29
ApplyBattleStatDeltasAt18:
    and.b #$7F
    sta.b battleWorkA
    lda (battleActor),y
    cmp.b battleWorkA
    bcs ApplyBattleStatDeltasAt26
    lda.b #$00
    bra ApplyBattleStatDeltasAt29
ApplyBattleStatDeltasAt26:
    sec
    sbc.b battleWorkA
ApplyBattleStatDeltasAt29:
    sta (battleActor),y
    ldx.b $AD
    inx
    stx.b $AD
    iny
    cpy.w #$0025
    bne ApplyBattleStatDeltasLoop03
    rts
ApplyBattleStatDeltasEnd:
.ENDS
