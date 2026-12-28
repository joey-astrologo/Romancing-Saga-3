; Proportional Latin compositor for the room and opening pilots, Japanese Rev 1.
; Entry via JML from FF:1FF7, after the game has fetched a block marker.
; A is 8-bit, X/Y 16-bit. DBR points to WRAM. All branches are local.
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
 .IFDEF NameStart
 .IFDEF Combined
.ORG Combined
 .ELSE
.ORG $5880
 .ENDIF
    ; The game has already expanded 4A 02. Only replace the display of
    ; the complete default name under this particular saved script cursor.
    lda.b $7a
    cmp.b #$7e
    bne Main
    lda.b $77
 .IFDEF TomResume
    ; Unlike Sarah's opening, the tavern uses the first return slot.
    cmp.b #1
    bne CheckSarah
    lda.w $d51f
    cmp.b #$fc
    bne Main
    rep #$20
    lda.w $d51b
    cmp.w #$084a
    bne Other
 .IFDEF KitchenResume
    ; Sarah's tavern call uses slot one. Reuse the opening's exact-name
    ; and length checks and its two precomposed Bold tiles.
    lda.w $d51d
    cmp.w #KitchenResume
    beq SarahBuffer
 .ENDIF
    jmp ExchangeName
CheckSarah:
 .ENDIF
    cmp.b #2
    bne Main
    lda.w $d524
    cmp.b #$fc
    bne Main
    rep #$20
    lda.w $d51b
    cmp.w #$0846
    bne Other
    lda.w $d522
    cmp.w #NameResume
    bne Other
SarahBuffer:
    lda.b $7b
    cmp.w #$d56f
    bne Other
    lda.w $d56d
    cmp.w #$a88c
    bne Other
    lda.b $78
    cmp.w #$d56e
    beq FirstHalf
    cmp.w #$d56f
    bne Other
    ldx.w #64
    bra CopyName
FirstHalf:
    ldx.w #0
CopyName:
    ldy.w #0
NameRow:
    lda.l $fa5a00,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne NameRow
    jmp Done
Other:
    sep #$20
Main:
 .ELSE
.ORG $58E0
 .ENDIF
.IFNDEF Widths
    .DEFINE Widths $FA59E0
.ENDIF
.IFNDEF Letters
.IFDEF StormStart
    .DEFINE Letters $FCE400
.ELSE
    .DEFINE Letters $FA5A00
.ENDIF
.ENDIF

    lda.b $7a
 .IFDEF SpanTable
    ; A nested return restores $78-$7C but leaves $D51B at the callee.
    ; Only accept markers from the relocated script, never RAM names.
    cmp.b #$fc
    bne Stock
    rep #$20
    lda.b $7b
    cmp.w #SpanLimit
    bne Stock
    lda.b $8d
    cmp.w #16
    bcs Stock
    ; Table entries are half-open intervals of post-fetch cursors.
    phx
    ldx.w #LastSpan
    lda.b $78
FindSpan:
    cmp.l SpanTable,x
    bcs FoundStart
    dex
    dex
    dex
    dex
    bpl FindSpan
    plx
    bra Stock
FoundStart:
    cmp.l SpanTable+2,x
    plx
    bcc Latin
 .ELSE
 .IFDEF Combined
    cmp.b #$fa
    bne OpeningBank
    rep #$20
    lda.w $d51b
 .IFDEF Ride
    cmp.w #$0849
    beq Latin
 .ENDIF
    cmp.w #$0401
    beq Latin
    bra Stock
OpeningBank:
 .ENDIF
 .IFDEF OpeningStart
    cmp.b #$fc
    bne Stock
    rep #$20
    lda.w $d51b
 .IFDEF BatchEvent
    cmp.w #BatchEvent
 .ELSE
    cmp.w #$0846
 .ENDIF
 .IFDEF ArrivalStart
    beq OpeningText
    cmp.w #$084a
    bne Stock
    ; Only the translated part of the tavern uses Latin markers.
    lda.b $78
    cmp.w #ArrivalStart+1
    bcc Stock
    cmp.w #ArrivalEnd+1
 .IFDEF TomResume
    bcs Stock
    jmp ExchangeText
 .ELSE
    bcc Latin
 .ENDIF
    bra Stock
