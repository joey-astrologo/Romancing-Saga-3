; Clear 0800 bytes at B100. Reset the lead byte of four $40-byte records
; and the four neighboring control bytes. A8 on exit, X=0100.
.BANK 0 SLOT 0
.ORG $19A3
.SECTION "ResetFieldBufferAndSlots" FORCE
ResetFieldBufferAndSlots:
    rep #$20
    ldx.w #$0000
    lda.w #$0000
ClearFieldBufferWord:
    sta.w wFieldBuffer,x
    inx
    inx
    cpx.w #$0800
    bne ClearFieldBufferWord
    sep #$20
    ldx.w #$0000
ClearFieldSlot:
    stz.w wFieldSlots,x
    rep #$20
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    cpx.w #$0100
    bne ClearFieldSlot
    stz.w $D598
    stz.w $D597
    stz.w $D5A5
    stz.w $D5A6
    rts
ResetFieldBufferAndSlotsEnd:
.ENDS

; Initialize selected fields of 32 records, each $40 bytes apart.
; Return A8=1, X=0040, Y=0800. Only record zero gets a final 01 at +1D.
.BANK 0 SLOT 0
.ORG $719C
.SECTION "InitializeFieldObjects" FORCE
InitializeFieldObjects:
    stz.w $D8DB
    lda.b #$20
    sta.b dpObjectCount
    ldx.w #$0000
    ldy.w #$0000
InitializeNextObject:
    lda.b #$00
    sta.w wFieldObjects,y
    sta.w wFieldObjects+$0A,y
    sta.w wFieldObjects+$1F,y
    sta.w wFieldObjects+$0F,y
    sta.w wFieldObjects+$1D,y
    sta.w wFieldObjects+$2D,y
    sta.w wFieldObjects+$2E,y
    sta.w wFieldObjects+$18,y
    sta.w wFieldObjects+$0D,y
    lda.b #$18
    sta.w wFieldObjects+$20,y
    lda.b #$00
    sta.w wFieldObjects+$1E,y
    lda.b #$08
    sta.w wFieldObjects+$0B,y
    lda.b #$FF
    sta.w wFieldObjects+$0E,y
    rep #$20                    ; The default at +06 is a word. Other stores above are bytes.
    lda.w #$108D
    sta.w wFieldObjects+$06,y
    inx
    inx
    tya
    clc
    adc.w #$0040
    tay
    sep #$20
    dec.b dpObjectCount
    bne InitializeNextObject
    lda.b #$01
    sta.w wFieldObjects+$1D
    rts
InitializeFieldObjectsEnd:
.ENDS

; Invalidate the first byte of each four-byte record consumed from E21F.
; The other three bytes of each entry survive.
.BANK 0 SLOT 0
.ORG $71F6
.SECTION "InvalidateSpriteList" FORCE
InvalidateSpriteList:
    lda.b #$FF
    ldx.w #$0000
InvalidateNextSprite:
    sta.w wSpriteList,x
    inx
    inx
    inx
    inx
    cpx.w #$0080
    bne InvalidateNextSprite
    stz.w $E21A
    stz.w $E21B
    rts
InvalidateSpriteListEnd:
.ENDS

; Default 16 slots to FF. A nonzero D019 reserves slots with FE and
; sets bit 6 in every object at +0D. This second path is static.
.BANK 0 SLOT 0
.ORG $720E
.SECTION "ResetSpriteSlots" FORCE
ResetSpriteSlots:
    stz.w $D8DC
    ldx.w #$0000
    lda.b #$FF
FreeSpriteSlot:
    sta.w wSpriteSlots,x
    inx
    cpx.w #$0010
    bne FreeSpriteSlot
    lda.w wReservedSpriteMode                 ; The sampled boot leaves all 16 entries free.
    beq FinishSpriteSlotReset
    ldx.w #$0000
    lda.b #$FE
ReserveLowSpriteSlots:
    sta.w wSpriteSlots,x
    inx
    cpx.w #$0008
    bne ReserveLowSpriteSlots
ReserveOddSpriteSlots:
    sta.w wSpriteSlots+1,x
    inx
    inx
    cpx.w #$0010
    bne ReserveOddSpriteSlots
    ldx.w #$0000
