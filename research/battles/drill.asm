; Standalone disposable playtest overlays only. After Continue, enqueue
; one native encounter on map 769. The reserve swap prevents re-entry.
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
.ORG $1600
Stage:
    .IFDEF Combined
        ; Practice only. Leave the field and the menu available until R.
        lda.b $01
        bit.b #$10
        beq Original
        jsr Practice
        bcc Original
        lda.w $D6BD
        cmp.b #$FF
        beq CheckRoster
Original:
        lda.w $D6BD
        cmp.b #$18
        rtl
CheckRoster:
    .ELSE
    lda.w $D6BD
    cmp.b #$FF
    bne Original
    rep #$20
    lda.w $D0A7
    cmp.w #$0301
    sep #$20
    bne Original
    .ENDIF
    lda.w $F323
    cmp.b #$01
    bne Original
    lda.w $F319
    cmp.b #$06
    bne Original
    .IFDEF Combined
        lda.w $F31A
        cmp.b #<(First+2)
        beq ShortParty
    .ENDIF
    phx
    ldx.w #$0006
Copy:
    lda.l $540000+Roster,x
    sta.w $F322,x
    dex
    bpl Copy
    plx
    lda.b #Members
    sta.w $F319
    rep #$20
    lda.w #Known
    .IFDEF Combined
        bra KnownSet
ShortParty:
        lda.b #4
        sta.w $F319
        rep #$20
        lda.w #$051A
        sta.w $F322
        lda.w #$0201
        sta.w $F324
        lda.w #$FF00
        sta.w $F326
        lda.w #$0010
KnownSet:
    .ENDIF
    sta.w $F52A
    stz.w $F52C
    lda.w #$0002
    sta.w $D6BB
    lda.w #$2319
    sta.w $D6BD
    lda.w #$00FF
    sta.w $D6BF
    sta.w $D6CD
    sep #$20
    .IFDEF Combined
        lda.w $F319
        cmp.b #4
        bne FullParty
        lda.b #0
        bra Selected
FullParty:
    .ENDIF
    lda.b #Magic
    .IFDEF Combined
Selected:
    .ENDIF
    sta.w $F52E
    stz.w $D0A4
    .IFDEF Combined
        jmp Original
    .ELSE
Original:
    lda.w $D6BD
    cmp.b #$18
    rtl
    .ENDIF
Roster:
    .IF Delta == 1
        .db $1A,5,1,2,0,255,255
    .ELSE
        .db $04,5,1,2,3,4,0
    .ENDIF
Casters:
    .IFDEF Combined
        jsr InRound
        bcc List
    .ENDIF
    lda.b $26
    cmp.b #$01
    bne List
    rep #$20
    lda.w #10000
    sta.w $2014
    sta.w $2016
    sta.w $2094
    sta.w $2096
    sep #$20
    lda.b #$02
    sta.b $53
    ldx.w #$0200
Setup:
    lda.b #$80
    sta.w $22D8,x
    lda.b #$18
    sta.w $22AA,x
    rep #$20
    txa
    sec
    sbc.w #$0080
    tax
    sep #$20
    bpl Setup
List:
    ldx.w #$14ED
    stx.b $A2
    rtl
Draw:
    .IFDEF Combined
        jsr InRound
        bcc Decide
    .ENDIF
    lda.b $26
    cmp.b #$01
    bne Decide
    phx
    ldx.w #180
    stx.b $14
    plx
Decide:
    lda.b #$10
    sta.b $40
    rtl
Physical:
    .IFDEF Combined
        jsr InRound
        bcc Show
        lda.w $F31A
        cmp.b #<(First+1)
        bne Show
    .ENDIF
    lda.b $26
    cmp.b #$01
    bne Show
    lda.b #$01
    sta.w $159F
    sta.w $15AE
Show:
    lda.b #$17
    jml $FEB839

.IFDEF Combined
; Restrict first-round controls to the three marked starts in this room.
; All reads use the live party, including the switch to Commander Mode.
InRound:
    lda.w $F323
    cmp.b #5
    bne Outside
Practice:
    rep #$20
    lda.w $D0A7
    cmp.w #$0301
    bne Clear
    lda.w $F31A
    sec
    sbc.w #First
    cmp.w #3
    bcs Clear
    sep #$20
    sec
    rts
Clear:
    sep #$20
Outside:
    clc
    rts
.ENDIF
