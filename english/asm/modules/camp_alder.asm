; Called from the 854 guard after the saved bank, depth, event number
; and limit are checked. A contains the word saved after the name lookup.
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
.ORG $75ff
    cmp.w #$883b
    bne Julian
    jml Monika
Julian:
    cmp.w #Actor
    bne Native
    lda.b $7b
    cmp.w #$d571
    bne Native
    lda.w $d56d
    cmp.w #$a9a6
    bne Native
    lda.w $d56f
    cmp.w #$ae82
    bne Native
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #4
    bcs Native
    jmp $76a3
Native:
    sep #$20
    jml $fa5b90
.ORG $76a3
    cmp.w #3
    beq Blank
    ldx.w #$78e3
    cmp.w #0
    beq Copy
    ldx.w #$c212
    cmp.w #1
    beq Copy
    ldx.w #$c315
Copy:
    ldy.w #0
Loop:
    lda.l $e30000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Loop
    jml $fa5cac
Blank:
    ldx.w #62
Clear:
    stz.w $d33f,x
    dex
    dex
    bpl Clear
    jml $fa5cac

; The proportional player name renderer already tests for the invitation
; comma before reaching this branch. Add the period only in this reply.
.ORG $cd3c
    bcs Comma
    lda.b $77
    and.w #$00ff
    cmp.w #2
    bne Last
    lda.w $d51b
    cmp.w #$0854
    bne Last
    lda.w $d524
    and.w #$00ff
    cmp.w #$ef
    bne Last
    lda.w $d522
    cmp.w #Actor
    bne Last
    lda.w $d525
    cmp.w #Limit
    bne Last
    lda.w #$0010
    jml $c6a287
Comma:
    lda.w #$001c
    jml $c6a287
Last:
    jml $c6a31c
