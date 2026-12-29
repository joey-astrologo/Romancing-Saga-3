; RS3N v5. Derived from the 8C2 validation rules. All 47 template IDs
; have storage. Party leader, slot identity and counts are checked separately.
; Validate at Ptr. No untrusted lengths or unchecked ID indexing.
; 0 erased, 1 good, 3 torn or bad CRC, 4 unsupported (including unsafe fields).
Validate:
    rep #$20
    ldy.w #4094
    lda [Ptr],y
    cmp.w #$a55a
    beq Marked
    cmp.b Fill
    bne Torn
Erased:
    dey
    dey
    lda [Ptr],y
    cmp.b Fill
    bne Torn
    cpy.w #0
    bne Erased
    sep #$20
    lda.b #0
    rts
Torn:
    sep #$20
    lda.b #3
    rts
Marked:
    ldy.w #0
    lda [Ptr],y
    cmp.w #$5352
    bne Unknown
    iny
    iny
    lda [Ptr],y
    cmp.w #$4e33
    bne Unknown
    iny
    iny
    lda [Ptr],y
    cmp.w #$0105
    beq VersionOK
    sep #$20
    inc.b ReadOnly             ; never add v5 to a foreign Enhanced board
    bra Unknown
VersionOK:
    jsr.w FullCRC
    lda [Ptr],y
    cmp.b CrcLo
    bne Torn
    iny
    iny
    lda [Ptr],y
    cmp.b CrcHi
    bne Torn
    ldy.w #8
    lda [Ptr],y
    iny
    iny
    eor [Ptr],y
    cmp.w #$ffff
    bne Unknown
    iny
    iny
    lda [Ptr],y
    cmp.w #58
    bne Unknown
    iny
    iny
    lda [Ptr],y
    cmp.w #2730
    bne Unknown
    iny
    iny
    lda [Ptr],y
    cmp.w #1056
    bne Unknown
    iny
    iny
    lda [Ptr],y
    cmp.w #246
    beq Identity
Unknown:
    sep #$20
    lda.b #4
    rts
Identity:
    sep #$20
    ldy.w #6
    lda [Ptr],y
    cmp.b SlotId
    bne Unknown
    iny
    lda [Ptr],y
    cmp.b #2
    bcs Unknown
    sta.b Kind
    ldy.w #20
    lda [Ptr],y
    cmp.b #$ff                  ; v5 has no dependency fields
    bne Unknown
    iny
    lda [Ptr],y
    cmp.b #33
    bne Unknown
    iny
Padding:
    lda [Ptr],y
    bne Unknown
    iny
    cpy.w #58
    bne Padding
    jsr.w CheckBody
    bcc Unknown
    jsr.w CheckProfiles
    bcc Unknown
    lda.b #1
    rts

; Slot-seeded stock checksum. Carry propagates within each group of four.
InnerSum:
    lda.b SlotId
    rep #$20
    and.w #$ff
    inc a
    ldy.w #60
Group:
    clc
    adc [Ptr],y
    iny
    iny
    adc [Ptr],y
    iny
    iny
    adc [Ptr],y
    iny
    iny
    adc [Ptr],y
    iny
    iny
    cpy.w #$ae4
    bne Group
    ldy.w #58
    rts
CheckBody:
    jsr.w InnerSum
    cmp [Ptr],y
    bne Invalid
    ldy.w #58+$111
    lda [Ptr],y
    cmp.w #10001
    bcs Invalid
    sep #$20
    dey
    lda [Ptr],y
    beq Invalid
    cmp.b #7
    bcs Invalid
    sta.b Count
    ldx.w #46
ClearIDs:
    stz.b Seen,x
    dex
    bpl ClearIDs
    ldy.w #60
    lda [Ptr],y
    cmp.b #8
    bcs Invalid
Party:
    jsr.w CheckID
    bcc Invalid
    lda.b Count
    beq NextID
    dec.b Count
