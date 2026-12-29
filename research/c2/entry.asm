; Disposable cart only. Python supplies the WLA memory map and reset jump.
; 4D:1400 entry, 4D:1500 long-call transaction. Start in native mode.
.ORG $1400
    sei
    clc
    xce
    rep #$30
    cld
    ldx.w #$1fff
    txs
    sep #$20
    stz.w $4200
    lda.b #$80
    sta.w $2100
    ; Poison all DP bytes and the free stack, both cold and after reset.
    lda.b #$cc
    ldx.w #$00ff
Paint:
    sta.l $7e0000,x
    sta.l $7e1f00,x
    dex
    bpl Paint
    rep #$30
    lda.w #$0200
    tcd
    lda.w #$1234
    ldx.w #$5678
    ldy.w #$9abc
BeginProof:
    jsl.l $4d1500
EndProof:
    ; Stamps are outside the input, DP and stack. Only a returned call stamps.
    lda.w #$c2a5
    sta.l $7e2000
Halt:
    bra Halt

; Direct-page fields. 16 bit quantities are marked w.
.DEFINE Ptr      $00
.DEFINE Target   $03
.DEFINE Source   $06
.DEFINE SlotId   $09
.DEFINE Row      $0a ; w
.DEFINE First    $0c
.DEFINE Second   $0d
.DEFINE Result   $0e
.DEFINE Stage    $0f
.DEFINE CrcLo    $10 ; w
.DEFINE CrcHi    $12 ; w
.DEFINE Limit    $14 ; w
.DEFINE SavedLo  $16 ; w
.DEFINE SavedHi  $18 ; w
.DEFINE ReadOnly $1a
.DEFINE Count    $1b
.DEFINE Kind     $1c
.DEFINE Locks    $1d ; 3 bytes
.DEFINE Rows     $30 ; 3 records of 16 bytes, see Choose
.DEFINE Seen     $60 ; 33 ID flags
.DEFINE Head     $90 ; 58 bytes
.DEFINE Op       $4d4300
.DEFINE Dest     $4d4301
.DEFINE Donor    $4d4302
.DEFINE Confirm  $4d4303
.DEFINE Expect   $4d4304
.DEFINE PauseAt  $4d4305
.DEFINE ExpGen   $4d4306
.DEFINE ExpLo    $4d4308
.DEFINE ExpHi    $4d430a
.DEFINE LengthIn $4d430c

.ORG $1500
Transaction:
    php
    rep #$30
    phb
    phd
    pha
    phx
    phy
    lda.w #0
    tcd
    sep #$20
    lda.b #0
    pha
    plb
    ; Explicit scratch lifetime. Clear even when power-on happened to be zero.
    ldx.w #$00c9
ClearDP:
    stz.b $00,x
    dex
    bpl ClearDP
    inc.b Result                 ; refused until positively accepted
    jsr.w Scan
    jsr.w Protect
Dispatch:
    lda.l Dest
    cmp.b #3
    bcs Return
    sta.b SlotId
    jsr.w SelectRow
    lda.l Op
    bne Mutate
    lda.b Rows,x
    dec a
    cmp.b #2                     ; normal or recoverable local read
    bcs Return
    stz.b Result
    bra Return
Mutate:
    lda.b ReadOnly
    bne Return
    lda.l Confirm
    cmp.b #1
    bne Return
    lda.b SlotId
    jsr.w IndexA
    lda.b Locks,x
    bne Return
    jsr.w Plan
    bcc Return
    jsr.w WritePage
Return:
    rep #$30
    ply
    plx
    pla
    pld
    plb
    plp
    rtl

; A=8. Explicitly discard the hidden high byte before indexing.
IndexA:
    rep #$20
    and.w #$00ff
    tax
    sep #$20
    rts
SelectRow:
    rep #$20
    and.w #$00ff
    asl a
    asl a
    asl a
    asl a
    tax
    stx.b Row
    sep #$20
    rts
