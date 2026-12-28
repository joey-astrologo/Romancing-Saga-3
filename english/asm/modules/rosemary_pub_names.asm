; Enter only at depth 3 from the Exile reader. A8, X/Y16.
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
.ORG $1000
    lda.w $d529
    cmp.b #$53
    bne Other
    jml $537a21
Other:
    ; B2E stays in FC. Only B2D in bank 53 uses our English member list.
    cmp.b #$fc
    bne Exit
    lda.b $7a
    cmp.b #$7e
    bne Exit
    lda.w $d524
    cmp.b #$53
    bne Exit
    rep #$20
    lda.w $d51b
    cmp.w #$0b2e
    bne Miss
    lda.w $d522
    cmp.w #$54da
    bne Miss
    lda.w $d525
    cmp.w #$552d
    bne Miss
    lda.w $d52a
    cmp.w #$c666
    bne Miss
    ldx.w #8
Find:
    lda.w $d527
    cmp.l $691180,x
    beq Found
    dex
    dex
    bpl Find
Miss:
    sep #$20
Exit:
    jml $fa5b90
Found:
    ; Map the return from 39 nn to one of the five live party records.
    ; The name ID at F000 can differ from the character ID at F001.
    lda.l $69118a,x
    tax
    lda.w $f000,x
    and.w #$00ff
    cmp.w #42
    bcs Miss
    asl a
    asl a
    asl a
    asl a
    tax
    lda.b $7b
    cmp.l $69120a,x
    bne Extension
    sec
    sbc.w #$d56d
    tay
    phx
    txa
    clc
    adc.l $69120a,x
    sec
    sbc.w #$d56d
    tax
Compare:
    ; Match the bytes the game actually read, excluding slot padding.
    dex
    dey
    sep #$20
    lda.w $d56d,y
    cmp.l $691200,x
    bne BadData
    rep #$20
    cpy.w #0
    bne Compare
    plx
    cpx.w #$0090
    beq Boy
    cpx.w #$0110
    beq Minstrel
    lda.b $78
    sec
    sbc.w #$d56e
    jmp Index
BadData:
    plx
    jml $fa5b90
Extension:
    cpx.w #$0090
    beq Boy
    cpx.w #$0110
    beq Minstrel
Invalid:
    sep #$20
    jml $fa5b90
Minstrel:
    ; One double-byte character and one single-byte character become
    ; three English cells. Append one blank in the scratch text buffer.
    lda.w $d56d
    cmp.w #$8f22
    bne Invalid
    sep #$20
    lda.w $d56f
    cmp.b #$f0
    bne Invalid
    rep #$20
    lda.b $7b
    cmp.w #$d570
    bne Extra
    sep #$20
    lda.b #$50
    sta.w $d570
    rep #$20
    inc.b $7b
Extra:
    lda.b $7b
    cmp.w #$d571
    bne Invalid
    lda.b $78
    sec
    sbc.w #$d56f
    bra Index
Boy:
    ; Two double-byte characters need four cells in English.
    ; The added blanks have no effect on the stored name.
    lda.w $d56d
    cmp.w #$0b21
    bne Invalid
    lda.w $d56f
    cmp.w #$0d21
    bne Invalid
    lda.b $7b
    cmp.w #$d571
    bne Extended
    lda.w #$5050
    sta.w $d571
    inc.b $7b
    inc.b $7b
Extended:
    lda.b $7b
    cmp.w #$d573
    bne Reject
    lda.b $78
    cmp.w #$d56f
    bne Beyond
    lda.w #0
    bra Index
Beyond:
    sec
    sbc.w #$d570
Index:
    ; X indexes a 16-byte record. A indexes a 64-byte drawing block.
    cmp.w #8
    bcs Reject
    cmp.l $69120c,x
    bcs Clear
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $691208,x
    tax
    ldy.w #0
Copy:
    lda.l $690000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
Clear:
    ; Preserve original name cadence when English needs fewer cells.
    ldx.w #62
Blank:
    stz.w $d33f,x
    dex
    dex
    bpl Blank
    jml $fa5cac
Reject:
    sep #$20
    jml $fa5b90

.ORG $1180
    .dw $c641,$c64a,$c653,$c65c,$c665
    .dw $0080,$0100,$0180,$0200,$0280
