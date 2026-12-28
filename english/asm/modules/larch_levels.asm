; Called by the shared field selector after lda.b $d6 in A16.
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
.ORG $FF00
Selector:
    and.w #$00ff
    cmp.w #3
    rts

; The native starter rows are drawn one transfer before equipped Spells.
; Request the existing cost masks in the same frame as the school names.
.ORG $FF10
Starter:
    jsl $5dfc00
    ldx.w #$2fd0
    stx.w $2b24
    rtl
