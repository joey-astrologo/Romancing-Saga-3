; Visit thirty slots on each side in reverse. Accelerate by A0 fractional
; units, move downward and resolve when the landing height is reached.
.BANK 4 SLOT 0
.ORG $50B3
.SECTION "TickTradeCoins" FORCE
TickTradeCoins:
    rep #$30
    lda.w #$1A10
    sta.b tradeWriteBits
    sep #$30
    stz.b $00
    ldx.b #$F8
TickTradeCoinsLoop0D:
    dex
    dex
    dex
    dex
    phx
    lda.w wTradeCoinSpeed,x
    beq TickTradeCoinsAt3E
    clc
    lda.w wTradeCoinFraction,x
    adc.b #$A0
    sta.w wTradeCoinFraction,x
    lda.w wTradeCoinSpeed,x
    adc.b #$00
    sta.w wTradeCoinSpeed,x
    clc
    lda.w wTradeCoinY,x
    adc.w wTradeCoinSpeed,x
    cmp.b #$F0
    bcs TickTradeCoinsAt3B
    cmp.w wTradeCoinEnd,x
    bcc TickTradeCoinsAt3B
    jsr.w LandRightCoin
TickTradeCoinsAt3B:
    sta.w wTradeCoinY,x
TickTradeCoinsAt3E:
    plx
    cpx.b #$80
    bne TickTradeCoinsLoop0D
    ldx.b #$78
TickTradeCoinsLoop45:
    dex
    dex
    dex
    dex
    phx
    lda.w wTradeCoinSpeed,x
    beq TickTradeCoinsAt76
    clc
    lda.w wTradeCoinFraction,x
    adc.b #$A0
    sta.w wTradeCoinFraction,x
    lda.w wTradeCoinSpeed,x
    adc.b #$00
    sta.w wTradeCoinSpeed,x
    clc
    lda.w wTradeCoinY,x
    adc.w wTradeCoinSpeed,x
    cmp.b #$F0
    bcs TickTradeCoinsAt73
    cmp.w wTradeCoinEnd,x
    bcc TickTradeCoinsAt73
    jsr.w LandLeftCoin
TickTradeCoinsAt73:
    sta.w wTradeCoinY,x
TickTradeCoinsAt76:
    plx
    bne TickTradeCoinsLoop45
    lda.b $00
    beq TickTradeCoinsAt8B
    lda.b tradeLargeCoinCount
    bne TickTradeCoinsAt8B
    lda.b #$19
    ldx.b #$79
    ldy.w wTradeCommandY
    jsr.w SendTradeCommand
TickTradeCoinsAt8B:
    rts
TickTradeCoinsEnd:
.ENDS

; Clear velocity. Special coins increment the landed count directly.
; Normal coins add one or five. Try to merge consecutive sprites at equal X.
.BANK 4 SLOT 0
.ORG $513F
.SECTION "LandRightCoin" FORCE
LandRightCoin:
    rep #$30
    stz.w wTradeCoinFraction,x
    lda.w wTradeCoinState,x
    and.w #$00FF
    beq LandRightCoinAt29
    ldy.b tradeSide
    lda.w $0056,y
    inc a
    sta.w $0056,y
    sep #$30
    lda.w wTradeCoinEnd,x
    sta.w wTradeCoinY,x
    lda.w wTradeCoinX,x
    sta.w wTradeCommandY
    inc.b $00
    brl HideLandedCoin
LandRightCoinAt29:
    ldy.w #$0001
    lda.w wTradeCoinTile,x
    and.w #$00FF
    cmp.w #$006E
    bne LandRightCoinAt47
    lda.b tradeLargeCoinCount
    inc a
    cmp.w #$0005
    bcc LandRightCoinAt42
    lda.w #$0000
LandRightCoinAt42:
    sta.b tradeLargeCoinCount
    ldy.w #$0005
LandRightCoinAt47:
    tya
    ldy.b tradeSide
    clc
    adc.w $0056,y
    sta.w $0056,y
    sep #$30
    lda.w wTradeCoinEnd,x
    sta.w wTradeCoinY,x
    lda.w wTradeCoinTile,x
    cmp.b #$6E
    beq StampRightPile
    lda.w wTradeCoinX,x
    sta.w wTradeCommandY
    cmp.w $1904,x
    beq LandRightCoinAt7E
