; Optional episode. Event entry/dispatch D=0, DB=7E, index registers 16 bit.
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
.ORG $0000
Select:
    rep #$20
    lda.b $8D
    cmp.w #$0985
    bne MaybeStory
    sep #$20
    lda.w $F4C5
    and.b #$0F
    cmp.b #13
    bcc Normal
    rep #$20
    lda.w #$0D00
    bra Point
Normal:
    rep #$20
    lda.b $8D
    jml $C01B50
MaybeStory:
    cmp.w #$0D00
    bcc Normal
    cmp.w #$0E00
    bcs Normal
Point:
    sta.w $D51B
    and.w #$00FF
    cmp.w #ScriptCount
    bcc InRange
    lda.w #1
InRange:
.IFDEF PageCount
    ; Local IDs are unchanged. Long continuations retain the owning event
    ; in D51B for the existing scene checks. A is a 16-bit record index.
PagedPoint:
    cmp.w #RecordCount
    bcc ValidIndex
    lda.w #1
ValidIndex:
    phx
    phy
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    asl a
    asl a
    tax
    lda.l Directory,x
    sta.b $78
    sep #$20
    lda.l Directory+2,x
    sta.b $7A
    rep #$20
    pla
    and.w #63
    sta.b $7B
    asl a
    asl a
    clc
    adc.b $7B
    tay
    lda.b [$78],y
    pha
    iny
    iny
    sep #$20
    lda.b [$78],y
    pha
    iny
    rep #$20
    lda.b [$78],y
    sta.b $7B
    sep #$20
    pla
    sta.b $7A
    rep #$20
    pla
    sta.b $78
    ply
    plx
    sep #$20
    jml $C01B8A
.ELSE
    phx
    asl a
    asl a
    asl a
    tax
    lda.l Directory,x
    sta.b $78
    lda.l Directory+3,x
    sta.b $7B
    sep #$20
    lda.l Directory+2,x
    sta.b $7A
    plx
    jml $C01B8A
.ENDIF

; Only intercept 4E. Preserve every ordinary dispatch instruction.
; In the private range 4E 00..EF is a two-byte tail call, compatible
; with 2F choice tables. Longer escapes keep Y relative to the selector.
Dispatch:
    lda.w $D51C
    cmp.b #$0D
    bne Pass
    lda.b $7A
    cmp.b #$40
    bcc Pass
    cmp.b #$70
    bcs Pass
    ldy.w #1
    lda.b [$78],y
    cmp.b #$F0
    bcc Jump
.IFDEF PageCount
    cmp.b #$FB
    bne OrdinaryEscape
    iny
    rep #$20
    lda.b [$78],y
    brl PagedPoint
OrdinaryEscape:
.ENDIF
    rep #$20
    inc.b $78
    sep #$20
    cmp.b #$FA
    bne NotMarch
    brl March
NotMarch:
    cmp.b #$FC
    bne NotStore
    brl StorePrize
NotStore:
    cmp.b #$F7
    beq Test
    cmp.b #$FD
    beq Test
    cmp.b #$F8
    beq Set
    cmp.b #$F9
    beq Lead
Pass:
    rep #$20
    inc.b $78
    jml $C02258
Lead:
    rep #$20
    lda.w $F000
    and.w #7
    tay
    sep #$20
    bra ReadJump
Jump:
    ldy.w #0
ReadJump:
    iny
    lda.b [$78],y
    rep #$20
    and.w #$00FF
    ora.w #$0D00
    brl Point
Test:
    ldy.w #1
    rep #$20
    lda.b [$78],y
    tax
    sep #$20
    ldy.w #3
    lda.b [$78]
    cmp.b #$FD
    beq Lower
    lda.w $0000,x
    and.b [$78],y
    iny
    cmp.b [$78],y
    beq ReadJump
    bra Miss
Lower:
    lda.w $0000,x
    and.b [$78],y
    iny
    cmp.b [$78],y
    bcc ReadJump
Miss:
    lda.b #6
    bra Skip
