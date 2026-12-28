; From C5:95D4 with A8 and the game data bank in WRAM. Keep the English
; keyboard path separate so a custom name has Relay's counter timing.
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
.ORG $2950
Profile:
    php
    lda.w $f300
    cmp.b #$e6
    bcs Custom
    ; Two direct-page reads preserve the counter sample on default routes.
    ; The pointer is live and unchanged. PLP below restores flags.
    bit.b $75
    bit.b $75
    rep #$20
    jsr $2a2a
    plp
    rts
Custom:
    nop
    nop
    nop
    nop
    nop
English:
    plp
    jmp $2900
Stock:
    plp
    jmp $de2d

; Leave save labels on their own path, reading the slot copy.
.ORG $2970
Slot:
    php
    sep #$20
    lda.b [$75]
    cmp.b #$e6
    bcc Stock
    bra English
