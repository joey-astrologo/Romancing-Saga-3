; Private dictionary reader only. Run by phrases.py in a reset harness.
; DP 00 source, 03 encoded length, 05 expected output length, 07 destination.
; DP 0A input cursor, 0C output cursor. Tables and both spans are bank-local.
; Return A8, X/Y16, carry set on length mismatch. Pinned dictionary is trusted.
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
.ORG $0000
    rep #$30
    stz.b $0a
    stz.b $0c
Next:
    ldy.b $0a
    cpy.b $03
    beq End
    sep #$20
    lda [$00],y
    rep #$20
    inc.b $0a
    and.w #$00ff
    asl a
    tax
    lda.l Phrases,x
    tax
    beq Error
    ldy.b $0c
    sep #$20
Copy:
    lda.l Phrases,x
    beq More
    cpy.b $05
    bcs Error
    sta [$07],y
    iny
    inx
    bra Copy
More:
    sty.b $0c
    rep #$20
    bra Next
End:
    ldy.b $0c
    cpy.b $05
    bne Error
    sep #$20
    clc
    rtl
Error:
    sep #$20
    sec
    rtl
