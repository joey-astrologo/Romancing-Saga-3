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
.ORG $ea00
; Bank, origin and saved status are checked in Thyme.
; X is the title and A is the actor, other than 155B.
    cmp.w #$153d
    bne Other
    cpx.w #$2874
    bne Other
    lda.b $80
    cmp.w #3
    bne Other
    jmp $eb00
Other:
    jmp $db6d
.ORG $ea20
; This branch already implies actor 155B. A holds the cell count.
    cpx.w #$29fa
    bne Other
    cmp.w #8
    bne Other
    jmp $eb80
.ORG $ea40
; Only 2874 with native width 3 may widen at position 153D.
; Rejoin the bank and origin checks after matching the actor.
    cmp.w #$153d
    bne Native
    lda.b $aa
    cmp.w #$2874
    bne Native
    jmp $dba8
Native:
    jmp $dbc5
