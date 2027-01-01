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
.IFDEF QuestPolish
    ; Only filter a talk directed at the sleeping graphic. Charl and the
    ; other room variants use this same dispatcher. Slots can move.
    cmp.w #$055D
    bne CheckAnna
    lda.w $D0A7
    cmp.w #769
    bne Normal
    lda.w $F4C5
    and.w #$000F
    cmp.w #9
    bcc Normal
    cmp.w #11
    bcs Normal
    lda.w $D519
    and.w #$00FF
    cmp.w #32
    bcs Normal
    xba
    lsr a
    lsr a
    phx
    tax
    lda.w $D9D4,x
    plx
    and.w #$00FF
    cmp.w #158
    bne Normal
    lda.w #QuietCode
    bra Point
CheckAnna:
.ENDIF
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
.IFDEF ChapterFour
    bne NativeDispatch
    lda.b $7A
    cmp.b #$40
    bcc NativeDispatch
    cmp.b #$70
    bcc PrivateDispatch
NativeDispatch:
    brl Pass
PrivateDispatch:
.ELSE
    bne Pass
    lda.b $7A
    cmp.b #$40
    bcc Pass
    cmp.b #$70
    bcs Pass
.ENDIF
    ldy.w #1
    lda.b [$78],y
    cmp.b #$F0
.IFDEF ChapterFour
    bcs TryEscape
    brl Jump
TryEscape:
.ELSE
    bcc Jump
.ENDIF
.IFDEF PageCount
    cmp.b #$FB
    bne OrdinaryEscape
    iny
    rep #$20
    lda.b [$78],y
    brl PagedPoint
OrdinaryEscape:
.IFDEF ChapterFour
    cmp.b #$F0
    bne NotFarLead
    rep #$20
    lda.w $F000
    and.w #7
    inc a
    asl a
    tay
    lda.b [$78],y
    brl PagedPoint
NotFarLead:
.IFDEF Summit
    cmp.b #$FF
    bne NotCompanion
    brl Companion
NotCompanion:
.ENDIF
.ENDIF
.ENDIF
    rep #$20
    inc.b $78
    sep #$20
.IFDEF ChapterThree
    cmp.b #$F1
    bne NotExpert
    brl Deposit
NotExpert:
    cmp.b #$F2
    bne NotDream
    brl Dream
NotDream:
    cmp.b #$F3
    bne NotBoy
    brl BoyCheck
NotBoy:
    cmp.b #$F4
    bne NotStageAction
    brl StageAction
NotStageAction:
.ENDIF
    cmp.b #$FA
    bne NotMarch
    brl March
NotMarch:
.IFDEF ChapterTwo
    cmp.b #$FE
    bne NotStride
    brl Stride
NotStride:
    cmp.b #$F6
    bne NotRing
    brl StoreRing
NotRing:
    cmp.b #$F5
    bne NotRoster
    brl Roster
NotRoster:
.ENDIF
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

; LocateEncounter is called for scenario 19. Only the connected floors,
; hub and linked memory scenes may select these private rows.
Lookup:
    rep #$20
    lda.l $7ED0A7
    cmp.w #$0396
    beq TryGroup
    cmp.w #$0380
.IFDEF Summit
    bcs InMaze
    brl StockGroup
InMaze:
.ELSE
    bcc StockGroup
.ENDIF
.IFDEF ChapterTwo
    cmp.w #$0397
    beq TryGroup
.IFDEF ChapterThree
    cmp.w #$0398
    beq TryGroup
    cmp.w #$0399
    beq TryGroup
.IFDEF ChapterFour
    cmp.w #922
    beq TryGroup
    cmp.w #917
.IFDEF Summit
    bne OutsideSummit
    lda.w $1306
    and.w #255
    cmp.w #181
    beq Group
    bra StockGroup
OutsideSummit:
.ENDIF
.ELSE
    cmp.w #$0390
.ENDIF
.ELSE
    cmp.w #$038B
.ENDIF
.ELSE
    cmp.w #$0386
.ENDIF
    bcs StockGroup
TryGroup:
    lda.w $1306
    and.w #$00FF
.IFDEF ChapterFour
    cmp.w #96
    bcc StockGroup
    cmp.w #109
    bcs OriginalIDs
    clc
    adc.w #103
    bra Group
OriginalIDs:
.ENDIF
    cmp.w #145
    bcc StockGroup
.IFDEF ChapterTwo
.IFDEF ChapterThree
.IFDEF ChapterFour
    cmp.w #181
.ELSE
    cmp.w #180
.ENDIF
    bcc Group
    cmp.w #183
    bcc StockGroup
    cmp.w #199
    bcc Group
    cmp.w #220
    bcc StockGroup
    cmp.w #224
    bcc Group
    cmp.w #245
    bcc StockGroup
.IFDEF ChapterFour
    cmp.w #254
    beq StockGroup
    bra Group
.ELSE
    cmp.w #250
.ENDIF
.ELSE
    cmp.w #179
    bcc Group
    cmp.w #183
    bcc StockGroup
    cmp.w #188
.ENDIF
.ELSE
    cmp.w #163
    bcc Group
    cmp.w #176
    bcc StockGroup
    cmp.w #178
.ENDIF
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
.IFDEF ChapterTwo
.IFDEF ChapterThree
.IFDEF ChapterFour
    cpx.w #Groups+3552
.ELSE
    cpx.w #Groups+3360
.ENDIF
.ELSE
    cpx.w #Groups+1376
.ENDIF
.ELSE
    cpx.w #Groups+1056
