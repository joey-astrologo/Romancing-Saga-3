; English rendering and dispatch routines, grouped by original program bank.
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
.DEFINE Tavern_Call_41581F $41581F
.DEFINE Tavern_Call_532C00 $532C00
.DEFINE Tavern_Call_534700 $534700
.DEFINE Tavern_Call_556000 $556000
.DEFINE Tavern_Call_556003 $556003
.DEFINE Tavern_Call_556100 $556100
.DEFINE Tavern_Call_5D1000 $5D1000
.DEFINE Tavern_Call_5D3380 $5D3380
.DEFINE Tavern_Call_5DCB80 $5DCB80
.DEFINE Tavern_Call_6B0B24 $6B0B24
.DEFINE Tavern_Call_6B0B80 $6B0B80
.DEFINE Tavern_Call_746EA0 $746EA0
.DEFINE Tavern_Call_FA5B10 $FA5B10

; Tavern   $542000..$542028
.ORG $2000
Tavern_542000:
    cmp.b #$56
    bcc 75 ; to $54204F
    cmp.b #$EF
    bne Tavern_54204B
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs 52 ; to $542045
    lda.b $78
    sec
    sbc.w #$8801
    cmp.w #$0600
    bcs 41 ; to $542045
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $E15B40,x
    bra 0 ; to $542029

; Tavern   $54204B..$54204E
.ORG $204B
Tavern_54204B:
    bcc Tavern_54209B
    bcs -8 ; to $542047

; Tavern   $54209B..$54209E
.ORG $209B
Tavern_54209B:
    jml.l Tavern_Call_746EA0

; Tavern   $5420A0..$5420C6
.ORG $20A0
Tavern_5420A0:
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs Path_5420C1
    lda.b $78
    dec a
    sec
    sbc.w #$5800
    bcc Path_5420C1
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $51A120,x
    jml.l Tavern_Call_41581F
Path_5420C1:
    sep #$20
    jml.l Tavern_Call_FA5B10

; Tavern   $5420C7..$5420D7
.ORG $20C7
Tavern_5420C7:
    cmp.b #$4F
    bne -71 ; to $542084
    bra Tavern_5420D8
    cmp.b #$4D
    bne Tavern_5420C7
    jmp.w Tavern_5420A0
    jml.l Tavern_Call_5D1000

; Tavern   $5420D8..$5420F7
.ORG $20D8
Tavern_5420D8:
    rep #$20
    lda.b $8D
    cmp.w #$0010
    bcs -95 ; to $542082
    lda.b $78
    dec a
    cmp.w #$1000
    bcc -103 ; to $542082
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $743FD0,x
    jml.l Tavern_Call_6B0B24

; Tavern   $542100..$54212F
.ORG $2100
Tavern_542100:
    cmp.b #$53
    bne Tavern_542180
    rep #$20
    lda.w $D520
    cmp.w #$161F
    beq Path_542113
    cmp.w #$173D
    bne Path_54218C
Path_542113:
    ldx.w #$0000
Path_542116:
    lda.w $D51D
    cmp.l $542800,x
    beq 17 ; to $542130
    txa
    clc
    adc.w #$000A
    tax
    cpx.w #$00F0
    bcc Path_542116
    sep #$20
    jml.l Tavern_Call_556000

; Tavern   $542180..$54218F
.ORG $2180
Tavern_542180:
    cmp.b #$4F
    beq Path_542188
    jml.l Tavern_Call_556003
Path_542188:
    jml.l Tavern_Call_6B0B80
Path_54218C:
    jml.l Tavern_Call_532C00

; Tavern   $542352..$542355
.ORG $2352
Tavern_542352:
    jml.l Tavern_Call_556100

; Tavern   $542370..$542373
.ORG $2370
Tavern_542370:
    jml.l Tavern_Call_534700

; Tavern   $5423F0..$5423F3
.ORG $23F0
Tavern_5423F0:
    jml.l Tavern_Call_5D3380

; Tavern   $5423F8..$5423FB
.ORG $23F8
Tavern_5423F8:
    jml.l Tavern_Call_5DCB80
