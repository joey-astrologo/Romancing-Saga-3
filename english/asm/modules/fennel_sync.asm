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
.ORG $8600
Native:
    ; Enter by JML from 5D:4177. The underlay already saved P and A.
    ; Its two special item transfers have already branched elsewhere.
    rep #$20
    lda.l $7ed51b
    cmp.w #$0b4a
    beq Palace
    ; Retain the original compare flags, saved P and A and every
    ; width-specific branch, including the Water of Life handler.
    lda.b $80
    cmp.w #7
    jml $ea0ee9
Palace:
    ; Keep the measured palace transfer phase.
    .REPT 8
        nop
    .ENDR
Lookup:
    ; The low source byte selects the first possible table entry.
    ; Reject aliases unless every field matches, including source bank.
    phx
    lda.b $aa
    and.w #$ff
    tax
    lda.l $688700,x
    and.w #255
    bne Match
Exit:
    plx
    pla
    plp
    jml $ea0ee0
Next:
    ; Continue through the repeated pointer for a different actor
    ; or for the same skill appearing below a newly learned skill.
    txa
    clc
    adc.w #18
    tax
    bra Check
Match:
    tax
Check:
    lda.b $aa
    cmp.l $688800,x
    bne Exit
    lda.b $ac
    and.w #$ff
    cmp.w #$fd
    bne Exit
    lda.b $9e
    cmp.l $688802,x
    bne Next
    lda.b $7e
    cmp.l $688804,x
    bne Next
    lda.b $80
    cmp.l $688806,x
    bne Exit
    lda.b $4b
    and.w #$ff
    cmp.l $68880e,x
    bne Exit
    txa
    pha
    lda.l $688810,x
    tax
Wait:
    ; Compensate for removing one single-byte glyph. A longer pair
    ; of tile transfers needs a correspondingly shorter wait.
    dex
    bne Wait
    sep #$20
    ; Keep right alignment for the Japanese underlay while staging.
    inc.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    inc.b $64
    dec.b $aa
    dec.b $7e
    dec.b $7e
    rep #$30
    plx
    phy
    phb
    lda.l $688808,x
    pha
    lda.l $68880a,x
    tay
    phy
    lda.l $68880c,x
    tax
    ; Stack offsets 1 and 3 hold the destination and byte count.
    ; MVN updates X so the second transfer continues in the same strip.
    .db $a3,$03
    .db $54,$7e,$68
    pla
    clc
    adc.w #$0200
    tay
    pla
    .db $54,$7e,$68
    plb
    ply
    plx
    pla
    plp
    ldx.b $aa
    rtl
