; Scan before any mutation. X = row offset, active side encoded as 60 or 70.
; Row bytes 0..15: state, side, generation(2), CRC(4), referenced slot,
; referenced generation(2), referenced CRC(4), previous-present flag.
Scan:
    stz.b SlotId
ScanNext:
    lda.b SlotId
    jsr.w SelectRow
    lda.b SlotId
    clc
    adc.b #$31
    sta.b Ptr+2
    stz.b Ptr
    lda.b #$60
    sta.b Ptr+1
    jsr.w Validate
    sta.b First
    cmp.b #1
    bne CheckSecond
    jsr.w Remember
CheckSecond:
    lda.b #$70
    sta.b Ptr+1
    jsr.w Validate
    sta.b Second
    ldx.b Row
    jsr.w Choose
    ldx.b Row
    sta.b Rows,x
    cmp.b #2
    bcc NextSlot
    inc.b ReadOnly
    cmp.b #3
    bcc NextSlot
    ; Erase all selected metadata for conflicts and unsupported schemas.
    ldy.w #15
ClearChoice:
    stz.b Rows+1,x
    inx
    dey
    bne ClearChoice
NextSlot:
    inc.b SlotId
    lda.b SlotId
    cmp.b #3
    bne ScanNext
    rts

Remember:
    ldx.b Row
    lda.b Ptr+1
    sta.b Rows+1,x
    rep #$20
    ldy.w #8
    lda [Ptr],y
    sta.b Rows+2,x
    lda.b CrcLo
    sta.b Rows+4,x
    lda.b CrcHi
    sta.b Rows+6,x
    ldy.w #22
    lda [Ptr],y
    sta.b Rows+9,x
    iny
    iny
    lda [Ptr],y
    sta.b Rows+11,x
    iny
    iny
    lda [Ptr],y
    sta.b Rows+13,x
    sep #$20
    ldy.w #20
    lda [Ptr],y
    sta.b Rows+8,x
    rts

Choose:
    lda.b First
    cmp.b #4
    beq UnknownCopy
    lda.b Second
    cmp.b #4
    beq UnknownCopy
    cmp.b #1
    bne Other
    lda.b First
    cmp.b #1
    beq Both
    jsr.w Remember
    lda.b First
    bra Single
Other:
    lda.b First
    cmp.b #1
    beq HaveFirst
    ora.b Second
    rts
HaveFirst:
    lda.b Second
Single:
    beq Normal
    lda.b #2
    rts
UnknownCopy:
    lda.b #4
    rts
Normal:
    lda.b #1
    rts
Both:
    ; Same origin and exactly adjacent generations, including FFFF -> 0000.
    ldy.w #20
    lda [Ptr],y
    cmp.b Rows+8,x
    bne Conflict
    rep #$20
    ldy.w #22
    lda [Ptr],y
    cmp.b Rows+9,x
    bne Conflict16
    iny
    iny
    lda [Ptr],y
    cmp.b Rows+11,x
    bne Conflict16
    iny
    iny
    lda [Ptr],y
    cmp.b Rows+13,x
    bne Conflict16
    ldy.w #8
    lda [Ptr],y
    sec
    sbc.b Rows+2,x
    cmp.w #$ffff
    beq KeepFirst
    cmp.w #1
    bne Conflict16
    sep #$20
    jsr.w Remember
KeepFirst:
    sep #$20
    inc.b Rows+15,x
    bra Normal
Conflict16:
    sep #$20
Conflict:
    lda.b #5
    rts

Protect:
    lda.b ReadOnly
    bne DoneLocks
    stz.b SlotId
LockNext:
    lda.b SlotId
    jsr.w SelectRow
    lda.b Rows,x
    beq AdvanceLock
    lda.b #3
    sta.b Count
TraceLink:
    lda.b Rows+8,x
    cmp.b #$ff
    beq AdvanceLock
    dec.b Count
    beq BrokenLink             ; third edge must repeat a node
    phx
    jsr.w IndexA
    lda.b #1
    sta.b Locks,x
    txa
    jsr.w SelectRow
    ply
    lda.b Rows,x
    cmp.b #1
    bne BrokenLink
    rep #$20
    lda.w Rows+9,y
    cmp.b Rows+2,x
    bne Broken16
    lda.w Rows+11,y
    cmp.b Rows+4,x
    bne Broken16
    lda.w Rows+13,y
    cmp.b Rows+6,x
    bne Broken16
    sep #$20
    bra TraceLink
AdvanceLock:
    inc.b SlotId
    lda.b SlotId
    cmp.b #3
    bne LockNext
DoneLocks:
    rts
Broken16:
    sep #$20
BrokenLink:
    inc.b ReadOnly
    rts
