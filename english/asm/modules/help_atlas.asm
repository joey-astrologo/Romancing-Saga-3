; Private two-row menu paging. M8/X16/DB=7E.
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
; $456800 indexed by 8*ability. Format mode, dual, two 24-bit pages.
; $4567c0 supplies the two fixed-width native map runs.
.ORG $6000
Draw:
    lda.b $77
    cmp.b #$45
    bne Delegate
    lda.b $06
    cmp.b #13
    bne Delegate
    rep #$20
    lda.b $75
    cmp.w #$67c0
    beq Matched
    cmp.w #$67ce
    beq Matched
    sep #$20
Delegate:
    jml $ebf300
Matched:
    sep #$20
    php
    phx
    phy
    jsr Active
    bcc Decline
    lda.w $3d99
    bpl First
    inx
    inx
    inx
First:
    lda.l $456804,x
    sta.b $7a
    rep #$20
    lda.l $456802,x
    sta.b $78
    lda.b $0a
    clc
    adc.w #832
    sta.b $06
    ldx.b $0a
    ldy.w #0
    lda.b $0a
    beq StartRow
    ldy.w #416
StartRow:
    jsr Expand
    ply
    plx
    plp
    sec
    rtl
Decline:
    ply
    plx
    plp
    bra Delegate

Active:
    lda.w $3d7f
    cmp.b #3
    beq Check
    cmp.b #4
    bne Inactive
Check:
    lda.w $3d97
    cmp.b #$d3
    bne Inactive
    lda.w $3d9a
    cmp.w $0906
    bne Inactive
    rep #$20
    lda.w $3d98
    and.w #255
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $456800,x
    cmp.w $3d7f
    bne Inactive
    sec
    rts
Inactive:
    clc
    rts

.ORG $6100
Tick:
    cmp.b #1
    bne Idle
    rtl
Idle:
    php
    rep #$20
    pha
    phx
    sep #$20
    jsr Active
    bcc Wait
    lda.l $456801,x
    beq Wait
    lda.w $3728
    cmp.b #$ff
    bne Wait
    lda.w $3d99
    inc a
    sta.w $3d99
    and.b #$7f
    cmp.b #120
    bcc Wait
    lda.w $3d99
    eor.b #$80
    and.b #$80
    sta.w $3d99
    rep #$20
    lda.w #832
    sta.w $372a
    lda.w #$3bb0
    sta.w $3728
Wait:
    rep #$20
    plx
    lda.b $04,s
    cmp.w #$411c
    bne Spells
    lda.w #$40e4
    bra Return
Spells:
    lda.w #$562e
Return:
    sta.b $04,s
    pla
    plp
    rtl

.ORG $6200
Lookup:
    php
    phx
    lda.w $3d7f
    cmp.b #3
    beq Search
    cmp.b #4
    bne Native
Search:
    rep #$20
    txa
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $456800,x
    cmp.w $3d7f
    beq Found
    jsr Clear
    bra Native
Found:
    lda.w $3d97
    cmp.b #$d3
    bne Reset
    lda.b $01,s
    cmp.w $3d98
    bne Reset
    lda.w $0906
    cmp.w $3d9a
    bne Reset
    lda.w $3d99
    clc
    adc.b #4
    sta.w $3d99
    bra Native
Reset:
    lda.b #$d3
    sta.w $3d97
    lda.b $01,s
    sta.w $3d98
    lda.w $0906
    sta.w $3d9a
    ; C5:38D5 uses the vertical pad bits. Cursor draws enter the idle
    ; loop one frame earlier than initial menu entry.
    lda.b $04
    and.b #$0c
    beq Opening
    lda.b #1
    bra SetClock
Opening:
    lda.b #2
SetClock:
    sta.w $3d99
Native:
    plx
    plp
    lda.l $fe94c3,x
    rtl

.ORG $6280
Clear:
    stz.w $3d97
    stz.w $3d98
    stz.w $3d99
    stz.w $3d9a
    rts

.ORG $6300
; Secondary queue. Low plane only, straight from cartridge to VRAM.
Transfer:
    rep #$20
    lda.w $3728
    cmp.w #$3bb0
    bne Normal
    lda.w $372a
    cmp.w #832
    bne Normal
    sep #$20
    phx
    jsr Active
    bcc NoMatch
    rep #$20
    lda.l $004218
    and.w #$8fb0
    beq Upload
    sep #$20
    lda.w $3d99
    eor.b #$80
    ora.b #119
    sta.w $3d99
    bra Done
NoMatch:
    plx
Normal:
    sep #$20
    lda.b #1
    sta.l $004300
    clc
    rtl
Upload:
    lda.w #$1800
    sta.l $004300
    sep #$20
    lda.b #0
    sta.l $002115
    lda.w $3d99
    bpl Send
    inx
    inx
    inx
Send:
    lda.l $456804,x
    sta.l $004304
    rep #$20
    lda.l $456802,x
    sta.l $004302
    lda.w #832
    sta.l $004305
    lda.w #$3bb0
    sta.l $002116
    sep #$20
    lda.b #1
    sta.l $00420b
    lda.b #$80
    sta.l $002115
Done:
    lda.b #$ff
    sta.w $3728
    plx
    sec
    rtl

.ORG $63a0
Leave:
    sta.w $3fde
    sta.w $3dde
    php
    pha
    lda.b $06,s
    cmp.b #2
    bne Exit
    jsr Clear
Exit:
    pla
    plp
    rtl

.ORG $63c0
Enter:
    jsr Clear
    lda.b #1
    sta.w $3d7f
    rtl

.ORG $63d0
Descriptor:
    phx
    jsr Active
    bcc Old
    rep #$20
    lda.w #$67c0
    sta.b $75
    lda.w #27
    sta.b $38
    sep #$20
    lda.b #$45
    bra Set
Old:
    lda.b #$fd
Set:
    sta.b $77
    plx
    rtl

.ORG $6400
Expand:
    lda [$78],y
    and.w #$ff
    sta.w $2b28,x
    iny
    lda [$78],y
    and.w #$ff
    sta.w $2b2a,x
    iny
    lda [$78],y
    and.w #$ff
    sta.w $2b2c,x
    iny
    lda [$78],y
    and.w #$ff
    sta.w $2b2e,x
    iny
    lda [$78],y
    and.w #$ff
    sta.w $2b30,x
    iny
    lda [$78],y
    and.w #$ff
    sta.w $2b32,x
    iny
    lda [$78],y
    and.w #$ff
    sta.w $2b34,x
    iny
    lda [$78],y
    and.w #$ff
    sta.w $2b36,x
    iny
    txa
    clc
    adc.w #16
    tax
    cpx.b $06
    bcc Expand
    rts