LandRightCoinLoop6B:
    phx
    rep #$30
    jsr.w FindCoinTile
    jsr.w ChooseRightCoinTile
    sep #$30
    plx
    sta.w wTradeCoinTile,x
    lda.w wTradeCoinEnd,x
    rts
LandRightCoinAt7E:
    lda.w $1906,x
    cmp.b #$80
    bcc LandRightCoinLoop6B
    lda.w $A007,x
    bne LandRightCoinLoop6B
    lda.b #$80
    sta.w $1904,x
    lda.w $1905,x
    sta.w wTradeCoinY,x
    lda.w $1906,x
    bit.b #$06
    beq StampRightPile
    dec a
    dec a
    sta.w wTradeCoinTile,x
    phx
    txa
    lsr a
    inc a
    inc a
    tay
    jsr.w TradeSetBit8
    plx
    lda.w wTradeCoinY,x
    rts
LandRightCoinEnd:
.ENDS

; Resolve eight tile words from neighbors. Near the top, move stationary
; sprites and lane heights down eight and scroll the right half one row.
.BANK 4 SLOT 0
.ORG $51EE
.SECTION "StampRightPile" FORCE
StampRightPile:
    phx
    inc.b $00
    rep #$30
    jsr.w FindCoinTile
    jsr.w RightPileTopLeft
    sta.w wTradePile,x
    jsr.w RightPileTopRight
    sta.w wTradePileRight,x
    jsr.w RightPileMiddleLeft
    sta.w wTradePileMid,x
    jsr.w RightPileMiddleRight
    sta.w wTradePileMidRight,x
    jsr.w RightPileLowerWest
    sta.w wTradePileEdge,x
    jsr.w RightPileLowerLeft
    sta.w wTradePileBase,x
    jsr.w RightPileLowerRight
    sta.w wTradePileBaseRight,x
    jsr.w RightPileLowerEast
    sta.w wTradePileEdgeRight,x
    cpx.w #$0080
    bcs ExpandPileTransfer
    sep #$20
    ldx.w #$00F8
StampRightPileLoop42:
    dex
    dex
    dex
    dex
    phx
    lda.w wTradeCoinSpeed,x
    bne StampRightPileAt55
    clc
    lda.w wTradeCoinY,x
    adc.b #$08
    sta.w wTradeCoinY,x
StampRightPileAt55:
    clc
    lda.w wTradeCoinEnd,x
    adc.b #$08
    sta.w wTradeCoinEnd,x
    plx
    cpx.w #$0080
    bne StampRightPileLoop42
    ldx.w #$0018
StampRightPileLoop67:
    dex
    phx
    clc
    lda.w wTradeHeightsTwo,x
    adc.b #$08
    sta.w wTradeHeightsTwo,x
    plx
    bne StampRightPileLoop67
    rep #$30
    ldx.w #$67BF
    ldy.w #$67FF
StampRightPileLoop7D:
    lda.w #$001F
    mvp $7E,$7E
    sec
    tya
    sbc.w #$0020
    tay
    sec
    txa
    sbc.w #$0020
    tax
    cpx.w #$6000
    bcs StampRightPileLoop7D
    lda.w #$6000
    sta.b tradeSource
    lda.w #$6800
    sta.b tradeDestination
    lda.w #$0800
    sta.b tradeLength
    bra QueuePileTransfer
StampRightPileEnd:
.ENDS

; Union this 88-byte span with pending damage in the 6000 shadow.
; Convert to VRAM word coordinates at 6800.
.BANK 4 SLOT 0
.ORG $5293
.SECTION "ExpandPileTransfer" FORCE
ExpandPileTransfer:
    lda.b tradeTransfer
    and.w #$00FF
    bne ExpandPileTransferAt11
    lda.w #$6800
    sta.b tradeSource
    lda.w #$F800
    sta.b tradeLength
ExpandPileTransferAt11:
    sec
    lda.b tradeSource
    sbc.w #$6000
    sta.b $8C
    clc
    lda.b $8C
    adc.b tradeLength
    sta.b $8E
    cpx.b $8C
    bcs ExpandPileTransferAt26
    stx.b $8C
ExpandPileTransferAt26:
    clc
    txa
    adc.w #$0088
    cmp.b $8E
    bcc ExpandPileTransferAt31
    sta.b $8E
