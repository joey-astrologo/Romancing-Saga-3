; Private 8I3b. Native A8, X/Y16, DB=7E, D=0900.
; Code in the unused tail of Reserve_tavern_84c_541000. The short
; bridges below replace just TestSpecialCombinationCounter in bank C2.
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
.ORG $1210

; The last byte of the waiting formation record is FF until hit,
; 80+slot during a cast and 00 after the first reply. No save state.
.DEFINE Reply $1596
.DEFINE Order $1588
.DEFINE Target $158D
.DEFINE Skill $1590
.DEFINE Queue $1611

Intercept:
    lda.b $20
    and.b #$05
    cmp.b #$04
    bne Miss
    lda.w Skill
    cmp.b #$51
    bne Miss
    lda.w Target
    cmp.b #$8B
    bne Miss
    lda.b $B2
    cmp.b #$FE
    bne Miss
    ldy.w #$0008
    lda ($9E),y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$1D00
    cmp.b $B0
    sep #$20
    bne Miss
    ldy.w #$0004
    lda [$B0],y
    and.b #$0F
    beq Miss
    ldy.w #$000A
    lda [$B0],y
    cmp.b #$16
    beq Miss
    ldy.w #$0005
    lda ($9E),y
    cmp.b $2D
    bcs Miss
    lda ($9E)
    bpl Miss
    and.b #$7F
    cmp.b $34
    bcs Miss
    ora.b #$80
    sta.w Reply
    ldy.w #$0001
    lda ($A0),y
    ora.b #$01
    sta ($A0),y
    lda.b #$FF
    rtl
Miss:
    lda.b #$00
    rtl

; A new hit can queue another reply in the same round. The native
; delayed latch suppresses charges and runs formation magic immediately.
BeginReply:
    lda.b $20
    and.b #$05
    cmp.b #$04
    bne Miss
    lda.b $1B
    bit.b #$01
    bne Miss
    lda.w Reply
    bpl Miss
    cmp.b #$FF
    beq Miss
    stz.w Reply
    ; If the caster disappeared, keep the remaining live enemies in
    ; slot order. Match TestRemovedTarget for primary and secondary.
    and.b #$7F
    jsr Valid
    beq Primary
    lda.b #$00
Retry:
    jsr Valid
    beq Primary
    inc a
    cmp.b $34
    bcc Retry
    bra Miss
Primary:
    ora.b #$80
    sta.w Target
    ldx.w #Order
    stx.b $9E
    lda.b #$01
    tsb.b $20
    lda.b #$01
    rtl
Valid:
    rep #$20
    and.w #$00FF
    pha
    xba
    lsr a
    tax
    pla
    sep #$20
    ; B is zero after the slot mask above. Test the native removal bits.
    pha
    lda.w $2007,x
    and.b #$84
    tax
    pla
    cpx.w #$0000
    rts
FinishReply:
    lda.b #$8B
    sta.w Target
    stz.w Reply
    lda.b #$01
    trb.b $20
    rtl
Arm:
    lda.b #$FF
    sta.w Reply
    lda.b #$04
    tsb.b $20
    rtl

; Keep the engine's actual previously selected orders. Stable partition
; moves only participating personal orders behind all incoming casts.
Hold:
    lda.b $20
    bit.b #$04
    beq Message
    ldx.b $9E
    phx
    ldy.w #$0000
    ldx.w #$0000
Scan:
    rep #$20
    lda.w Queue,x
    sta.b $9E
    cmp.w #$FFFF
    sep #$20
    beq Sorted
    jsr Member
    beq Next
    phx
    rep #$20
    lda.b $9E
    pha
    sty.b $9E
Shift:
    cpx.b $9E
    beq Insert
    lda.w Queue-2,x
    sta.w Queue,x
    dex
    dex
    bra Shift
Insert:
    pla
    sta.w Queue,x
    sep #$20
    plx
    iny
    iny
Next:
    inx
    inx
    bra Scan
Sorted:
    plx
    stx.b $9E
Message:
    lda.b #$17
    sta.w $0F00
    rtl

; Z set only for an ordinary order owned by a participant.
Member:
    rep #$20
    lda.b $9E
    cmp.w #Order
    sep #$20
    bcs Other
    lda ($9E)
    cmp.w Order
    beq Found
    cmp.w Order+1
    beq Found
    cmp.w Order+2
Found:
    rts
Other:
    lda.b #$01
    rts
Consumed:
    lda.b $20
    bit.b #$04
    beq Available
    lda.w Reply
    bne Available
    jsr Member
    bne Available
    lda.b #$FF
    rtl
Available:
    lda.b #$00
    rtl
EndCode:

; All JSRs in this block run at C2:A9DB. The original caller has
; saved the command pointer on the stack until AdvanceTurnOrder.
Bridges:
    jsl.l $540000+Intercept
    rts
Present:
    jsr.w $6652
    jsl.l $540000+BeginReply
    beq Done
    jsr.w $BEE7
    jsr.w $0450
    jsr.w $BEF2
    jsr.w $BD21
    bne Restore
    jsr.w $64DB
Restore:
    jsl.l $540000+FinishReply
Done:
    rts
Charge:
    jsr.w $B6C8
    jsl.l $540000+Arm
    rts
Disabled:
    jsl.l $540000+Consumed
    bne Skip
    jmp.w $BD31
Skip:
    rts
EndBridges:
