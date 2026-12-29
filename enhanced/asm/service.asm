; A8, XY16. Session above the normal stack top, initialized on every title.
; On all departures the game still owns D and DBR. Fresh scans supply any
; actual load or mutation. A row drawn for the UI is never sufficient.
TitleBoot:
    phx
    ldx.w #$007f
    lda.b #0
ClearSession:
    sta.l $7e1f80,x
    dex
    bpl ClearSession
    lda.b #$ff
    sta.l $7e1f80
    sta.l $7e1f95
    lda.b #$a7
    sta.l $7e1f9e
    plx
    jml $c50003                 ; displaced long call, return to FF:5B61

MenuCursor:
    lda.w NewStage
    cmp.b #2
    bne StandardCursor
    lda.w SourceSlot
    rtl
StandardCursor:
    stz.w Cache
    lda.w Last
    rtl

FreshScan:
    stz.w Cache
CachedScan:
    lda.w Cache
    bne Ready
    ldx.w #$00ff
ClearScan:
    stz.b $00,x
    dex
    bpl ClearScan
    jsr.w Scan
    inc.w Cache
Ready:
    rts

SetSlot:
    sta.b SlotId
    jsr.w SelectRow
    lda.b SlotId
    clc
    adc.b #$31
    sta.b Ptr+2
    lda.b Rows+1,x
    sta.b Ptr+1
    stz.b Ptr
    rts

Snapshot:
    lda.b SlotId
    sta.w Wanted
    ldy.w #0
SnapshotByte:
    lda.b Rows,x
    sta.w Expected,y
    inx
    iny
    cpy.w #16
    bne SnapshotByte
    ldx.b Row
    rts

CompareRow:
    cmp.b #3
    bcs RowChanged
    cmp.w Wanted
    bne RowChanged
    jsr.w SetSlot
    ldy.w #0
CompareByte:
    lda.b Rows,x
    cmp.w Expected,y
    bne RowChanged
    inx
    iny
    cpy.w #16
    bne CompareByte
    ldx.b Row
    sec
    rts
RowChanged:
    clc
    rts

; Replace C5:ED2A validation only. C5:ED7E still constructs the real preview.
CheckPreview:
    phd
    ldx.w #DP
    phx
    pld
    lda.w Cache
    bne PreviewReady
    jsr.w FreshScan
    ; A long scan leaves a stale VBlank flag. Resume row construction at
    ; the beginning of a menu frame. Boot service 0B has no menu NMI.
    lda.w $1302
    cmp.b #$c5
    bne PreviewReady
    stz.w $0605
SyncPreview:
    lda.w $0605
    beq SyncPreview
    stz.w $0605
PreviewReady:
    lda.w SlotArg
    cmp.b #3
    bcs InvalidPreview
    jsr.w SetSlot
    jsr.w Snapshot
    lda.w NewStage
    cmp.b #2
    bne PreviewAvailable
    lda.b ReadOnly
    bne InvalidPreview
    lda.b Rows,x
    cmp.b #1
    bne InvalidPreview
PreviewAvailable:
    lda.b Rows,x
    dec a
    cmp.b #2
    bcs InvalidPreview
    rep #$20
    lda.b Ptr
    clc
    adc.w #58
    sta.w Preview
    sep #$20
    lda.b Ptr+2
    sta.w Preview+2
    pld
    lda.b #0
    rtl
InvalidPreview:
    pld
    lda.b #1
    rtl

; The live run always reads pending characters from the most recently
; accepted page. No pointer to another slot ever goes on disk.
BindRow:
    lda.b SlotId
    sta.w ProfileSlot
    lda.b Rows+1,x
    sta.w ProfileY
    rep #$20
    lda.b Rows+2,x
    sta.w ProfileG
    lda.b Rows+4,x
    sta.w ProfileC
    lda.b Rows+6,x
    sta.w ProfileC+2
    sep #$20
    rts

; Copy only after rechecking the exact selected identity. The original call
; site branches on Z. Set it from the status after restoring D.
LoadSnapshot:
    phd
    ldx.w #DP
    phx
    pld
    jsr.w FreshScan
    lda.w SlotArg
    jsr.w CompareRow
    bcc FailLoad
    lda.b Rows,x
    dec a
    cmp.b #2
    bcs FailLoad
    lda.b SlotId
    sta.w Last
    jsr.w BindRow
    lda.b Rows+8,x
    sta.w Eligible
    asl a
    sta.w Restart
    stz.w Borrowed
