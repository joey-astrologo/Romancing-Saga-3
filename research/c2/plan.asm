; Construct the complete intended header and CRC before touching SRAM.
; Dispatch already checked the destination, global state, pins and confirmation.
Plan:
    ldx.b Row
    lda.b SlotId
    sta.b Head+6
    clc
    adc.b #$31
    sta.b Target+2
    lda.b #$60
    sta.b Target+1
    lda.b #$ff
    sta.b Head+20
    lda.b #33
    sta.b Head+21
    rep #$20
    lda.w #$5352
    sta.b Head
    lda.w #$3258
    sta.b Head+2
    lda.w #$0101
    sta.b Head+4
    lda.w #58
    sta.b Head+12
    lda.w #2730
    sta.b Head+14
    lda.w #1056
    sta.b Head+16
    lda.w #246
    sta.b Head+18
    sep #$20
    lda.l Op
    cmp.b #1
    beq NewFork
    cmp.b #3
    beq NewRoot
    cmp.b #2
    beq Existing
    cmp.b #4
    bne Refuse
    lda.b Rows+15,x
    beq Refuse
    bra Existing
NewRoot:
    lda.b Rows,x
    bne Refuse
    lda.l Donor
    cmp.b #$ff
    bne Refuse
    cmp.l Expect
    bne Refuse
    rep #$20
    lda.l ExpGen
    ora.l ExpLo
    ora.l ExpHi
    bne Refuse
    bra Build
NewFork:
    lda.b Rows,x
    bne Refuse
    lda.l Donor
    cmp.b #3
    bcs Refuse
    cmp.b SlotId
    beq Refuse
    sta.b Head+20
    inc.b Head+7
    jsr.w SelectRow
    lda.b Head+20
    jsr.w Match
    bcc Refuse
    rep #$20
    lda.b Rows+2,x
    sta.b Head+22
    lda.b Rows+4,x
    sta.b Head+24
    lda.b Rows+6,x
    sta.b Head+26
    bra Build
Refuse:
    sep #$20
    clc
    rts
Existing:
    lda.l Donor
    cmp.b #$ff
    bne Refuse
    lda.b SlotId
    jsr.w Match
    bcc Refuse
    lda.b Rows+1,x
    eor.b #$10
    sta.b Target+1
    lda.b Rows+8,x
    sta.b Head+20
    cmp.b #$ff
    beq NoLink
    inc.b Head+7
NoLink:
    rep #$20
    lda.b Rows+2,x
    inc a
    sta.b Head+8
    lda.b Rows+9,x
    sta.b Head+22
    lda.b Rows+11,x
    sta.b Head+24
    lda.b Rows+13,x
    sta.b Head+26
Build:
    lda.b Head+8
    eor.w #$ffff
    sta.b Head+10
    sep #$20
    lda.l Op
    cmp.b #4
    bne Fixture
    ; Prior body is already at Target. Header and trailer are disjoint.
    rep #$20
    lda.l LengthIn
    bne Refuse
    lda.b Target
    sta.b Source
    sep #$20
    lda.b Target+2
    sta.b Source+2
    bra Staged
Fixture:
    rep #$20
    lda.l LengthIn
    cmp.w #4032
    bne Refuse
    lda.w #$4400
    sta.b Source
    sep #$20
    lda.b #$4d
    sta.b Source+2
Staged:
    jsr.w UseSource
    jsr.w CheckBody
    bcc Refuse
    rep #$20
    jsr.w StartCRC
    lda.w #Head
    sta.b Ptr
    stz.b Ptr+2                ; also clears Target low (page aligned)
    lda.w #58
    sta.b Limit
    jsr.w Feed
    sep #$20
    jsr.w UseSource
    rep #$20
    lda.w #4090
    sta.b Limit
    jsr.w Feed
    jsr.w FinishCRC
    lda.b CrcLo
    sta.b SavedLo
    lda.b CrcHi
    sta.b SavedHi
    sep #$20
    sec
    rts
UseSource:
    lda.b Source
    sta.b Ptr
    lda.b Source+1
    sta.b Ptr+1
    lda.b Source+2
    sta.b Ptr+2
    rts

Match:
    cmp.l Expect
    bne Mismatch
    lda.b Rows,x
    cmp.b #1
    bne Mismatch
    rep #$20
    lda.b Rows+2,x
    cmp.l ExpGen
    bne Mismatch
    lda.b Rows+4,x
    cmp.l ExpLo
    bne Mismatch
    lda.b Rows+6,x
    cmp.l ExpHi
    bne Mismatch
    sep #$20
    sec
    rts
Mismatch:
    sep #$20
    clc
    rts
