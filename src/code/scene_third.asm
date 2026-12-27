; Decode seven layers. Clear two subranges of the D8
; palette and set all three vertical offsets to 16.
.BANK 42 SLOT 0
.ORG $9F51
.SECTION "LoadThirdScene" FORCE
LoadThirdScene:
    sep #$20
    lda.b #$01
    sta.b eaMode
    lda.b #$62
    sta.l OBSEL
    lda.b #$02
    sta.b eaBlend
    lda.b #$81
    sta.b eaMath
    lda.b #$70
    sta.b eaMap1
    lda.b #$78
    sta.b eaMap2
    lda.b #$6C
    sta.l BG3SC
    lda.b #$20
    sta.l BG12NBA
    lda.b #$06
    sta.l BG34NBA
    lda.b #$E0
    sta.b eaFixedColor
    lda.b #$33
    sta.b eaLayers12
    lda.b #$00
    sta.b eaLayers34
    lda.b #$00
    sta.b eaObjWindow
    lda.b #$00
    sta.b eaWindowLogic
    lda.b #$08
    sta.b eaObjLogic
    lda.b #$17
    sta.b eaMainWindow
    lda.b #$17
    sta.b eaSubWindow
    jsr.w ResetSceneWindows
    jsr.w EnableSceneWindows
    ldy.w #$52B6
    ldx.w #$C000
    lda.b #$7E
    xba
    lda.b #$D8
    jsl.l TradeServiceTwo
    ldx.w #$0000
    ldy.w #$1400
    jsr.w SendSceneScratch
    ldy.w #$52B6
    ldx.w #$CF00
    lda.b #$7E
    xba
    lda.b #$D8
    jsl.l TradeServiceTwo
    ldx.w #$6000
    ldy.w #$0800
    jsr.w SendSceneScratch
    ldy.w #$52B6
    ldx.w #$D380
    lda.b #$7E
    xba
    lda.b #$D8
    jsl.l TradeServiceTwo
    ldx.w #$2000
    ldy.w #$1000
    jsr.w SendSceneScratch
    ldy.w #$52B6
    ldx.w #$F400
    lda.b #$7E
    xba
    lda.b #$D8
    jsl.l TradeServiceTwo
    ldx.w #$4000
    ldy.w #$3000
    jsr.w SendSceneScratch
    ldy.w #$52B6
    ldx.w #$CD00
    lda.b #$7E
    xba
    lda.b #$D8
    jsl.l TradeServiceTwo
    ldx.w #$7000
    ldy.w #$0800
    jsr.w SendSceneScratch
    ldy.w #$52B6
    ldx.w #$D980
    lda.b #$7E
    xba
    lda.b #$D8
    jsl.l TradeServiceTwo
    ldx.w #$7800
    ldy.w #$0800
    jsr.w SendSceneScratch
    ldy.w #$52B6
    ldx.w #$D000
    lda.b #$7E
    xba
    lda.b #$D8
    jsl.l TradeServiceTwo
    ldx.w #$6C00
    ldy.w #$0800
    jsr.w SendSceneScratch
    ldx.w #$0000
LoadThirdSceneLoopFF:
    lda.l $D8D180,x
    sta.w wEaPalette,x
    inx
    cpx.w #$0200
    bne LoadThirdSceneLoopFF
    ldx.w #$0080
LoadThirdSceneLoop10F:
    lda.b #$00
    sta.w wEaPalette,x
    inx
    cpx.w #$00C0
    bne LoadThirdSceneLoop10F
    ldx.w #$0100
LoadThirdSceneLoop11D:
    lda.b #$00
    sta.w wEaPalette,x
    inx
    cpx.w #$0180
    bne LoadThirdSceneLoop11D
    rep #$20
    lda.w #$0010
    stz.b eaX1
    sta.b eaY1
    stz.b eaX2
    sta.b eaY2
    sta.b eaY3
    lda.w #$0000
    sta.b eaX3
    sep #$20
    jsr.w HideSceneObjects
    lda.b #$13
    sta.b eaMain
    lda.b #$14
    sta.b eaSub
    lda.b #$01
    sta.b eaBrightness
    lda.b #$81
    sta.l NMITIMEN
    jmp.w BeginThirdSequence
LoadThirdSceneEnd:
.ENDS

; Move object zero horizontally and alternate palette
; brightness each frame.
.BANK 42 SLOT 0
.ORG $A0A7
.SECTION "BlinkMovieObject" FORCE
BlinkMovieObject:
    sep #$20
    lda.w wMovieSize
    clc
    adc.b #$97
    sta.b $06
    stz.b $07
    lda.b #$67
    sta.b $08
    stz.b $09
    lda.b #$28
    sta.b $0A
    lda.b #$09
    sta.b $0B
    stz.b $0C
    lda.b #$00
    jsr.w SetSceneObject
    lda.w wMovieSpeed
    inc a
    and.b #$01
    sta.w wMovieSpeed
    beq BlinkMovieObjectAt2E
    lda.b #$0F
BlinkMovieObjectAt2E:
    pha
    lda.b #$C0
    sta.b $06
    lda.b #$10
    sta.b $07
    ldx.w #$D260
    stx.b eaStream
    lda.b #$D8
    sta.b eaStreamBank
    pla
    jsr.w LightenScenePalette
    rts
BlinkMovieObjectEnd:
.ENDS

; Rise and fall over four times speed ticks. Adjust green
; by half the red and blue amount.
.BANK 42 SLOT 0
.ORG $A0EC
.SECTION "OscillateMovieTint" FORCE
OscillateMovieTint:
    lda.w wMovieSpeed
    asl a
    asl a
    sta.b $3C
    lda.w wMovieSize
    inc a
    cmp.b $3C
    bcc OscillateMovieTintAt11
    lda.b #$00
OscillateMovieTintAt11:
    sta.w wMovieSize
    lsr a
    sta.b $38
    cmp.w wMovieSpeed
    bcc OscillateMovieTintAt25
    lda.w wMovieSpeed
    asl a
    clc
    sbc.b $38
    sta.b $38
OscillateMovieTintAt25:
    lda.b #$10
    sta.b $06
    lda.b #$30
    sta.b $07
    ldx.w #$D1A0
    stx.b eaStream
    lda.b #$D8
    sta.b eaStreamBank
    lda.b $38
    jsr.w TintScenePalette
    rts
OscillateMovieTintEnd:
.ENDS

; Clear sixty type bytes, stride two.
.BANK 42 SLOT 0
.ORG $A128
.SECTION "ClearSparkPool" FORCE
ClearSparkPool:
    sep #$20
    ldx.w #$0000
ClearSparkPoolLoop05:
    stz.w wSparkType,x
    inx
    inx
    cpx.w #$0078
    bne ClearSparkPoolLoop05
    rts
ClearSparkPoolEnd:
.ENDS

; Prefer the first free slot. The final slot is reused
; if the other 59 are occupied.
.BANK 42 SLOT 0
.ORG $A138
.SECTION "AllocateSpark" FORCE
AllocateSpark:
    lda.b #$3B
    sta.b $38
    ldx.w #$0000
AllocateSparkLoop07:
    lda.w wSparkType,x
    beq AllocateSparkAt12
    inx
    inx
    dec.b $38
    bne AllocateSparkLoop07
AllocateSparkAt12:
    lda.b #$00
    sta.w wSparkAge,x
    sta.w wSparkX,x
    sta.w wSparkXHigh,x
    sta.w wSparkY,x
    sta.w wSparkYHigh,x
    sta.w wSparkParameter,x
    sta.w $519C,x
    sta.w $5213,x
    sta.w $5214,x
    rts
AllocateSparkEnd:
.ENDS

; Randomize in the central region. The incoming carry
; also participates in each coordinate.
.BANK 42 SLOT 0
.ORG $A168
.SECTION "SpawnCenterSpark" FORCE
SpawnCenterSpark:
    jsr.w AllocateSpark
    lda.b #$01
    sta.w wSparkType,x
    jsr.w RollSceneRandom
    and.b #$3F
    adc.b #$58
    sta.w wSparkX,x
    jsr.w RollSceneRandom
    and.b #$3F
    adc.b #$48
    sta.w wSparkY,x
    rts
SpawnCenterSparkEnd:
.ENDS

; Use the entire random byte for each coordinate.
.BANK 42 SLOT 0
.ORG $A185
.SECTION "SpawnFullSpark" FORCE
SpawnFullSpark:
    jsr.w AllocateSpark
    lda.b #$01
    sta.w wSparkType,x
    jsr.w RollSceneRandom
    sta.w wSparkX,x
    jsr.w RollSceneRandom
    sta.w wSparkY,x
    rts
SpawnFullSparkEnd:
.ENDS

; Types one and three show six frames of two ticks.
; Type three also jitters and repeats.
.BANK 42 SLOT 0
.ORG $A19A
.SECTION "TickSceneSparks" FORCE
TickSceneSparks:
    lda.b #$3C
    sta.b eaSpritesLeft
    ldx.w #$0000
CheckSparkSlot:
    lda.w wSparkType,x
    bne TickSceneSparksAt13
AdvanceSparkSlot:
    inx
    inx
    dec.b eaSpritesLeft
    bne CheckSparkSlot
    rts
TickSceneSparksAt13:
    cmp.b #$03
    beq AnimateSpark
    cmp.b #$01
    beq AnimateSpark
    brl MoveFallingSpark
AnimateSpark:
    lda.w wSparkX,x
    sta.b $06
    stz.b $07
    lda.w wSparkY,x
    sta.b $08
    stz.b $09
    lda.b #$2E
    sta.b $0A
    lda.w wSparkAge,x
    lsr a
    clc
    adc.b #$10
    sta.b $0B
    stz.b $0C
    lda.w wSparkType,x
    cmp.b #$03
    bne TickSceneSparksAt65
    lda.w wSparkAge,x
    and.b #$01
    bne TickSceneSparksAt65
    jsr.w RollSceneRandom
    and.b #$01
    asl a
    dec a
    clc
    adc.w wSparkX,x
    sta.w wSparkX,x
    jsr.w RollSceneRandom
    and.b #$01
    asl a
    dec a
    clc
    adc.w wSparkY,x
    sta.w wSparkY,x
TickSceneSparksAt65:
    inc.w wSparkAge,x
    lda.w wSparkAge,x
    cmp.b #$0C
    bcc TickSceneSparksAt87
    lda.w wSparkType,x
    cmp.b #$01
    beq TickSceneSparksAt80
    dec.w wSparkParameter,x
    beq TickSceneSparksAt80
    stz.w wSparkAge,x
    bra TickSceneSparksAt87
TickSceneSparksAt80:
    stz.w wSparkType,x
    lda.b #$E0
    sta.b $08
TickSceneSparksAt87:
    lda.b eaSpritesLeft
    clc
    adc.b #$04
    jsr.w SetSceneObject
    brl AdvanceSparkSlot
TickSceneSparksEnd:
.ENDS

; Type two advances four pixels vertically and adds
; a fixed-point X velocity. Emit two kinds of trail.
.BANK 42 SLOT 0
.ORG $A22C
.SECTION "MoveFallingSpark" FORCE
MoveFallingSpark:
    cmp.b #$02
    beq MoveFallingSparkAt07
    brl MoveSparkFragment
MoveFallingSparkAt07:
    lda.w wSparkXHigh,x
    sta.b $06
    stz.b $07
    lda.w wSparkYHigh,x
    sta.b $08
    stz.b $09
    lda.b #$2E
    sta.b $0A
    lda.b #$23
    sta.b $0B
    stz.b $0C
    lda.w wSparkYHigh,x
    clc
    adc.b #$04
    sta.w wSparkYHigh,x
    rep #$20
    lda.w wSparkX,x
    clc
    adc.w wSparkParameter,x
    sta.w wSparkX,x
    sep #$20
    lda.w wSparkYHigh,x
    cmp.b #$E0
    bcc MoveFallingSparkAt44
    stz.w wSparkType,x
    lda.b #$E0
    sta.b $08
MoveFallingSparkAt44:
    lda.b eaSpritesLeft
    clc
    adc.b #$04
    jsr.w SetSceneObject
    lda.w wSparkXHigh,x
    sta.b $06
    lda.w wSparkYHigh,x
    sta.b $08
    lda.w wSparkAge,x
    inc a
    and.b #$03
    sta.w wSparkAge,x
    bne MoveFallingSparkAt7A
    phx
    jsr.w AllocateSpark
    lda.b #$03
    sta.w wSparkType,x
    lda.b $06
    sta.w wSparkX,x
    lda.b $08
    sta.w wSparkY,x
    lda.b #$05
    sta.w wSparkParameter,x
    plx
MoveFallingSparkAt7A:
    lda.w wSparkAge,x
    and.b #$01
    bne MoveFallingSparkAt9F
    phx
    jsr.w AllocateSpark
    lda.b #$04
    sta.w wSparkType,x
    lda.b $06
    sta.w wSparkXHigh,x
    lda.b $08
    sta.w wSparkYHigh,x
    jsr.w RollSceneRandom
    and.b #$3F
    adc.b #$C0
    sta.w wSparkParameter,x
    plx
MoveFallingSparkAt9F:
    brl AdvanceSparkSlot
MoveFallingSparkEnd:
.ENDS

; Type four adds jitter and a polar vector. Hide at age
; 104 or move out-of-range coordinates offscreen.
.BANK 42 SLOT 0
.ORG $A2CE
.SECTION "MoveSparkFragment" FORCE
MoveSparkFragment:
    lda.w wSparkXHigh,x
    sta.b $06
    stz.b $07
    lda.w wSparkYHigh,x
    sta.b $08
    stz.b $09
    lda.b #$2E
    sta.b $0A
    lda.w wSparkAge,x
    lsr a
    lsr a
    lsr a
    clc
    adc.b #$16
    sta.b $0B
    stz.b $0C
    lda.w wSparkAge,x
    and.b #$03
    bne MoveSparkFragmentAt42
    jsr.w RollSceneRandom
    and.b #$01
    asl a
    dec a
    clc
    adc.w wSparkXHigh,x
    sta.w wSparkXHigh,x
    jsr.w RollSceneRandom
    and.b #$01
    asl a
    dec a
    clc
    adc.w wSparkYHigh,x
    sta.w wSparkYHigh,x
MoveSparkFragmentAt42:
    inc.w wSparkAge,x
    lda.w wSparkAge,x
    cmp.b #$68
    bcc MoveSparkFragmentAt53
    stz.w wSparkType,x
    lda.b #$E0
    sta.b $08
MoveSparkFragmentAt53:
    lda.b eaSpritesLeft
    clc
    adc.b #$04
    jsr.w SetSceneObject
    lda.w wSparkParameter,x
    rep #$20
    and.w #$00FF
    asl a
    sta.b $06
    lda.w #$00BE
    jsr.w ScaleSceneVector
    lda.b $06
    clc
    adc.w wSparkX,x
    sta.w wSparkX,x
    lda.b $0A
    clc
    adc.w wSparkY,x
    sta.w wSparkY,x
    sep #$20
    lda.w wSparkXHigh,x
    cmp.b #$03
    bcs MoveSparkFragmentAt8C
    lda.b #$FF
    sta.w wSparkXHigh,x
MoveSparkFragmentAt8C:
    lda.w wSparkYHigh,x
    cmp.b #$E0
    bcc MoveSparkFragmentAt98
    lda.b #$E8
    sta.w wSparkYHigh,x
MoveSparkFragmentAt98:
    brl AdvanceSparkSlot
MoveSparkFragmentEnd:
.ENDS

; Eight objects in the last OAM slots. Move right one
; pixel every 24 frames.
.BANK 42 SLOT 0
.ORG $A38A
.SECTION "SlideMovieGroup" FORCE
SlideMovieGroup:
    sep #$20
    lda.w wMovieSpriteTick
    inc a
    cmp.b #$18
    bne SlideMovieGroupAt13
    rep #$20
    inc.w wMovieSpriteX
    sep #$20
    lda.b #$00
SlideMovieGroupAt13:
    sta.w wMovieSpriteTick
    lda.b #$01
    sta.b $0C
    lda.b #$78
    sta.b $44
    ldx.w #$0000
SlideMovieGroupLoop21:
    lda.l $EAA36A,x
    inx
    sta.b $0A
    lda.l $EAA36A,x
    inx
    sta.b $0B
    lda.l $EAA36A,x
    inx
    rep #$20
    and.w #$003F
    asl a
    asl a
    asl a
    clc
    adc.w wMovieSpriteX
    sta.b $06
    lda.l $EAA36A,x
    inx
    and.w #$003F
    asl a
    asl a
    asl a
    sta.b $08
    sep #$20
    phx
    lda.b $44
    jsr.w SetSceneObject
    plx
    inc.b $44
    lda.b $44
    cmp.b #$80
    bne SlideMovieGroupLoop21
    rts
SlideMovieGroupEnd:
.ENDS

; Fade eight colors down and three up in each of four
; successive palette rows.
.BANK 42 SLOT 0
.ORG $A3EB
.SECTION "CrossfadeMovieRows" FORCE
CrossfadeMovieRows:
    lda.w $52A0
    cmp.b #$04
    bne CrossfadeMovieRowsAt08
    rts
CrossfadeMovieRowsAt08:
    lda.w $52A0
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b $48
    asl a
    clc
    adc.w #$D280
    sta.b eaStream
    sep #$20
    lda.b $48
    clc
    adc.b #$80
    sta.b $06
    lda.b #$08
    sta.b $07
    lda.b #$D8
    sta.b eaStreamBank
    lda.w $529F
    lsr a
    jsr.w DimScenePalette
    lda.b $48
    clc
    adc.b #$88
    sta.b $06
    lda.b #$03
    sta.b $07
    rep #$20
    lda.b eaStream
    clc
    adc.w #$0010
    sta.b eaStream
    sep #$20
    lda.w $529F
    lsr a
    jsr.w LightenScenePalette
    dec.w $529F
    bne CrossfadeMovieRowsAt60
    lda.b #$40
    sta.w $529F
    inc.w $52A0
CrossfadeMovieRowsAt60:
    rts
CrossfadeMovieRowsEnd:
.ENDS

; Reveal the next of forty entries in table order.
.BANK 42 SLOT 0
.ORG $A49C
.SECTION "ActivateMovieStreak" FORCE
ActivateMovieStreak:
    sep #$20
    lda.w wMovieActivation
    cmp.b #$28
    bcc ActivateMovieStreakAt0A
    rts
ActivateMovieStreakAt0A:
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l $EAA474,x
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    inc.w wMovieVisible,x
    inc.w wMovieActivation
    rts
ActivateMovieStreakEnd:
.ENDS

; Set random even X and staggered heights in multiples
; of five. Read tile variants and clear visibility.
.BANK 42 SLOT 0
.ORG $A4C2
.SECTION "SeedMovieStreaks" FORCE
SeedMovieStreaks:
    stz.b eaSpritesLeft
    stz.b $3C
    ldy.w #$0000
    ldx.w #$0000
SeedMovieStreaksLoop0A:
    lda.b eaSpritesLeft
    clc
    adc.b #$05
    sta.b eaSpritesLeft
    sta.w wEaPointB,y
    jsr.w RollSceneRandom
    and.b #$FE
    sta.w wEaPointA,y
    lda.b #$00
    sta.w $4F44,y
    sta.w $4F94,y
    lda.l $EAA44C,x
    clc
    adc.b #$0A
    sta.w wMovieTile,y
    lda.b #$00
    sta.w wMovieVisible,y
    inx
    iny
    iny
    cpy.w #$0050
    bne SeedMovieStreaksLoop0A
    rts
SeedMovieStreaksEnd:
.ENDS

; Add a fractional step based on Y. Hide until enabled
; and wrap a right-edge crossing to -16.
.BANK 42 SLOT 0
.ORG $A4FE
.SECTION "MoveMovieStreaks" FORCE
MoveMovieStreaks:
    lda.b #$28
    sta.b eaSpritesLeft
    ldx.w #$0000
MoveMovieStreaksLoop07:
    lda.w wEaPointA,x
    sta.b $06
    lda.w $4F44,x
    sta.b $07
    lda.w wEaPointB,x
    sta.b $08
    stz.b $09
    lda.w wMovieVisible,x
    bne MoveMovieStreaksAt21
    lda.b #$E0
    sta.b $08
MoveMovieStreaksAt21:
    lda.b #$2C
    sta.b $0A
    lda.w wMovieTile,x
    sta.b $0B
    stz.b $0C
    lda.b eaSpritesLeft
    clc
    adc.b #$46
    jsr.w SetSceneObject
    lda.w wEaPointB,x
    lsr a
    lsr a
    clc
    adc.b #$0A
    adc.w $4F94,x
    sta.w $4F94,x
    lda.w wEaPointA,x
    adc.b #$00
    sta.w wEaPointA,x
    lda.w $4F44,x
    adc.b #$00
    sta.w $4F44,x
    lda.w wEaPointA,x
    cmp.b #$FC
    bcc MoveMovieStreaksAt6A
    lda.w $4F44,x
    and.b #$80
    bne MoveMovieStreaksAt6A
    lda.b #$F0
    sta.w wEaPointA,x
    lda.b #$FF
    sta.w $4F44,x
MoveMovieStreaksAt6A:
    inx
    inx
    dec.b eaSpritesLeft
    bne MoveMovieStreaksLoop07
    rts
MoveMovieStreaksEnd:
.ENDS

; Wait, request 59, then start the radial object pool.
; Increase brightness and activate patterns over time.
.BANK 42 SLOT 0
.ORG $A56F
.SECTION "BeginThirdSequence" FORCE
BeginThirdSequence:
    ldx.w #$0118
    jsr.w WaitSceneFrames
    lda.b #$59
    jsr.w RequestSceneTrack
    ldx.w #$00A0
    jsr.w WaitSceneFrames
    jsr.w ClearSparkPool
    jsr.w SeedRadialPool
    stz.w wMovieTime
    lda.b #$01
    sta.w wMovieTick
    stz.w wMovieCounter
    lda.b #$5D
    sta.w wMovieLevel
StartRadialFrame:
    jsr.w WaitSceneFrame
    jsr.w TickSceneSparks
    jsr.w MoveRadialPool
    lda.w wMovieTime
    inc a
    sta.w wMovieTime
    cmp.b #$16
    bcc BeginThirdSequenceAt69
    stz.w wMovieTime
    inc.w wMovieTick
    lda.w wMovieTick
    cmp.b #$08
    bcc BeginThirdSequenceAt69
    lda.w wMovieCounter
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    inc.w wMoviePattern,x
    lda.w wMovieCounter
    clc
    adc.b #$19
    sta.w wMovieCounter
    cmp.b #$32
    bcc BeginThirdSequenceAt69
    sec
    sbc.b #$31
    sta.w wMovieCounter
BeginThirdSequenceAt69:
    lda.w wMovieTick
    cmp.b #$10
    bcs BeginThirdSequenceAt72
    sta.b eaBrightness
BeginThirdSequenceAt72:
    lda.w wMovieLevel
    dec a
    cmp.w wMovieTick
    bcs BeginThirdSequenceAt80
    jsr.w SpawnCenterSpark
    lda.b #$3F
BeginThirdSequenceAt80:
    sta.w wMovieLevel
    lda.w wMovieTick
    cmp.b #$3C
    bne StartRadialFrame
    stz.w wMovieTime
    stz.w wMovieTick
    lda.b #$03
    sta.w wMovieLevel
    stz.w wMovieSize
    lda.b #$1C
    sta.w wMovieSpeed
BeginThirdSequenceEnd:
.ENDS

; Grow a centered aperture, take the tint speed down
; to one and keep the radial pool moving.
.BANK 42 SLOT 0
.ORG $A60C
.SECTION "OpenThirdSceneWindow" FORCE
OpenThirdSceneWindow:
    jsr.w WaitSceneFrame
    jsr.w TickSceneSparks
    jsr.w MoveRadialPool
    lda.b #$00
    jsr.w SelectSceneWindow
    lda.w wMovieTime
    sta.b $06
    lda.w wMovieTime
    sta.b $07
    lda.b #$80
    sta.b $08
    lda.b #$70
    sta.b $09
    jsr.w DrawSceneWindow
    lda.w wMovieTick
    inc a
    cmp.b #$0E
    bne OpenThirdSceneWindowAt30
    inc.w wMovieTime
    lda.b #$00
OpenThirdSceneWindowAt30:
    sta.w wMovieTick
    jsr.w OscillateMovieTint
    dec.w wMovieLevel
    bne OpenThirdSceneWindowAt4A
    lda.w wMovieTime
    cmp.b #$1F
    bcs OpenThirdSceneWindowAt4A
    jsr.w SpawnCenterSpark
    lda.b #$03
    sta.w wMovieLevel
OpenThirdSceneWindowAt4A:
    lda.w wMovieTime
    cmp.b #$30
    bne OpenThirdSceneWindow
    stz.w wMovieTime
    stz.w wMovieTick
OpenThirdSceneWindowLoop57:
    jsr.w WaitSceneFrame
    jsr.w MoveRadialPool
    jsr.w OscillateMovieTint
    lda.w wMovieTick
    inc a
    cmp.b #$0E
    bne OpenThirdSceneWindowAt77
    inc.w wMovieTime
    lda.w wMovieSpeed
    cmp.b #$01
    beq OpenThirdSceneWindowAt75
    dec.w wMovieSpeed
OpenThirdSceneWindowAt75:
    lda.b #$00
OpenThirdSceneWindowAt77:
    sta.w wMovieTick
    lda.w wMovieTime
    cmp.b #$23
    bne OpenThirdSceneWindowLoop57
OpenThirdSceneWindowEnd:
.ENDS

; Dim one range, then rotate through six D8 rows.
; Permit patterns to vanish as points return to center.
.BANK 42 SLOT 0
.ORG $A68D
.SECTION "CycleThirdSceneColors" FORCE
CycleThirdSceneColors:
    stz.b eaLayers12
    stz.w wMovieTime
    stz.w wMovieTick
    stz.w wMovieCounter
    stz.w wMovieCounter
UpdateThirdColors:
    jsr.w WaitSceneFrame
    jsr.w MoveRadialPool
    lda.w wMovieCounter
    cmp.b #$80
    bne CycleThirdSceneColorsAt4C
    lda.w wMovieTick
    inc a
    cmp.b #$20
    bne CycleThirdSceneColorsAt49
    lda.w wMovieTime
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    ldy.w #$0000
CycleThirdSceneColorsLoop36:
    lda.l $D8DF00,x
    inx
    sta.w $4099,y
    iny
    cpy.w #$0020
    bne CycleThirdSceneColorsLoop36
    inc.w wMovieTime
    lda.b #$00
CycleThirdSceneColorsAt49:
    sta.w wMovieTick
CycleThirdSceneColorsAt4C:
    lda.w wMovieCounter
    cmp.b #$80
    beq CycleThirdSceneColorsAt6F
    lda.b #$C0
    sta.b $06
    lda.b #$10
    sta.b $07
    ldx.w #$D300
    stx.b eaStream
    lda.b #$D8
    sta.b eaStreamBank
    inc.w wMovieCounter
    lda.w wMovieCounter
    lsr a
    lsr a
    jsr.w DimScenePalette
CycleThirdSceneColorsAt6F:
    lda.w wMovieCounter
    cmp.b #$40
    bne CycleThirdSceneColorsAt79
    inc.w wMovieClearPattern
CycleThirdSceneColorsAt79:
    lda.w wMovieTime
    cmp.b #$06
    beq SweepThirdSceneRays
    brl UpdateThirdColors
CycleThirdSceneColorsEnd:
.ENDS

; Use two triangles from neighboring origins and
; saturate color zero to white.
.BANK 42 SLOT 0
.ORG $A710
.SECTION "SweepThirdSceneRays" FORCE
SweepThirdSceneRays:
    jsr.w WaitSceneFrame
    jsr.w HideSceneObjects
    lda.b #$04
    sta.b eaSub
    stz.w wMovieTime
    lda.b #$01
    sta.w wMovieSize
    jsr.w BlinkMovieObject
    ldy.w #$0000
    sty.w wMovieTick
SweepThirdSceneRaysLoop1B:
    jsr.w WaitSceneFrame
    lda.b #$20
    sta.b eaLayers12
    lda.b #$00
    sta.b eaLayers34
    lda.b #$A6
    sta.b $06
    lda.b #$70
    sta.b $07
    lda.b #$BE
    sta.b $0A
    lda.b #$03
    sta.b $0B
    stz.b $0C
    lda.w wMovieTime
    asl a
    clc
    adc.b #$DE
    jsr.w DrawSceneTriangle
    lda.b #$4A
    sta.b $06
    lda.b #$06
    sta.b $07
    ldx.w #$D214
    stx.b eaStream
    lda.b #$D8
    sta.b eaStreamBank
    lda.w wMovieTime
    asl a
    jsr.w LightenScenePalette
    rep #$20
    lda.w wMovieTick
    cmp.w #$FFFF
    beq SweepThirdSceneRaysAt70
    clc
    adc.w #$0C63
    cmp.w #$8000
    bcc SweepThirdSceneRaysAt70
    lda.w #$FFFF
SweepThirdSceneRaysAt70:
    sta.w wMovieTick
    sta.w wEaPalette
    sep #$20
    jsr.w WaitSceneFrame
    lda.b #$A7
    sta.b $06
    lda.b #$70
    sta.b $07
    lda.b #$BE
    sta.b $0A
    lda.b #$04
    sta.b $0B
    stz.b $0C
    lda.w wMovieTime
    asl a
    asl a
    asl a
    sta.b $38
    lda.b #$3C
    clc
    sbc.b $38
    jsr.w DrawSceneTriangle
    inc.w wMovieTime
    lda.w wMovieTime
    cmp.b #$0A
    beq StartMovieStreaks
    brl SweepThirdSceneRaysLoop1B
SweepThirdSceneRaysEnd:
.ENDS