.ENDIF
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
.IFDEF Summit
    cpy.w #Groups+1158
    bne NotYama
    ldy.w #Bosses+125
    bra WriteBoss
NotYama:
.ENDIF
.IFDEF ChapterTwo
.IFDEF ChapterThree
.IFDEF ChapterFour
    cpy.w #Groups+1126
    bne NotZahhak
    ldy.w #Bosses+100
    bra WriteBoss
NotZahhak:
.ENDIF
    cpy.w #Groups+1094
    bne NotWanderlust
    ldy.w #Bosses+75
    bra WriteBoss
NotWanderlust:
.ENDIF
    cpy.w #Groups+1062
    bne NotMeal
    ldy.w #Bosses+50
    bra WriteBoss
NotMeal:
.ENDIF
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
.IFDEF Summit
    ; Preserve the cast slot numbers, but remove the boss from the
    ; collision map before the engine claims his cell.
    rep #$20
    lda.w $D0A7
    cmp.w #917
    bne SpawnNormal
    lda.w $F4F3
    and.w #$0030
    beq SpawnNormal
    lda.w #$0101
    sta.w $B910
SpawnNormal:
.ENDIF
    rep #$20
    lda.w $D0A7
    cmp.w #$0380
    beq Guardian
.IFDEF ChapterTwo
.IFDEF ChapterThree
.IFDEF ChapterFour
    cmp.w #916
    bne NotFourth
    lda.w $B914
    cmp.w #ForestCode
    bne NativeActor
    sep #$20
    lda.w $F501
    and.b #4
    bne Absent
    bra DefaultActor
NotFourth:
.ENDIF
    cmp.w #911
    bne NotChild
    lda.w $B914
    cmp.w #ChildCode
    bne NativeActor
    sep #$20
    lda.w $F4FD
    and.b #64
    bne Absent
    bra DefaultActor
NotChild:
.ENDIF
    cmp.w #$038A
    bne NotFamily
    lda.w $B914
    cmp.w #FamilyCode
    bne NativeActor
    sep #$20
    lda.w $F506
    bmi Absent
    bra DefaultActor
NotFamily:
.ENDIF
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
; ChapterTwo halves the stride and doubles the number of steps.
; Both versions stop the walking poses at the same marks.
March:
.IFDEF ChapterTwo
    lda.b #0
MarchTick:
    pha
.ELSE
    ldy.w #1
    lda.b [$78],y
.ENDIF
    rep #$20
    and.w #$00FF
    pha
.IFNDEF ChapterTwo
    asl a
.ENDIF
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
.IFNDEF ChapterTwo
    asl a
.ENDIF
    eor.w #$FFFF
    sec
    adc.w #288
    sta.w $DAAA
    sta.w $DAEA
    sta.w $DB2A
    pla
    sep #$20
.IFDEF ChapterTwo
    lsr a
.ENDIF
    lsr a
    lsr a
    and.b #3
.IFDEF Patrols
    cmp.w $D9E4
    beq MarchDone
    pha
    lda.b #$80
    tsb.w $D9E7
    tsb.w $DA27
    tsb.w $DA67
    tsb.w $DAA7
    tsb.w $DAE7
    tsb.w $DB27
    pla
.ENDIF
    sta.w $D9E4
    sta.w $DA24
    sta.w $DA64
    sta.w $DAA4
    sta.w $DAE4
    sta.w $DB24
MarchDone:
.IFDEF ChapterTwo
    pla
    cmp.b #96
    beq MarchEnd
    pha
    jsl $C006E7
    jsl $C006E7
    jsl $C006E7
    pla
    inc a
    brl MarchTick
MarchEnd:
.ENDIF
    lda.b #2
    brl Skip

; Show the six participants at their initial marks even during the
; native entrance fade. Keep the player and the late arrival hidden.
Stage:
    php
    rep #$20
    pha
    lda.w $D0A7
.IFDEF ChapterThree
    cmp.w #896
    bcs MazeStages
    lda.w $D51B
.IFDEF Summit
.IFDEF Aftermath
    cmp.w #SandsCode
    bne MaybeVision
    sep #$20
    stz.w $D9DA
    stz.w $DA1A
    stz.w $DA5A
    bra StageEnd
MaybeVision:
    cmp.w #VisionCode
    bne NoVision
    sep #$20
    stz.w $DADA
    bra OnlyCast
NoVision:
.ENDIF
    cmp.w #EclipseCode
    beq OnlyCast
.ENDIF
    cmp.w #harborCode
    beq OnlyCast
    cmp.w #villageCode
    beq AnotherWorld
    cmp.w #recountCode
    beq DarkWorld
    cmp.w #returningCode
    beq DarkWorld
    cmp.w #outwardCode
    bne MazeStages
DarkWorld:
    sep #$20
    stz.w $D9DA
    cmp.b #(outwardCode-$D00)
    beq StageEnd
    stz.w $D99A
    bra StageEnd
AnotherWorld:
    sep #$20
    stz.w $DA1A
    stz.w $DA5A
OnlyCast:
    sep #$20
    stz.w $D99A
StageEnd:
    rep #$20
    brl NextField
MazeStages:
    lda.w $D0A7
.IFDEF Summit
    cmp.w #917
    bne OtherSummit
    sep #$20
    stz.w $DA1A
    stz.w $DA5A
    stz.w $DA9A
    stz.w $DADA
    ; Hidden actors still collide. Only bring the cast to the player's
    ; mark during the scripted return from Sinon.
    rep #$20
    lda.w $D51B
    cmp.w #HomeCode
    bne AtSummit
    lda.w #280
    sta.w $DA2C
    sta.w $DA6C
    sta.w $DAAC
    sta.w $DAEC
    lda.w #256
    sta.w $DA2A
    sta.w $DA6A
    sta.w $DAAA
    sta.w $DAEA