ExpandPileTransferAt31:
    clc
    lda.b $8C
    adc.w #$6000
    sta.b tradeSource
    lda.b $8C
    lsr a
    clc
    adc.w #$6800
    sta.b tradeDestination
    sec
    lda.b $8E
    sbc.b $8C
    sta.b tradeLength
ExpandPileTransferEnd:
.ENDS

; Request a paired VRAM write and hide the adjacent coin.
.BANK 4 SLOT 0
.ORG $52DC
.SECTION "QueuePileTransfer" FORCE
QueuePileTransfer:
    sep #$30
    lda.b #$03
    sta.b tradeTransfer
    plx
    phx
    txa
    lsr a
    inc a
    inc a
    tay
    jsr.w TradeSetBit8
    plx
QueuePileTransferEnd:
.ENDS

; Set the high X bit and move this sprite offscreen.
.BANK 4 SLOT 0
.ORG $52ED
.SECTION "HideLandedCoin" FORCE
HideLandedCoin:
    phx
    txa
    lsr a
    tay
    jsr.w TradeSetBit8
    plx
    lda.b #$80
    sta.w wTradeCoinX,x
    lda.w wTradeCoinY,x
    rts
HideLandedCoinEnd:
.ENDS

; X is OAM byte offset. Return tilemap byte offset from sprite X and aligned Y.
.BANK 4 SLOT 0
.ORG $52FE
.SECTION "FindCoinTile" FORCE
FindCoinTile:
    lda.w wTradeCoinX,x
    and.w #$00FF
    lsr a
    lsr a
    lsr a
    sta.b $8C
    lda.w wTradeCoinY,x
    and.w #$00FF
    asl a
    asl a
    ora.b $8C
    asl a
    tax
    rts
FindCoinTileEnd:
.ENDS

; Inspect the E and F neighbors to pick one of four sprite variants.
.BANK 4 SLOT 0
.ORG $5316
.SECTION "ChooseRightCoinTile" FORCE
ChooseRightCoinTile:
    ldy.w #$0000
    lda.w wTradePileRight,x
    and.w #$00F0
    cmp.w #$00E0
    bne ChooseRightCoinTileAt0F
    iny
ChooseRightCoinTileAt0F:
    lda.w wTradePile,x
    and.w #$00F0
    cmp.w #$00F0
    bne ChooseRightCoinTileAt1E
    iny
    iny
    iny
    iny
ChooseRightCoinTileAt1E:
    tya
    asl a
    asl a
    asl a
    adc.w #$0086
    rts
ChooseRightCoinTileEnd:
.ENDS

; Select CC, CD or C9 by old tile range.
.BANK 4 SLOT 0
.ORG $533C
.SECTION "RightPileTopLeft" FORCE
RightPileTopLeft:
    lda.w wTradePile,x
    and.w #$00FF
    cmp.w #$0010
    bcs RightPileTopLeftAt0F
    lda.w #$1ECC
    rts
RightPileTopLeftAt0F:
    cmp.w #$0080
    bcs RightPileTopLeftAt18
    lda.w #$1ECD
    rts
RightPileTopLeftAt18:
    lda.w #$1EC9
    rts
RightPileTopLeftEnd:
.ENDS

; Select DD, DC or D9.
.BANK 4 SLOT 0
.ORG $5358
.SECTION "RightPileTopRight" FORCE
RightPileTopRight:
    lda.w wTradePileRight,x
    and.w #$00FF
    cmp.w #$0010
    bcs RightPileTopRightAt0F
    lda.w #$1EDD
    rts
RightPileTopRightAt0F:
    cmp.w #$0080
    bcs RightPileTopRightAt18
    lda.w #$1EDC
    rts
RightPileTopRightAt18:
    lda.w #$1ED9
    rts
RightPileTopRightEnd:
.ENDS

; Choose E8 or an EA/EC variant using bit 3.
.BANK 4 SLOT 0
.ORG $5374
.SECTION "RightPileMiddleLeft" FORCE
RightPileMiddleLeft:
    lda.w wTradePileMid,x
    and.w #$00FF
    cmp.w #$0080
    bcc RightPileMiddleLeftAt0F
    lda.w #$1EE8
    rts
RightPileMiddleLeftAt0F:
    bit.w #$0008
    bne RightPileMiddleLeftAt18
    lda.w #$1EEA
    rts
RightPileMiddleLeftAt18:
    lda.w #$1EEC
    rts
RightPileMiddleLeftEnd:
.ENDS

