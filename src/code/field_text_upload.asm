; Select one of four color rows using the low two bits.
; With display disabled write colors 1..15 and 0800 tile bytes
; directly. Cache two 32-byte patterns for window erase and redraw.
.BANK 0 SLOT 0
.ORG $19D9
.SECTION "LoadFieldTextTiles" FORCE
LoadFieldTextTiles:
    lda.b dpAlternateVramClear
    bne QueueFieldTextTiles
    lda.b #$01
    sta.l CGADD
    lda.w wEventTileSet
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    ldy.w #$001E
LoadFieldTextTilesLoop1D:
    lda.l $FDE802,x
    sta.l CGDATA
    inx
    dey
    bne LoadFieldTextTilesLoop1D
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.w #$3000
    sta.l VMADDL
    ldx.w #$0000
LoadFieldTextTilesLoop3B:
    lda.l $FDE000,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0800
    bne LoadFieldTextTilesLoop3B
    ldx.w #$0000
LoadFieldTextTilesLoop4D:
    lda.l $FDE020,x
    sta.w wTileBlank,x
    inx
    inx
    cpx.w #$0020
    bne LoadFieldTextTilesLoop4D
    ldx.w #$0000
LoadFieldTextTilesLoop5E:
    lda.l $FDE120,x
    sta.w $D39F,x
    inx
    inx
    cpx.w #$0020
    bne LoadFieldTextTilesLoop5E
    sep #$20
    rts
LoadFieldTextTilesEnd:
.ENDS

; Queue 32 palette bytes at color one then 0800 bytes at
; VRAM 3000. Wait separately and refresh the same WRAM patterns.
.BANK 0 SLOT 0
.ORG $1A48
.SECTION "QueueFieldTextTiles" FORCE
QueueFieldTextTiles:
    ldx.b dpQueue0100Cursor
    lda.w wEventTileSet
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$E802
    sta.b $03,x
    sep #$20
    lda.b #$FD
    sta.b $05,x
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.w #$0001
    sta.b $01,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l RunTransferFrame
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.w #$E000
    sta.b $03,x
    lda.w #$3000
    sta.b $01,x
    lda.w #$0800
    sta.b $06,x
    sep #$20
    lda.b #$FD
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l RunTransferFrame
    rep #$20
    ldx.w #$0000
QueueFieldTextTilesLoop6D:
    lda.l $FDE020,x
    sta.w wTileBlank,x
    inx
    inx
    cpx.w #$0020
    bne QueueFieldTextTilesLoop6D
    ldx.w #$0000
QueueFieldTextTilesLoop7E:
    lda.l $FDE120,x
    sta.w $D39F,x
    inx
    inx
    cpx.w #$0020
    bne QueueFieldTextTilesLoop7E
    sep #$20
    rts
QueueFieldTextTilesEnd:
.ENDS

; Isolated duplicate of SendEventFollowup. Wait for mailbox
; availability and submit command 82 with arguments 00,FF.
.BANK 0 SLOT 0
.ORG $25BA
.SECTION "AlternateEventFollowup" FORCE
AlternateEventFollowup:
    lda.w wSoundCommand
    bne AlternateEventFollowup
    lda.b #$82
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundArgument
    lda.b #$FF
    sta.w $1C02
    jsl.l SubmitEventMailbox
    rts
AlternateEventFollowupEnd:
.ENDS