AtSummit:
    sep #$20
    lda.w $F4F3
    and.b #$30
    bne NoBoss
    brl StageEnd
NoBoss:
    stz.w $D9DA
    rep #$20
    lda.w #8
    sta.w $D9EA
    brl NextField
OtherSummit:
.ENDIF
    cmp.w #920
    bne MaybeBridge
    sep #$20
    stz.w $D99A
    stz.w $D9DA
    stz.w $DA9A
    brl StageEnd
MaybeBridge:
.IFDEF ChapterFour
    cmp.w #922
    bne NotWoods
    sep #$20
    stz.w $D99A
    stz.w $D9DA
    stz.w $DA9A
    stz.w $DADA
    brl StageEnd
NotWoods:
.ENDIF
    cmp.w #921
    bne OldStages
    sep #$20
    stz.w $D99A
    stz.w $DA5A
    brl StageEnd
OldStages:
.ENDIF
.IFDEF ChapterTwo
    cmp.w #$0397
    bne OtherStage
    lda.w $D51B
    cmp.w #MealCode
    bne NextField
    sep #$20
    stz.w $D99A
    stz.w $DA1A
    stz.w $DA5A
    stz.w $DA9A
    stz.w $DADA
    rep #$20
    bra NextField
OtherStage:
.ENDIF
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

.IFDEF Patrols
; C2:1972. Only the explicit word-list handler reaches here. Its B0
; points to the count. Keep the stock D7 navigation row and the three
; FE header bytes. Only the bounding corners come from the private row.
Layout:
    lda.b $B2
    cmp.b #GroupBank
    bne NativeLayout
    ldx.b $B0
    cpx.w #Groups+6
    bcc NativeLayout
.IFDEF ChapterTwo
.IFDEF ChapterThree
.IFDEF ChapterFour
    cpx.w #Groups+3552
.ELSE
    cpx.w #Groups+3360
.ENDIF
.ELSE
    cpx.w #Groups+1376
.ENDIF
.ELSE
    cpx.w #Groups+582
.ENDIF
    bcs NativeLayout
    cpx.w $1436
    bne NativeLayout
    lda.l (GroupBank*$10000)+11,x
    bne UseCorners
NativeLayout:
    lda.b $59
    jml $C2176F
UseCorners:
    rep #$20
    txa
    clc
    adc.w #12
    pha
    ldx.w #$7585
    sep #$20
    lda.b $59
    cmp.b #2
    beq CopyLayout
.IFDEF ChapterTwo
    ldx.w #$75C6
    cmp.b #7
    beq CopyLayout
.ENDIF
    ldx.w #$759F
CopyLayout:
    rep #$20
    lda.w #$E0DE
    cpx.w #$7585
    beq StoreRow
.IFDEF ChapterTwo
    lda.w #$E129
    cpx.w #$75C6
    beq StoreRow
.ENDIF
    lda.w #$E0FC
StoreRow:
    sta.w $146E
    clc
    adc.w #10
    sta.w $1470
    sep #$20
    lda.l $FE0000,x
    sta.b $5A
    lda.l $FE0002,x
    sta.b $5B
    lda.l $FE0001,x
    sta.b $5C
    ldy.w #1
    plx
    jml $C217C2

; C1:1080. The final two images of groups 155..157 (also 165 on Floor 7) share
; six blocks. Keep distinct actors, bounds, palettes and status records.
; Only the initial ordered packet can alias its preceding image.
Share:
.IFDEF ChapterThree
    lda.w $1306
.IFDEF ChapterFour
    cmp.b #103
    beq TrySmall
    cmp.b #251
    bne NotNewCompact
    cpy.w #0
    bne NotNewCompact
TrySmall:
    brl NewCompact
NotNewCompact:
.ENDIF
    cmp.b #248
    bne NotCompact
    brl Compact
NotCompact:
    cmp.b #192
    bne NotTwins
    brl Twins
NotTwins:
.ENDIF
    cpy.w #108
    bne Allocate
.IFDEF ChapterTwo
    cpx.w #18
    bne Allocate
    lda.w $1306
    cmp.b #165
    bne OriginalPair
    rep #$20
    lda.l $7ED0A7
    cmp.w #$0387
    bne Allocate16
    lda.w $1436
    cmp.w #Groups+646
    beq PairImages
    bra Allocate16
OriginalPair:
.ENDIF
    cpx.w #18
    bne Allocate
    lda.w $1306
    cmp.b #155
    bcc Allocate
    cmp.b #158
    bcs Allocate
    rep #$20
    lda.l $7ED0A7
    sec
    sbc.w #$0384
    cmp.w #2
    bcs Allocate16
    lda.w $1436
    cmp.w #Groups+326
    bcc Allocate16
    cmp.w #Groups+422
    bcs Allocate16
PairImages:
    lda.w $0F14
    cmp.w $0F0E
    bne Allocate16
    lda.w $10C6
    sta.w $10EA
    lda.w $10C8
    sta.w $10EC
    lda.w $10CA
    sta.w $10EE
    sep #$20
    lda.w $10DA
    sta.w $10FE
    jml $C1107F
Allocate16:
    sep #$20
Allocate:
    ; Save the packet index for the PLX after composition. The native
    ; allocator preserves X. Its RTS resumes just after the displaced PHX.
    phx
    pea.w $1083
    jml $C111AD

