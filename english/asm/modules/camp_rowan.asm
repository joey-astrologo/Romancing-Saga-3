; Reached from both the normal and expanded guard for EF events >= 854.
; The data bank still points at WRAM. A holds the 16-bit event number.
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
.ORG $86bc
    bne Branches
    ; Rejoin Alder's existing 854 guard for Monika and Julian.
    lda.w $d525
    cmp.w #$892c
    bne Native
    lda.w $d522
    jml $e375ff
Branches:
    cmp.w #$0857
    beq Prayer
    cmp.w #$0855
    beq Ellen
    cmp.w #$0856
    bne Native
    lda.w $d525
    cmp.w #SarahEnd
    bne Native
    lda.w $d522
    cmp.w #SarahName
    bne Native
    ldx.w #$8e20
    bra Check
Ellen:
    lda.w $d525
    cmp.w #EllenEnd
    bne Native
    lda.w $d522
    cmp.w #EllenName
    bne Native
    ldx.w #$8e00
Check:
    lda.b $7b
    cmp.w #$d56f
    bne Native
    lda.w $d56d
    cmp.w #$a88c
    bne Native
    lda.b $78
    cmp.w #$d56e
    bne Second
    ; Shared opening Sarah reader, beginning at LDX #0.
    jml $fa5b75
Second:
    cmp.w #$d56f
    bne Native
    ; Only the default name needs the third punctuation block. Bypass
    ; its two-byte skip in the nested name return, leaving 852 intact.
    inc.w $d522
    inc.w $d522
    ldy.w #0
Prefix:
    phx
    tyx
    lda.l $fa5a40,x
    plx
    sta.w $d33f,y
    iny
    iny
    cpy.w #32
    bne Prefix
    bra EndTile
Native:
    sep #$20
    jml $fa5b90
Prayer:
    lda.w $d525
    cmp.w #MonikaEnd
    bne Native
    lda.w $d522
    cmp.w #MonikaName
    bne Native
    lda.b $7b
    cmp.w #$d571
    bne Native
    lda.w $d56d
    cmp.w #$2155
    bne Native
    lda.w $d56f
    cmp.w #$ed29
    bne Native
    lda.b $78
    cmp.w #$d56e
    beq First
    cmp.w #$d570
    beq Middle
    cmp.w #$d571
    bne Native
    ldx.w #128
    bra Copy
First:
    ldx.w #0
    bra Copy
Middle:
    ldx.w #64
Copy:
    ldy.w #0
Block:
    lda.l $ed9e00,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Block
    cpx.w #192
    bne Draw
    ldx.w #$8e40
    ldy.w #32
EndTile:
    lda.l $ef0000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne EndTile
Draw:
    jml $fa5cac

; Final fallback from the Hazel keyboard reader. It already handled 853
; and 854. Edited Sarah names carry punctuation in the last printed cell.
.ORG $87c0
    lda.b $77
    and.w #$00ff
    cmp.w #2
    bne Last
    lda.w $d524
    and.w #$00ff
    cmp.w #$ef
    bne Last
    lda.w $d51b
    cmp.w #$0856
    bne Last
    lda.w $d525
    cmp.w #SarahEnd
    bne Last
    lda.w $d522
    cmp.w #SarahName
    bne Last
    lda.w #1
    jml $c6a287
Last:
    jml $c6a31c
