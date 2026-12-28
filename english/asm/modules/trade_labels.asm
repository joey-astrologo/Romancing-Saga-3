; Shared high-resolution business name buffer. Keep C4:3A89 and its original
; address calculation. Dispatch the panel labels by their original message ID.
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
.ORG $1b00
Entry:
    sta.b $1c
    stx.b $1e
    lda 1,s
    cmp.w #$3a86
    bne Label
    jmp Town
Label:
    cmp.w #$3ac3
    bne Firm
    ldx.b $1a
    cpx.w #1072
    bcs Resume
    lda.l $6c6240,x
    beq Resume
    tax
    lda.b $1a
    cmp.w #26
    bcs Day
    phx
    tax
    lda.l $6c2410,x
    tax
    beq NoDelay
Pace:
    dex
    bne Pace
NoDelay:
    plx
    jmp Print
Day:
    cmp.w #600
    bne CheckDay
    lda.w $cdce
    and.w #255
    cmp.w #1
    bne Towns
    ldx.w #$24a0
Towns:
    jmp Print
CheckDay:
    cmp.w #124
    bne Print
    phx
    ldx.w #5300
Clock:
    dex
    bne Clock
    plx
    jmp Print
Resume:
    ldx.b $1e
Firm:
    lda.b $1c
    cpx.w #$0efd
    bne Native
    cmp.w #$3e40
    bcc Native
.IFDEF OWNERS
    cmp.w #$4c32
.ELSE
    cmp.w #$495a
.ENDIF
    bcs Native
    ldy.b $c7
    cpy.w #2
    bne Native
    ; (address - base) / 14. The inverse of 7 mod 256 is -73.
    sec
    sbc.w #$3e40
    lsr a
    sta.b $1a
    asl a
    asl a
    asl a
    clc
    adc.b $1a
    asl a
    asl a
    asl a
    clc
    adc.b $1a
    eor.w #$ffff
    inc a
    and.w #255
    asl a
    tax
.IFDEF OWNERS
    lda.l $6c5820,x
.ELSE
    lda.l $6c1800,x
.ENDIF
    tax
    ; Keep the animated hand clear of the first letter. The original
    ; list loops set BF separately for each company.
    lda 4,s
    cmp.w #$a410
    beq Inset
    cmp.w #$5cb3
    beq Inset
    cmp.w #$6374
    beq Inset
    cmp.w #$b28a
    beq Inset
    cmp.w #$b728
    bne Print
Inset:
    lda.b $bf
    clc
    adc.w #12
    sta.b $bf
    jmp Print
Native:
    jml $c439ff

; X points at advance width followed by Bold glyph IDs and FF.
Print:
    lda.l $6c0000,x
    and.w #255
    clc
    adc.b $bf
    sta.b $1a
    lda.b $c3
    and.w #255
    bne Paint
    jmp Done
Paint:
    ; High-resolution tile offsets. One 128-pixel block uses 256
    ; bytes, with the bottom eight scanlines at +128.
    lda.b $c1
    and.w #$07f0
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $0e
    ; The acquisition list is masked by a scanline at each outer edge.
    ; Shift only the first and third text rows into the visible area.
    stz.b $16
    ; The board's town count shares these coordinates without a mask.
    lda.b $1c
.IFDEF PANELS
    ; Group skills start at BF 0880. The first scanline of the
    ; three-row picker is hidden by the upper edge of the window.
    lda 3,s
    cmp.w #$8696
    bne CompanyRows
    lda.b $bf
    cmp.w #$0a00
    bcs Straight
    dec.b $16
    bra Straight
CompanyRows:
    lda.b $1c
    ; The item, town and skill lists share the same buffer addresses.
    ; Only fixed-size company names use the masked acquisition rows.
    cmp.w #$3e40
    bcc Straight
.IFDEF OWNERS
    cmp.w #$4c32
.ELSE
    cmp.w #$495a
.ENDIF
    bcs Straight
.ELSE
    cmp.w #$899e
    beq Straight
    cmp.w #$89a3
    beq Straight
.ENDIF
    lda.b $c1
    bne Straight
    lda.b $bf
    cmp.w #$0980
    bcc Straight
    cmp.w #$0b00
    bcs Lower
    dec.b $16
    bra Straight
