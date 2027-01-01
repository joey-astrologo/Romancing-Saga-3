; Private Enhanced equipment. Preserve both 15-byte clear packets so the
; English cache, preview delta packets and the terminate byte stay in place.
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
.ORG $13C0
; X is disposable until the original PLX. QueueMenuNumber sets Y to
; the end of the packet. $10 still addresses its terminator.
Paint:
    rep #$20
    ldx.b $10
    lda.w #$238C
    sta.w $3FDE-30+7,x
    inc a
    inc a
    sta.w $3FDE-30+9,x
    ; Move a single digit directly under Wt. Pack two digits using
    ; the narrow Equipment atlas used by the adjacent defenses.
    lda.w $3FDE-15+7,x
    cmp.w #$2000
    bne Tens
    lda.w $3FDE-15+11,x
    sta.w $3FDE-15+7,x
    inc a
    inc a
    sta.w $3FDE-15+9,x
    lda.w #$2000
    sta.w $3FDE-15+11,x
    sta.w $3FDE-15+13,x
    bra Finish
Tens:
    clc
    adc.w #$002C
    sta.w $3FDE-15+7,x
    inc a
    inc a
    sta.w $3FDE-15+9,x
    lda.w $3FDE-15+11,x
    clc
    adc.w #$0054
    sta.w $3FDE-15+11,x
    inc a
    inc a
    sta.w $3FDE-15+13,x
Finish:
    ; Preserve Y from the earlier two-digit Mag DEF packet.
    txa
    sec
    sbc.w #30
    tay
    sep #$20
    rtl

; The first cell in the three-cell Page label is normally blank. Only
; Equipment maps $038C. Keep Page in the same columns on a long list.
Page:
    ldx.w $3FE1
    cpx.w #$238C
    bne Slash
    ldx.w #$2000
    stx.w $3FE1
    stx.w $3FE3
Slash:
    ldx.w #$202E
    stx.w $3FF1
    rtl
End:

; Relocated into C5:678D. Keep the native speed calculation intact.
; X16 copies adjacent defense bytes together, making room for PHA.
Keep:
    lda.b $3D
    pha
    lsr a
    sta.b $3D
    lda.w $3D44
    sec
    sbc.b $3D
    bcs Store
    lda.b #$00
Store:
    asl a
    sta.w $3D44
    ldx.b $3A
    stx.w $3D42
    nop
    nop
    nop
    nop
; C5:67EC. The preceding clear leaves width three and a zero high byte.
; Status and candidate calculations discard these packets as before.
Value:
    lda.b #$18
    sta.b $08
    pla
    sta.b $0E
    jsr.w $CBA8
    jsl $540000+Paint
    nop
Done:
