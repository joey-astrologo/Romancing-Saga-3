; Each slot has two 4 KiB pages. Oldest page is always the target.
; Save packing has already run in C5. Keep its NMI and ordinary game clock.
Plan:
    ldx.b Row
    lda.b SlotId
    sta.b Head+6
    clc
    adc.b #$31
    sta.b Target+2
    lda.b #$60
    sta.b Target+1
    lda.b #33
    sta.b Head+21
    rep #$20
    lda.w #$5352
    sta.b Head
    lda.w #$4e33
    sta.b Head+2
    lda.w #$0105
    sta.b Head+4
    lda.w #58
    sta.b Head+12
    lda.w #2730
    sta.b Head+14
    lda.w #1056
    sta.b Head+16
    lda.w #246
    sta.b Head+18
    sep #$20
    lda.b Rows,x
    beq EmptyTarget
    lda.b Rows+1,x
    eor.b #$10
    sta.b Target+1
    rep #$20
    lda.b Rows+2,x
    inc a
    sta.b Head+8
    sep #$20
EmptyTarget:
    lda.b #$ff
    sta.b Head+20
    lda.w Undo
    beq FromSession
    ldy.w #7
    lda [Target],y              ; rollback restores the prior mode too
    bra SetMode
FromSession:
    lda.w Restart
    lsr a                       ; normal 0, active NG+ 2
SetMode:
    sta.b Head+7
    rep #$20
    lda.b Head+8
    eor.w #$ffff
    sta.b Head+10
    sep #$20
    lda.w Undo
    beq PackedSave
    lda.b Target+2
    sta.b Source+2
    rep #$20
    lda.b Target
    sta.b Source
    bra PrepareCRC
PackedSave:
    lda.b #$7e
    sta.b Source+2
    rep #$20
    lda.w #BaseIn
    sta.b Source
    ; Omitted final five bytes of the stock buffer are never gameplay data.
    stz.w Buffer+2725
    stz.w Buffer+2727
    stz.w Buffer+2728
    jsr.w UseSource
    jsr.w InnerSum
    sta.w Buffer
    sep #$20
    jsr.w CheckBody
    bcs BodyAccepted
    clc
    rts
BodyAccepted:
    rep #$20
PrepareCRC:
    jsr.w StartCRC
    lda.w #DP+Head
    sta.b Ptr
    lda.w #$007e
    sta.b Ptr+2                ; Target low stays zero
    lda.w #58
    sta.b Limit
    jsr.w Feed
    jsr.w UseSource
    lda.w #$ae4
    sta.b Limit
    jsr.w Feed
    sep #$20
    sec
    rts

UseSource:
    lda.b Source
    sta.b Ptr
    sep #$20
    lda.b Source+2
    sta.b Ptr+2
    rep #$20
    rts

; Once the base has been written the same 2,730-byte buffer is available for
; the profile and extension tail. No live map, party or graphics buffer loan.
StageTail:
    lda.w Undo
    bne UsePrevious
    jsr.w PrepareProfiles
    rep #$20
    lda.w #TailIn
    sta.b Source
    jsr.w UseSource
    sep #$20
    jsr.w CheckProfiles
    bcs UsePrevious
    clc
    rts
UsePrevious:
    rep #$20
    ldy.w #$ae4
    lda.w #4090
    sta.b Limit
    jsr.w Feed
    jsr.w FinishCRC
    lda.b CrcLo
    sta.b SavedLo
    lda.b CrcHi
    sta.b SavedHi
    ldy.w #$ae4
    sep #$20
    sec
    rts

PrepareProfiles:
    rep #$20
    ldx.w #1300
ZeroTail:
    stz.w Buffer,x
    dex
    dex
    bpl ZeroTail
    ldx.w #0
    stz.b Count
Ordinal:
    lda.b Count
    and.w #$ff
    sta.w Buffer,x
    inc.b Count
    txa
    clc
    adc.w #32
    tax
    cpx.w #1056
    bne Ordinal
    sep #$20
    jsr.w SaveWide
    jmp.w Develop
