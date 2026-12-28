; Enter only after FA:5B10 identified a WRAM expansion. Keep the
; Japanese glyph loop untouched, including names used by other actors.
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
.ORG PlayerOrigin
    lda.w $f300
    cmp.b #$e6
    bcc Native
    cmp.w $d56d
    bne Native
    ; The proportional reader checks the cursor bounds and every
    ; expanded byte. Clear both edges for its stock glyph fallback.
    rep #$20
    stz.w $d33f
    stz.w $d35f
    sep #$20
    jml PlayerProportional
Native:
    ; Preserve the tested timing of Khalid's return from Garuda.
    nop
    lda.b $77
    cmp.b #1
    jml $fa5b1a