RestoreConsumed:
    jsr.w LoadFormer
    ldy.w #$f73
    lda [Ptr],y
    sta.w Joined
    ldy.w #$f04
    ldx.w #0
RestoreFlags:
    lda [Ptr],y
    sta.w Merged,x
    iny
    inx
    cpx.w #32
    bne RestoreFlags
    rep #$20
    ldy.w #58
RestoreWord:
    lda [Ptr],y
    sta.w BaseIn,y
    iny
    iny
    cpy.w #$ae4
    bne RestoreWord
    sep #$20
    stz.w $0605
    pld
    lda.b #0
    rtl
FailLoad:
    pld
    lda.b #1
    rtl

; SaveSelectedSlot has finished packing Buffer+2 through +AA4.
StoreSnapshot:
    phd
    ldx.w #DP
    phx
    pld
    lda.w Setup
    beq StoreNormal
    jsr.w InitializeBoard
    bcc StoreRefused
StoreNormal:
    jsr.w SaveTransaction
StoreRefused:
    lda.b Result
    sta.w Issue
    beq ReportOK
    stz.w Written                ; suppress the stock Saved notice
ReportOK:
    stz.w $0605
    pld
    rtl

SaveTransaction:
    jsr.w FreshScan
    inc.b Result
    lda.w Session
    cmp.b #$a7
    bne CannotSave
    lda.b ReadOnly
    bne CannotSave
    lda.w SlotArg
    jsr.w CompareRow
    bcc CannotSave
    lda.b Rows,x
    cmp.b #2
    bcs CannotSave
    jsr.w CheckSource
    bcc CannotSave
    jsr.w Plan
    bcc CannotSave
    stz.w Cache
    jsr.w WritePage
    lda.b Result
    bne CannotSave
    lda.b SlotId
    sta.w Last
    stz.w Borrowed
    ; The committed page contains every unconsumed profile. Switch the
    ; session only after WritePage has verified the final marker and CRC.
    lda.b SlotId
    sta.w ProfileSlot
    lda.b Target+1
    sta.w ProfileY
    rep #$20
    lda.b Head+8
    sta.w ProfileG
    lda.b SavedLo
    sta.w ProfileC
    lda.b SavedHi
    sta.w ProfileC+2
    sep #$20
CannotSave:
    rts

CheckSource:
    ldx.b Row
    lda.w Restart
    beq Allow
    cmp.b #2
    bne SourceError
    lda.w ProfileSlot
    cmp.b #3
    bcs SourceError
    jsr.w SelectRow
    lda.b Rows,x
    dec a
    cmp.b #2
    bcs SourceError
    lda.b Rows+1,x
    cmp.w ProfileY
    bne SourceError
    rep #$20
    lda.b Rows+2,x
    cmp.w ProfileG
    bne SourceError16
    lda.b Rows+4,x
    cmp.w ProfileC
    bne SourceError16
    lda.b Rows+6,x
    cmp.w ProfileC+2
    bne SourceError16
    sep #$20
    lda.b SlotId
    jsr.w SelectRow
Allow:
    sec
    rts
SourceError16:
    sep #$20
SourceError:
    clc
    rts

; Save screen only. Reject damaged or incompatible rows before the stock
; overwrite prompt. The C5 stub plays sound 1 and returns to PollSaveMenu.
; Repeat all media checks during the transaction, after packing.
PermitRow:
    stz.w Setup
    lda.b $dc
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    adc.b #5
    sta.b $4c
    lda.b $dc
    dec a
    cmp.b #3
    bcs ForbiddenRow
    phd
    ldx.w #DP
    phx
    pld
    jsr.w SelectRow
    lda.b ReadOnly
    beq KnownBoard
    jsr.w OfferSetup
    bcc Blocked
    bra PermitSelected
KnownBoard:
    lda.b Rows,x
    cmp.b #2
    bcs Blocked
    lda.w Session
    cmp.b #$a7
    bne Blocked
PermitSelected:
    pld
    lda.b #0
    rtl
Blocked:
    pld
ForbiddenRow:
    lda.b #1
    sta.b $06
    sta.w Issue
    rtl
