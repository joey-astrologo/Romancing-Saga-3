; First use of randomized battery RAM. Never initialize at boot, while
; looking at rows, on load, or merely because one checksum failed.
; D=0600, DBR=7E. Continue through the game's normal Yes/No dialogue.
CancelQuestion:
    stz.w Setup
    lda.b $dc
    dec a
    sta.b $06
    rtl
QuestionRoute:
    lda.b $dc
    dec a
    sta.b $07
    lda.w Setup
    beq RegularQuestion
    lda.b $07
    sta.w Wanted
    lda.b #0
    rtl
RegularQuestion:
    lda.b #2
    rtl

; The translated prompt has 12 cells above the unchanged Yes / No row.
; Replace just their ink and start on No. Preserve the other bitplane.
SaveQuestion:
    stz.b $48
    lda.w Setup
    beq PublishQuestion
    inc.b $48
    phx
    phy
    ldy.w #0
    ldx.w #0
WriteQuestion:
    lda.l $4d3b80,x
    sta.w $2b28,y
    iny
    iny
    inx
    cpx.w #384
    bne WriteQuestion
    ply
    plx
PublishQuestion:
    ; A VBlank can arrive during either text pass. Discard its stale
    ; flag and release the completed $1DC0/$0440 transfer to the NMI.
    stz.b $05
    lda.b #$c0
    sta.w $2b24
QuestionBlank:
    lda.w $2b24
    cmp.b #$ff
    bne QuestionBlank
    stz.b $05
    lda.b $4c
    sta.b $08
    lda.b #$12
    rtl

; Empty spans columns 14..16 across the top and bottom clear rows.
; Widen both left margins for setup only. An occupied row has vitals
; to the left of column 16 that must survive ordinary confirmation.
QuestionMargin:
    lda.w Setup
    beq OccupiedMargin
    lda.b #14
    sta.b $06
    lda.b #4
    bra SetMarginWidth
OccupiedMargin:
    lda.b #16
    sta.b $06
    lda.b #2
SetMarginWidth:
    sta.b $0c
    rtl

; D=1E00. Only an ordinary live game can request first use. Recompute
; eligibility and fingerprint after confirmation before the first store.
OfferSetup:
    jsr.w Candidate
    bcc NoSetup
    rep #$20
    lda.b CrcLo
    sta.w SetupCRC
    lda.b CrcHi
    sta.w SetupCRC+2
    sep #$20
    lda.b #1
    sta.w Setup
    stz.w $0605
    sec
    rts
NoSetup:
    clc
    rts

InitializeBoard:
    lda.w Setup
    stz.w Setup
    cmp.b #1
    bne InitFailed
    lda.w $0648
    bne InitFailed
    lda.w SlotArg
    cmp.b #3
    bcs InitFailed
    cmp.w Wanted
    bne InitFailed
    jsr.w Candidate
    bcc InitFailed
    rep #$20
    lda.b CrcLo
    cmp.w SetupCRC
    bne InitChanged
    lda.b CrcHi
    cmp.w SetupCRC+2
    bne InitChanged
    jsr.w ClearBoard
    bcc InitChanged
    sep #$20
    jsr.w FreshScan
    lda.b ReadOnly
    ora.b Rows
    ora.b Rows+16
    ora.b Rows+32
    bne InitFailed
    lda.w SlotArg
    jsr.w SetSlot
    jsr.w Snapshot
    sec
    rts
InitChanged:
    sep #$20
InitFailed:
    stz.w Cache
    lda.b #1
    sta.b Result
    clc
    rts

; No alias writes as a detection mechanism. Reject stock saves in bank
; 30, mirrored headers, journal signatures or structured page data.
; All eight pages must pass unless retrying our own interrupted sweep.
.DEFINE Retrying $dd
.DEFINE Distribution $de
Candidate:
    lda.w Restart
    bne NoSetup
    lda.w Session
    cmp.b #$a7
    bne NoSetup
    stz.b Retrying
    lda.b #$30
    sta.b Ptr+2
CheckStockBank:
    stz.b SlotId
    rep #$20
    lda.w #$6002-58
    sta.b Ptr
CheckStock:
    ldy.w #60
    lda [Ptr],y
    and.w #$00ff
    cmp.w #8
    bcs NextStock
    jsr.w InnerSum
    cmp [Ptr],y
    bne NextStock
    jmp.w RejectBoard
NextStock:
    lda.b Ptr
    clc
    adc.w #2730
    sta.b Ptr
    sep #$20
    inc.b SlotId
    lda.b SlotId
    cmp.b #3
    rep #$20
    bcc CheckStock
    sep #$20
    inc.b Ptr+2
    lda.b Ptr+2
    cmp.b #$34
    bcc CheckStockBank
    lda.b #$30
    sta.b Ptr+2
    rep #$20
    ; Seven zero words and A900. The A9 is the last byte to be
    ; cleared, so a reset in any bank still requires confirmation.
    lda.l $30600e
    cmp.w #$a900
    bne RandomBoard
    ldx.w #12
