; Reset repeat timer and wait until a requested bit intersects AC.
.BANK 4 SLOT 0
.ORG $41F1
.SECTION "WaitTradeButtons" FORCE
WaitTradeButtons:
    php
    sep #$20
    stz.b tradeRepeatTimer
    rep #$20
WaitTradeButtonsLoop07:
    jsr.w WaitTradeFrame
    bit.b tradeButtons
    beq WaitTradeButtonsLoop07
    lda.b tradeButtons
    plp
    rts
WaitTradeButtonsEnd:
.ENDS

; Wait until the sound service clears the mailbox.
.BANK 4 SLOT 0
.ORG $4236
.SECTION "WaitTradeCommand" FORCE
WaitTradeCommand:
    php
    sep #$20
WaitTradeCommandLoop03:
    lda.w wSoundCommand
    bne WaitTradeCommandLoop03
    plp
    rts
WaitTradeCommandEnd:
.ENDS

; Wait for the plane mode byte to clear.
.BANK 4 SLOT 0
.ORG $4240
.SECTION "WaitTradePlane" FORCE
WaitTradePlane:
    php
    sep #$20
WaitTradePlaneLoop03:
    lda.b tradeUpdate
    bne WaitTradePlaneLoop03
    plp
    rts
WaitTradePlaneEnd:
.ENDS

; Wait A low frames. Zero wraps through 256.
.BANK 4 SLOT 0
.ORG $425B
.SECTION "WaitTradeFrames" FORCE
WaitTradeFrames:
    php
    sep #$20
WaitTradeFramesLoop03:
    jsr.w WaitTradeFrame
    dec a
    bne WaitTradeFramesLoop03
    plp
    rts
WaitTradeFramesEnd:
.ENDS

; Step through levels 1 to 15, one frame per level.
.BANK 4 SLOT 0
.ORG $4266
.SECTION "FadeTradeIn" FORCE
FadeTradeIn:
    php
    sep #$20
    lda.b #$01
FadeTradeInLoop05:
    sta.l INIDISP
    jsr.w WaitTradeFrame
    inc a
    cmp.b #$10
    bne FadeTradeInLoop05
    plp
    rts
FadeTradeInEnd:
.ENDS

; Step down from 14 to 1 then force blank.
.BANK 4 SLOT 0
.ORG $4279
.SECTION "FadeTradeOut" FORCE
FadeTradeOut:
    php
    sep #$20
    lda.b #$0E
FadeTradeOutLoop05:
    sta.l INIDISP
    jsr.w WaitTradeFrame
    dec a
    bne FadeTradeOutLoop05
    lda.b #$80
    sta.l INIDISP
    plp
    rts
FadeTradeOutEnd:
.ENDS
