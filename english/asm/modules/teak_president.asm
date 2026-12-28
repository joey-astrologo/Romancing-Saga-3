; C4:C2C9 enters with AXY16 and DB 7E. Build the first business question
; in the original 1bpp buffer, with a variable live name. Scratch $BF,
; $D0 and $D2 are overwritten by the three choices before returning.
.MEMORYMAP
    DEFAULTSLOT 0
    SLOTSIZE $10000
    SLOT 0 $0000
.ENDME
.ROMBANKMAP
    BANKSTOTAL 1
    BANKSIZE $10000
    BANKS 1
.ENDRO
.BANK 0 SLOT 0
.IFDEF COMPANY
.IFDEF BID
.IFDEF HERO
.ORG $2a00
.ELSE
.ORG $bd00
    lda.w $fa94
    and.w #15
    cmp.w #14
    bcc ValidSetting
    lda.w #$f300
    ldx.w #$087e
    jml $c47b48
ValidSetting:
.ENDIF
    lda.b $bf
    pha
    bra Question
.ELSE
.ORG $b900
    ; Title fallback. Preserve all other company suffixes for now.
    lda.w $fa94
    and.w #15
.IFDEF SUFFIX
    cmp.w #14
    bcc Title
.ELSE
    cmp.w #2
    beq Title
.ENDIF
    lda.w #$f300
    ldx.w #$087e
    jml $c47d96
Title:
    lda.b $c3
    bne Paint
    lda.w #108
    sta.b $bf
    jml $c47da6
Paint:
    lda.b $bf
    pha
    bra Question
.ORG $b940
    lda.w $fa94
    and.w #15
.IFDEF SUFFIX
    cmp.w #14
    bcc Paint
.ELSE
    cmp.w #2
    beq Paint
.ENDIF
    lda.w #$f300
    ldx.w #$087e
    jml $c4c3cb
.ENDIF
.ELSE
.IFDEF PARTNERS
.ORG $8fc0
.ELSE
.ORG $ab00
.ENDIF
.ENDIF
Question:
    ldx.w #0
DefaultName:
    lda.w $f300
    cmp.l $fd1480,x
    bne Next
    lda.w $f302
    cmp.l $fd1482,x
    bne Next
    lda.w $f304
    cmp.l $fd1484,x
    bne Next
    lda.w $f306
    cmp.l $fd1486,x
    beq Matched
Next:
    txa
    clc
    adc.w #8
    tax
    cpx.w #64
    bcc DefaultName
Matched:
    stx.b $d2
    sep #$20
    lda.b #0
    pha
.IFDEF SUFFIX
.IFNDEF HERO
    rep #$20
    lda.w $fa94
    and.w #15
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
PushSuffix:
    lda.l $6cbc00,x
    beq FinishedSuffix
    pha
    inx
    bra PushSuffix
FinishedSuffix:
.ENDIF
.ELSE
.IFDEF COMPANY
    ldx.w #7
.ELSE
.IFDEF PARTNERS
    ldx.w #22
.ELSE
    ldx.w #27
.ENDIF
.ENDIF
Suffix:
.IFDEF COMPANY
    lda.l $6cb660,x
.ELSE
.IFDEF PARTNERS
    lda.l $6c8c30,x
.ELSE
    lda.l $6cb640,x
.ENDIF
.ENDIF
    pha
    dex
    bpl Suffix
.ENDIF
    rep #$20
    lda.b $d2
    clc
    adc.w #7
    tax
    ldy.w #0
    sep #$20
Name:
    cpx.w #64
    bcc Stock
    lda.w $f2c0,x
    bra Letter
Stock:
    lda.l $c529a0,x
Letter:
    cpy.w #0
    bne PushName
    cmp.b #$50
    beq More
PushName:
    pha
    iny
More:
    dex
    bmi EndName
    cpx.b $d2
    bcs Name
EndName:
.IFNDEF COMPANY
    ldx.w #9
Prefix:
    lda.l $6cb620,x
    pha
    dex
    bpl Prefix
.ENDIF
    rep #$20
    stz.b $d0
    stz.b $d2
    tsc
    tax
    lda.w #1
    sta.b $bf
Measure:
    inx
    lda.w $0000,x
    and.w #255
    beq Budget
    cmp.w #$50
    bne MeasureGlyph
    inc.b $d0
MeasureGlyph:
    phx
    tax
    lda.l $6cb500,x
    and.w #255
    clc
    adc.b $bf
    sta.b $bf
    plx
    bra Measure
