; Caller passes source offset X, destination Y and bank pair A.
; Preserve P, DB and D. D=1200 holds stream work. Length zero skips the body.
.BANK 4 SLOT 0
.ORG $0527
.SECTION "UnpackSharedStream" FORCE
UnpackSharedStream:
    php
    phb
    phd
    rep #$30
    sta.l wC4StreamBanks
    lda.w #$1200
    tcd
    stx.b inflateSource
    sty.b inflateDest
    lda [inflateSource]
    bne PrepareSharedStream
    brl AdvanceStreamCommandAt0D
UnpackSharedStreamEnd:
.ENDS

; Skip the compressed byte count, clear the output cursor and use destination DB.
.BANK 4 SLOT 0
.ORG $053F
.SECTION "PrepareSharedStream" FORCE
PrepareSharedStream:
    sta.b inflateLength
    inc.b inflateSource
    inc.b inflateSource
    lda.w #$0000
    sta.b inflateWritten
    sta.b inflateFrom
    sta.b inflateRun
    tay
    sep #$20
    lda.b inflateBank
    pha
    plb
PrepareSharedStreamEnd:
.ENDS

; Consume up to eight commands per flag byte, least significant bit first.
.BANK 4 SLOT 0
.ORG $0555
.SECTION "ReadStreamFlags" FORCE
ReadStreamFlags:
    lda.b #$08
    sta.b inflateBits
    lda [inflateSource],y
    iny
ReadStreamFlagsLoop07:
    sta.b inflateFlags
    lsr a
    bcc CopyStreamRun
ReadStreamFlagsEnd:
.ENDS

; Copy one source byte directly into the next output position.
.BANK 4 SLOT 0
.ORG $0561
.SECTION "CopyStreamLiteral" FORCE
CopyStreamLiteral:
    lda [inflateSource],y
    iny
    tyx
    ldy.b inflateWritten
    sta (inflateDest),y
    iny
    sty.b inflateWritten
    txy
    bra AdvanceStreamCommand
CopyStreamLiteralEnd:
.ENDS

; Combine the first byte and the next high nibble into a twelve-bit distance.
; Low nibble plus three gives 3..18 bytes. Copy forward to allow overlap.
.BANK 4 SLOT 0
.ORG $056F
.SECTION "CopyStreamRun" FORCE
CopyStreamRun:
    lda [inflateSource],y
    iny
    sta.b inflateFrom
    stz.b inflateDistanceHigh
    lda [inflateSource],y
    iny
    tax
    and.b #$0F
    inc a
    inc a
    inc a
    sta.b inflateRun
    rep #$20
    txa
    and.w #$00F0
    asl a
    asl a
    asl a
    asl a
    ora.b inflateFrom
    sta.b inflateFrom
    lda.b inflateWritten
    sec
    sbc.b inflateFrom
    sta.b inflateFrom
    phy
    ldy.w #$0000
CopyStreamRunLoop2B:
    rep #$20
    tyx
    tya
    clc
    adc.b inflateFrom
    tay
    sep #$20
    lda (inflateDest),y
    ldy.b inflateWritten
    sta (inflateDest),y
    iny
    sty.b inflateWritten
    txy
    iny
    cpy.b inflateRun
    bmi CopyStreamRunLoop2B
    ply
CopyStreamRunEnd:
.ENDS

; Shift the remaining flags and compare input Y against the declared body length.
.BANK 4 SLOT 0
.ORG $05B4
.SECTION "AdvanceStreamCommand" FORCE
AdvanceStreamCommand:
    lda.b inflateFlags
    lsr a
    cpy.b inflateLength
    beq AdvanceStreamCommandAt0D
    dec.b inflateBits
    bne ReadStreamFlagsLoop07
    bra ReadStreamFlags
AdvanceStreamCommandAt0D:
    pld
    plb
    plp
    rts
AdvanceStreamCommandEnd:
.ENDS