Lower:
    cmp.w #$0c80
    bcc Straight
    cmp.w #$0e00
    bcs Straight
    inc.b $16
Straight:
    lda.b $bf
    jsr Offset
    inc a
    inc a
    ldy.b $c7
    bne Single
    dec a
    dec a
    asl a
    clc
    adc.w #10
Single:
    sta.b $d0
Next:
    inx
    lda.l $6c0000,x
    and.w #255
    cmp.w #255
    beq Done
    stx.b $10
    tax
    lda.l $6c2380,x
    and.w #255
    pha
    txa
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b $16
    tax
    lda.b $bf
    and.w #7
    sta.b $14
    lda.b $bf
    jsr Offset
    ldy.b $c7
    bne Normal
    asl a
    clc
    adc.w #8
    tay
    and.w #$f0
    cmp.w #$f0
    beq DoubleEdge
    jsr Double
    bra Advance
DoubleEdge:
    jsr FarEdge
    bra Advance
Normal:
    tay
    and.w #$78
    cmp.w #$78
    beq Edge
    jsr Regular
    bra Advance
Edge:
    jsr Boundary
Advance:
    pla
    clc
    adc.b $bf
    sta.b $bf
    ldx.b $10
    bra Next
Done:
    lda.b $1a
    sta.b $bf
    lda.b $c3
    and.w #255
    beq Return
    lda.b $bf
    dec.b $bf
    dec a
    jsr Offset
    inc.b $bf
    ldy.b $c7
    bne ShortEnd
    asl a
    clc
    adc.w #$116
    bra SetEnd
ShortEnd:
    clc
    adc.w #$8e
SetEnd:
    sta.b $d2
Return:
    sep #$20
    stz.b $09
    rep #$20
    lda.b $1e
    xba
    and.w #255
    tay
    ldx.w #12
    lda.w #$50
    jml $c43a53

Offset:
    and.w #$ff80
    asl a
    clc
    adc.b $0e
    sta.b $12
    lda.b $bf
    and.w #$78
    ora.b $12
    rts

.MACRO Columns
Row\@:
    sep #$20
    lda.l $6c2d00,x
    beq Skip\@
    xba
    lda.b #0
    rep #$20
    phx
    ldx.b $14
    beq Shifted\@
Shift\@:
    lsr a
    dex
    bne Shift\@
Shifted\@:
    plx
    sep #$20
    pha
    xba
    ora.w $2000,y
    sta.w $2000,y
    pla
    beq Skip\@
    ora.w \1,y
    sta.w \1,y
Skip\@:
    rep #$20
    iny
    inx
    txa
    sec
    sbc.b $16
    and.w #15
    beq Finished\@
    cmp.w #8
    bne Row\@
    tya
    clc
    adc.w #\2
    tay
    bra Row\@
Finished\@:
    rts
.ENDM
Regular:
    Columns $2008 120
Boundary:
    Columns $2088 120

Double:
    Columns $2010 248
FarEdge:
    Columns $2110 248

.ORG $2000
Message:
    asl a
    tax
    stx.b $1a
    sec
    lda.l $fd7802,x
    jml $c43aaf

; FD:1DC0. Ten bytes per place. -51 is the inverse of 5 mod 256.
Town:
    lda.b $1c
    sec
    sbc.w #$1dc0
    lsr a
    sta.b $1a
    asl a
    clc
    adc.b $1a
    sta.b $1a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.b $1a
    eor.w #$ffff
    inc a
    and.w #255
    cmp.w #73
    bcs Original
    asl a
    tax
    lda.l $6c19a0,x
    beq Original
    tax
    jmp Print
Original:
    ldx.b $1e
    lda.b $1c
    jml $c439ff

.ORG $20a0
; Reassign one blank cell from the numerical area after the board's
; compressed tilemap has been unpacked, before the first transfer.
Board:
    lda.w #$224e
    sta.w $62d6
    lda.w #$0400
    ldx.w #$6000
    jml $c47c2e

.IFDEF FUNDS
.ORG $20c0
; Synthetic sentence prefix. X points to a local string, with no SFC ID.
    stz.b $1c
    stz.b $1e
    jmp Print
.ENDIF