Budget:
    ; Reserve both outer columns. Tighten only interword spaces, using
    ; the same adjustment on all spaces, including inside a custom name.
    lda.b $bf
    cmp.w #257
    bcc Center
    sec
    sbc.b $d0
    sta.b $bf
    inc.b $d2
    bra Budget
Center:
.IFDEF COMPANY
.IFDEF BID
    lda.b $c3
    bne AtPen
    ; Native centering pass. Discard text up to the terminator, then
    ; advance by the actual combined width of the name and suffix.
    txs
    pla
    clc
    adc.b $bf
    sta.b $bf
    jml $c47b58
AtPen:
    ; Allow the extra paint time of long native titles in the full
    ; draw pass. The measurement and outline passes need no padding.
    lda.b $c3
    cmp.w #$42
    bne PlaceBid
    lda.b $bf
    sec
    sbc.w #84
    bcc PlaceBid
    beq PlaceBid
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    phx
    tax
BidPace:
    dex
    bne BidPace
    plx
PlaceBid:
    lda.w $0001,x
    sta.b $bf
.ELSE
    ; Saved pen lies beyond the zero terminator addressed by X.
    lda.w $0001,x
    cmp.w #$0c00
    bne CenterTitle
    lda.w #$0c01
    bra SetPen
CenterTitle:
    lda.b $bf
    lsr a
    sta.b $bf
    lda.w #81
    sec
    sbc.b $bf
.IFDEF SUFFIX
    ; Leave tile 0 blank. The board also maps this tile across the background.
    cmp.w #17
    bcs SetPen
    lda.w #17
.ENDIF
SetPen:
    sta.b $bf
.ENDIF
.ELSE
    lsr a
    sta.b $bf
    lda.w #129
    sec
    sbc.b $bf
    sta.b $bf
.ENDIF
Draw:
    sep #$20
    pla
    bne Live
    rep #$20
.IFDEF COMPANY
    pla
.IFDEF BID
    jml $c47b58
.ELSE
    clc
    adc.w #108
    sta.b $bf
    ldx.w #10300
    cmp.w #$0c00
    bcc WaitTitle
    ldx.w #8500
WaitTitle:
    dex
    bne WaitTitle
    jml $c4c3db
.ENDIF
.ELSE
    ldx.w #8750
Delay:
    dex
    bne Delay
.IFDEF PARTNERS
    lda.w #26
    ldx.w #29
    jml $c4c2bb
.ELSE
    jml $c4c2d8
.ENDIF
.ENDIF
Live:
    rep #$20
    and.w #255
    tax
    lda.l $6cb500,x
    and.w #255
    cpx.w #$50
    bne AdvanceReady
    sec
    sbc.b $d2
AdvanceReady:
    pha
    lda.l $6caf00,x
    and.w #255
    asl a
    asl a
    asl a
    asl a
    tax
    lda.b $bf
    and.w #7
    sta.b $d0
    lda.b $bf
    and.w #$ff80
    asl a
    pha
    lda.b $bf
    and.w #$78
    ora 1,s
    tay
    pla
Row:
    sep #$20
    lda.l $6cb100,x
    beq Skip
    xba
    lda.b #0
    rep #$20
    phx
    ldx.b $d0
    beq Shifted
Shift:
    lsr a
    dex
    bne Shift
Shifted:
    plx
    sep #$20
    pha
    xba
.IFDEF COMPANY
    ora.w $2000,y
.ELSE
    ora.w $2400,y
.ENDIF
.IFDEF COMPANY
    sta.w $2000,y
.ELSE
    sta.w $2400,y
.ENDIF
    tya
    and.b #$78
    cmp.b #$78
    beq Edge
    pla
.IFDEF COMPANY
    ora.w $2008,y
.ELSE
    ora.w $2408,y
.ENDIF
.IFDEF COMPANY
    sta.w $2008,y
.ELSE
    sta.w $2408,y
.ENDIF
    bra Skip
Edge:
    pla
.IFDEF COMPANY
    ora.w $2088,y
.ELSE
    ora.w $2488,y
.ENDIF
.IFDEF COMPANY
    sta.w $2088,y
.ELSE
    sta.w $2488,y
.ENDIF
Skip:
    rep #$20
    iny
    inx
    txa
    and.w #7
    bne Row
    txa
    and.w #8
    beq Advance
    tya
    clc
    adc.w #120
    tay
    bra Row
Advance:
    pla
    clc
    adc.b $bf
    sta.b $bf
    brl Draw