MarkReservedSpriteMode:
    lda.w wFieldObjects+$0D,x
    ora.b #$40
    sta.w wFieldObjects+$0D,x
    rep #$20
    txa
    clc
    adc.w #$0040
    tax
    sep #$20
    cpx.w #$0800
    bne MarkReservedSpriteMode
FinishSpriteSlotReset:
    rts
ResetSpriteSlotsEnd:
.ENDS

; Two indirect line runs cover 100 and 124 lines. The forward MVN
; propagates a 00FF seed through 224 words. Preserve Y and DBR.
.BANK 0 SLOT 0
.ORG $F42B
.SECTION "InitializeWordScanlines" FORCE
InitializeWordScanlines:
    lda.b #$E4                  ; E4, C425 and FC, C4ED followed by a zero terminator.
    sta.w wWordLineTable
    lda.b #$25
    sta.w wWordLineTable+$01
    lda.b #$C4
    sta.w wWordLineTable+$02
    lda.b #$FC
    sta.w wWordLineTable+$03
    lda.b #$ED
    sta.w wWordLineTable+$04
    lda.b #$C4
    sta.w wWordLineTable+$05
    stz.w wWordLineTable+$06
    rep #$20
    ldx.w #wWordScanlines
    phy
    ldy.w #wWordScanlines+2
    lda.w #$00FF
    sta.w wWordScanlines
    lda.w #$01BD                ; MVN transfers A+1 bytes. The source trails the destination by two.
    phb
    mvn $7E,$7E
    plb
    ply
    sep #$20
    rts
InitializeWordScanlinesEnd:
.ENDS

; Long-call adapter for the 22-record reset.
.BANK 63 SLOT 0
.ORG $06B4
.SECTION "ResetSmallSlotsLong" FORCE
ResetSmallSlotsLong:
    jsr.w ResetSmallSlots
    rtl
ResetSmallSlotsLongEnd:
.ENDS

; Write FF to the first byte of 22 records at stride $10. Leaves X=0160.
.BANK 63 SLOT 0
.ORG $17B6
.SECTION "ResetSmallSlots" FORCE
ResetSmallSlots:
    lda.b #$16
    sta.b dpObjectCount
    ldx.w #$0000
ResetNextSmallSlot:
    lda.b #$FF
    sta.w wSmallSlots,x
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    dec.b dpObjectCount
    bne ResetNextSmallSlot
    rts
ResetSmallSlotsEnd:
.ENDS

; Long-call adapter for the one-page clear.
.BANK 63 SLOT 0
.ORG $1F80
.SECTION "ClearB000PageLong" FORCE
ClearB000PageLong:
    jsr.w ClearB000Page
    rtl
ClearB000PageLongEnd:
.ENDS

; Clear 128 words of field text tile owners. Returns A8, X=0100 and DBR unchanged.
.BANK 63 SLOT 0
.ORG $28F9
.SECTION "ClearB000Page" FORCE
ClearB000Page:
    rep #$20
    ldx.w #$0000
ClearNextB000Word:
    stz.w wTileOwners,x
    inx
    inx
    cpx.w #$0100
    bne ClearNextB000Word
    sep #$20
    rts
ClearB000PageEnd:
.ENDS

; Build a second indirect line table with the same 100+124 split.
; Fill each scanline byte with 0F and clear D0A5. Returns with X=00E0.
.BANK 63 SLOT 0
.ORG $6976
.SECTION "InitializeByteScanlines" FORCE
InitializeByteScanlines:
    lda.b #$E4
    sta.w wByteLineTable
    lda.b #$FC
    sta.w wByteLineTable+$03
    stz.w wByteLineTable+$06
    rep #$20
    lda.w #wByteScanlines
    sta.w wByteLineTable+$01
    lda.w #wByteScanlines+100   ; Second data pointer advances by 100 bytes, one per scanline.
    sta.w wByteLineTable+$04
    sep #$20
    ldx.w #$0000
    lda.b #$0F
SetInitialLineValue:
    sta.w wByteScanlines,x
    inx
    cpx.w #$00E0
    bne SetInitialLineValue
    stz.w wRasterPeak
ReturnFromRasterMeter:
    rtl
InitializeByteScanlinesEnd:
.ENDS