; Choose F9 or FA/FB.
.BANK 4 SLOT 0
.ORG $5390
.SECTION "RightPileMiddleRight" FORCE
RightPileMiddleRight:
    lda.w wTradePileMidRight,x
    and.w #$00FF
    cmp.w #$0080
    bcc RightPileMiddleRightAt0F
    lda.w #$1EF9
    rts
RightPileMiddleRightAt0F:
    bit.w #$0008
    bne RightPileMiddleRightAt18
    lda.w #$1EFA
    rts
RightPileMiddleRightAt18:
    lda.w #$1EFB
    rts
RightPileMiddleRightEnd:
.ENDS

; Patch a C tile below an F neighbor or preserve the current word.
.BANK 4 SLOT 0
.ORG $53AC
.SECTION "RightPileLowerWest" FORCE
RightPileLowerWest:
    lda.w wTradePileEdge,x
    and.w #$00FF
    cmp.w #$0080
    bcc RightPileLowerWestAt35
    and.w #$00F0
    cmp.w #$00C0
    bne RightPileLowerWestAt35
    lda.w wTradePileWest,x
    and.w #$00F0
    cmp.w #$00F0
    bne RightPileLowerWestAt22
    lda.w #$1ECE
    rts
RightPileLowerWestAt22:
    lda.w wTradePileEdge,x
    and.w #$00FF
    cmp.w #$00CC
    bne RightPileLowerWestAt31
    lda.w #$1EC8
    rts
RightPileLowerWestAt31:
    lda.w #$1ECB
    rts
RightPileLowerWestAt35:
    lda.w wTradePileEdge,x
    rts
RightPileLowerWestEnd:
.ENDS

; Join D tiles below F. Lower numbered overlap tiles may advance by 1D.
.BANK 4 SLOT 0
.ORG $53E5
.SECTION "RightPileLowerLeft" FORCE
RightPileLowerLeft:
    lda.w wTradePileBase,x
    and.w #$00FF
    cmp.w #$0080
    bcc RightPileLowerLeftAt26
    and.w #$00F0
    cmp.w #$00D0
    bne RightPileLowerLeftAt33
    lda.w wTradePileWest,x
    and.w #$00F0
    cmp.w #$00F0
    bne RightPileLowerLeftAt22
    lda.w #$1EDE
    rts
RightPileLowerLeftAt22:
    lda.w #$1EDA
    rts
RightPileLowerLeftAt26:
    cmp.w #$0050
    bcc RightPileLowerLeftAt33
    clc
    lda.w wTradePileBase,x
    adc.w #$001D
    rts
RightPileLowerLeftAt33:
    lda.w wTradePileBase,x
    rts
RightPileLowerLeftEnd:
.ENDS

; Join C tiles beside E using the right neighbor.
.BANK 4 SLOT 0
.ORG $541C
.SECTION "RightPileLowerRight" FORCE
RightPileLowerRight:
    lda.w wTradePileBaseRight,x
    and.w #$00FF
    cmp.w #$0080
    bcc RightPileLowerRightAt26
    and.w #$00F0
    cmp.w #$00C0
    bne RightPileLowerRightAt33
    lda.w wTradePileEast,x
    and.w #$00F0
    cmp.w #$00E0
    bne RightPileLowerRightAt22
    lda.w #$1ECE
    rts
RightPileLowerRightAt22:
    lda.w #$1ECA
    rts
RightPileLowerRightAt26:
    cmp.w #$0050
    bcc RightPileLowerRightAt33
    clc
    lda.w wTradePileBaseRight,x
    adc.w #$001D
    rts
RightPileLowerRightAt33:
    lda.w wTradePileBaseRight,x
    rts
RightPileLowerRightEnd:
.ENDS

; Patch a D tile beside E or keep the current word.
.BANK 4 SLOT 0
.ORG $5453
.SECTION "RightPileLowerEast" FORCE
RightPileLowerEast:
    lda.w wTradePileEdgeRight,x
    and.w #$00FF
    cmp.w #$0080
    bcc RightPileLowerEastAt35
    and.w #$00F0
    cmp.w #$00D0
    bne RightPileLowerEastAt35
    lda.w wTradePileEast,x
    and.w #$00F0
    cmp.w #$00E0
    bne RightPileLowerEastAt22
    lda.w #$1EDE
    rts
RightPileLowerEastAt22:
    lda.w wTradePileEdgeRight,x
    and.w #$00FF
    cmp.w #$00DD
    bne RightPileLowerEastAt31
    lda.w #$1ED8
    rts
RightPileLowerEastAt31:
    lda.w #$1EDB
    rts
RightPileLowerEastAt35:
    lda.w wTradePileEdgeRight,x
    rts
RightPileLowerEastEnd:
.ENDS

; Mirror the landing logic. This side sets the adjacent X byte before
; testing the special flag. Share the right side upload and hide paths.
.BANK 4 SLOT 0
.ORG $548C
.SECTION "LandLeftCoin" FORCE
LandLeftCoin:
    rep #$30
    stz.w wTradeCoinFraction,x
    lda.w wTradeCoinState,x
    and.w #$00FF
    beq LandLeftCoinAt29
    ldy.b tradeSide
    lda.w $0056,y
    inc a
    sta.w $0056,y
    sep #$30
    lda.w wTradeCoinEnd,x
    sta.w wTradeCoinY,x
    lda.w wTradeCoinX,x
    sta.w wTradeCommandY
    inc.b $00
    brl HideLandedCoin
LandLeftCoinAt29:
    ldy.w #$0001
    lda.w wTradeCoinTile,x
    and.w #$00FF
    cmp.w #$006E
    bne LandLeftCoinAt47
    lda.b tradeLargeCoinCount
    inc a
    cmp.w #$0005
    bcc LandLeftCoinAt42
    lda.w #$0000
LandLeftCoinAt42:
    sta.b tradeLargeCoinCount
    ldy.w #$0005
LandLeftCoinAt47:
    tya
    ldy.b tradeSide
    clc
    adc.w $0056,y
    sta.w $0056,y
    sep #$30
    lda.w wTradeCoinEnd,x
    sta.w wTradeCoinY,x
    lda.w wTradeCoinTile,x
    cmp.b #$6E
    beq StampLeftPile
    lda.w wTradeCoinX,x
    sta.w wTradeCommandY
    cmp.w $1904,x
    beq LandLeftCoinAt7E
LandLeftCoinLoop6B:
    phx
    rep #$30
    jsr.w FindCoinTile
    jsr.w ChooseLeftCoinTile
    sep #$30
    plx
    sta.w wTradeCoinTile,x
    lda.w wTradeCoinEnd,x
    rts
LandLeftCoinAt7E:
    lda.w $1906,x
    cmp.b #$80
    bcc LandLeftCoinLoop6B
    lda.b #$80
    sta.w $1904,x
    lda.w $A007,x
    bne LandLeftCoinLoop6B
    lda.w $1905,x
    sta.w wTradeCoinY,x
    lda.w $1906,x
    bit.b #$06
    beq StampLeftPile
    dec a
    dec a
    sta.w wTradeCoinTile,x
    phx
    txa
    lsr a
    inc a
    inc a
    tay
    jsr.w TradeSetBit8
    plx
    lda.w wTradeCoinY,x
    rts
LandLeftCoinEnd:
.ENDS

; Recompute the horizontally flipped tiles. Scroll only left half-rows
; when a stack reaches the top.
.BANK 4 SLOT 0
.ORG $553B
.SECTION "StampLeftPile" FORCE
StampLeftPile:
    phx
    inc.b $00
    rep #$31
    jsr.w FindCoinTile
    jsr.w LeftPileTopLeft
    sta.w wTradePile,x
    jsr.w LeftPileTopRight
    sta.w wTradePileRight,x
    jsr.w LeftPileMiddleLeft
    sta.w wTradePileMid,x
    jsr.w LeftPileMiddleRight
    sta.w wTradePileMidRight,x
    jsr.w LeftPileLowerWest
    sta.w wTradePileEdge,x
    jsr.w LeftPileLowerLeft
    sta.w wTradePileBase,x
    jsr.w LeftPileLowerRight
    sta.w wTradePileBaseRight,x
    jsr.w LeftPileLowerEast
    sta.w wTradePileEdgeRight,x
    cpx.w #$0080
    bcc StampLeftPileAt40
    brl ExpandPileTransfer
StampLeftPileAt40:
    sep #$20
    ldx.w #$0078
StampLeftPileLoop45:
    dex
    dex
    dex
    dex
    phx
    lda.w wTradeCoinSpeed,x
    bne StampLeftPileAt58
    clc
    lda.w wTradeCoinY,x
    adc.b #$08
    sta.w wTradeCoinY,x
StampLeftPileAt58:
    clc
    lda.w wTradeCoinEnd,x
    adc.b #$08
    sta.w wTradeCoinEnd,x
    plx
    bne StampLeftPileLoop45
    ldx.w #$0018
StampLeftPileLoop67:
    dex
    phx
    clc
    lda.w wTradeHeightsOne,x
    adc.b #$08
    sta.w wTradeHeightsOne,x
    plx
    bne StampLeftPileLoop67
    rep #$30
    ldx.w #$679F
    ldy.w #$67DF
StampLeftPileLoop7D:
    lda.w #$001F
    mvp $7E,$7E
    sec
    tya
    sbc.w #$0020
    tay
    sec
    txa
    sbc.w #$0020
    tax
    cpx.w #$6000
    bcs StampLeftPileLoop7D
    lda.w #$6000
    sta.b tradeSource
    lda.w #$6800
    sta.b tradeDestination
    lda.w #$0800
    sta.b tradeLength
    brl QueuePileTransfer
StampLeftPileEnd:
.ENDS

; Reverse the two neighbor tests.
.BANK 4 SLOT 0
.ORG $55E1
.SECTION "ChooseLeftCoinTile" FORCE
ChooseLeftCoinTile:
    ldy.w #$0000
    lda.w wTradePileRight,x
    and.w #$00F0
    cmp.w #$00F0
    bne ChooseLeftCoinTileAt12
    iny
    iny
    iny
    iny
ChooseLeftCoinTileAt12:
    lda.w wTradePile,x
    and.w #$00F0
    cmp.w #$00E0
    bne ChooseLeftCoinTileAt1E
    iny
ChooseLeftCoinTileAt1E:
    tya
    asl a
    asl a
    asl a
    adc.w #$0086
    rts
ChooseLeftCoinTileEnd:
.ENDS

; Select flipped DD, DC or D9.
.BANK 4 SLOT 0
.ORG $5607
.SECTION "LeftPileTopLeft" FORCE
LeftPileTopLeft:
    lda.w wTradePile,x
    and.w #$00FF
    cmp.w #$0010
    bcs LeftPileTopLeftAt0F
    lda.w #$5EDD
    rts
LeftPileTopLeftAt0F:
    cmp.w #$0080
    bcs LeftPileTopLeftAt18
    lda.w #$5EDC
    rts
LeftPileTopLeftAt18:
    lda.w #$5ED9
    rts
LeftPileTopLeftEnd:
.ENDS

; Select flipped CC, CD or C9.
.BANK 4 SLOT 0
.ORG $5623
.SECTION "LeftPileTopRight" FORCE
LeftPileTopRight:
    lda.w wTradePileRight,x
    and.w #$00FF
    cmp.w #$0010
    bcs LeftPileTopRightAt0F
    lda.w #$5ECC
    rts
LeftPileTopRightAt0F:
    cmp.w #$0080
    bcs LeftPileTopRightAt18
    lda.w #$5ECD
    rts
LeftPileTopRightAt18:
    lda.w #$5EC9
    rts
LeftPileTopRightEnd:
.ENDS

; Choose flipped F9 or FA/FB.
.BANK 4 SLOT 0
.ORG $563F
.SECTION "LeftPileMiddleLeft" FORCE
LeftPileMiddleLeft:
    lda.w wTradePileMid,x
    and.w #$00FF
    cmp.w #$0080
    bcc LeftPileMiddleLeftAt0F
    lda.w #$5EF9
    rts
LeftPileMiddleLeftAt0F:
    bit.w #$0008
    bne LeftPileMiddleLeftAt18
    lda.w #$5EFA
    rts
LeftPileMiddleLeftAt18:
    lda.w #$5EFB
    rts
LeftPileMiddleLeftEnd:
.ENDS

; Choose flipped E8 or EA/EC.
.BANK 4 SLOT 0
.ORG $565B
.SECTION "LeftPileMiddleRight" FORCE
LeftPileMiddleRight:
    lda.w wTradePileMidRight,x
    and.w #$00FF
    cmp.w #$0080
    bcc LeftPileMiddleRightAt0F
    lda.w #$5EE8
    rts
LeftPileMiddleRightAt0F:
    bit.w #$0008
    bne LeftPileMiddleRightAt18
    lda.w #$5EEA
    rts
