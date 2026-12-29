.DEFINE NewStage $1fa4 ; 0 normal, 1 question, 2 source list, 3 party
.DEFINE SourceSlot $1fa6
; Production cartridge only. Save services use a separate D=1E00 and DBR=7E.
; The instrumented 8C2 cartridge is never linked. Keep its serialized selector
; rules here, with absolute Y access relocated to the private direct page.
.DEFINE DP       $1e00
.DEFINE Buffer   $43de
.DEFINE Last     $1f80 ; last menu cursor, session only
.DEFINE Cache    $1f81 ; reusable preview scan
.DEFINE Wanted   $1f82 ; previewed slot
.DEFINE Expected $1f83 ; 16 bytes, selected page identity
.DEFINE Restart  $1f93 ; 0 ordinary, 1 pending, 2 active
.DEFINE ProfileSlot $1f95 ; source only until the first save, then the active slot
.DEFINE ProfileG    $1f96 ; identity of the session's pending development
.DEFINE ProfileC    $1f98
.DEFINE ProfileY    $1f9c
.DEFINE Session  $1f9e
.DEFINE Issue    $1f9f
.DEFINE Merged   $1fc0 ; 32 one-byte consumption flags
.DEFINE Joined  $1fb4 ; real hero appearances, excluding script 800 reserve setup
.DEFINE Borrowed $1fb3 ; active restart before its first successful save
.DEFINE Setup     $1fb5 ; one-shot first-use permission, 1 while prompting
.DEFINE SetupCRC  $1fb6 ; full board fingerprint when permission was requested
.DEFINE Eligible $1fb1 ; validated bank for delayed appearances
.DEFINE SlotArg  $0607
.DEFINE Preview  $0678
.DEFINE Written  $064d
.DEFINE BaseIn   $43a4 ; Buffer - 58
.DEFINE TailIn   $38fa ; Buffer - AE4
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
.DEFINE Fill     $28 ; word. Supported erased board pattern
.DEFINE Rows     $30 ; 3 records of 16 bytes, see Choose
.DEFINE Seen     $60 ; 47 ID flags
.DEFINE Head     $90 ; 58 bytes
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
; Scan before any mutation. X = row offset, active side encoded as 60 or 70.
; Row bytes 0..15: state, side, generation(2), CRC(4), NG+ flag,
; older CRC(4), reserved(2), previous-present flag. No inter-slot references.
Scan:
    jsr.w CheckBoard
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

; A clean first bank is also a guard against padded stock saves and
; inconsistent initial fills. Never initialize, repair or probe by writing.
CheckBoard:
    rep #$20
    lda.l $306000
    sta.b Fill
    cmp.w #$ffff
    beq CheckFill
    cmp.w #$6060
    beq CheckFill
    cmp.w #0
    bne UnsafeBank
CheckFill:
    ldx.w #$1ffe
CheckGuard:
    lda.l $306000,x
    cmp.b Fill
    bne UnsafeBank
    dex
    dex
    bne CheckGuard
    sep #$20
    rts
UnsafeBank:
    sep #$20
    inc.b ReadOnly
    rts

Remember:
    ldx.b Row
    ldy.w #7
    lda [Ptr],y
    sta.b Rows+8,x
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
    sep #$20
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
    ; Adjacent generations suffice. Either page may hold a different
    ; adventure. Preserve both fingerprints for stale selections.
    rep #$20
    ldy.w #8
    lda [Ptr],y
    sec
    sbc.b Rows+2,x
    cmp.w #$ffff
    beq KeepFirst
    cmp.w #1
    bne Conflict16
    lda.b Rows+4,x
    sta.b Rows+9,x
    lda.b Rows+6,x
    sta.b Rows+11,x
    sep #$20
    jsr.w Remember
    bra HasPrevious
KeepFirst:
    lda.b CrcLo
    sta.b Rows+9,x
    lda.b CrcHi
    sta.b Rows+11,x
    sep #$20
HasPrevious:
    inc.b Rows+15,x
    bra Normal
Conflict16:
    sep #$20
    lda.b #5
    rts