; C1:1697. The ordinary path returns to the packed dimension setup
; in retire.asm. The native caller still runs ReleaseEnemyBlocks.
Retire:
.IFDEF ChapterThree
    lda.w $1306
    cmp.b #192
    bne NotRetireTwins
    brl RetireTwins
NotRetireTwins:
.ENDIF
    cpy.w #72
    bcs PossiblePair
OrdinaryRetire:
    jml $C1169B
PossiblePair:
    beq CheckPair
    cpy.w #108
    bne OrdinaryRetire
CheckPair:
    lda.w $1306
.IFDEF ChapterTwo
    cmp.b #165
    bne FirstChapterPair
    rep #$20
    lda.l $7ED0A7
    cmp.w #$0387
    sep #$20
    beq SharedRetire
    bra OrdinaryRetire
FirstChapterPair:
.ENDIF
    cmp.b #155
    bcc OrdinaryRetire
    cmp.b #158
    bcs OrdinaryRetire
    lda.l $7ED0A8
    cmp.b #3
    bne OrdinaryRetire
    lda.l $7ED0A7
    cmp.b #$84
    bcc OrdinaryRetire
    cmp.b #$86
    bcs OrdinaryRetire
SharedRetire:
    lda.w $10C6
    cmp.b #$FF
    beq OrdinaryRetire
    cmp.w $10EA
    bne OrdinaryRetire
    ; Only discard the retiring copy's list. The last owner still
    ; needs all six blocks until its own native retirement.
    rep #$20
    lda.w #$FFFF
    sta.w $107E,y
    sta.w $1080,y
    sta.w $1082,y
    sep #$20
    jml $C116D9

; C0:5E65. StartLongWander is only used as the patrol entry for our
; sequence 6 actors. Hold cursor zero and use the saved branch byte as
; a waypoint offset. Move one cell per task so a save can interrupt a leg.
Patrol:
    lda.b $8D
    pha
    lda.b $8E
    pha
    rep #$20
    lda.w $D0A7
    sec
    sbc.w #$0381
.IFDEF ChapterTwo
.IFDEF ChapterThree
.IFDEF ChapterFour
    cmp.w #20
.ELSE
    cmp.w #15
.ENDIF
.ELSE
    cmp.w #10
.ENDIF
.ELSE
    cmp.w #5
.ENDIF
    bcs StockTask
    cpy.w #$0040
    bcc StockTask
.IFDEF ChapterTwo
    cpy.w #$03C0
.ELSE
    cpy.w #$02C0
.ENDIF
    bcs StockTask
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $8D
    tya
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora.b $8D
    tax
    lda.l Patrols,x
    beq StockTask
    tax
    sep #$20
    lda.w $D9D2,y
    cmp.b #$19
    bne StockTask
    lda.w $D9D3,y
    cmp.l Patrols,x
    bne StockTask
    lda.w $D9A6,y
    cmp.l Patrols+1,x
    beq PatrolTask
StockTask:
    sep #$20
    pla
    sta.b $8E
    pla
    sta.b $8D
    ldx.w #$58
    lda.b #16
    sta.b $0D
    jml $C05E6F
PatrolTask:
    pla
    pla
    rep #$20
    lda.w #0
    sta.w $D9B5,y
    sep #$20
NextTarget:
    lda.w $D9C8,y
    and.b #$FE
    cmp.l Patrols+2,x
    bcc ReadTarget
    lda.b #0
ReadTarget:
    sta.w $D9C8,y
    rep #$20
    and.w #$00FF
    stx.b $8D
    clc
    adc.b $8D
    tax
    lda.l Patrols+4,x
    and.w #255
    asl a
    asl a
    asl a
    cmp.w $D9AC,y
    bcc North
    bne South
    lda.l Patrols+3,x
    and.w #255
    asl a
    asl a
    asl a
    cmp.w $D9AA,y
    bcc West
    bne East
    sep #$20
    lda.w $D9C8,y
    inc a
    inc a
    sta.w $D9C8,y
    ldx.b $8D
    bra NextTarget
North:
    lda.w #0
    bra Walk
South:
    lda.w #1
    bra Walk
West:
    lda.w #2
    bra Walk
East:
    lda.w #3
Walk:
    sep #$20
    pha
    lda.b #0
    sta.w $D9B8,y
    sta.w $D9C7,y
    lda.b #1
    sta.w $D9B7,y
    sta.w $D9B9,y
    pla
    jml $C060E8
.ENDIF

.IFDEF ChapterTwo
; FF:1A8C, after the original step handler has requested the room cue.
; Replace only the door panel in the visible BG1 ring until the fade.
; The descriptor remains closed for the return visit.
Door:
    pha
    cmp.w #$00DF
    bne NativeDoor
    lda.w $D0A7
    sec
    sbc.w #$0381
.IFDEF ChapterThree
.IFDEF ChapterFour
    cmp.w #19
.ELSE
    cmp.w #14
.ENDIF
.ELSE
    cmp.w #9
.ENDIF
    bcc MazeDoor
NativeDoor:
    lda.w $D2D9
    jml $FF1A90
MazeDoor:
    pla
    phx
    phy
    ldx.b $12
    cpx.w #$1AC0
    bcs DoorDone
    sep #$20
    lda.w $D0E9
    sec
    sbc.w $D909
    clc
    adc.w $D91B
    sta.b $8D
    ldy.w #5
