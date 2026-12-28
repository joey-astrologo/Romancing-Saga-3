; The profile reads $7E:F300 directly. A later latch at C0:01AA
; seeds the field RNG from the horizontal counter. Keep the three NOPs
; to match the tested default openings on Snes9x.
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
    nop
    nop
    nop
    php
    sep #$20
    lda.l $7ef300
    cmp.b #$e6
    bcs English
Stock:
    plp
    jmp $de2d
English:
    plp
    jmp $2900

; Continue and Save draw from an eight-byte copy, before the party
; has necessarily loaded. Never consult the current hero for a slot.
.ORG $2970
Slot:
    php
    sep #$20
    lda.b [$75]
    cmp.b #$e6
    bcc Stock
    bra English

; Use the native full-name rejection when kana remain. The battle
; and dialogue readers require a leading English capital.
.ORG $2980
Length:
    lda.l $7ef300
    cmp.b #$50
    beq Ready
    cmp.b #$e6
    bcs Ready
    lda.b #8
    rts
Ready:
    lda.w $3d89
    rts
