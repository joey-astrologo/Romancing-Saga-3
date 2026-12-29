; Gold chapter heading, cream body, green selection and control strip.
; Background colors match across normal text and accent text.
PanelColors:
    .DW 0,$20C5,0,$639D
    .DSB 24,0
    .DW 0,$3DE7,0,$7FFF
    .DSB 24,0
    .DW 0,$20C5,0,$373F
    .DSB 24,0
    .DW 0,$373F,0,$1483
    .DSB 24,0

Paint:
    rep #$20
    ldx.w #766
    lda.w #$3180
ClearBox:
    sta.l $7f4800,x
    dex
    dex
    bpl ClearBox
    sep #$20
    lda.b #$39
    sta.w Ink
    ldx.w #Caption
    ldy.w #64+6
    jsr.w Print
    ldx.w #SaveHint
    ldy.w #64+36
    jsr.w Print
    lda.b #$31
    sta.w Ink
    lda.w Box
    cmp.b #2
    bcc ListPages
    beq PreviewPage
    jsr.w UndoPage
    jmp.w ShowPanel
PreviewPage:
    jsr.w Summary
    jmp.w ShowPanel
ListPages:
    ldx.w #SelectSource
    ldy.w #3*64+6
    jsr.w Print
    stz.w Number
    ldy.w #5*64+6
    jsr.w DrawSlot
    inc.w Number
    ldy.w #6*64+6
    jsr.w DrawSlot
    inc.w Number
    ldy.w #7*64+6
    jsr.w DrawSlot

    lda.b #$39
    sta.w Ink
    lda.w DP+ReadOnly
    beq ActionHint
    ldx.w #NoWriting
    bra ShowHint
ActionHint:
    lda.w Notice
    asl a
    jsr.w IndexA
    rep #$20
    lda.l $4d0000+Notes,x
    tax
    sep #$20
ShowHint:
    ldy.w #9*64+6
    jsr.w Print
    ldx.w #Controls
    ldy.w #10*64+6
    jsr.w Print
    jmp.w ShowPanel

DrawSlot:
    lda.b #$31
    sta.w Ink
    lda.w Number
    cmp.w Pick
    bne NormalLine
    lda.b #$35
    sta.w Ink
    rep #$20
    tya
    tax
    lda.w #$3580
    phy
    ldy.w #26
ColorBar:
    sta.l $7f4800,x
    inx
    inx
    dey
    bne ColorBar
    ply
    sep #$20
NormalLine:
    phy
    ldx.w #SlotWord
    jsr.w Print
    lda.w Number
    jsr.w SlotDigit
    lda.w Number
    asl a
    asl a
    asl a
    asl a
    jsr.w IndexA
    lda.w DP+Rows,x
    beq FreeLine
    dec a
    cmp.b #2
    bcs CorruptLine
    lda.w Number
    clc
    adc.b #$31
    sta.w DP+Ptr+2
    lda.w DP+Rows+1,x
    sta.w DP+Ptr+1
    stz.w DP+Ptr
    phx
    phy
    phd
    ldx.w #DP
    phx
    pld
    ldy.w #60
    lda [Ptr],y
    pld
    ply
    cmp.b #8
    bcs UnknownHero
    asl a
    jsr.w IndexA
    rep #$20
    lda.l $4d0000+Heroes,x
    tax
    sep #$20
    bra DrawName
UnknownHero:
    ldx.w #UnknownName
DrawName:
    iny
    iny
    iny
    iny
    jsr.w Print
    plx
    ply
    rep #$20
    tya
    clc
    adc.w #38
    tay
    sep #$20
    lda.w DP+Rows,x
    cmp.b #2
    beq ShowDamaged
    ldx.w #SavedWord
    bra Detail
FreeLine:
    ldx.w #FreeWord
    bra StatusOnly
CorruptLine:
    ldx.w #BadWord
StatusOnly:
    pla
    pla
    iny
    iny
    iny
    iny
    bra Detail
ShowDamaged:
    ldx.w #ReadWord
    bra Detail
Detail:
    jsr.w Print
    rts
SlotDigit:
    clc
    adc.b #$91
    tyx
    sta.l $7f4800,x
    iny
    iny
    rts

Summary:
    ldx.w #FromSlot
    ldy.w #3*64+6
    jsr.w Print
    lda.w Origin
    jsr.w SlotDigit
    ldy.w #4*64+6
    ldx.w #Cash
    jsr.w Print
    rep #$20
    lda.w Wallet
    sta.w Number
    sep #$20
    jsr.w Decimal
    ldy.w #5*64+6
    ldx.w #Types
    jsr.w Print
    lda.w Stacks
    jsr.w Small
    ldy.w #6*64+6
    ldx.w #Arts
    jsr.w Print
    lda.w Learned
    jsr.w Small
    ldy.w #7*64+6
    ldx.w #Skills
    jsr.w Print
    lda.w HeroesReady
    jsr.w Small
    lda.b #$39
    sta.w Ink
    ldx.w #Limits
    lda.w Clipped
    beq ShowLimits
    ldx.w #Capped
