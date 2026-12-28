; Read phase from D7. FF omits a destination. Valid shifts are
; 0,2,4,6. Each entry drops through successive single-bit shifts.
.BANK 62 SLOT 0
.ORG $B011
.SECTION "ShiftBattleInk" FORCE
ShiftBattleInk:
    ldx.b feBufferAddress
    stx.b feBufferPtr
    ldx.b feShiftOffset
    stx.b feShiftPtr
    lda.b #$D7
    sta.b feShiftBank
    ldy.w #$0000
    lda [feShiftPtr],y
    cmp.b #$FF
    beq ShiftBattleInkAt21
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jmp (BattleInkShifts,x)
ShiftBattleInkAt21:
    jmp.w ShiftBattleSpill
ShiftBattleInkEnd:
.ENDS

; Six shifts toward the first tile.
.BANK 62 SLOT 0
.ORG $B035
.SECTION "ShiftBattleInkSix" FORCE
ShiftBattleInkSix:
    lsr.w wFeInk
    lsr.w $0A79
    lsr.w $0A7B
    lsr.w $0A7D
    lsr.w $0A7F
    lsr.w $0A81
    lsr.w $0A83
    lsr.w $0A85
    lsr.w wFeOutline
    lsr.w $0A89
    lsr.w $0A8B
    lsr.w $0A8D
    lsr.w $0A8F
    lsr.w $0A91
    lsr.w $0A93
    lsr.w $0A95
    lsr.w wFeInk
    lsr.w $0A79
    lsr.w $0A7B
    lsr.w $0A7D
    lsr.w $0A7F
    lsr.w $0A81
    lsr.w $0A83
    lsr.w $0A85
    lsr.w wFeOutline
    lsr.w $0A89
    lsr.w $0A8B
    lsr.w $0A8D
    lsr.w $0A8F
    lsr.w $0A91
    lsr.w $0A93
    lsr.w $0A95
ShiftBattleInkSixEnd:
.ENDS

; Four shifts toward the first tile.
.BANK 62 SLOT 0
.ORG $B095
.SECTION "ShiftBattleInkFour" FORCE
ShiftBattleInkFour:
    lsr.w wFeInk
    lsr.w $0A79
    lsr.w $0A7B
    lsr.w $0A7D
    lsr.w $0A7F
    lsr.w $0A81
    lsr.w $0A83
    lsr.w $0A85
    lsr.w wFeOutline
    lsr.w $0A89
    lsr.w $0A8B
    lsr.w $0A8D
    lsr.w $0A8F
    lsr.w $0A91
    lsr.w $0A93
    lsr.w $0A95
    lsr.w wFeInk
    lsr.w $0A79
    lsr.w $0A7B
    lsr.w $0A7D
    lsr.w $0A7F
    lsr.w $0A81
    lsr.w $0A83
    lsr.w $0A85
    lsr.w wFeOutline
    lsr.w $0A89
    lsr.w $0A8B
    lsr.w $0A8D
    lsr.w $0A8F
    lsr.w $0A91
    lsr.w $0A93
    lsr.w $0A95
ShiftBattleInkFourEnd:
.ENDS

; Two shifts toward the first tile.
.BANK 62 SLOT 0
.ORG $B0F5
.SECTION "ShiftBattleInkTwo" FORCE
ShiftBattleInkTwo:
    lsr.w wFeInk
    lsr.w $0A79
    lsr.w $0A7B
    lsr.w $0A7D
    lsr.w $0A7F
    lsr.w $0A81
    lsr.w $0A83
    lsr.w $0A85
    lsr.w wFeOutline
    lsr.w $0A89
    lsr.w $0A8B
    lsr.w $0A8D
    lsr.w $0A8F
    lsr.w $0A91
    lsr.w $0A93
    lsr.w $0A95
    lsr.w wFeInk
    lsr.w $0A79
    lsr.w $0A7B
    lsr.w $0A7D
    lsr.w $0A7F
    lsr.w $0A81
    lsr.w $0A83
    lsr.w $0A85
    lsr.w wFeOutline
    lsr.w $0A89
    lsr.w $0A8B
    lsr.w $0A8D
    lsr.w $0A8F
    lsr.w $0A91
    lsr.w $0A93
    lsr.w $0A95
ShiftBattleInkTwoEnd:
.ENDS

; Set the first plane for ink and outline. Clear the second plane
; where there is ink and set it where only the outline is present.
.BANK 62 SLOT 0
.ORG $B155
.SECTION "MergeBattleInk" FORCE
MergeBattleInk:
    ldy.w #$0000
    lda (feBufferPtr),y
    ora.w wFeInk
    ora.w wFeOutline
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w wFeOutline
    sta (feBufferPtr),y
    lda.w wFeInk
    eor.b #$FF
    sta.w wFeInk
    lda (feBufferPtr),y
    and.w wFeInk
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A79
    ora.w $0A89
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A89
    sta (feBufferPtr),y
    lda.w $0A79
    eor.b #$FF
    sta.w $0A79
    lda (feBufferPtr),y
    and.w $0A79
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A7B
    ora.w $0A8B
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A8B
    sta (feBufferPtr),y
    lda.w $0A7B
    eor.b #$FF
    sta.w $0A7B
    lda (feBufferPtr),y
    and.w $0A7B
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A7D
    ora.w $0A8D
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A8D
    sta (feBufferPtr),y
    lda.w $0A7D
    eor.b #$FF
    sta.w $0A7D
    lda (feBufferPtr),y
    and.w $0A7D
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A7F
    ora.w $0A8F
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A8F
    sta (feBufferPtr),y
    lda.w $0A7F
    eor.b #$FF
    sta.w $0A7F
    lda (feBufferPtr),y
    and.w $0A7F
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A81
    ora.w $0A91
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A91
    sta (feBufferPtr),y
    lda.w $0A81
    eor.b #$FF
    sta.w $0A81
    lda (feBufferPtr),y
    and.w $0A81
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A83
    ora.w $0A93
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A93
    sta (feBufferPtr),y
    lda.w $0A83
    eor.b #$FF
    sta.w $0A83
    lda (feBufferPtr),y
    and.w $0A83
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A85
    ora.w $0A95
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A95
    sta (feBufferPtr),y
    lda.w $0A85
    eor.b #$FF
    sta.w $0A85
    lda (feBufferPtr),y
    and.w $0A85
    sta (feBufferPtr),y
    rep #$20
    lda.b feBufferPtr
    clc
    adc.w #$0010
    sta.b feBufferPtr
    sep #$20
MergeBattleInkEnd:
.ENDS

; Read the other half of the pair and select the left shifts.
.BANK 62 SLOT 0
.ORG $B273
.SECTION "ShiftBattleSpill" FORCE
ShiftBattleSpill:
    ldy.w #$0001
    lda [feShiftPtr],y
    cmp.b #$FF
    beq ShiftBattleSpillAt15
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jmp (BattleSpillShifts,x)
ShiftBattleSpillAt15:
    jmp.w FinishBattleInk
ShiftBattleSpillEnd:
.ENDS

; Six shifts toward the second tile.
.BANK 62 SLOT 0
.ORG $B28B
.SECTION "ShiftBattleSpillSix" FORCE
ShiftBattleSpillSix:
    asl.w wFeInkSpill
    asl.w $0A7A
    asl.w $0A7C
    asl.w $0A7E
    asl.w $0A80
    asl.w $0A82
    asl.w $0A84
    asl.w $0A86
    asl.w wFeOutlineSpill
    asl.w $0A8A
    asl.w $0A8C
    asl.w $0A8E
    asl.w $0A90
    asl.w $0A92
    asl.w $0A94
    asl.w $0A96
    asl.w wFeInkSpill
    asl.w $0A7A
    asl.w $0A7C
    asl.w $0A7E
    asl.w $0A80
    asl.w $0A82
    asl.w $0A84
    asl.w $0A86
    asl.w wFeOutlineSpill
    asl.w $0A8A
    asl.w $0A8C
    asl.w $0A8E
    asl.w $0A90
    asl.w $0A92
    asl.w $0A94
    asl.w $0A96
