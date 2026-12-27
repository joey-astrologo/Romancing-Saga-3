; Build the party slot list excluding mask 84 at +07. Count
; standing actors separately by excluding mask C0 at +05.
.BANK 62 SLOT 0
.ORG $CD1E
.SECTION "CountStandingParty" FORCE
CountStandingParty:
    ldx.b battleActor
    phx
    lda.b #$FF
    sta.w $152A
    sta.w $152B
    sta.w $152C
    sta.w $152D
    sta.w $152E
    ldx.w #$2280
    stx.b battleActor
    stz.b $2E
    stz.b $30
    stz.b battleWorkA
    ldx.w #$0000
CheckPartySurvivor:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$84
    bne AdvancePartySurvivor
    lda.b battleWorkA
    sta.w $152A,x
    inx
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$C0
    bne CountPartyCandidate
    inc.b $30
CountPartyCandidate:
    inc.b $2E
AdvancePartySurvivor:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleWorkA
    lda.b battleWorkA
    cmp.b battlePartySize
    bne CheckPartySurvivor
    plx
    stx.b battleActor
    lda.b $2E
    beq EndStandingCount
    lda.b $30
EndStandingCount:
    rtl
CountStandingPartyEnd:
.ENDS

; Build the compact enemy list excluding removed and fallen
; actors. Return count with Z set for victory.
.BANK 62 SLOT 0
.ORG $CD7A
.SECTION "CountStandingEnemies" FORCE
CountStandingEnemies:
    ldx.b battleActor
    phx
    lda.b #$FF
    sta.w $152F
    sta.w $1530
    sta.w $1531
    sta.w $1532
    sta.w $1533
    ldx.w #$2000
    stx.b battleActor
    stz.b $35
    stz.b battleWorkA
    ldx.w #$0000
CheckEnemySurvivor:
    ldy.w #$0007
    lda (battleActor),y
    bit.b #$80
    bne AdvanceEnemySurvivor
    ldy.w #$0005
    lda (battleActor),y
    bit.b #$C0
    bne AdvanceEnemySurvivor
    lda.b battleWorkA
    sta.w $152F,x
    inx
    inc.b $35
AdvanceEnemySurvivor:
    rep #$20
    lda.b battleActor
    clc
    adc.w #$0080
    sta.b battleActor
    sep #$20
    inc.b battleWorkA
    lda.b battleWorkA
    cmp.b battleEnemyCount
    bne CheckEnemySurvivor
    plx
    stx.b battleActor
    lda.b $35
    rtl
CountStandingEnemiesEnd:
.ENDS

; Clear bits 03, 20 and 60 of actor bytes 5, 6 and 7.
.BANK 62 SLOT 0
.ORG $E927
.SECTION "ClearRoundConditions" FORCE
ClearRoundConditions:
    ldy.w #$0005
    lda (battleActor),y
    and.b #$FC
    sta (battleActor),y
    ldy.w #$0006
    lda (battleActor),y
    and.b #$DF
    sta (battleActor),y
    ldy.w #$0007
    lda (battleActor),y
    and.b #$9F
    sta (battleActor),y
    rtl
ClearRoundConditionsEnd:
.ENDS