OpeningText:
 .ELSE
    bne Stock
 .ENDIF
    ; The script cursor is one byte past the marker. Later text is Japanese.
    lda.b $78
    cmp.w #OpeningStart+1
    bcc Stock
    cmp.w #OpeningPause+1
    bcc Latin
 .IFDEF StormStart
    cmp.w #StormStart+1
    bcc Stock
    cmp.w #StormPause+1
    bcc Latin
 .IFDEF SarahStart
    cmp.w #SarahStart+1
    bcc Stock
    cmp.w #SarahPause+1
    bcc Latin
    cmp.w #ThomasStart+1
    bcc Stock
    cmp.w #ThomasPause+1
    bcc Latin
 .ENDIF
 .IFDEF NameStart
    cmp.w #NameStart+1
    bcc Stock
    cmp.w #NamePause+1
    bcc Latin
 .IFDEF LaughterStart
    cmp.w #LaughterStart+1
    bcc Stock
    cmp.w #LaughterPause+1
    bcc Latin
    cmp.w #RainStart+1
    bcc Stock
    cmp.w #RainPause+1
    bcc Latin
 .ENDIF
 .ENDIF
 .ENDIF
 .ELSE
    cmp.b #$fa
    bne Stock
    rep #$20
    lda.w $d51b
    cmp.w #$0401
    beq Latin
 .ENDIF
 .ENDIF
Stock:
    rep #$20
    stz.w $d33f
    jml $ff1ffc

Latin:
    ; $8D = marker minus $50. Start just off the left edge for split letters.
    lda.w #0
    sec
    sbc.b $8d
    sta.b $93
    ldx.w #62
Clear:
    stz.w $d33f,x
    dex
    dex
    bpl Clear
Next:
    lda.b [$78]
    and.w #$00ff
    cmp.w #$0080
    bcc Done
    inc.b $78
    and.w #$007f
    tax
    lda.l Widths,x
    and.w #$00ff
    sta.b $96
    txa
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Row:
    lda.l Letters,x
    sta.b $8d
    lda.l Letters+2,x
    phx
    ldx.b $93
    bmi Left
    beq Placed
Right:
    lsr a
    lsr.b $8d
    dex
    bne Right
    bra Placed
Left:
    asl a
    asl.b $8d
    inx
    bne Left
Placed:
    plx
    ; Upper byte of each source word goes to the left tile.
    sta.b $90
    sep #$20
    lda.b $8e
    ora.w $d33f,y
    sta.w $d33f,y
    lda.b $91
    ora.w $d340,y
    sta.w $d340,y
    lda.b $8d
    ora.w $d35f,y
    sta.w $d35f,y
    lda.b $90
    ora.w $d360,y
    sta.w $d360,y
    rep #$20
    inx
    inx
    inx
    inx
    iny
    iny
    cpy.w #32
    bne Row
    lda.b $93
    clc
    adc.b $96
    sta.b $93
    bra Next
Done:
    ; The first block of a line already has a tile pair. Roll forward
    ; before subsequent aligned draws, just as the shifted paths do.
    ldy.w $d5a5
    lda.w $d5c2,y
    and.w #$00ff
    beq Aligned
    lda.b $a5
    sta.b $a2
    sep #$20
    jsl $ff1f78
Aligned:
    ; Use the stock aligned block path for transfer and option lists.
    sep #$20
    lda.b #0
    sta.w $d5b1,y
    jml $ff2066

.IFDEF TomResume
; A stock 4A expansion in 84A. Match the complete name, including length,
; before substituting the precomposed name and its punctuation.
ExchangeName:
    lda.w $d51d
 .IFDEF ShipEllenResume
    cmp.w #YarmouthResume
    bcc NotPlace
    jmp ShipPlace
NotPlace:
 .ENDIF
    cmp.w #TomResume
    bne CheckEllen
    lda.b $7b
    cmp.w #$d571
    bne Native
    lda.w $d56d
    cmp.w #$e595
    bne Native
    lda.w $d56f
    cmp.w #$8ea0
    bne Native
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #4
    bcs Native
    bra NameOffset
