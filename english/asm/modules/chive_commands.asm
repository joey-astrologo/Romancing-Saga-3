; Reuse Caraway's checked seven-cell drawing path and leave measurement alone.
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
.ORG $a400
Wide:
    cmp.w #$2cde
    beq Volley
    jml $ffe146
Volley:
    phx
    ; Keep the setup time of the earlier multi-width path. Check the
    ; seven-cell width here and again in the shared geometry check.
    ldx.w #$97e0
    lda.b $80
    cmp.w #7
    beq Seven
    jmp $9076
Seven:
    ldx.w #$97e0
    bra Draw
Draw:
    jmp $9044
.ORG $a420
LastId:
    cpx.w #$9820
    bne Reject
    ldx.w #$97f0
    bra Draw
Reject:
    jmp $9076
.ORG $a440
Cancel:
    ; B returns through the original unmodified renderer for other widths.
    cmp.w #$2cde
    bne Previous
    lda.b $80
    cmp.w #7
    beq Volley
    jmp $915a
Previous:
    cmp.w #$2cd4
    jmp $9153
