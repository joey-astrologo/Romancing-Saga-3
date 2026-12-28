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
.ORG $6880
    phx
    jsr Skill
    lda.l $606800,x
    plx
    rtl
Skill:
    lda.b $3d
    clc
    adc.b #3
Index:
    rep #$20
    and.w #255
    asl a
    asl a
    asl a
    tax
    sep #$20
    rts
.ORG $68a0
    rep #$20
    pha
    lda 6,s
    cmp.w #$ce1f
    bne Other
    sep #$20
    lda.b $80
    cmp.b #13
    bne Normal
    lda.b $7a
    cmp.b #14
    bcc Normal
    lda.b #13
    sta.b $7a
Normal:
    lda.b $3d
    bit.b #1
    bne Plain
    cmp.b #5
    bcc Fast
Plain:
    rep #$20
    pla
    sep #$20
    jml $fea4d0
Fast:
    jmp Frame
Other:
    pla
    sep #$20
    jml $52d860
.ORG $68e0
Health:
    ldx.w #0
    bra Draw
.ORG $68f0
Points:
    lda.b $3d
    inc a
    jsr Index
    bra Draw
.ORG $6900
Level:
    jsr Skill
Draw:
    phb
    rep #$20
    phx
    lda.b $7e
    and.w #$fe
    pha
    asl a
    asl a
    asl a
    sec
    sbc 1,s
    sta 1,s
    lda.l $606801,x
    and.w #$ff
    clc
    adc 1,s
    and.w #$f8
    sta 1,s
    lda.b $7e
    and.w #$ff00
    ora 1,s
    asl a
    clc
    adc.w #$8200
    tay
    clc
    adc.w #$0200
    sta 1,s
    lda.l $606804,x
    pha
    lda.l $606806,x
    pha
    pha
    lda.l $606802,x
    tax
    pla
    .db $54,$7e,$60
    pla
    plx
    ply
    .db $54,$7e,$60
    plx
    lda.l $606a80,x
    tax
    plb
Wait:
    dex
    bne Wait
    ldx.w #$9a5e
    stx.b $aa
    ldy.w #15
    sep #$20
    lda.b #17
    sta.b $65
    lda.b #$fd
    sta.b $ac
    rtl

; For the three widened windows, paint only the paper beside the fully
; opaque text strip. Use the original game routines for all edges.
Frame:
    rep #$20
    pla
    sep #$20
    lda.b $7a
    pha
    lda.b $7b
    pha
    lda.b $7c
    bit.b #1
    beq Even
    inc.b $7c
Even:
    lda.b $1e
    bit.b #$40
    bne Borders
    ora.b #$20
    sta.b $1e
Borders:
    lda.b $7a
    sta.b $7e
    lda.b $7b
    sta.b $7f
    phk
    pea.w Left-1
    pea.w $a50f
    pea.w $a712
    pea.w $a686
    jml $fea633
Left:
    lda.b $7c
    pha
    lda.b #4
    sta.b $7c
    phk
    pea.w Right-1
    pea.w $a50f
    jml $fea7af
Right:
    lda 1,s
    sec
    sbc.b #4
    clc
    adc.b $7a
    sta.b $7a
    phk
    pea.w Finish-1
    pea.w $a50f
    jml $fea7af
Finish:
    pla
    sta.b $7c
    jml $fea504