DoorLine:
    lda.w $D0E8
    sec
    sbc.w $D900
    clc
    adc.w $D912
    dec a
    sta.b $8E
    lda.b #3
    sta.b $8F
    rep #$20
    lda.b $8D
    and.w #31
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $90
    lda.w $D924
    and.w #$FC00
    ora.b $90
    sta.b $90
DoorCell:
    lda.b $8E
    and.w #31
    ora.b $90
    sep #$20
    sta.b $92
    lda.b $8E
    and.b #32
    lsr a
    lsr a
    lsr a
    eor.b $91
    sta.b $93
    rep #$20
    lda.b $92
    sta.b $00,x
    lda.w #DoorVoid
    sta.b $02,x
    inx
    inx
    inx
    inx
    sep #$20
    inc.b $8E
    dec.b $8F
    rep #$20
    bne DoorCell
    sep #$20
    dec.b $8D
    dey
    bne DoorLine
    rep #$20
    stz.b $00,x
    stx.b $12
DoorDone:
    ply
    plx
    sep #$20
    jml $FF191A
.ENDIF

.IFDEF ChapterTwo
; Storage shares the enhanced nine-copy limit with the bag.
StoreRing:
    lda.w $F461
    cmp.b #9
    bcs RingFull
    inc.w $F461
    lda.b #3
    brl Skip
RingFull:
    lda.b #1
    brl Skip

; The saved party can contain an alias. Inspect its active rows, including
; the reserve. Never infer membership from historical recruitment alone.
Roster:
    ldx.w #0
    lda.w $F319
    beq NoMember
    cmp.b #7
    bcs NoMember
    rep #$20
    and.w #255
    tay
    sep #$20
RosterLoop:
    lda.w $F000,x
    cmp.b #18
    beq FoundMember
    cmp.b #33
    bcc NextMember
    cmp.b #41
    bcc FoundMember
NextMember:
    rep #$20
    txa
    clc
    adc.w #128
    tax
    sep #$20
    dey
    bne RosterLoop
NoMember:
    lda.b #2
    brl Skip
FoundMember:
    ldy.w #0
    brl ReadJump

; 4E FE slot*64 (word), direction, target pixel (word).
; Re-read operands after the native scheduler has used its scratch area.
; Horizontal legs use direction 2 or 3, vertical legs 0 or 1.
Stride:
    ldy.w #1
    rep #$20
    lda.b [$78],y
    tax
    sep #$20
    ldy.w #3
    lda.b [$78],y
.IFDEF QuestPolish
    ; The next walking pose can be eight pixels away. Request new
    ; graphics on the first step of a turn, only during the inn scene.
    cmp.w $D9A9,x
    beq StepFacing
    pha
    rep #$20
    lda.w $D51B
    cmp.w #InnCode
    sep #$20
    bne RestoreFacing
    lda.w $D9A7,x
    ora.b #$80
    sta.w $D9A7,x
RestoreFacing:
    pla
StepFacing:
.ENDIF
    sta.w $D9A9,x
    cmp.b #2
    bcs MoveAxis
    inx
    inx
MoveAxis:
    ldy.w #4
    rep #$20
    lda.w $D9AA,x
    cmp.b [$78],y
    beq Arrived
    bcc Forward
    dec a
    bra SetAxis
Forward:
    inc a
SetAxis:
    sta.w $D9AA,x
    sep #$20
    lsr a
    lsr a
    lsr a
    and.b #3
    pha
    ldy.w #1
    rep #$20
    lda.b [$78],y
    tax
    sep #$20
    pla
    cmp.w $D9A4,x
    beq StepTick
    sta.w $D9A4,x
    lda.w $D9A7,x
    ora.b #$80
    sta.w $D9A7,x
StepTick:
    jsl $C006E7
    jsl $C006E7
    bra Stride
Arrived:
    ldy.w #1
    lda.b [$78],y
    tax
    sep #$20
    stz.w $D9A4,x
    lda.w $D9A7,x
    ora.b #$80
    sta.w $D9A7,x
    lda.b #6
    brl Skip
.ENDIF

.IFDEF ChapterThree
; SelectFieldSpritePieces has already derived both half-sprite priorities.
; Promote them together only on the near side of the narrow rail.
Rail:
    php
    rep #$20
    pha
    lda.w $D0A7
.IFDEF ChapterFour
    cmp.w #534
    bne CheckTemple
    lda.w $D51B
    cmp.w #harborCode
    bne PortEnd
    brl InFront
PortEnd:
    brl RailDone
CheckTemple:
.IFDEF SceneDepth
    cmp.w #922
    bne TempleRoom
    ; Only the two parents at the Woodland conversation mark. Both halves
    ; clear the overhang before switching back to normal field depth.
    cpx.w #128
    bcc PortEnd
    cpx.w #256
    bcs PortEnd
    lda.w $D9AC,x
    sec
    sbc.w #224
    cmp.w #32
    bcs PortEnd
    brl InFront
TempleRoom:
.ENDIF
    cmp.w #920
    bne CheckVoid
.IFDEF SceneDepth
    ; Slot 4 is airborne throughout its appearance in this room.
    cpx.w #256
    beq TempleFront
.ENDIF
    ; Raise ground actors only on the near side of each row of small bells.
    lda.w $D9AA,x
    cmp.w #176
    bcs PortEnd
    lda.w $D9AC,x
    sec
    sbc.w #104
    cmp.w #32
    bcc TempleFront
    sbc.w #96
    cmp.w #32
    bcs PortEnd
TempleFront:
    brl InFront
CheckVoid:
.ENDIF
    cmp.w #594
    bne TryHubRail
    lda.w $D51B
    and.w #$FF00
    cmp.w #$0D00
.IFDEF ChapterFour
    bne PortEnd
.ELSE
    bne RailDone
.ENDIF
    brl InFront
TryHubRail:
    cmp.w #896
    beq HubRail
    cmp.w #901
    beq FirstRail
    cmp.w #906
    beq SecondRail
    cmp.w #911
    beq ThirdRail
.IFDEF ChapterFour
    cmp.w #916
    beq ThirdRail
.ENDIF
    cmp.w #919
    bne RailDone
    lda.w $D9AC,x
    sec
    sbc.w #112
.IFDEF ChapterFour
    cmp.w #24
.ELSE
    cmp.w #40
.ENDIF
    bcs RailDone
    lda.w $D9AA,x
    sec
    sbc.w #128
    cmp.w #80
    bcc InFront
    bra RailDone
HubRail:
    lda.w $D9AC,x
    sec
    sbc.w #176
.IFDEF ChapterFour
    cmp.w #24
.ELSE
    cmp.w #40
.ENDIF
    bcs RailDone
    lda.w $D9AA,x
    sec
    sbc.w #224
    cmp.w #72
    bcc InFront
    bra RailDone
FirstRail:
    lda.w #296
    bra CheckRail
SecondRail:
    lda.w #336
    bra CheckRail
ThirdRail:
    lda.w #464
CheckRail:
    eor.w #$FFFF
    sec
    adc.w $D9AA,x
    cmp.w #72
    bcs RailDone
    lda.w $D9AC,x
    sec
    sbc.w #112
    cmp.w #40
    bcs RailDone
InFront:
    sep #$20
    lda.b #$30
    tsb.b $9A
    tsb.b $A6
    rep #$20
RailDone:
    pla
    plp
    lda.b #$E1
    sta.b $95
    rtl

; 4E F4 00/01 mask. One visibility edge per group, no half-updated frame.
StageAction:
    ldy.w #1
    lda.b [$78],y
    cmp.b #2
    bcs Lighting
    ldx.w #0
    iny
    lda.b [$78],y
GroupNext:
    lsr a
    bcc GroupSkip
    pha
    dey
    lda.b [$78],y
    sta.w $D99A,x
    lda.w $D9A7,x
    ora.b #$80
    sta.w $D9A7,x
    iny
    pla
GroupSkip:
    beq GroupDone
    pha
    rep #$20
    txa
    clc
    adc.w #64
    tax
    sep #$20
    pla
    bra GroupNext
GroupDone:
    lda.b #3
    brl Skip
Lighting:
.IFDEF Aftermath
    cmp.b #8
    bne NotGrant
    brl MayorGrant
NotGrant:
.ENDIF
    cmp.b #6
    bne TryCompanion
    rep #$20
    lda.w #8
    sta.w $DCAA
    sta.w $DCAC
    sep #$20
    lda.b #2
    brl Skip
TryCompanion:
    cmp.b #5
    bne DimOrPair
    ; Start the companion at the player's mark, independent of approach.
    rep #$20
    lda.w $D9AA
    sta.w $DCAA
    lda.w $D9AC
    sta.w $DCAC
    sep #$20
    lda.b #2
    brl Skip
DimOrPair:
    cmp.b #4
    bcs Pair
    iny
    lda.b $84
    cmp.b [$78],y
    beq GroupDone
    bcc Brighter
    dec a
    bra LightFrame
Brighter:
    inc a
LightFrame:
    sta.b $84
    jsl $C006E7
    jsl $C006E7
    jsl $C006E7
    jsl $C006E7
    brl StageAction

; Run two independent tracks on the same two-frame stride clock.
; Parameters: mode, ticks, slot A, direction A, slot B, direction B.
Pair:
    iny
    lda.b [$78],y
PairTick:
    pha
    ldy.w #3
    per +
    brl PairActor
+:
    nop
    ldy.w #5
    per +
    brl PairActor
+:
    nop
.IFDEF ChapterFour
    ldy.w #1
    lda.b [$78],y
    cmp.b #7
    bne PairWait
    ldy.w #7
    per +
    brl PairActor
+:
    nop
PairWait:
.ENDIF
    jsl $C006E7
    jsl $C006E7
    pla
    dec a
    bne PairTick
.IFDEF ChapterFour
    ldy.w #1
    lda.b [$78],y
    cmp.b #7
    bne PairDone
    lda.b #9
    brl Skip
PairDone:
.ENDIF
    lda.b #7
    brl Skip
PairActor:
    rep #$20
    lda.b [$78],y
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    iny
    sep #$20
    lda.b [$78],y
    cmp.b #8
    bcc PairVisible
    stz.w $D99A,x
    rts
PairVisible:
    pha
    and.b #3
    sta.w $D9A9,x
    lda.b #1
    sta.w $D99A,x
    pla
    cmp.b #4
    bcc PairMove
    stz.w $D9A4,x
    bra PairDirty
PairMove:
    cmp.b #2
    bcs PairX
    inx
    inx
PairX:
    rep #$20
    lsr a
    lda.w $D9AA,x
    bcc PairDec
    inc a
    bra PairSet
PairDec:
    dec a
PairSet:
    sta.w $D9AA,x
    sep #$20
    lsr a
    lsr a
    lsr a
    and.b #3
    pha
    lda.b [$78],y
    cmp.b #2
    bcs PairFrame
    dex
    dex
PairFrame:
    pla
    sta.w $D9A4,x
