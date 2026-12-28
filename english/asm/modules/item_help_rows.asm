; Add the remaining item records to the direct trial without a page timer.
; Use the menu's native one-, two- or three-row selection and transfer.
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
.ORG $4000
; C5:6B3E, A16. The help selector has already supplied FD and its offset.
    lda.b $75
    cmp.w #$6279
    beq Panacea
    cmp.w #$6299
    beq Depetrifier
    cmp.w #$70f3
    beq Stone
    cmp.w #$725e
    bne Original
    lda.w #$4230
    bra Two
Stone:
    lda.w #$4220
Two:
    sta.b $75
    sep #$20
    lda.b #3
    bra Source
Panacea:
    lda.w #$4200
    bra Three
Depetrifier:
    lda.w #$4210
Three:
    sta.b $75
    sep #$20
    lda.b #5
Source:
    sta.b $38
    lda.b #$5a
    sta.b $77
Original:
    sep #$20
    lda.b $38
    rtl

.ORG $4080
; C5:DD91. A single control cell in each synthetic row consumes the
; correct number of native bytes while the map uses the English width.
    phx
    jsr Lookup
    bcc OriginalWidth
    lda.l $5a4300,x
    plx
    sta.b $0c
    rtl
OriginalWidth:
    plx
    jml $5a0000

.ORG $40a0
; C5:DDA3. Replace the staged row, then advance by its displayed width.
    phx
    jsr Lookup
    bcs Transfer
    plx
    jml $5a0020
Transfer:
    phb
    phy
    lda.l $5a4300,x
    sta.b $4a
    rep #$20
    lda.b $0a
    clc
    adc.w #$2b28
    tay
    lda.l $5a4302,x
    tax
    lda.b $4a
    and.w #$ff
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    dec a
    .db $54,$7e,$5a
    ply
    plb
    plx
    lda.b $4a
    rtl
Lookup:
    lda.b $77
    cmp.b #$5a
    bne Native
    lda.b $76
    cmp.b #$42
    bne Native
    rep #$20
    lda.b $75
    and.w #$ff
    asl a
    tax
    sep #$20
    lda.l $5a4300,x
    beq Native
    sec
    rts
Native:
    clc
    rts

; C5:69E5 leaves the former HDMA height in effect. Restore the
; original before hiding only after an expanded item record.
.ORG $4120
Hide:
    rep #$20
    lda.b $04,s
    cmp.w #$74eb
    beq Bag
    cmp.w #$7647
    beq Bag
    cmp.w #$7837
    beq Bag
    sep #$20
    lda.b $77
    cmp.b #$5a
    bne Hidden
    lda.b $76
    cmp.b #$42
    bne Hidden
    lda.b $75
    cmp.b #$06
    beq WasTwo
    cmp.b #$16
    beq WasTwo
    cmp.b #$24
    beq WasOne
    cmp.b #$34
    bne Hidden
WasOne:
    lda.b #$08
    bra Restore
WasTwo:
    lda.b #$18
Restore:
    sta.w $57b7
Hidden:
    lda.b #$30
    rtl


; As in C5:798A, look up the current row. The bag heading can have
; replaced $75 after the initial item was displayed.
Bag:
    phx
    sep #$20
    lda.w $3d84
    asl a
    asl a
    asl a
    clc
    adc.b $db
    asl a
    rep #$20
    and.w #$ff
    tax
    sep #$20
    lda.w $4f05,x
    plx
    cmp.b #3
    beq WasTwo
    cmp.b #4
    beq WasTwo
    cmp.b #5
    beq WasOne
    cmp.b #6
    beq WasOne
    cmp.b #7
    beq WasOne
    cmp.b #$f0
    beq WasOne
    bra Hidden