ShiftBattleSpillSixEnd:
.ENDS

; Four shifts toward the second tile.
.BANK 62 SLOT 0
.ORG $B2EB
.SECTION "ShiftBattleSpillFour" FORCE
ShiftBattleSpillFour:
    asl.w wFeInkSpill
    asl.w $0A7A
    asl.w $0A7C
    asl.w $0A7E
    asl.w $0A80
    asl.w $0A82
    asl.w $0A84
    asl.w $0A86
    asl.w wFeOutlineSpill
    asl.w $0A8A
    asl.w $0A8C
    asl.w $0A8E
    asl.w $0A90
    asl.w $0A92
    asl.w $0A94
    asl.w $0A96
    asl.w wFeInkSpill
    asl.w $0A7A
    asl.w $0A7C
    asl.w $0A7E
    asl.w $0A80
    asl.w $0A82
    asl.w $0A84
    asl.w $0A86
    asl.w wFeOutlineSpill
    asl.w $0A8A
    asl.w $0A8C
    asl.w $0A8E
    asl.w $0A90
    asl.w $0A92
    asl.w $0A94
    asl.w $0A96
ShiftBattleSpillFourEnd:
.ENDS

; Two shifts toward the second tile.
.BANK 62 SLOT 0
.ORG $B34B
.SECTION "ShiftBattleSpillTwo" FORCE
ShiftBattleSpillTwo:
    asl.w wFeInkSpill
    asl.w $0A7A
    asl.w $0A7C
    asl.w $0A7E
    asl.w $0A80
    asl.w $0A82
    asl.w $0A84
    asl.w $0A86
    asl.w wFeOutlineSpill
    asl.w $0A8A
    asl.w $0A8C
    asl.w $0A8E
    asl.w $0A90
    asl.w $0A92
    asl.w $0A94
    asl.w $0A96
    asl.w wFeInkSpill
    asl.w $0A7A
    asl.w $0A7C
    asl.w $0A7E
    asl.w $0A80
    asl.w $0A82
    asl.w $0A84
    asl.w $0A86
    asl.w wFeOutlineSpill
    asl.w $0A8A
    asl.w $0A8C
    asl.w $0A8E
    asl.w $0A90
    asl.w $0A92
    asl.w $0A94
    asl.w $0A96
ShiftBattleSpillTwoEnd:
.ENDS

; Apply the same composition to the second output tile.
.BANK 62 SLOT 0
.ORG $B3AB
.SECTION "MergeBattleSpill" FORCE
MergeBattleSpill:
    ldy.w #$0000
    lda (feBufferPtr),y
    ora.w wFeInkSpill
    ora.w wFeOutlineSpill
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w wFeOutlineSpill
    sta (feBufferPtr),y
    lda.w wFeInkSpill
    eor.b #$FF
    sta.w wFeInkSpill
    lda (feBufferPtr),y
    and.w wFeInkSpill
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A7A
    ora.w $0A8A
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A8A
    sta (feBufferPtr),y
    lda.w $0A7A
    eor.b #$FF
    sta.w $0A7A
    lda (feBufferPtr),y
    and.w $0A7A
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A7C
    ora.w $0A8C
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A8C
    sta (feBufferPtr),y
    lda.w $0A7C
    eor.b #$FF
    sta.w $0A7C
    lda (feBufferPtr),y
    and.w $0A7C
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A7E
    ora.w $0A8E
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A8E
    sta (feBufferPtr),y
    lda.w $0A7E
    eor.b #$FF
    sta.w $0A7E
    lda (feBufferPtr),y
    and.w $0A7E
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A80
    ora.w $0A90
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A90
    sta (feBufferPtr),y
    lda.w $0A80
    eor.b #$FF
    sta.w $0A80
    lda (feBufferPtr),y
    and.w $0A80
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A82
    ora.w $0A92
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A92
    sta (feBufferPtr),y
    lda.w $0A82
    eor.b #$FF
    sta.w $0A82
    lda (feBufferPtr),y
    and.w $0A82
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A84
    ora.w $0A94
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A94
    sta (feBufferPtr),y
    lda.w $0A84
    eor.b #$FF
    sta.w $0A84
    lda (feBufferPtr),y
    and.w $0A84
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A86
    ora.w $0A96
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    ora.w $0A96
    sta (feBufferPtr),y
    lda.w $0A86
    eor.b #$FF
    sta.w $0A86
    lda (feBufferPtr),y
    and.w $0A86
    sta (feBufferPtr),y
