; Entry at C0:1B4C with a 16-bit ID in dpEventArgument. Native mode,
; 16-bit indices, binary arithmetic, D=0, DBR=7E. No bounds check here.
; Returns A8=1, Y=slot*2, X unchanged. See docs/phase2.md for callers.
.DEFINE FirstEventBank $FA
.DEFINE EventBodyBase $0800

.BANK 0 SLOT 0
.ORG $1B4C
.SECTION "SelectEventRange" FORCE
SelectEventRange:
    rep #$20
    lda.b dpEventArgument
    sta.w wCurrentEvent
    sep #$20
    lda.b dpEventArgument+1
    lsr a
    lsr a
    clc
    adc.b #FirstEventBank
    sta.b dpEventBank
    sta.b dpEventDirectory+2
    rep #$20
    stz.b dpEventDirectory
    lda.b dpEventArgument
    and.w #$03FF
    beq FirstEventInBank
    dec a
    asl a
    tay
    lda [dpEventDirectory],y
    clc
    adc.w #EventBodyBase
    bra StoreEventCursor
FirstEventInBank:
    lda.w #EventBodyBase
    ldy.w #$FFFE              ; two INYs wrap to directory offset zero
StoreEventCursor:
    sta.b dpEventCursor
    iny
    iny
    lda [dpEventDirectory],y
    clc
    adc.w #EventBodyBase
    sta.b dpEventEnd
    sep #$20
    lda.b #$01
    sta.b dpEventActive
    rts
SelectEventRangeEnd:
.ENDS

; A8, X16. The middle class indexes 48 little-endian addresses in PBR.
; Reuse the two argument bytes to zero-extend the doubled offset into X.
.ORG $1BC6
.SECTION "DispatchEventByte" FORCE
DispatchEventByte:
    lda [dpEventCursor]
    cmp.b #$20
    bcc EventBelow20
    cmp.b #$50
    bcs EventAtLeast50
    sec
    sbc.b #$20
    asl a
    sta.b dpEventArgument
    stz.b dpEventArgument+1
    ldx.b dpEventArgument
    jmp (EventHandlerTable,x)
DispatchEventByteEnd:
.ENDS
