; EF00 = 80 selects the leader and FF selects the current
; action actor. Search the remaining 31 active slots for
; a link match, counting 80 links for selectors 81..8F.
; Return a byte offset in X or FFFF on failure.
.BANK 0 SLOT 0
.ORG $E994
.SECTION "ResolveFieldActor" FORCE
ResolveFieldActor:
    ldx.w #$0000
    lda.w wEventScratch
    cmp.b #$80
    beq ResolveFieldActorAt53
    cmp.b #$FF
    beq ResolveActionActor
    ldx.w #$0040
    lda.b #$1F
    sta.b $8D
    lda.w wEventScratch
    and.b #$0F
    dec a
    sta.b $8E
ResolveFieldActorLoop1D:
    lda.w wFieldObjects,x
    beq ResolveFieldActorAt42
    lda.w wEventScratch
    cmp.b #$80
    bcc ResolveFieldActorAt3A
    cmp.b #$90
    bcs ResolveFieldActorAt3A
    lda.w wObjectLink,x
    cmp.b #$80
    bne ResolveFieldActorAt42
    lda.b $8E
    beq ResolveFieldActorAt53
    dec.b $8E
ResolveFieldActorAt3A:
    lda.w wObjectLink,x
    cmp.w wEventScratch
    beq ResolveFieldActorAt53
ResolveFieldActorAt42:
    rep #$20
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    dec.b $8D
    bne ResolveFieldActorLoop1D
    ldx.w #$FFFF
ResolveFieldActorAt53:
    rts
ResolveFieldActorEnd:
.ENDS

; Multiply the implicit actor index by 64.
.BANK 0 SLOT 0
.ORG $E9E8
.SECTION "ResolveActionActor" FORCE
ResolveActionActor:
    lda.w wActionActor
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tax
    sep #$20
    rts
ResolveActionActorEnd:
.ENDS

; Long-call form for FF.
.BANK 0 SLOT 0
.ORG $E9F7
.SECTION "SendFieldCueLong" FORCE
SendFieldCueLong:
    jsr.w SendFieldCue
    rtl
SendFieldCueLongEnd:
.ENDS

; Submit A and 80 through APUIO1 and APUIO2. Hold command
; 18 until acknowledged then clear the command port.
.BANK 0 SLOT 0
.ORG $E9FB
.SECTION "SendFieldCue" FORCE
SendFieldCue:
    pha
SendFieldCueLoop01:
    lda.w wSoundCommand
    bne SendFieldCueLoop01
    pla
    sta.l APUIO1
    lda.b #$80
    sta.l APUIO2
    lda.b #$18
    sta.l APUIO0
SendFieldCueLoop17:
    cmp.l APUIO0
    bne SendFieldCueLoop17
    lda.b #$00
    sta.l APUIO0
    rts
SendFieldCueEnd:
.ENDS

; As above, on command 19.
.BANK 0 SLOT 0
.ORG $EA1F
.SECTION "SendFieldCue19" FORCE
SendFieldCue19:
    pha
SendFieldCue19Loop01:
    lda.w wSoundCommand
    bne SendFieldCue19Loop01
    pla
    sta.l APUIO1
    lda.b #$80
    sta.l APUIO2
    lda.b #$19
    sta.l APUIO0
SendFieldCue19Loop17:
    cmp.l APUIO0
    bne SendFieldCue19Loop17
    lda.b #$00
    sta.l APUIO0
    rts
SendFieldCue19End:
.ENDS

; Long-call wrapper around command 82.
.BANK 0 SLOT 0
.ORG $EA43
.SECTION "SendFieldLevelLong" FORCE
SendFieldLevelLong:
    jsr.w SendFieldLevel
    rtl
SendFieldLevelLongEnd:
.ENDS

; Send zero and A through the two parameter ports, waiting
; for an echo of command 82 before release.
.BANK 0 SLOT 0
.ORG $EA47
.SECTION "SendFieldLevel" FORCE
SendFieldLevel:
    pha
SendFieldLevelLoop01:
    lda.w wSoundCommand
    bne SendFieldLevelLoop01
    lda.b #$00
    sta.l APUIO1
    pla
    sta.l APUIO2
    lda.b #$82
    sta.l APUIO0
SendFieldLevelLoop17:
    cmp.l APUIO0
    bne SendFieldLevelLoop17
    lda.b #$00
    sta.l APUIO0
    rts
SendFieldLevelEnd:
.ENDS
