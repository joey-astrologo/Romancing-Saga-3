; The battle writes the inventory and sets the breakage bit before this
; window. Supply only the measured width and the two display rows.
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
.IFDEF Mastery
.DEFINE ArtBank $57
.ORG $2800
    jsl $feb585
    phx
    pha
    jsr Skill
    pla
    cmp.l $572400,x
    bcs Keep
    lda.l $572400,x
Keep:
    plx
    rtl
Skill:
    rep #$20
    lda.b $42
    and.w #255
    asl a
    asl a
    tax
    sep #$20
    rts
.ORG $2840
    php
    rep #$20
    pha
    phb
    jsr Skill
    rep #$20
    lda.l $572402,x
    pha
    ldy.w #$8a40
    lda.l $572900
    jsr Row
    pla
    ldy.w #$8e40
    jsr Row
    ldx.w #22400
Wait:
    dex
    bne Wait
    plb
    pla
    ldx.b $aa
    ldy.w #1
    plp
    rtl
.ELSE
.DEFINE ArtBank $63
.ORG $8a00
    jsl $feb585
    rep #$20
    pha
    phx
    jsr Index
    sep #$20
    lda.l $638200,x
    sta 3,s
    plx
    rep #$20
    pla
    sep #$20
    rtl
Index:
    lda.b $46
    and.w #255
    asl a
    asl a
    asl a
    tax
    rts
.ORG $8a40
    php
    rep #$20
    pha
    phb
    jsr Index
    ldy.w #$8a40
    lda.b $1c
    bit.w #2
    bne Broken
    lda.l $638206,x
    jsr Row
    jsr Index
    lda.l $638202,x
    bra Last
Broken:
    lda.l $638204,x
    jsr Row
    lda.l $638aff
Last:
    ldy.w #$8e40
    jsr Row
    ldx.w #13300
Pause:
    dex
    bne Pause
    plb
    pla
    ldx.b $aa
    ldy.w #15
    plp
    rtl
.ENDIF
Row:
    tax
Loop:
    lda.l ArtBank*$10000,x
    beq End
    phx
    tax
    phy
    lda.w #15
    .db $54,$7e,ArtBank
    tya
    clc
    adc.w #$01f0
    tay
    lda.w #15
    .db $54,$7e,ArtBank
    pla
    clc
    adc.w #16
    tay
    plx
    inx
    inx
    bra Loop
End:
    rts