LeftPileMiddleRightAt18:
    lda.w #$5EEC
    rts
LeftPileMiddleRightEnd:
.ENDS

; Inspect the left E neighbor before joining D.
.BANK 4 SLOT 0
.ORG $5677
.SECTION "LeftPileLowerWest" FORCE
LeftPileLowerWest:
    lda.w wTradePileEdge,x
    and.w #$00FF
    cmp.w #$0080
    bcc LeftPileLowerWestAt35
    and.w #$00F0
    cmp.w #$00D0
    bne LeftPileLowerWestAt35
    lda.w wTradePileWest,x
    and.w #$00F0
    cmp.w #$00E0
    bne LeftPileLowerWestAt22
    lda.w #$5EDE
    rts
LeftPileLowerWestAt22:
    lda.w wTradePileEdge,x
    and.w #$00FF
    cmp.w #$00DD
    bne LeftPileLowerWestAt31
    lda.w #$5ED8
    rts
LeftPileLowerWestAt31:
    lda.w #$5EDB
    rts
LeftPileLowerWestAt35:
    lda.w wTradePileEdge,x
    rts
LeftPileLowerWestEnd:
.ENDS

; Join flipped C tiles or adjust an overlap tile.
.BANK 4 SLOT 0
.ORG $56B0
.SECTION "LeftPileLowerLeft" FORCE
LeftPileLowerLeft:
    lda.w wTradePileBase,x
    and.w #$00FF
    cmp.w #$0080
    bcc LeftPileLowerLeftAt26
    and.w #$00F0
    cmp.w #$00C0
    bne LeftPileLowerLeftAt33
    lda.w wTradePileWest,x
    and.w #$00F0
    cmp.w #$00E0
    bne LeftPileLowerLeftAt22
    lda.w #$5ECE
    rts
LeftPileLowerLeftAt22:
    lda.w #$5ECA
    rts
LeftPileLowerLeftAt26:
    cmp.w #$0050
    bcc LeftPileLowerLeftAt33
    clc
    lda.w wTradePileBase,x
    adc.w #$001D
    rts
LeftPileLowerLeftAt33:
    lda.w wTradePileBase,x
    rts
LeftPileLowerLeftEnd:
.ENDS

; Join flipped D tiles or adjust an overlap tile.
.BANK 4 SLOT 0
.ORG $56E7
.SECTION "LeftPileLowerRight" FORCE
LeftPileLowerRight:
    lda.w wTradePileBaseRight,x
    and.w #$00FF
    cmp.w #$0080
    bcc LeftPileLowerRightAt26
    and.w #$00F0
    cmp.w #$00D0
    bne LeftPileLowerRightAt33
    lda.w wTradePileEast,x
    and.w #$00F0
    cmp.w #$00F0
    bne LeftPileLowerRightAt22
    lda.w #$5EDE
    rts
LeftPileLowerRightAt22:
    lda.w #$5EDA
    rts
LeftPileLowerRightAt26:
    cmp.w #$0050
    bcc LeftPileLowerRightAt33
    clc
    lda.w wTradePileBaseRight,x
    adc.w #$001D
    rts
LeftPileLowerRightAt33:
    lda.w wTradePileBaseRight,x
    rts
LeftPileLowerRightEnd:
.ENDS

; Inspect the right F neighbor before joining C.
.BANK 4 SLOT 0
.ORG $571E
.SECTION "LeftPileLowerEast" FORCE
LeftPileLowerEast:
    lda.w wTradePileEdgeRight,x
    and.w #$00FF
    cmp.w #$0080
    bcc LeftPileLowerEastAt35
    and.w #$00F0
    cmp.w #$00C0
    bne LeftPileLowerEastAt35
    lda.w wTradePileEast,x
    and.w #$00F0
    cmp.w #$00F0
    bne LeftPileLowerEastAt22
    lda.w #$5ECE
    rts
LeftPileLowerEastAt22:
    lda.w wTradePileEdgeRight,x
    and.w #$00FF
    cmp.w #$00CC
    bne LeftPileLowerEastAt31
    lda.w #$5EC8
    rts
LeftPileLowerEastAt31:
    lda.w #$5ECB
    rts
LeftPileLowerEastAt35:
    lda.w wTradePileEdgeRight,x
    rts
LeftPileLowerEastEnd:
.ENDS
