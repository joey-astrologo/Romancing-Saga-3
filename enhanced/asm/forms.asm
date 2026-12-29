; Event 61E writes 26 over 22 in-place. The remaster retains *both*
; histories. Keep the prior development, book and loadout until the save
; writer can normalize it. Never set flags, join a character or change the
; scenario. D=0 and DBR=7E on the live 4F45 interpreter path.
.DEFINE EarlierForm $1fe0
.DEFINE OldHerman   Buffer+704
ChangeForm:
    lda.w $ef00,y
    php
    cmp.b #26
    bne WriteIndirect
    phx
    ldx.b $8d
    cpx.w #$f000
    bcc NotHerman
    cpx.w #$f300
    bcs NotHerman
    txa
    and.b #$7f
    bne NotHerman
    lda.w $0000,x
    cmp.b #22
    bne NotHerman
    phy
    sta.w EarlierForm
    lda.b #5
    sta.w EarlierForm+1
    lda.w $001b,x
    sta.w EarlierForm+14
    lda.w $001d,x
    sta.w EarlierForm+15
    phx
    ldy.w #0
RememberLevels:
    lda.w $0025,x
    sta.w EarlierForm+2,y
    inx
    iny
    cpy.w #12
    bne RememberLevels
    plx
    ldy.w #0
RememberItems:
    lda.w $003f,x
    sta.w EarlierForm+16,y
    inx
    iny
    cpy.w #16
    bne RememberItems
    ply
NotHerman:
    plx
    lda.b #26
WriteIndirect:
    plp
    sta [$8d]
    rtl

; For another ordinary save of this run, reload the historical record
; and convert the page's one-based equipment back to native slot IDs.
LoadFormer:
    stz.w EarlierForm+1
    ldy.w #$ae4+705
    lda [Ptr],y
    cmp.b #5
    bne NoFormer
    dey
    ldx.w #0
LoadFormerByte:
    lda [Ptr],y
    cpx.w #24
    bcc AssignFormer
    dec a
AssignFormer:
    sta.w EarlierForm,x
    iny
    inx
    cpx.w #32
    bne LoadFormerByte
NoFormer:
    rts

SaveFormer:
    lda.w EarlierForm+1
    cmp.b #5
    bne NoFormer
    lda.b Seen+22
    bne NoFormer
    lda.b #22
    sta.b ProfileID
    stz.w Buffer+1103+22
    stz.w Buffer+1135+22
    ldx.w #15
StageFormer:
    lda.w EarlierForm,x
    sta.w OldHerman,x
    dex
    bpl StageFormer
    rep #$20
    lda.w #704
    sta.b ProfileAt
    lda.w #EarlierForm-9        ; +25 is the live spell book
    sta.b Member
    sep #$20
    lda.b #$7e
    sta.b Member+2
    stz.b Delta
    jsr.w GrowOldLevels
    jmp.w SaveBook

; 800 builds seven reserve records by adding and immediately dismissing
; each other protagonist. It is absent from the remaster's normal starts.
; Track genuine membership separately from the native F4D2 story mask.
TrackMember:
    pha
    phx
    ldx.w $d51b
    cpx.w #$0800
    beq TrackDone
    rep #$20
    and.w #$ff
    tax
    sep #$20
    cpx.w #8
    bcs CheckFormation
    lda.l $c4c728,x
    ora.w Joined
    sta.w Joined
CheckFormation:
    lda.w Restart
    cmp.b #2
    bne TrackDone
    rep #$20
    txa
    asl a
    tax
    lda.l $4d3d00,x
    ora.w $f320
    sta.w $f320
    sep #$20
TrackDone:
    plx
    pla
    clc
    adc.b #$30
    sta.b $8d
    rtl

; 9471 restores equipment defaults after transferring the old set. A
; subsequent restart may therefore bank template gear again. Unrecruited
; characters are ineligible, and we never bank the old custom set twice.
ResetGear:
    ldx.b ProfileAt
    lda.w Buffer+1,x
    cmp.b #4
    beq NoLoadout
    lda.b ProfileID
    cmp.b #8
    bcs GetLoadout
    jsr.w IndexA
    lda.l $c4c728,x
    and.w Joined
    beq NoLoadout
GetLoadout:
    rep #$20
    lda.b ProfileAt
    tay
    lsr a
    lsr a
    tax
    sep #$20
    lda.b #8
    sta.b Position
CopyLoadout:
    lda.l $4d3e00,x
    sta.w Buffer+24,y
    iny
    inx
    dec.b Position
    bne CopyLoadout
NoLoadout:
    rts