MergeBattleSpillEnd:
.ENDS

; FF for the second tile returns directly.
.BANK 62 SLOT 0
.ORG $B4BD
.SECTION "FinishBattleInk" FORCE
FinishBattleInk:
    rts
FinishBattleInkEnd:
.ENDS

; Plain path uses loops for both halves. OR the first plane and
; mask the second by the inverse of the ink.
.BANK 62 SLOT 0
.ORG $B4DA
.SECTION "MergePlainBattleInk" FORCE
MergePlainBattleInk:
    ldx.b feBufferAddress
    stx.b feBufferPtr
    ldx.b feShiftOffset
    stx.b feShiftPtr
    lda.b #$D7
    sta.b feShiftBank
    ldy.w #$0000
    lda [feShiftPtr],y
    beq MergePlainBattleInkAt32
    cmp.b #$FF
    beq MergePlainBattleInkAt61
MergePlainBattleInkLoop17:
    lsr.w wFeInk
    lsr.w $0A79
    lsr.w $0A7B
    lsr.w $0A7D
    lsr.w $0A7F
    lsr.w $0A81
    lsr.w $0A83
    lsr.w $0A85
    dec a
    bne MergePlainBattleInkLoop17
MergePlainBattleInkAt32:
    ldx.w #$0000
    txy
MergePlainBattleInkLoop36:
    lda.w wFeInk,x
    eor.b #$FF
    sta.w wFeOutline,x
    lda (feBufferPtr),y
    ora.w wFeInk,x
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    and.w wFeOutline,x
    sta (feBufferPtr),y
    iny
    inx
    inx
    cpx.w #$0010
    bne MergePlainBattleInkLoop36
    rep #$20
    lda.b feBufferPtr
    clc
    adc.w #$0010
    sta.b feBufferPtr
    sep #$20
MergePlainBattleInkAt61:
    ldy.w #$0001
    lda [feShiftPtr],y
    beq MergePlainBattleInkAt87
    cmp.b #$FF
    beq MergePlainBattleInkAtAA
MergePlainBattleInkLoop6C:
    asl.w wFeInkSpill
    asl.w $0A7A
    asl.w $0A7C
    asl.w $0A7E
    asl.w $0A80
    asl.w $0A82
    asl.w $0A84
    asl.w $0A86
    dec a
    bne MergePlainBattleInkLoop6C
MergePlainBattleInkAt87:
    ldx.w #$0000
    txy
MergePlainBattleInkLoop8B:
    lda.w wFeInkSpill,x
    eor.b #$FF
    sta.w wFeOutlineSpill,x
    lda (feBufferPtr),y
    ora.w wFeInkSpill,x
    sta (feBufferPtr),y
    iny
    lda (feBufferPtr),y
    and.w wFeOutlineSpill,x
    sta (feBufferPtr),y
    iny
    inx
    inx
    cpx.w #$0010
    bne MergePlainBattleInkLoop8B
MergePlainBattleInkAtAA:
    rts
MergePlainBattleInkEnd:
.ENDS
