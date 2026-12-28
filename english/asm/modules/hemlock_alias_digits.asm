; Branch from the existing Party Check only for IDs >= $08.
; $5E:7093 = SEC, RTS and $5E:7098 = CLC, RTS.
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
.ORG $7093
Accept:
.ORG $7098
Reject:
.ORG $709a
    cmp.w #$21
    bcc Reject
    cmp.w #$29
    bcs Reject
    cpx.w #0
    beq Reject
    ; Rebalance only the initial map generation (JSR Check at 5E:710A).
    ; Name upload, save width and item refresh must not wait.
    lda.b $01,s
    cmp.w #$710c
    bne Accepted
    lda.w #172
Balance:
    dec a
    bne Balance
    nop
    nop
Accepted:
    bra Accept