PairDirty:
    lda.w $D9A7,x
    ora.b #$80
    sta.w $D9A7,x
    rts
.ENDIF

.IFDEF ChapterThree
BoyCheck:
    lda.w $F319
    beq BoyAbsent
    cmp.b #7
    bcs BoyAbsent
    rep #$20
    and.w #255
    tay
    ldx.w #0
    sep #$20
BoyNext:
    lda.w $F000,x
    cmp.b #9
    beq BoyPresent
    cmp.b #32
    beq BoyPresent
    rep #$20
    txa
    clc
    adc.w #128
    tax
    sep #$20
    dey
    bne BoyNext
BoyAbsent:
    lda.b #2
    brl Skip
BoyPresent:
    ldy.w #0
    brl ReadJump
.ENDIF

.IFDEF ChapterThree
; Floor 12, 192. Packet 2 repeats packet 1, both 2 by 4.
Twins:
    cpy.w #72
    bne NotTwin
    cpx.w #12
    bne NotTwin
    rep #$20
    lda.w $1436
    cmp.w #Groups+1510
    bne NotTwin16
    lda.w $0F0E
    cmp.w $0F08
    bne NotTwin16
    lda.w $10A2
    sta.w $10C6
    lda.w $10A4
    sta.w $10C8
    lda.w $10A6
    sta.w $10CA
    lda.w $10A8
    sta.w $10CC
    sep #$20
    lda.w $10B6
    sta.w $10DA
    jml $C1107F
NotTwin16:
    sep #$20
NotTwin:
    brl Allocate
RetireTwins:
    cpy.w #36
    beq TwinOwner
    cpy.w #72
    bne NormalOwner
TwinOwner:
    lda.l $7ED0A7
    cmp.b #$8C
    bne NormalOwner
    lda.l $7ED0A8
    cmp.b #3
    bne NormalOwner
    lda.w $10A2
    cmp.b #$FF
    beq NormalOwner
    cmp.w $10C6
    bne NormalOwner
    rep #$20
    lda.w #$FFFF
    sta.w $107E,y
    sta.w $1080,y
    sta.w $1082,y
    sta.w $1084,y
    sep #$20
    jml $C116D9
NormalOwner:
    brl OrdinaryRetire

; 6648 uses the same dimensions for packet bounds, selection and C1.
; The actual enemy IDs and stats, palette keys and action tables stay native.
Dimensions248:
    lda.l $7E1306
.IFDEF ChapterFour
    cmp.b #103
    bne CheckSmall
    cpx.w #168
    bne DefaultDim
    rep #$20
    lda.l $7E1436
    cmp.w #Groups+1958
    bne DefaultDim16
    sep #$20
    bra SmallDim
CheckSmall:
    cmp.b #251
    bne CheckTrio
    cpx.w #52
    bne DefaultDim
    rep #$20
    lda.l $7E1436
    cmp.w #Groups+3398
    bne DefaultDim16
    sep #$20
    bra SmallDim
CheckTrio:
.ENDIF
    cmp.b #248
    bne DefaultDim
    rep #$20
    lda.l $7E1436
    cmp.w #Groups+3302
    bne DefaultDim16
    lda.l $7ED0A7
    cmp.w #911
    bne DefaultDim16
    sep #$20
    cpx.w #27
    beq SmallDim
    cpx.w #25
    beq SmallDim
    cpx.w #20
    bne DefaultDim
SmallDim:
    lda.b #$22
    rtl
DefaultDim16:
    sep #$20
DefaultDim:
    lda.l $E6E400,x
    rtl

; Four contiguous blocks per image on a freshly cleared native buffer.
; Each pair of 32px blocks is separated by a stride of 16 tiles.
CompactSkip:
    brl NotTwin16
.IFDEF ChapterFour
NewCompact:
    rep #$20
    lda.w $1436
    cmp.w #Groups+1958
    beq NewVerified
    cmp.w #Groups+3398
    bne CompactSkip
NewVerified:
    phx
    phy
    bra CompactSlot
.ENDIF
Compact:
    rep #$20
    lda.w $1436
    cmp.w #Groups+3302
    bne CompactSkip
    lda.l $7ED0A7
    cmp.w #911
    bne CompactSkip
    phx
    phy
CompactSlot:
    cpy.w #0
    beq CompactFirst
    cpy.w #36
    beq CompactSecond
    ldx.w #8
    bra CompactList
CompactSecond:
    ldx.w #4
    bra CompactList
CompactFirst:
    ldx.w #0
CompactList:
    sep #$20
    txa
    sta.w $107E,y
    inc a
    sta.w $107F,y
    inc a
    sta.w $1080,y
    inc a
    sta.w $1081,y
    rep #$20
    stz.w $1123,x
    stz.w $1125,x
    txa
    xba
    asl a
    tax
    tay
.IFDEF ChapterFour
    lda.w $1436
    cmp.w #Groups+3398
    bne TryDouble
    ldx.w #6144
    bra BandStart
TryDouble:
    cmp.w #Groups+1958
    bne BandStart
    ldx.w #8192
BandStart:
.ENDIF
    lda.w #4
CompactBand:
    pha
    lda.w #128
CompactWord:
    pha
    lda.l Trio,x
    sta.w $3E00,y
    lda.l Trio+1024,x
    sta.w $3F00,y
    inx
    inx
    iny
    iny
    pla
    dec a
    bne CompactWord
    tya
    clc
    adc.w #256
    tay
    pla
    dec a
    bne CompactBand
    ply
    plx
    sep #$20
    jml $C1107F
.ENDIF

