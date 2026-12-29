; Title preview and actual merge call the same projection. Reads use the
; selected page at Ptr. The destination is private title scratch or fresh
; storage after C0:EDE4. Never inherit story, money reserves or party state.
.DEFINE Goods    $20 ; destination for 256 counts
.DEFINE Cap      $23
.DEFINE Item     $24
.DEFINE Wallet   $1fa0
.DEFINE Stacks   $1fa2
.DEFINE Learned  $1fa3
.DEFINE Box      $1fa4
.DEFINE Pick     $1fa5
.DEFINE Origin   $1fa6
.DEFINE Ink      $1fa8
.DEFINE Number   $1fa9 ; word
.DEFINE Notice   $1fab
.DEFINE Clipped  $1fb0
.DEFINE HeroesReady $1fb2

; D=1E00. Point at a known, freshly selected page and compute the preview.
PreviewGoods:
    lda.b #$7f
    sta.b Goods+2
    rep #$20
    lda.w #$4c00
    sta.b Goods
    sep #$20
    jmp.w Project

; Called as the selected hero finishes the normal C0:EE4E reserve reset.
; Hero, name, specialty, formation and all flags have fresh game values.
BeginCarry:
    ; Displaced terminal loop, X=0 on entry. The C0 stub retains RTS.
ClearNewReserve:
    lda.b #$ff
    sta.w $f561,x
    inx
    cpx.w #$04e0
    bne ClearNewReserve
    stz.w $f560
    php
    rep #$30
    pha
    phx
    phy
    phd
    lda.w #DP
    tcd
    sep #$20
    lda.w $f000
    and.b #7
    jsr.w IndexA
    lda.l $c4c728,x
    sta.w Joined
    lda.w Restart
    cmp.b #1
    bne FinishCarry
    jsr.w FreshScan
    lda.w ReadOnly+DP
    bne LostOrigin
    lda.w ProfileSlot
    jsr.w CompareRow
    bcc LostOrigin
    lda.b #$7e
    sta.b Goods+2
    rep #$20
    lda.w #$f36a
    sta.b Goods
    sep #$20
    jsr.w Project
    jsr.w CarryKnowledge
    ldy.w #$f73
    lda [Ptr],y
    ora.w Joined
    sta.w Joined
    ; Suggest an empty slot when possible. No destination is reserved.
    stz.w Last
SuggestSlot:
    lda.w Last
    jsr.w SelectRow
    lda.b Rows,x
    beq SlotSuggested
    inc.w Last
    lda.w Last
    cmp.b #3
    bcc SuggestSlot
    lda.w ProfileSlot
    sta.w Last
SlotSuggested:
    inc.w Restart
    lda.b #1
    sta.w Eligible
    sta.w Borrowed
    ldx.w #0
    jsr.w FirstJoin
    bra FinishCarry
LostOrigin:
    stz.w Session                ; refuse saves until a clean restart
    lda.b #1
    sta.w Issue
FinishCarry:
    rep #$30
    pld
    ply
    plx
    pla
    plp
    rtl

Project:
    stz.w Clipped
    rep #$20
    ldy.w #58+$111
    lda [Ptr],y
    cmp.w #100
    bcs HaveCash
    lda.w #100
HaveCash:
    sta.w Wallet
    sep #$20
    lda.b Goods+2
    cmp.b #$7e
    bne ReadCounts
    rep #$20
    lda.w Wallet
    sta.w $f31a
    sep #$20
ReadCounts:
    ; Unpack both full-byte islands and the intervening nibble range.
    ldx.w #0
    ldy.w #58+$161
NextCount:
    stz.b Count
    cpx.w #8
    bcc Whole
    cpx.w #$e0
    bcc Nibble
    cpx.w #$f0
    bcc Whole
    bra Nibble
Whole:
    lda [Ptr],y
    iny
    bra Clamp
Nibble:
    txa
    and.b #1
    beq LowCount
    lda [Ptr],y
    lsr a
    lsr a
    lsr a
    lsr a
    iny
    bra Clamp
LowCount:
    lda [Ptr],y
    and.b #15
Clamp:
    cpx.w #$f0
    bcc SmallID
    cpx.w #$ff
    beq SmallID
    phy
    sta.b Cap
    rep #$20
    txa
    clc
    adc.w #$f24-$f0
    tay
    sep #$20
    lda [Ptr],y
    ora.b Cap
    ply
SmallID:
    cmp.l $4d4700,x
    bcc KeepCount
    beq KeepCount
    jsr.w MarkLimit
    lda.l $4d4700,x
KeepCount:
    phy
    txy
    sta [Goods],y
    ply
    inx
    cpx.w #256
    bne NextCount
    ; Add bag stacks with saturation. Count <=99 on both inputs.
    ldy.w #58+$121
BagStack:
    lda [Ptr],y
    jsr.w IndexA
    iny
    lda [Ptr],y
    iny
    phy
    txy
    clc
    adc [Goods],y
    cmp.l $4d4700,x
    bcc StoreBag
    beq StoreBag
    jsr.w MarkLimit
    lda.l $4d4700,x
StoreBag:
    sta [Goods],y
    ply
    cpy.w #58+$161
    bne BagStack
    jsr.w BankGear
    stz.w Stacks
    ldy.w #255
HowMany:
    lda [Goods],y
    beq EmptyStack
    inc.w Stacks
EmptyStack:
    dey
    bpl HowMany

    stz.w Learned
    ldy.w #58+$28d
    ldx.w #0
ArtBits:
    lda [Ptr],y
    and.l $4d46e0,x
    sta.b Count
    lda.b Goods+2
    cmp.b #$7e
    bne CountBits
    lda.b Count
    ora.w $f50a,x
    sta.w $f50a,x
CountBits:
    lda.b Count
    beq NextArt
BitLoop:
    lsr a
    bcc ClearArt
    inc.w Learned
ClearArt:
    cmp.b #0
    bne BitLoop
NextArt:
    iny
    inx
    cpx.w #32
    bne ArtBits
    rts

MarkLimit:
    lda.l $4d4700,x
    beq NoRoom
    lda.b #1
    sta.w Clipped
NoRoom:
    rts

BankGear:
    ; 800 fills seven extra reserves. Count only actual prior members.
    ; Preview and play both use the source page's own join history.
    ldy.w #$f73
    lda [Ptr],y
    sta.b Item
    stz.w HeroesReady
    ldy.w #$ae4+1
EquipRow:
    lda [Ptr],y
    beq NextIdentity
    cmp.b #4
    beq NextIdentity
    cpy.w #$ae4+257
    bcs CountMember
    dey
    lda [Ptr],y
    iny
    jsr.w IndexA
    lda.l $c4c728,x
    and.b Item
    beq NextIdentity
CountMember:
    inc.w HeroesReady
    rep #$20
    tya
    clc
    adc.w #23
    tay
    sep #$20
    lda.b #8
    sta.b Count
EquipSlot:
    lda [Ptr],y
    beq AdvanceGear
    dec a
    jsr.w IndexA
    phy
    txy
    lda [Goods],y
    cmp.l $4d4700,x
    bcs LimitedGear
    inc a
    sta [Goods],y
    bra Banked
LimitedGear:
    jsr.w MarkLimit
Banked:
    ply
AdvanceGear:
    iny
    dec.b Count
    bne EquipSlot
    ; The cursor now points at the next ordinal.
    iny
    bra MoreGear
NextIdentity:
    rep #$20
    tya
    clc
    adc.w #32
    tay
    sep #$20
MoreGear:
    cpy.w #$ee4+1
    bne EquipRow
    rts