NextID:
    rep #$20
    tya
    clc
    adc.w #41
    tay
    sep #$20
    cpy.w #60+246
    bne Party
    ldy.w #58+$2e3
ReserveID:
    jsr.w CheckID
    bcc Invalid
    rep #$20
    tya
    clc
    adc.w #48
    tay
    sep #$20
    cpy.w #58+$6d3
    bne ReserveID
    bra Inventory
Invalid:
    sep #$20
    clc
    rts
CheckID:
    lda [Ptr],y
    cmp.b #$ff
    bne Present
    lda.b Count
    bne Invalid
    sec
    rts
Present:
    cmp.b #47
    bcs Invalid
    jsr.w IndexA
    lda.b Seen,x
    bne Invalid
    inc.b Seen,x
    sec
    rts
Inventory:
    ldy.w #58+$121
Bag:
    lda [Ptr],y
    iny
    cmp.b #$ff
    beq Unused
    lda [Ptr],y
    beq Invalid
    cmp.b #100
    bcs Invalid
    bra NextStack
Unused:
    lda [Ptr],y
    bne Invalid
NextStack:
    iny
    cpy.w #58+$161
    bne Bag
Storage:
    lda [Ptr],y
    cmp.b #100
    bcs Invalid
    iny
    cpy.w #58+$169
    bne More
    ldy.w #58+$1d5
More:
    cpy.w #58+$1e5
    bne Storage

    sec
    rts
CheckProfiles:
    ldy.w #$ae4
    stz.b Count
Profile:
    lda [Ptr],y
    cmp.b Count
    bne BadProfile
    iny
    lda [Ptr],y
    iny
    cmp.b #0
    beq Absent
    cmp.b #1
    beq Levels
    cmp.b #3
    beq Levels
    cmp.b #4
    beq Levels
    cmp.b #5
    bne BadProfile
    lda.b Count
    cmp.b #22
    bne BadProfile
    lda.b #5
Levels:
    sta.b Former
    lda.b Count
    cmp.b #32
    bcs BadProfile
    cmp.b #27
    beq BadProfile
    jsr.w CheckPersonal
    bcc BadProfile
    bra NextProfile
Absent:
    ldx.w #30
ZeroProfile:
    lda [Ptr],y
    bne BadProfile
    iny
    dex
    bne ZeroProfile
NextProfile:
    inc.b Count
    cpy.w #$f04
    bne Profile
CheckConsumed:
    lda [Ptr],y
    cmp.b #2
    bcs BadProfile
    iny
    cpy.w #$f24
    bne CheckConsumed
    jsr.w CheckWide
    bcc BadProfile
CheckGrowthSteps:
    lda [Ptr],y
    cmp.b #16
    bcs BadProfile
    iny
    cpy.w #$f53
    bne CheckGrowthSteps
    ldy.w #$f74
ReservedTail:
    lda [Ptr],y
    bne BadProfile
    iny
    cpy.w #4090
    bne ReservedTail
    sec
    rts
BadProfile:
    clc
    rts

; Reflected IEEE CRC32. AXY=16 throughout. Y ends at the CRC field.
FullCRC:
    jsr.w StartCRC
    lda.w #4090
    sta.b Limit
    jsr.w Feed
FinishCRC:
    lda.b CrcLo
    eor.w #$ffff
    sta.b CrcLo
    lda.b CrcHi
    eor.w #$ffff
    sta.b CrcHi
    rts
StartCRC:
    lda.w #$ffff
    sta.b CrcLo
    sta.b CrcHi
    ldy.w #0
    rts
Feed:
    lda [Ptr],y
    eor.b CrcLo
    and.w #$ff
    asl a
    tax
    lda.b CrcLo+1
    eor.l $4d5000,x
    sta.b CrcLo
    lda.b CrcHi+1
    and.w #$ff
    eor.l $4d5200,x
    sta.b CrcHi
    iny
    cpy.b Limit
    bne Feed
    rts