Set:
    ldy.w #1
    rep #$20
    lda.b [$78],y
    tax
    sep #$20
    ldy.w #3
    lda.w $0000,x
    and.b [$78],y
    iny
    ora.b [$78],y
    sta.w $0000,x
    lda.b #5
Skip:
    rep #$20
    and.w #$00ff
    clc
    adc.b $78
    sta.b $78
    sep #$20
    jml $C01B8E

Glyph:
    lda.w $D51C
    cmp.b #$0D
    bne OtherGlyph
    lda.b $7A
    cmp.b #$40
    bcc OtherGlyph
    cmp.b #$70
    bcs OtherGlyph
    rep #$20
    jml $FA5C1C
OtherGlyph:
    lda.b $7A
    cmp.b #$7E
    jml $FA5B14

; World view has DB=7F and D=0300. Suppress the appended entry until
; the last page of Anna's answer has been acknowledged.
Region:
    cpx.w #NewPoint
    bne Existing
    lda.l $7EF505
    and.b #1
    bne Existing
    lda.b #$FF
    rtl
Existing:
    lda.l Regions,x
    rtl
MapCaption:
    cpx.w #90
    beq NewCaption
    jml $790600
NewCaption:
    rep #$20
    lda.w #$8000
    sta.b $D6
    sep #$20
    lda.b #LabelTiles
    sta.b $D9
    lda.b #30-2*LabelTiles
    cmp.b $DE
    bcs KeepX
    sta.b $DE
    sta.b $E4
KeepX:
    lda.b $DE
    cmp.b #2
    bcs KeepY
    lda.b #2
    sta.b $DE
    sta.b $E4
KeepY:
    lda.b $DC
    cmp.b #23
    bcc Done
    lda.b #23
    sta.b $DC
    sta.b $E1
Done:
    rtl
MapTile:
    ldx.b $D6
    cpx.w #$8000
    bcc CaptionStock
    cpx.w #$8000+64*LabelTiles
    bcs CaptionStock
    lda.b $D9
    cmp.b #LabelTiles+1
    bcs CaptionStock
LabelLoop:
    ; Adapt the English 790700 tile service to an independent address.
    rep #$20
    lda.b $DB
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.b $EE
    asl a
    asl a
    tay
    lda.w #16
    pha
Row:
    lda.l LabelData-$8000,x
    sta.w $00BE,y
    lda.l LabelData-$7FE0,x
    sta.w $02DE,y
    inx
    inx
    iny
    iny
    pla
    dec a
    pha
    bne Row
    pla
    txa
    clc
    adc.w #32
    sta.b $D6
    sep #$20
    rtl
CaptionStock:
    jml $790700

; 0E/00 is the world marker. Keep the queued Y for the native retirement.
Arrival:
    lda.w $D6BE,y
    bne Invalid
    lda.w $F505
    and.b #1
    beq Invalid
    ply
    stz.w $D011
    rep #$20
    lda.w #LandingLo
    sta.b $2B
    sep #$20
    lda.b #LandingBank
    sta.b $2D
    jml $C0C155
Invalid:
    jml $C0B1B3

; LocateEncounter is called for scenario 19. Only the six live d40
; maps and the first memory may select these private rows.
Lookup:
    rep #$20
    lda.l $7ED0A7
    cmp.w #$0396
    beq TryGroup
    cmp.w #$0380
    bcc StockGroup
    cmp.w #$0386
    bcs StockGroup
TryGroup:
    lda.w $1306
    and.w #$00FF
    cmp.w #145
    bcc StockGroup
    cmp.w #163
    bcc Group
    cmp.w #176
    bcc StockGroup
    cmp.w #178
    bcs StockGroup
Group:
    and.w #$00ff
    sec
    sbc.w #145
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #Groups
    sta.b $B0
    sep #$20
    lda.b #GroupBank
    sta.b $B2
    rtl
StockGroup:
    lda.w $1306
    and.w #$00FF
    asl a
    tax
    lda.l $FE7F5B,x
    sta.b $B0
    sep #$20
    lda.b #$FE
    sta.b $B2
    rtl

; The native group phase reinstalls the FE bank after party initialization.
; Distinguish our bank-local offsets from all 256 FE offsets (>=815B).
GroupData:
    lda.b #$FE
    cpx.w #Groups
    bcc ApplyBank
    cpx.w #Groups+1056
    bcs ApplyBank
    lda.b #GroupBank
ApplyBank:
    sta.b $B2
    rtl
Profile:
    phy
    lda.b #$FE
    sta.b $AC
    lda.w $1314
    cmp.b #$19
    bne ProfileDone
    ldy.w $1436
    cpy.w #Groups+998
    beq FirstBoss
    cpy.w #Groups+1030
    bne ProfileDone
    ldy.w #Bosses+25
    bra WriteBoss
FirstBoss:
    ldy.w #Bosses
WriteBoss:
    sty.b $AA
    lda.b #BossBank
    sta.b $AC
ProfileDone:
    ply
    rtl

; The map reader has already filled the actor template. Omit defeated
; one-time actors before allocating the live field slot.
Spawn:
    rep #$20
    lda.w $D0A7
    cmp.w #$0380
    beq Guardian
    cmp.w #$0385
    bne NativeActor
    lda.w $B914
    cmp.w #MemoryCode
    bne NativeActor
    sep #$20
    lda.w $F505
    and.b #$10
    bne Absent
    bra DefaultActor
Guardian:
    sep #$20
    lda.w $F505
    and.b #$02
    bne Absent
    bra DefaultActor
NativeActor:
    sep #$20
DefaultActor:
    lda.b $8E
    bne Install
    jml $C04A7D
Install:
    jml $C04A9C
Absent:
    jml $C04A78

StorePrize:
    lda.w $F460
    cmp.b #9
    bcs Filled
    inc.w $F460
    lda.b #3
    brl Skip
Filled:
    lda.b #1
    brl Skip

; Interpolate the two parties toward x=16/14/12 and x=24.
; 2 pixels per frame pair. Their walk phases stop at the marks.
March:
    ldy.w #1
    lda.b [$78],y
    rep #$20
    and.w #$00FF
    pha
    asl a
    clc
    adc.w #32
    sta.w $D9EA
    sec
    sbc.w #16
    sta.w $DA2A
    sec
    sbc.w #16
    sta.w $DA6A
    pla
    pha
    asl a
    eor.w #$FFFF
    sec
    adc.w #288
    sta.w $DAAA
    sta.w $DAEA
    sta.w $DB2A
    pla
    sep #$20
    lsr a
    lsr a
    and.b #3
    sta.w $D9E4
    sta.w $DA24
    sta.w $DA64
    sta.w $DAA4
    sta.w $DAE4
    sta.w $DB24
    lda.b #2
    brl Skip

; Show the six participants at their initial marks even during the
; native entrance fade. Keep the player and the late arrival hidden.
Stage:
    php
    rep #$20
    pha
    lda.w $D0A7
    cmp.w #$0396
    bne NextField
    lda.w $D51B
    cmp.w #EnterCode
    bne NextField
    lda.w #32
    sta.w $D9EA
    lda.w #16
    sta.w $DA2A
    stz.w $DA6A
    lda.w #288
    sta.w $DAAA
    sta.w $DAEA
    sta.w $DB2A
    sep #$20
    stz.w $D99A
    stz.w $DB5A
    rep #$20
NextField:
    pla
    plp
    jml $FF2C00

; Save and Continue use the same 10 cell, 1bpp English location.
Place:
    phx
    ldx.b $38
    cpx.w #188
    beq Draw
    plx
    jml $E26000
Draw:
    phy
    ldy.b $0A
    ldx.w #0
DrawTile:
    lda.l PlaceArt,x
    sta.w $2B28,y
    iny
    iny
    inx
    cpx.w #320
    bcc DrawTile
    rep #$20
    sty.b $06
    stz.b $12
    sep #$20
    ply
    plx
    sec
    rtl
