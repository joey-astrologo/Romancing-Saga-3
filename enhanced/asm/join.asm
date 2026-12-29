; Both C0:D4BF and C0:D530 call the full initializer. Let it finish,
; retain its ABI, and merge only on this run's first appearance. C0:D543
; is a different (return from reserve) path and deliberately has no hook.
JoinParty:
    jsl.l $ff6a37
    php
    rep #$30
    pha
    phx
    phy
    phd
    lda.w #DP
    tcd
    sep #$20
    jsr.w FirstJoin
    rep #$30
    pld
    ply
    plx
    pla
    plp
    rtl

PointToProfiles:
    lda.w ProfileSlot
    clc
    adc.b #$31
    sta.b Member+2
    stz.b Member
    lda.w ProfileY
    sta.b Member+1
    rts

FirstJoin:
    lda.w Session
    cmp.b #$a7
    bne SkipJoin
    lda.w Restart
    cmp.b #2
    bne SkipJoin
    lda.w Eligible
    beq SkipJoin
    lda.w ProfileSlot
    cmp.b #3
    bcs SkipJoin
    cpx.w #$0300
    bcs SkipJoin
    stx.b Live
    lda.w $f000,x
    jsr.w Canonical
    bcc SkipJoin
    lda.w Merged,x
    bne SkipJoin
    inc.w Merged,x
    jsr.w PointToProfiles
    ; The page was verified at start, load or the last successful save. Detect
    ; replacement during play before reading any additional profiles.
    rep #$20
    ldy.w #4094
    lda [Member],y
    cmp.w #$a55a
    bne StaleProfile
    ldy.w #8
    lda [Member],y
    cmp.w ProfileG
    bne StaleProfile
    ldy.w #4090
    lda [Member],y
    cmp.w ProfileC
    bne StaleProfile
    iny
    iny
    lda [Member],y
    cmp.w ProfileC+2
    bne StaleProfile
    sep #$20
    jsr.w ProfileOffset
    rep #$20
    txa
    clc
    adc.w #$ae4
    tay
    sep #$20
    lda [Member],y
    cmp.b ProfileID
    bne StaleProfile
    iny
    lda [Member],y
    bne MergeLevels
SkipJoin:
    rts
StaleProfile:
    sep #$20
    stz.w Eligible
    stz.w Session
    rts

MergeLevels:
    jsr.w PendingRank
    rep #$20
    lda.b ProfileAt
    lsr a
    sta.b Personal              ; 16-byte growth rows
    lsr a
    sta.b HeroIndex             ; eight bytes per protagonist
    sep #$20
    lda.b #$ff
    sta.b Specialty
    lda.b Live
    ora.b Live+1
    bne JoinHealth
    lda.b ProfileID
    cmp.b #8
    bcs JoinHealth
    lda.w $f309
    cmp.b #9
    bcs JoinHealth
    asl a
    jsr.w IndexA
    lda.l $fe9706,x
    sta.b Specialty
    jsr.w RegisterLeader
    bra CopyLevels

; HP was reset before outside growth. F532 can have advanced while a
; character was waiting. Count only progress since the old dismissal.
JoinHealth:
    ldx.b Personal
    lda.l $4d440c,x
    beq CopyLevels
    lda.b Units
    lsr a
    lsr a
    lsr a
    rep #$20
    and.w #$ff
    sta.b Total
    asl a
    asl a
    asl a
    asl a
    sec
    sbc.b Total
    clc
    adc.l $4d440d,x
    cmp.w #1000
    bcc JoinHP
    lda.w #999
JoinHP:
    ldx.b Live
    sta.w $f014,x
    sta.w $f016,x
    sep #$20
CopyLevels:
    iny
    stz.b Position
    stz.b Nature
JoinLevel:
    lda.b Position
    cmp.b #5
    bcc CanGrow
    cmp.b #11
    beq CanGrow
    lda [Member],y
    beq WriteJoin
    inc.b Nature
CanGrow:
    ldx.b Personal
    lda.l $4d4400,x
    beq NoJoinGrowth
    lda [Member],y
    clc
    adc.b Delta
    cmp.b #50
    bcc CheckSpecialty
    lda.b #50
    bra CheckSpecialty
NoJoinGrowth:
    lda [Member],y
CheckSpecialty:
    sta.b Maximum
    lda.b Position
    cmp.b #5
    bcs SameLevel
    cmp.b Specialty
    bne SameLevel
    ldx.b HeroIndex
    lda.l $4d4680,x
    cmp.b Maximum
    bne SameLevel
    inc.b Maximum
SameLevel:
    lda.b Maximum
WriteJoin:
    ldx.b Live
    sta.w $f025,x
    rep #$20
    inc.b Live
    inc.b Personal
    inc.b HeroIndex
    sep #$20
    iny
    inc.b Position
    lda.b Position
    cmp.b #12
    bne JoinLevel
    rep #$20
    lda.b Live
    sec
    sbc.w #12
    sta.b Live
    tax
    sep #$20
    lda [Member],y
    sta.w $f01b,x
    sta.w $f01a,x
    iny
    lda [Member],y
    sta.w $f01d,x
    sta.w $f01c,x
    lda.b Specialty
    cmp.b #11                  ; no weapon, FE:9716
    bne CopyBook
    lda.b Nature
    bne CopyBook
    ldx.b HeroIndex
    lda.l $4d4679,x            ; +12 above, guardian offset +5
    jsr.w IndexA
    inc.w $f02a,x
    ldx.b Live
    lda.w $f01d
    bne CopyBook
    lda.b #5
    sta.w $f01d
    sta.w $f01c
CopyBook:
    lda.b ProfileID
    cmp.b #8
    beq EndJoin                 ; template-only vampire techniques
    lda.b #8
    sta.b Position
JoinBook:
    iny
    lda [Member],y
    sta.w $f03f,x
    inx
    dec.b Position
    bne JoinBook
EndJoin:
    rts

RegisterLeader:
    ; Character's formation, in the SFC high-bit-first numbering.
    phx
    ldx.b HeroIndex
    lda.l $4d4686,x
    ldx.w #0
    cmp.b #8
    bcc LeaderBit
    inx
    and.b #7
LeaderBit:
    sta.b Position
    lda.b #$80
LeaderShift:
    dec.b Position
    bmi AddFormation
    lsr a
    bra LeaderShift
AddFormation:
    ora.w $f320,x
    sta.w $f320,x
    plx
    rts
