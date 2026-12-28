; Shared marker dispatch for low halves of 53 and 55, reached only on
; odd banks from 41:5841. Keep EF overflow and the Japanese miss path.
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
.ORG $2000
    cmp.b #$ef
    bne New
    rep #$20
    lda.b $8d
    jml $415849
New:
    cmp.b #$53
    beq Check
    cmp.b #$55
    bne Miss
Check:
    rep #$20
    lda.b $8d
    cmp.w #16
    bcs Invalid
    lda.b $78
    dec a
    bmi Invalid
    phx
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.b $7a
    cmp.b #$53
    beq First
    lda.l $541000,x
    jml $41581f
First:
    lda.l $540000,x
    jml $41581f
Invalid:
    sep #$20
Miss:
    jml $fa5b10

; Native WRAM names at the first depth in both events. The caller and
; expansion must agree before any static masks may replace the glyphs.
.ORG $2100
    cmp.b #$53
    bne Fallback
    rep #$20
    lda.w $d520
    cmp.w #Limit84C
    beq Find
    cmp.w #Limit84D
    bne Reject
Find:
    ldx.w #0
Next:
    lda.w $d51d
    cmp.l $542800,x
    beq Found
    txa
    clc
    adc.w #10
    tax
    cpx.w #Length
    bcc Next
Reject:
    sep #$20
Fallback:
    jml $fa5b90
Found:
    lda.b $7b
    cmp.l $542804,x
    bne Reject
    lda.w $d56d
    cmp.l $542806,x
    bne Reject
    lda.b $7b
    tay
    dey
    dey
    lda.w $0000,y
    cmp.l $542808,x
    bne Reject
    lda.b $78
    cmp.b $7b
    beq Position
    bcs Reject
Position:
    sec
    sbc.w #$d56e
    bcc Reject
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $542802,x
    tax
    ldy.w #0
Copy:
    lda.l $540000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac

; 4F 5C is a no-op outside 53. At dispatch, $78 points to the subopcode.
; The next three bytes give the actor and two offsets from the first row.
.ORG $2200
    lda.b $7a
    cmp.b #$53
    bne Stock
    ldy.w #1
    lda.b [$78],y
    cmp.w $f000
    bne Default
    .ifdef Forest
    ; The matching player slot occurs once for Khalid and twice for
    ; Julian. Keep the battle clock aligned on both controller routes.
    ; The balanced push and pull leave X intact. Never touch the RNG.
    cmp.b #4
    bne Name
    phx
    plx
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
Name:
    .endif
    lda.w $f300
    cmp.b #$e6
    bcc Default
    iny
    lda.w $f302
    cmp.b #$50
    bne Long
    iny
Long:
    lda.b [$78],y
    bra Advance
Default:
    lda.b #0
Advance:
    rep #$20
    and.w #$00ff
    clc
    adc.w #3
    adc.b $78
    sta.b $78
    sep #$20
    jml $c01c7a
Stock:
    jml $c01c8c

; English name keyboard. Enter with A16 and return the punctuation glyph
; only if the current return matches an edited layout in the correct slot.
.ORG $2300
    lda.b $77
    and.w #$00ff
    cmp.w #1
    bne Other
    lda.w $d51f
    and.w #$00ff
    cmp.w #$0053
    bne Other
    lda.w $d520
    cmp.w #Limit84C
    beq Lookup
    cmp.w #Limit84D
    bne Other
Lookup:
    ldx.w #0
    lda.w $d51d
Compare:
    cmp.l $542c00,x
    beq Punct
    inx
    inx
    inx
    inx
    cpx.w #Punctuation
    bcc Compare
Other:
    jml $ef87c0
Punct:
    lda.l $542c02,x
    jml $c6a287

; Start the keyboard reader at the exact pen after a static prefix. Carry
; the prefix's last partial mask into the first block of the live name.
.ORG $2400
    lda.w $d51f
    and.w #$00ff
    cmp.w #$0053
    beq Full
    stz.w $d37d
    stz.w $d37b
    stz.w $d379
    stz.w $d377
    stz.w $d375
    stz.w $d373
    stz.w $d371
    stz.w $d36f
    stz.w $d36d
    stz.w $d36b
    stz.w $d369
    stz.w $d367
    stz.w $d365
    ldx.w #36
Fast:
    stz.w $d33f,x
    dex
    dex
    bpl Fast
    .ifdef Elm
    ; Match the earlier Monika-to-Sinon map transition with both menu
    ; delete changes and the aligned 45:5000 keyboard reader installed.
    nop
    nop
    nop
    .endif
    rtl
Full:
Clear:
    stz.w $d33f,x
    dex
    dex
    bpl Clear
    lda.b $77
    and.w #$00ff
    cmp.w #1
    bne Restore
    lda.w $d51f
    and.w #$00ff
    cmp.w #$0053
    bne Restore
    lda.w $d520
    cmp.w #Limit84C
    beq Locate
    cmp.w #Limit84D
    bne Restore
Locate:
    ldx.w #0
Search:
    lda.w $d51d
    cmp.l $542e00,x
    beq Inline
    txa
    clc
    adc.w #6
    tax
    cpx.w #Offsets
    bcc Search
Restore:
    rtl
Inline:
    lda.l $542e02,x
    bpl Normal
    ldy.w $f301
    cpy.w #$5050
    beq Normal
    sec
    sbc.w #16
Normal:
    clc
    adc.b $93
    sta.b $93
    lda.b $78
    cmp.w #$d56e
    bne Restore
    lda.l $542e04,x
    beq Restore
    tax
    ldy.w #0
Fill:
    lda.l $540000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Fill
    bra Restore