ShowLimits:
    ldy.w #9*64+6
    jsr.w Print
    ldx.w #BeginText
    ldy.w #10*64+6
    jmp.w Print

Small:
    sta.w Number
    stz.w Number+1
Decimal:
    rep #$20
    ldx.w #10000
    stx.w $1fac
    ldx.w #0
    stx.w $1fae
    tyx
DigitStart:
    lda.w #$3190
    sta.l $7f4800,x
    lda.w Number
DigitMinus:
    cmp.w $1fac
    bcc DigitDone
    sbc.w $1fac
    sta.w Number
    lda.l $7f4800,x
    inc a
    sta.l $7f4800,x
    lda.w Number
    bra DigitMinus
DigitDone:
    lda.l $7f4800,x
    cmp.w #$3190
    bne Significant
    lda.w $1fae
    cmp.w #8
    beq Significant
    bit.w #$8000
    bne Significant
    lda.w #$3180
    sta.l $7f4800,x
    bra AdvanceDigit
Significant:
    lda.w $1fae
    ora.w #$8000
    sta.w $1fae
AdvanceDigit:
    inx
    inx
    inc.w $1fae
    inc.w $1fae
    lda.w $1fae
    and.w #$ff
    cmp.w #10
    beq DigitsDone
    phx
    tax
    lda.l $4d0000+Powers,x
    sta.w $1fac
    plx
    bra DigitStart
DigitsDone:
    sep #$20
    rts
Powers:
    .DW 10000,1000,100,10,1
UndoPage:
    ldx.w #UndoText
    ldy.w #3*64+6
    jsr.w Print
    lda.w Origin
    jsr.w SlotDigit
    ldx.w #UndoEffect
    ldy.w #5*64+6
    jsr.w Print
    ldx.w #UndoNote
    ldy.w #6*64+6
    jsr.w Print
    lda.b #$39
    sta.w Ink
    ldx.w #UndoKeys
    ldy.w #9*64+6
    jmp.w Print

HintText:     .DB " X NEW GAME+",0
Caption:      .DB "NEW GAME+",0
SaveHint:    .DB "SAVE LATER",0
SelectSource: .DB "CHOOSE A SAVE TO INHERIT",0
SlotWord:     .DB " SLOT ",0
FreeWord:     .DB "EMPTY",0
BadWord:      .DB "UNAVAILABLE",0
SavedWord:    .DB "SAVED",0
ReadWord:     .DB "READ",0
UnknownName:  .DB "UNKNOWN",0
Controls:     .DB "A VIEW    B BACK    Y UNDO",0
NoWriting:    .DB "READ ONLY / CHECK SAVES",0
FromSlot:     .DB "INHERIT FROM SLOT ",0
Cash:         .DB "PARTY GOLD           ",0
Types:        .DB "STORAGE TYPES        ",0
Arts:         .DB "ARTS AND EVASIONS    ",0
Skills:       .DB "PAST MEMBERS         ",0
Limits:       .DB "FRESH STORY / ITEMS STORED",0
Capped:       .DB "FRESH STORY / GOODS CAPPED",0
BeginText:    .DB "A CHOOSE HERO      B BACK",0
UndoText:     .DB "UNDO LAST SAVE IN SLOT ",0
UndoEffect:   .DB "MAKE THE PRIOR SAVE ACTIVE",0
UndoNote:     .DB "KEEP THE CURRENT AS BACKUP",0
UndoKeys:     .DB "A RESTORE        B CANCEL",0
Notes:        .DW Nav,EmptyError,EmptyError,NoUndo,UndoDone
Nav:          .DB "UP / DOWN TO SELECT",0
EmptyError:   .DB "CHOOSE AN AVAILABLE SLOT",0
NoUndo:       .DB "NO SAFE BACKUP TO RESTORE",0
UndoDone:     .DB "PRIOR SAVE RESTORED",0
Heroes:       .DW H0,H1,H2,H3,H4,H5,H6,H7
H0:           .DB "JULIAN",0
H1:           .DB "ELLEN",0
H2:           .DB "SARAH",0
H3:           .DB "THOMAS",0
H4:           .DB "KHALID",0
H5:           .DB "MIKHAIL",0
H6:           .DB "MONIKA",0
H7:           .DB "KATARINA",0
