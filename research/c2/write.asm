; Verify invalidation, all data, then the last-byte commit.
WritePage:
    inc.b Result
    jsr.w Step                 ; 1 preflight
    ldy.w #4095
    lda.b #0
    sta [Target],y
InvalidationCheck:
    lda [Target],y
    beq Invalidated
    rts
Invalidated:
    jsr.w Step                 ; 2 invalidated
    ldy.w #0
EmitHead:
    lda.w Head,y
    sta [Target],y
    iny
    cpy.w #58
    bne EmitHead
    jsr.w Step                 ; 3 header
    ldx.w #$ae4
    jsr.w CopyBody
    jsr.w Step                 ; 4 base
    ldx.w #$f04
    jsr.w CopyBody
    jsr.w Step                 ; 5 profiles
    ldx.w #4090
    jsr.w CopyBody
    jsr.w Step                 ; 6 extension
    rep #$20
    lda.b SavedLo
    sta [Target],y
    iny
    iny
    lda.b SavedHi
    sta [Target],y
    sep #$20
    jsr.w Step                 ; 7 CRC
    ldy.w #4094
    lda.b #$5a
    sta [Target],y
    jsr.w Step                 ; 8 inverse
    lda.b Target+2
    sta.b Ptr+2
    rep #$20
    lda.b Target
    sta.b Ptr
    jsr.w FullCRC
    lda [Ptr],y
    cmp.b SavedLo
    bne WriteFailed
    cmp.b CrcLo
    bne WriteFailed
    iny
    iny
    lda [Ptr],y
    cmp.b SavedHi
    bne WriteFailed
    cmp.b CrcHi
    bne WriteFailed
    iny
    iny
    lda [Ptr],y
    cmp.w #$005a
    bne WriteFailed
    sep #$20
    jsr.w Step                 ; 9 verified
    iny
    lda.b #$a5
    sta [Target],y
    jsr.w Step                 ; 10 committed
    jsr.w Validate
    cmp.b #1
    bne WriteFailed
    rep #$20
    lda.b CrcLo
    cmp.b SavedLo
    bne WriteFailed
    lda.b CrcHi
    cmp.b SavedHi
    bne WriteFailed
    sep #$20
    jsr.w Step                 ; 11 confirmed
    stz.b Result
WriteFailed:
    sep #$20
    rts
CopyBody:
    stx.b Limit
CopyNext:
    lda [Source],y
    sta [Target],y
    iny
    cpy.b Limit
    bne CopyNext
    rts

; Instrumentation for isolated resets only. Never returns at the armed stage.
Step:
    inc.b Stage
    lda.b Stage
StepHit:
    cmp.l PauseAt
    bne Continue
Park:
    bra Park
Continue:
    rts
