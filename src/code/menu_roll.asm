; Mix two state words with PPU reads using carry throughout.
; The incoming carry and beam timing both matter. Restore
; P on return. The tournament tests mask the low byte.
.BANK 5 SLOT 0
.ORG $F669
.SECTION "RollWithVideoCounters" FORCE
RollWithVideoCounters:
    php
    rep #$20
    lda.w wMenuRandomState
    adc.w wMenuVideoMix
    rol a
    ror.w wMenuRandomState
    adc.w wMenuRandomState
    sta.w wMenuRandomState
    adc.l SLHV
    adc.l STAT77
    adc.l OPHCT
    sta.w wMenuVideoMix
    ror.w wMenuVideoMix
    rol a
    adc.w wMenuVideoMix
    sta.w wMenuRandom
    sep #$20
    lda.w wMenuRandom
    plp
    rts
RollWithVideoCountersEnd:
.ENDS