.IFDEF ChapterThree
Deposit:
.IFDEF ChapterFour
    rep #$20
    lda.w $D51B
.IFDEF Summit
    cmp.w #MasterCode
    bne NotMaster
    sep #$20
    lda.w $F463
    cmp.b #9
    bcs FilledShard
    inc.w $F463
    lda.b #3
    brl Skip
NotMaster:
.ENDIF
    cmp.w #ShardCode
    sep #$20
    bne StoreExpert
    lda.w $F45C
    cmp.b #99
    bcs FilledShard
    inc.w $F45C
    lda.b #3
    brl Skip
FilledShard:
    lda.b #1
    brl Skip
StoreExpert:
.ENDIF
    lda.w $F462
    cmp.b #9
    bcc CanStore
    lda.b #1
    brl Skip
CanStore:
    inc.w $F462
    lda.b #3
    brl Skip
Dream:
.IFDEF ChapterFour
    lda.w $D0A7
    cmp.b #$90
    bcc OldDream
    lda.w $F4F5
    and.b #240
    bra CheckDream
OldDream:
.ENDIF
    lda.w $F4FD
    and.b #30
CheckDream:
    ldy.w #1
    cmp.b [$78],y
    bcc NewDream
    rep #$20
    lda.w #1
    brl Point
NewDream:
    lda.b #2
    brl Skip
.ENDIF

.IFDEF ChapterFour
; TestNewTrigger checks the terrain flag before calling TestFieldTrigger.
; The extra cells are deliberately not in the native room scanner's table.
StripFlag:
    rep #$20
    lda.w $D0A7
    cmp.w #914
    bne OrdinaryTerrain
    tya
    cmp.w #$2700
    bcc OrdinaryTerrain
    cmp.w #$2900
    bcs OrdinaryTerrain
    and.w #$007F
    cmp.w #23
    beq ExtraTrigger
    cmp.w #46
    bne OrdinaryTerrain
ExtraTrigger:
    sep #$20
    lda.b #8
    rtl
OrdinaryTerrain:
    sep #$20
    lda [$19],y
    and.b #8
    rtl
; At C0:EA84 alias only the trigger lookup, never the actual player cell.
StripCell:
    rep #$20
    lda.w $D0A7
    cmp.w #914
    bne StripDone
    lda.b $8D
    cmp.w #$4E00
    bcc StripDone
    cmp.w #$5200
    bcs StripDone
    and.w #$00FF
    cmp.w #23
    beq SameStrip
    cmp.w #46
    bne StripDone
SameStrip:
    ora.w #$4D00
    sta.b $8D
StripDone:
    ldx.w #0
    rtl
.ENDIF

.IFDEF Summit
; 4E FF, character, 16-bit continuation. Count the reserve but skip
; the protagonist. The compiler emits this only inside the final memory.
Companion:
    rep #$20
    lda.w $F319
    and.w #$FF
    cmp.w #7
    bcs NoCompanion
    cmp.w #2
    bcc NoCompanion
    dec a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #2
FindCompanion:
    sep #$20
    lda.w $F000,x
    cmp.b [$78],y
    beq CompanionPresent
    rep #$20
    txa
    sec
    sbc.w #128
    tax
    bne FindCompanion
NoCompanion:
    lda.w #5
    brl Skip
CompanionPresent:
    iny
    rep #$20
    lda.b [$78],y
    brl PagedPoint

; CopyBattleProfile reads four words, indexed by eight times the page.
; Leave the stock zero page in FE untouched outside this one encounter.
SummitActions:
    cpx.w #1304
    bcc NativeActions
    cpx.w #1312
    bcs NativeActions
    lda.w $1436
    cmp.w #Groups+1158
    bne NativeActions
    lda.l $7ED0A7
    cmp.w #917
    bne NativeActions
    lda.l YamaActions-1304,x
    rtl
NativeActions:
    lda.l $FE5ECB,x
    rtl
.ENDIF

.IFDEF Aftermath
; Record only the three relocated commands. Preserve the native flag
; handlers, including their saturation, and their original cursor increment.
Trapped:
    rep #$20
    pha
    lda.b $78
    cmp.w #$1FB6
    bne PassInc
    sep #$20
    lda.b $7A
    cmp.b #$67
    bne PassInc
    lda.b #$10
    tsb.w $F4FA
PassInc:
    rep #$20
    pla
    inc.b $78
    jml $C0306D
RatWon:
    rep #$20
    pha
    lda.b $78
    cmp.w #$074A
    beq TestRats
    cmp.w #$074F
    bne PassSet
TestRats:
    sep #$20
    lda.b $7A
    cmp.b #$6D
    bne PassSet
    lda.b #$20
    tsb.w $F4FA
PassSet:
    rep #$20
    pla
    inc.b $78
    jml $C03055

; 4E F4 08. Exactly 10,000 aurum fills the wallet and deposits its
; previous balance. Saturate a full treasury like the native shop.
MayorGrant:
    lda.w $F4FA
    and.b #$70
    cmp.b #$30
    bne GrantDone
    rep #$20
    lda.w $F31C
    clc
    adc.w $F31A
    sta.w $F31C
    lda.w $F31E
    adc.w #0
    sta.w $F31E
    bcc FillPurse
    lda.w #$FFFF
    sta.w $F31C
    sta.w $F31E
FillPurse:
    lda.w #$2710
    sta.w $F31A
    sep #$20
    lda.b #$10
    trb.w $F4FA
    lda.b #$40
    tsb.w $F4FA
GrantDone:
    lda.b #2
    brl Skip
.ENDIF