CheckEllen:
 .IFDEF ShipEllenResume
    cmp.w #ShipEllenResume
    beq EllenBytes
 .ENDIF
    cmp.w #EllenResume
    bne Native
EllenBytes:
    lda.b $7b
    cmp.w #$d570
    bne Native
    lda.w $d56d
    cmp.w #$ab85
    bne Native
    lda.w $d56e
    cmp.w #$aeab
    bne Native
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #3
    bcs Native
    clc
 .IFDEF ShipEllenResume
    ldx.w $d51d
    cpx.w #ShipEllenResume
    beq ShipIndex
 .ENDIF
    adc.w #4
NameOffset:
 .IFDEF ShipEllenResume
    clc
    adc.w #11
ShipIndex:
 .ENDIF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
ExchangeRow:
 .IFDEF ShipEllenResume
 .IFDEF LoanneResume
    lda.l $edc800,x
 .ELSE
    lda.l $fce8c0,x
 .ENDIF
 .ELSE
    lda.l $fceb80,x
 .ENDIF
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne ExchangeRow
    jmp Done
Native:
    jmp Stock

 .IFDEF ShipEllenResume
; Both 3B commands use the same RAM buffer as 4A. Require the full
; original spelling and the corresponding return before using its tiles.
ShipPlace:
 .IFDEF LoanneResume
    ; Eight bytes per four-character substitution: resume cursor, native
    ; bytes, and starting block. Only match the complete saved buffer.
    ldx.w #24
FindPlace:
    cmp.l $edc7e0,x
    beq MatchPlace
    dex
    dex
    dex
    dex
    dex
    dex
    dex
    dex
    bpl FindPlace
    bra Native
MatchPlace:
    ldy.b $7b
    cpy.w #$d571
    bne Native
    lda.w $d56d
    cmp.l $edc7e2,x
    bne Native
    lda.w $d56f
    cmp.l $edc7e4,x
    bne Native
    lda.l $edc7e6,x
    tax
 .ELSE
    ldx.b $7b
    cpx.w #$d571
    bne Native
    cmp.w #YarmouthResume
    bne CheckMyules
    lda.w $d56d
    cmp.w #$e5a5
    bne Native
    lda.w $d56f
    cmp.w #$8ea0
    bne Native
    ldx.w #3
    bra PlaceIndex
CheckMyules:
    cmp.w #MyulesResume
    bne Native
    lda.w $d56d
    cmp.w #$b5a1
    bne Native
    lda.w $d56f
    cmp.w #$8eaa
    bne Native
    ldx.w #7
 .ENDIF
PlaceIndex:
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #4
    bcs Native
    sta.b $93
    txa
    clc
    adc.b $93
    jmp ShipIndex
 .ENDIF

; Default names already include their punctuation. For a player-entered
; name, print it in the next block, even if the default is a prefix.
ExchangeText:
 .IFDEF JulianResume
    cmp.w #JulianResume+1
    bne TryTom
    lda.w $f000
    and.w #$00ff
    bne SkipPunct
    lda.w $f300
    cmp.w #$a9a6
    bne DrawLatin
    lda.w $f302
    cmp.w #$ae82
    bne DrawLatin
    lda.w $f304
    bra NameEnd
TryTom:
 .ENDIF
    cmp.w #TomResume+1
    bne EllenPunct
    lda.w $f300
    cmp.w #$e595
    bne DrawLatin
    lda.w $f302
    cmp.w #$8ea0
    bne DrawLatin
    lda.w $f304
    bra NameEnd
EllenPunct:
 .IFDEF ShipEllenResume
    cmp.w #ShipEllenResume+1
    beq EllenPlayer
 .ENDIF
    cmp.w #EllenResume+1
    bne DrawLatin
EllenPlayer:
    lda.w $f000
    and.w #$00ff
    cmp.w #1
    bne SkipPunct
    lda.w $f300
    cmp.w #$ab85
    bne DrawLatin
    lda.w $f301
    cmp.w #$aeab
    bne DrawLatin
    lda.w $f303
NameEnd:
    and.w #$00ff
    beq SkipPunct
    cmp.w #$0050
    bne DrawLatin
SkipPunct:
    inc.b $78
DrawLatin:
    jmp Latin
.ENDIF
