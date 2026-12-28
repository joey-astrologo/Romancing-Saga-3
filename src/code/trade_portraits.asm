; A selects a 4 by 4 tile layout, X the F9 actor, Y the output.
; Layout class one adds 02A0. Higher classes add 03C0.
; Bit 13 blanks a tile. Bit 14 reverses each bitplane byte.
.BANK 4 SLOT 0
.ORG $3E9D
.SECTION "BuildTradePortrait" FORCE
BuildTradePortrait:
    sty.b portraitRow
    sty.b portraitOutput
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    adc.w #$C977
    sta.b portraitLayout
    sep #$20
    lda.b #$C4
    sta.b portraitLayoutBank
    rep #$20
    txa
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l romFieldActors,x
    and.w #$00FF
    cmp.w #$0001
    bcc LoadPortraitTileSource
    beq MiddlePortraitLayout
    clc
    lda.b portraitLayout
    adc.w #$03C0
    sta.b portraitLayout
    bra LoadPortraitTileSource
MiddlePortraitLayout:
    clc
    lda.b portraitLayout
    adc.w #$02A0
    sta.b portraitLayout
LoadPortraitTileSource:
    lda.l romFieldActors+$1,x
    and.w #$FFE0
    sta.b portraitBase
    sep #$20
    lda.l romFieldActors+$1,x
    and.b #$1F
    clc
    adc.b #$DA
    sta.b portraitBank
    rep #$20
    lda.w #$7E54                ; MVN to bank 7E at 7E:0A0A.
    sta.b portraitMove
    lda.l romFieldActors+$1,x
    and.w #$001F
    clc
    adc.w #$6BDA                ; Insert the source bank followed by RTL.
    sta.b portraitMoveSource
    lda.w #$0010
NextPortraitTile:
    pha
    lda [portraitLayout]
    inc.b portraitLayout
    inc.b portraitLayout
    bit.w #$2000
    bne BlankPortraitTile
    bit.w #$4000
    bne MirrorPortraitTile
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    adc.b portraitBase
    tax
    ldy.b portraitOutput
    lda.w #$001F
    jsl.l wPortraitCopy               ; A = 31 copies 32 bytes, DBR becomes 7E.
    lda.b portraitOutput
    clc
    adc.w #$0020
    sta.b portraitOutput
AdvancePortraitLayout:
    pla
    dec a
    pha
    and.w #$0003
    bne CheckPortraitEnd
    lda.b portraitRow
    clc
    adc.w #$0200
    sta.b portraitRow
    sta.b portraitOutput
CheckPortraitEnd:
    pla
    and.w #$000F
    bne NextPortraitTile
    rts
BlankPortraitTile:
    ldx.b portraitOutput
    ldy.w #$0010
BuildTradePortraitLoopB8:
    stz.w $0000,x
    inx
    inx
    dey
    bne BuildTradePortraitLoopB8
    stx.b portraitOutput
    bra AdvancePortraitLayout
MirrorPortraitTile:
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tay
    ldx.b portraitOutput
    txa
    clc
    adc.w #$0020
    sta.b portraitOutput
    lda.w #$0000
    sep #$20
ReversePortraitPlanes:
    lda [portraitBase],y
    iny
    phx
    tax
    lda.l TradeReverseBits,x
    plx
    sta.w $0000,x
    inx
    cpx.b portraitOutput
    bne ReversePortraitPlanes
    rep #$30
    bra AdvancePortraitLayout
BuildTradePortraitEnd:
.ENDS

; Select one of sixteen 32-byte palette slots using Y.
.BANK 4 SLOT 0
.ORG $3F9E
.SECTION "CopyTradePortraitPalette" FORCE
CopyTradePortraitPalette:
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l romFieldActors+$3,x
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    adc.w #$8000
    tax
    tya
    and.w #$000F
    asl a
    asl a
    asl a
    asl a
    asl a
    adc.w #$1400
    tay
    lda.w #$001F
    mvn $EC,$7E
    rts
CopyTradePortraitPaletteEnd:
.ENDS

; Static entry. Work on two actors per half cycle. At phase
; eight, request transfer of all four and adjust sprite positions.
.BANK 4 SLOT 0
.ORG $3FC8
.SECTION "CycleTradePortraits" FORCE
CycleTradePortraits:
    php
    rep #$30
    lda.b tradePortraitPhase
    and.w #$0003
    tax
    lda.l TradePortraitPoses,x
    pha
    lda.b tradeFrame
    and.w #$000F
    bne CheckSecondPortraitPair
    jsr.w WaitTradeTransfer
    lda.b tradePortraitActors
    ldy.w #$000C
    jsr.w CopyTradePortraitPalette
    pla
    pha
    ldx.b tradePortraitActors
    ldy.w #$4000
    jsr.w BuildTradePortrait
    lda.b tradePortraitActors+1
    ldy.w #$000D
    jsr.w CopyTradePortraitPalette
    pla
    pha
    ldx.b tradePortraitActors+1
    ldy.w #$4080
    jsr.w BuildTradePortrait
CheckSecondPortraitPair:
    plx
    lda.b tradeFrame
    and.w #$000F
    cmp.w #$0008
    bne CycleTradePortraitsAtAC
    phx
    jsr.w WaitTradeTransfer
    lda.b tradePortraitActors+2
    ldy.w #$000E
    jsr.w CopyTradePortraitPalette
    pla
    pha
    ldx.b tradePortraitActors+2
    ldy.w #$4100
    jsr.w BuildTradePortrait
    lda.b tradePortraitActors+3
    ldy.w #$000F
    jsr.w CopyTradePortraitPalette
    pla
    pha
    ldx.b tradePortraitActors+3
    ldy.w #$4180
    jsr.w BuildTradePortrait
    lda.w #$4000
    sta.b tradeSource
    lda.w #$6000
    sta.b tradeDestination
    lda.w #$0800
    sta.b tradeLength
    pla
    sep #$30
    and.b #$01
    bne StepPortraitsLeft
    inc.w $1805
    inc.w $1809
    inc.w $180D
    inc.w $1811
    bra QueuePortraitSheet
StepPortraitsLeft:
    dec.w $1805
    dec.w $1809
    dec.w $180D
    dec.w $1811
QueuePortraitSheet:
    lda.b #$80
    tsb.b $BD
    lda.b #$03
    sta.b tradeTransfer
    inc.b tradePortraitPhase
    jsr.w WaitTradeTransfer
CycleTradePortraitsAtAC:
    plp
    rts
CycleTradePortraitsEnd:
.ENDS

; Wait until the video handler consumes DB.
.BANK 4 SLOT 0
.ORG $4249
.SECTION "WaitTradeTransfer" FORCE
WaitTradeTransfer:
    php
    sep #$20
WaitTradeTransferLoop03:
    lda.b tradeTransfer
    bne WaitTradeTransferLoop03
    plp
    rts
WaitTradeTransferEnd:
.ENDS

; Poll E8 independently of the first request.
.BANK 4 SLOT 0
.ORG $4252
.SECTION "WaitTradeSecondTransfer" FORCE
WaitTradeSecondTransfer:
    php
    sep #$20
WaitTradeSecondTransferLoop03:
    lda.b $E8
    bne WaitTradeSecondTransferLoop03
    plp
    rts
WaitTradeSecondTransferEnd:
.ENDS
