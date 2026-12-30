; Isolated 8G1d selector. JSL from C0:3C71 with M=X=0, D=0, DBR=7E.
; X is twice the room number. Return the adjacent offsets in B7 and BA.
; B9 used to be set to F8 at C0:3C8A. The test now rereads B9 there.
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
SelectRecord:
    php
    cpx.w #OriginalEnd
    bcc Original
    cpx.w #TrialEnd
    bcs Invalid
    lda.l TrialIndex,x
    sta.b $B7
    lda.l TrialIndex+2,x
    cmp.b $B7
    beq Invalid
    bcc Invalid
    sta.b $BA
    sep #$20
    lda.b #TrialBank
    bra StoreBank
Original:
    lda.l $F80500,x
    sta.b $B7
    lda.l $F80502,x
    sta.b $BA
    sep #$20
    lda.b #$F8
StoreBank:
    sta.b $B9
    plp
    rtl
; No valid route reaches an absent or descending record. Fail closed in
; the test image before the reader can consume the wrong bank.
Invalid:
    bra Invalid
SelectEnd:
