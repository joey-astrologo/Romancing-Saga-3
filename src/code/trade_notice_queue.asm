; Append A to the eight-word ring at AAF9. Low byte duration, high byte type.
.BANK 4 SLOT 0
.ORG $4CDE
.SECTION "EnqueueTradeNotice" FORCE
EnqueueTradeNotice:
    php
    rep #$20
    sep #$10
    ldx.w wTradeWriteIndex
    sta.w wTradeNotices,x
    inx
    inx
    cpx.b #$10
    bne EnqueueTradeNoticeAt13
    ldx.b #$00
EnqueueTradeNoticeAt13:
    stx.w wTradeWriteIndex
    plp
    rts
EnqueueTradeNoticeEnd:
.ENDS

; Decrement the read cursor with wrap before storing.
.BANK 4 SLOT 0
.ORG $4CF6
.SECTION "PrependTradeNotice" FORCE
PrependTradeNotice:
    php
    rep #$20
    sep #$10
    ldx.w wTradeReadIndex
    bne PrependTradeNoticeAt0C
    ldx.b #$10
PrependTradeNoticeAt0C:
    dex
    dex
    stx.w wTradeReadIndex
    sta.w wTradeNotices,x
    plp
    rts
PrependTradeNoticeEnd:
.ENDS

; When idle dequeue and show the next type. A suppressed message clears
; duration. When empty restore type 2 if another notice was visible.
.BANK 4 SLOT 0
.ORG $4D0C
.SECTION "TickTradeNotice" FORCE
TickTradeNotice:
    lda.w wTradeNoticeTime
    bne TickTradeNoticeAt2D
    ldx.w wTradeReadIndex
    cpx.w wTradeWriteIndex
    beq TickTradeNoticeAt31
    lda.w wTradeNotices,x
    sta.w wTradeNoticeTime
    lda.w wTradeNoticeType,x
    sta.w wTradeLastNotice
    inx
    inx
    cpx.b #$10
    bne TickTradeNoticeAt21
    ldx.b #$00
TickTradeNoticeAt21:
    stx.w wTradeReadIndex
    jsr.w ShowTradeNotice
    lda.b tacticUpdate
    bit.b #$01
    bne TickTradeNoticeAt44
TickTradeNoticeAt2D:
    dec.w wTradeNoticeTime
    rts
TickTradeNoticeAt31:
    lda.b #$01
    sta.w wTradeNoticeTime
    lda.w wTradeLastNotice
    beq TickTradeNoticeAt2D
    lda.b #$02
    jsr.w ShowTradeNotice
    stz.w wTradeLastNotice
    rts
TickTradeNoticeAt44:
    stz.w wTradeNoticeTime
    rts
TickTradeNoticeEnd:
.ENDS