; Activate streaks at five-tick intervals, scatter sparks
; and scroll BG3 until X reaches 34.
.BANK 42 SLOT 0
.ORG $A7BA
.SECTION "StartMovieStreaks" FORCE
StartMovieStreaks:
    jsr.w WaitSceneFrame
    jsr.w SeedMovieStreaks
    jsr.w WaitSceneFrame
    lda.b #$E0
    sta.b eaFixedColor
    lda.b #$00
    sta.b eaLayers12
    lda.b #$00
    sta.b eaLayers34
    stz.w wMovieTime
    stz.w wMovieTick
    stz.w wMovieCounter
    lda.b #$20
    sta.w wMovieLevel
    stz.w wMovieSize
    stz.w wMovieActivation
    lda.b #$0A
    sta.w wMovieDelay
UpdateMovieStreaks:
    jsr.w WaitSceneFrame
    jsr.w MoveMovieStreaks
    jsr.w TickSceneSparks
    dec.w wMovieDelay
    bne StartMovieStreaksAt44
    jsr.w ActivateMovieStreak
    lda.b #$05
    sta.w wMovieDelay
StartMovieStreaksAt44:
    lda.b eaX3
    cmp.b #$03
    bcs StartMovieStreaksAt54
    lda.w wMovieDelay
    and.b #$01
    beq StartMovieStreaksAt54
    jsr.w SpawnFullSpark
StartMovieStreaksAt54:
    lda.w wMovieTick
    inc a
    cmp.b #$78
    bne StartMovieStreaksAt61
    inc.w wMovieSize
    lda.b #$00
StartMovieStreaksAt61:
    sta.w wMovieTick
    lda.w wMovieCounter
    inc a
    cmp.b #$19
    bne StartMovieStreaksAt74
    rep #$20
    inc.b eaX3
    sep #$20
    lda.b #$00
StartMovieStreaksAt74:
    sta.w wMovieCounter
    lda.w wMovieCounter
    cmp.b #$01
    beq StartMovieStreaksAtB4
    lda.w wMovieLevel
    beq StartMovieStreaksAtB4
    lda.b #$00
    sta.b $06
    lda.b #$60
    sta.b $07
    ldx.w #$D180
    stx.b eaStream
    lda.b #$D8
    sta.b eaStreamBank
    dec.w wMovieLevel
    lda.w wMovieLevel
    jsr.w LightenScenePalette
    lda.b #$E0
    sta.b $06
    lda.b #$20
    sta.b $07
    ldx.w #$D340
    stx.b eaStream
    lda.b #$D8
    sta.b eaStreamBank
    lda.w wMovieLevel
    jsr.w LightenScenePalette
StartMovieStreaksAtB4:
    jsr.w BlinkMovieObject
    lda.b eaX3
    cmp.b #$22
    beq SendFallingSpark
    brl UpdateMovieStreaks
StartMovieStreaksEnd:
.ENDS

; Slide an eight-object group and fade its palette rows.
; Start the falling spark in slot 58, moving down and left.
.BANK 42 SLOT 0
.ORG $A87A
.SECTION "SendFallingSpark" FORCE
SendFallingSpark:
    ldx.w #$FFE0
    stx.w wMovieSpriteX
    stz.w wMovieSpriteTick
    stz.w $52A0
    lda.b #$40
    sta.w $529F
    ldx.w #$0000
SendFallingSparkLoop14:
    phx
    jsr.w WaitSceneFrame
    jsr.w BlinkMovieObject
    jsr.w MoveMovieStreaks
    jsr.w SlideMovieGroup
    plx
    phx
    cpx.w #$006E
    bcc SendFallingSparkAt2B
    jsr.w CrossfadeMovieRows
SendFallingSparkAt2B:
    plx
    inx
    cpx.w #$024E
    bne SendFallingSparkLoop14
    ldx.w #$0074
    lda.b #$02
    sta.w wSparkType,x
    lda.b #$E0
    sta.w wSparkXHigh,x
    stz.w wSparkX,x
    lda.b #$00
    sta.w wSparkYHigh,x
    stz.w wSparkY,x
    rep #$20
    lda.w #$FC00
    sta.w wSparkParameter,x
    sep #$20
    stz.w wMovieActivation
    lda.b #$0A
    sta.w wMovieDelay
FallAcrossScene:
    jsr.w WaitSceneFrame
    jsr.w MoveMovieStreaks
    jsr.w TickSceneSparks
    jsr.w BlinkMovieObject
    jsr.w SlideMovieGroup
    jsr.w CrossfadeMovieRows
    dec.w wMovieDelay
    bne SendFallingSparkAt7B
    lda.b #$0A
    sta.w wMovieDelay
    inc.w wMovieActivation
SendFallingSparkAt7B:
    lda.w wMovieActivation
    cmp.b #$29
    bne FallAcrossScene
SendFallingSparkEnd:
.ENDS

; Dim four palette ranges to black. Disable HDMA and
; blank before restoring the original handler.
.BANK 42 SLOT 0
.ORG $A8FC
.SECTION "FadeThirdScene" FORCE
FadeThirdScene:
    stz.w wMovieTime
    stz.w wMovieTick
DimThirdPalette:
    jsr.w MoveMovieStreaks
    jsr.w SlideMovieGroup
    jsr.w CrossfadeMovieRows
    lda.b #$10
    sta.b $06
    lda.b #$50
    sta.b $07
    ldx.w #$D1A0
    stx.b eaStream
    lda.b #$D8
    sta.b eaStreamBank
    lda.w wMovieTime
    jsr.w DimScenePalette
    lda.b #$80
    sta.b $06
    lda.b #$30
    sta.b $07
    ldx.w #$D280
    stx.b eaStream
    lda.b #$D8
    sta.b eaStreamBank
    lda.w wMovieTime
    jsr.w DimScenePalette
    lda.b #$C0
    sta.b $06
    lda.b #$10
    sta.b $07
    ldx.w #$D260
    stx.b eaStream
    lda.b #$D8
    sta.b eaStreamBank
    lda.w wMovieTime
    jsr.w DimScenePalette
    lda.b #$E0
    sta.b $06
    lda.b #$10
    sta.b $07
    ldx.w #$D340
    stx.b eaStream
    lda.b #$D8
    sta.b eaStreamBank
    lda.w wMovieTime
    jsr.w DimScenePalette
    lda.w wMovieTick
    inc a
    cmp.b #$08
    bne FadeThirdSceneAt78
    inc.w wMovieTime
    lda.b #$00
FadeThirdSceneAt78:
    sta.w wMovieTick
    lda.w wMovieTime
    cmp.b #$20
    bne DimThirdPalette
    lda.b #$01
    sta.b eaBrightness
    jsr.w WaitSceneFrame
    stz.w wEaHdma
    jsr.w WaitSceneFrame
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l NMITIMEN
    rts
FadeThirdSceneEnd:
.ENDS

; Assign fifty objects to four quadrants. Set independent
; X and Y factors and stagger the distance counters.
.BANK 42 SLOT 0
.ORG $A9CB
.SECTION "SeedRadialPool" FORCE
SeedRadialPool:
    sep #$20
    stz.b eaSpritesLeft
    stz.b $3C
    ldx.w #$0000
SeedRadialPoolLoop09:
    inc.b eaSpritesLeft
    lda.b eaSpritesLeft
    and.b #$03
    inc a
    sta.w wMovieQuadrant,x
    lda.b $3C
    sta.w wMovieDistance,x
    clc
    adc.b #$05
    sta.b $3C
    jsr.w RollSceneRandom
    and.b #$FF
    sta.w wMovieSlopeX,x
    jsr.w RollSceneRandom
    and.b #$FF
    sta.w wMovieSlopeY,x
    stz.w wMoviePattern,x
    inx
    cpx.w #$0032
    bne SeedRadialPoolLoop09
    stz.w wMovieClearPattern
    rts
SeedRadialPoolEnd:
.ENDS

; Reduce distance by two per frame. Scale both offsets
; by the squared distance around (120,104).
.BANK 42 SLOT 0
.ORG $AA05
.SECTION "MoveRadialPool" FORCE
MoveRadialPool:
    sep #$20
    stz.b eaSpritesLeft
    ldx.w #$0000
MoveRadialPoolLoop07:
    lda.w wMovieDistance,x
    sta.b $46
    sta.l WRMPYA
    sta.l WRMPYB
    lda.w wMovieQuadrant,x
    dec a
    sta.b $44
    lda.l $004217
    sta.l WRMPYA
    lda.w wMovieSlopeX,x
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.b $38
    stz.b $07
    lda.b $44
    and.b #$01
    beq MoveRadialPoolAt4A
    lda.b #$78
    sec
    sbc.b $38
    sta.b $06
    lda.b #$00
    sbc.b #$00
    sta.b $07
    bra MoveRadialPoolAt57
MoveRadialPoolAt4A:
    lda.b #$78
    clc
    adc.b $38
    sta.b $06
    lda.b #$00
    adc.b #$00
    sta.b $07
MoveRadialPoolAt57:
    lda.w wMovieSlopeY,x
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.b $38
    lda.b $44
    and.b #$02
    beq MoveRadialPoolAt7D
    lda.b #$68
    sec
    sbc.b $38
    sta.b $08
    lda.b #$00
    sbc.b #$00
    sta.b $09
    bra MoveRadialPoolAt8A
MoveRadialPoolAt7D:
    lda.b #$68
    clc
    adc.b $38
    sta.b $08
    lda.b #$00
    adc.b #$00
    sta.b $09
MoveRadialPoolAt8A:
    lda.b #$28
    sta.b $0A
    lda.b $46
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    inc a
    sta.b $0B
    lda.w wMoviePattern,x
    bne MoveRadialPoolAt9F
    stz.b $0B
MoveRadialPoolAt9F:
    stz.b $0C
    lda.b eaSpritesLeft
    jsr.w SetSceneObject
    lda.w wMovieDistance,x
    dec a
    dec a
    sta.w wMovieDistance,x
    cmp.b #$08
    bcs MoveRadialPoolAtBF
    lda.b #$FF
    sta.w wMovieDistance,x
    lda.w wMovieClearPattern
    beq MoveRadialPoolAtBF
    stz.w wMoviePattern,x
MoveRadialPoolAtBF:
    inx
    inc.b eaSpritesLeft
    cpx.w #$0032
    beq MoveRadialPoolAtCA
    brl MoveRadialPoolLoop07
MoveRadialPoolAtCA:
    rts
MoveRadialPoolEnd:
.ENDS
