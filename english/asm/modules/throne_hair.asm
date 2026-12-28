; Bank 55 only. Keep the existing farewell lookup at both stack depths.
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
.ORG $7c00
    ; Only reached after the original B69 comparison misses.
    cmp.w #$0b66
    beq Hair
    clc
    rts
Hair:
    ; Discard the failed lookup's JSR return. A is still 16-bit.
    pla
    jsr Locate
    bcc Reject
    cmp.w #Return
    bne Reject
    lda.b $7b
    cmp.w #$d571
    bne Reject
    lda.w $d56d
    cmp.w #$9187
    bne Reject
    lda.w $d56f
    cmp.w #$96a9
    bne Reject
    lda.b $78
    cmp.w #$d571
    bne Draw
    ; Skip the extra keyboard cell. Stock ends with three dots.
    inc.w $d522,x
    inc.w $d522,x
Draw:
    sec
    sbc.w #$d56e
    cmp.w #4
    bcs Reject
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Loop:
    lda.l $557e00,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Loop
    jml $fa5cac
Reject:
    sep #$20
    jml $fa5b90
Locate:
    ldx.w #0
    lda.b $77
    and.w #255
    cmp.w #2
    beq Check
    cmp.w #3
    bne Unknown
    ldx.w #5
Check:
    lda.w $d524,x
    and.w #255
    cmp.w #$55
    bne Unknown
    lda.w $d525,x
    cmp.w #Limit
    bne Unknown
    lda.w $d522,x
    sec
    rts
Unknown:
    clc
    rts

.ORG $7ca0
    jsr Locate
    bcc Native
    cmp.w #Return
    beq First
    cmp.w #Return+2
    bne Native
    ; A one-letter name with its dots can overflow a single cell.
    lda.b $7b
    cmp.w #$d56e
    bne Native
    lda.w #$fff0
    sta.b $93
    bra Clone
Native:
    jml $4550b7
First:
    lda.b $78
    cmp.b $7b
    bne Clone
    cmp.w #$d56e
    beq Clone
    inc.w $d522,x
    inc.w $d522,x
Clone:
    pla
    sep #$20
    pla
    rep #$20
    ldx.w #62
    jmp $7d00

.ORG $7ce0
Dots:
    ; A equals the buffer base plus Y. Append exactly three periods.
    sec
    sbc.b $7b
    cmp.w #3
    bcs Done
    lda.w #$10
    jmp $7d18
Done:
    jmp $7dad