MarkerWord:
    lda.l $306000,x
    bne RandomBoard
    dex
    dex
    bpl MarkerWord
    sep #$20
    inc.b Retrying
    rep #$20
    bra CheckBanks
RandomBoard:
    lda.l $306020
    cmp.l $316020
    beq MaybeSmall
    cmp.l $326020
    bne CheckBanks
MaybeSmall:
    lda.l $306022
    cmp.l $316022
    beq RejectBoard
    cmp.l $326022
    beq RejectBoard
CheckBanks:
    jsr.w StartCRC
    lda.w #$6000
    sta.b Ptr
    lda.w #$2000
    sta.b Limit
CheckBank:
    ldy.w #0
    jsr.w CheckRandomPage
    bcc RejectBoard
    ldy.w #$1000
    jsr.w CheckRandomPage
    bcc RejectBoard
    ldy.w #0
    jsr.w Feed
    sep #$20
    inc.b Ptr+2
    lda.b Ptr+2
    cmp.b #$34
    rep #$20
    bcc CheckBank
    jsr.w FinishCRC
    sep #$20
    sec
    rts
RejectBoard:
    sep #$20
    clc
    rts

CheckRandomPage:
    lda [Ptr],y
    cmp.w #$5352
    bne CheckLengths
    iny
    iny
    lda [Ptr],y
    dey
    dey
    cmp.w #$4e33                  ; RS3N
    bne NotProduction
    clc
    rts
NotProduction:
    cmp.w #$3258                  ; RSX2
    bne CheckLengths
    clc
    rts
CheckLengths:
    phy
    tya
    clc
    adc.w #12
    tay
    lda [Ptr],y
    cmp.w #58
    bne NoShape
    iny
    iny
    lda [Ptr],y
    cmp.w #2730
    bne NoShape
    ply
    clc
    rts
NoShape:
    ply
    ; Defend a damaged header independently of the magic. Original v5
    ; pages contain reserved zeros, and old committed copies have both
    ; an adjacent inverse generation and the final marker.
    phy
    tya
    clc
    adc.w #$1c
    tay
    lda [Ptr],y
    bne TestCommit
    iny
    iny
    lda [Ptr],y
    bne TestCommit
    iny
    iny
    lda [Ptr],y
    bne TestCommit
    lda.b Retrying
    bit.w #$ff
    bne TestCommit
    ply
    clc
    rts
TestCommit:
    ply
    phy
    tya
    clc
    adc.w #8
    tay
    lda [Ptr],y
    iny
    iny
    eor [Ptr],y
    inc a
    bne CheckSpread
    tya
    clc
    adc.w #$0ff4
    tay
    lda [Ptr],y
    cmp.w #$a55a
    beq Recognized
CheckSpread:
    ply
    lda.b Retrying
    bit.w #$00ff
    bne RandomOK
    ; Require every high and low nibble value in 512 distributed
    ; samples in EACH 4 KiB. Constant, padded and sparse media fail.
    stz.b Distribution
    stz.b Distribution+2
SamplePage:
    lda [Ptr],y
    and.w #15
    asl a
    tax
    lda.l $4d0000+NibbleBits,x
    tsb.b Distribution
    lda [Ptr],y
    lsr a
    lsr a
    lsr a
    lsr a
    and.w #15
    asl a
    tax
    lda.l $4d0000+NibbleBits,x
    tsb.b Distribution+2
    tya
    clc
    adc.w #8
    tay
    and.w #$0fff
    bne SamplePage
    lda.b Distribution
    and.b Distribution+2
    inc a
    bne NotRandom
RandomOK:
    sec
    rts
Recognized:
    ply
NotRandom:
    clc
    rts
NibbleBits:
    .DW 1,2,4,8,16,32,64,128,256,512,1024,2048,4096,8192,16384,32768

; Caller checked both the player's selection and the whole medium.
; Write and check the retry marker before touching the slot banks.
ClearBoard:
    lda.b Retrying
    bit.w #$ff
    bne SetupMarked
    lda.w #0
    ldx.w #14
MarkSetup:
    sta.l $306000,x
    dex
    dex
    bpl MarkSetup
    lda.w #$a900
    sta.l $30600e
    cmp.l $30600e
    bne ClearFailed
    ldx.w #12
VerifyMark:
    lda.l $306000,x
    bne ClearFailed
    dex
    dex
    bpl VerifyMark
SetupMarked:
    lda.w #$6000
    sta.b Ptr
    sep #$20
    lda.b #$33
    sta.b Ptr+2
ClearBank:
    rep #$20
    ldy.w #$1ffe
ClearWord:
    lda.w #0
    sta [Ptr],y
    lda [Ptr],y
    bne ClearFailed
    dey
    dey
    cpy.w #14
    bne CheckEnd
    sep #$20
    lda.b Ptr+2
    cmp.b #$30
    rep #$20
    beq FinishSetup
CheckEnd:
    tya
    bpl ClearWord
    sep #$20
    dec.b Ptr+2
    bra ClearBank
FinishSetup:
    lda.w #0
    sta.l $30600e
    lda.l $30600e
    bne ClearFailed
    sec
    rts
ClearFailed:
    clc
    rts
