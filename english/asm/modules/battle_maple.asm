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
.ORG $0f80
; C2:CC1A. Replace the name at x=120, y=103. The game draws the
; punctuation separately. Advance its origin one step past the last r.
Speech:
    php
    rep #$20
    pha
    lda.b $aa
    cmp.w #$28ce
    bne Regular
    lda.b $7e
    cmp.w #$0d13
    bne Regular
    lda.b $80
    cmp.w #6
    bne Regular
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Regular
    rep #$20
    phx
    ldx.w #158
SpeechCopy:
    lda.l $d9fec0,x
    sta.l $7e9cf0,x
    lda.l $d9ff60,x
    sta.l $7e9ef0,x
    dex
    dex
    bpl SpeechCopy
    plx
    inc.b $7e
    pla
    plp
    rtl
Regular:
    rep #$20
    pla
    plp
    jml $d9e540

.ORG $0fd0
; C2:CBFF. The first combat action at $153D uses the formation coordinates
; in $164E..4F. Match the observed position and exact FD:28CE record.
; Keep the measured glyph count in scratch but request one extra cell.
SpeechWidth:
    pha
    lda.b $ac
    cmp.b #$fd
    bne SpeechStock
    rep #$20
    lda.b $aa
    cmp.w #$28ce
    bne SpeechStock
    lda.b $9e
    cmp.w #$153d
    bne SpeechStock
    lda.w $164e
    cmp.w #$180f
    sep #$20
    bne SpeechStock
    pla
    lda.b #3
    sta.b $64
    lda.b #4
    rtl
SpeechStock:
    sep #$20
    pla
    jml $feb585


.ORG $fad0
; C2:CD06. Preserve the original FE:A4D0 frame routine everywhere
; except this six-cell window. The game rounds the inner tile count
; from 9 to 10 and saves x, y for its epilogue at FE:A504.
Interior:
    rep #$20
    lda.b $aa
    cmp.w #$28ce
    bne Native
    lda.b $7a
    cmp.w #$0d13
    bne Native
    lda.b $80
    cmp.w #6
    bne Native
    lda.b $7c
    cmp.w #$0209
    bne Native
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Native
    inc.b $7c
    lda.b $7a
    pha
    sta.b $7e
    lda.b $7b
    pha
    sta.b $7f
    lda.b $1e
    bit.b #$40
    bne Frame
    ora.b #$20
    sta.b $1e
; Run the stock edge routines FE:A633, A687, A713. Each returns via
; RTS to the address after the pushed word. FE:A510 is the original
; RTL instruction, which returns here without patching the shared bank.
Frame:
    phk
    pea.w Inside-1
    pea.w $a50f
    pea.w $a712
    pea.w $a686
    jml $fea633
; Only fill the rightmost two cells of the interior. The new tiles
; cover the other three. This keeps the Naga draw ahead of VBlank.
Inside:
    lda.b #4
    sta.b $7c
    lda.b #$19
    sta.b $7a
    phk
    pea.w Restore-1
    pea.w $a50f
    jml $fea7af
Restore:
    lda.b #10
    sta.b $7c
    jml $fea504
Native:
    sep #$20
    jml $fea4d0
