; English rendering and dispatch routines, grouped by original program bank.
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
.DEFINE oregano_menu_awards_Call_C30FAD $C30FAD
.DEFINE oregano_menu_edited_Call_C311CA $C311CA

; oregano_menu_awards   $695400..$695443
.ORG $5400
oregano_menu_awards_695400:
    lda.w $C95B
    cmp.w #$A525
    beq Path_695425
    cmp.w #$A5A5
    beq Path_695425
    lda.w $0085
    asl a
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    nop
    jml.l oregano_menu_awards_Call_C30FAD
Path_695425:
    lda.l $695000,x
    tay
    sty.b $0C
    lda.w #$6900
    sta.b $08
    stz.b $07
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bra Path_69543E
Path_69543E:
    bra Path_695440
Path_695440:
    jml.l oregano_menu_awards_Call_C30FAD

; oregano_menu_awards   $695600..$695668
.ORG $5600
oregano_menu_awards_695600:
    cmp.w #$0070
    bne Path_695645
    lda.l $0003D6
    and.w #$00FF
    asl a
    tax
    lda.l $697000,x
    beq Path_69562B
    tay
    sty.b $0C
    lda.w #$6900
    sta.b $08
    stz.b $07
    bit.w #$0000
    bit.w #$0000
    nop
    nop
    nop
    jml.l oregano_menu_awards_Call_C30FAD
Path_69562B:
    lda.w $0085
    asl a
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    bit.w #$0000
    jml.l oregano_menu_awards_Call_C30FAD
Path_695645:
    lda.w $0085
    asl a
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    ldx.w #$0003
Path_69565B:
    dex
    bne Path_69565B
    nop
    bit.w #$0000
    bit.w #$0000
    jml.l oregano_menu_awards_Call_C30FAD

; oregano_menu_edited   $69C000..$69C09A
.ORG $C000
oregano_menu_edited_69C000:
    lda.l $690000,x
    and.w #$FFFC
    ora.b $1E
    sta.b $1E
    lda.l $690002,x
    and.w #$FFFC
    ora.b $20
    sta.b $20
    lda.l $690004,x
    and.w #$FFFC
    ora.b $22
    sta.b $22
    lda.l $690006,x
    and.w #$FFFC
    ora.b $24
    sta.b $24
    lda.l $690008,x
    and.w #$FFFC
    ora.b $26
    sta.b $26
    lda.l $69000A,x
    and.w #$FFFC
    ora.b $28
    sta.b $28
    lda.l $69000C,x
    and.w #$FFFC
    ora.b $2A
    sta.b $2A
    lda.l $69000E,x
    and.w #$FFFC
    ora.b $2C
    sta.b $2C
    lda.l $690010,x
    and.w #$FFFC
    ora.b $2E
    sta.b $2E
    lda.l $690012,x
    and.w #$FFFC
    ora.b $30
    sta.b $30
    lda.l $690014,x
    and.w #$FFFC
    ora.b $32
    sta.b $32
    lda.l $690016,x
    and.w #$FFFC
    ora.b $34
    sta.b $34
    lda.l $690018,x
    and.w #$FFFC
    ora.b $36
    sta.b $36
    lda.l $69001A,x
    and.w #$FFFC
    ora.b $38
    sta.b $38
    rts

; oregano_menu_edited   $69C100..$69C1A8
.ORG $C100
oregano_menu_edited_69C100:
    lda.l $690000,x
    xba
    and.w #$FF00
    ora.b $1E
    sta.b $1E
    lda.l $690002,x
    xba
    and.w #$FF00
    ora.b $20
    sta.b $20
    lda.l $690004,x
    xba
    and.w #$FF00
    ora.b $22
    sta.b $22
    lda.l $690006,x
    xba
    and.w #$FF00
    ora.b $24
    sta.b $24
    lda.l $690008,x
    xba
    and.w #$FF00
    ora.b $26
    sta.b $26
    lda.l $69000A,x
    xba
    and.w #$FF00
    ora.b $28
    sta.b $28
    lda.l $69000C,x
    xba
    and.w #$FF00
    ora.b $2A
    sta.b $2A
    lda.l $69000E,x
    xba
    and.w #$FF00
    ora.b $2C
    sta.b $2C
    lda.l $690010,x
    xba
    and.w #$FF00
    ora.b $2E
    sta.b $2E
    lda.l $690012,x
    xba
    and.w #$FF00
    ora.b $30
    sta.b $30
    lda.l $690014,x
    xba
    and.w #$FF00
    ora.b $32
    sta.b $32
    lda.l $690016,x
    xba
    and.w #$FF00
    ora.b $34
    sta.b $34
    lda.l $690018,x
    xba
    and.w #$FF00
    ora.b $36
    sta.b $36
    lda.l $69001A,x
    xba
    and.w #$FF00
    ora.b $38
    sta.b $38
    rts

; oregano_menu_edited   $69C200..$69C2A8
.ORG $C200
oregano_menu_edited_69C200:
    lda.l $690000,x
    xba
    and.w #$00FC
    ora.b $1E
    sta.b $1E
    lda.l $690002,x
    xba
    and.w #$00FC
    ora.b $20
    sta.b $20
    lda.l $690004,x
    xba
    and.w #$00FC
    ora.b $22
    sta.b $22
    lda.l $690006,x
    xba
    and.w #$00FC
    ora.b $24
    sta.b $24
    lda.l $690008,x
    xba
    and.w #$00FC
    ora.b $26
    sta.b $26
    lda.l $69000A,x
    xba
    and.w #$00FC
    ora.b $28
    sta.b $28
    lda.l $69000C,x
    xba
    and.w #$00FC
    ora.b $2A
    sta.b $2A
    lda.l $69000E,x
    xba
    and.w #$00FC
    ora.b $2C
    sta.b $2C
    lda.l $690010,x
    xba
    and.w #$00FC
    ora.b $2E
    sta.b $2E
    lda.l $690012,x
    xba
    and.w #$00FC
    ora.b $30
    sta.b $30
    lda.l $690014,x
    xba
    and.w #$00FC
    ora.b $32
    sta.b $32
    lda.l $690016,x
    xba
    and.w #$00FC
    ora.b $34
    sta.b $34
    lda.l $690018,x
    xba
    and.w #$00FC
    ora.b $36
    sta.b $36
    lda.l $69001A,x
    xba
    and.w #$00FC
    ora.b $38
    sta.b $38
    rts

; oregano_menu_edited   $69C300..$69C58F
.ORG $C300
oregano_menu_edited_69C300:
    lda.w #$0000
    sta.b $12
    ora.b $38
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $5C
    lda.b $13
    sta.b $4C
    lda.b $10
    sta.b $5D
    lda.b $11
    sta.b $4D
    rep #$20
    lda.b $38
    sta.b $12
    ora.b $36
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $5A
    lda.b $13
    sta.b $4A
    lda.b $10
    sta.b $5B
    lda.b $11
    sta.b $4B
    rep #$20
    lda.b $36
    sta.b $12
    ora.b $34
    ora.b $38
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $58
    lda.b $13
    sta.b $48
    lda.b $10
    sta.b $59
    lda.b $11
    sta.b $49
    rep #$20
    lda.b $34
    sta.b $12
    ora.b $32
    ora.b $36
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $56
    lda.b $13
    sta.b $46
    lda.b $10
    sta.b $57
    lda.b $11
    sta.b $47
    rep #$20
    lda.b $32
    sta.b $12
    ora.b $30
    ora.b $34
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $54
    lda.b $13
    sta.b $44
    lda.b $10
    sta.b $55
    lda.b $11
    sta.b $45
    rep #$20
    lda.b $30
    sta.b $12
    ora.b $2E
    ora.b $32
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $52
    lda.b $13
    sta.b $42
    lda.b $10
    sta.b $53
    lda.b $11
    sta.b $43
    rep #$20
    lda.b $2E
    sta.b $12
    ora.b $2C
    ora.b $30
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $50
    lda.b $13
    sta.b $40
    lda.b $10
    sta.b $51
    lda.b $11
    sta.b $41
    rep #$20
    lda.b $2C
    sta.b $12
    ora.b $2A
    ora.b $2E
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $4E
    lda.b $13
    sta.b $3E
    lda.b $10
    sta.b $4F
    lda.b $11
    sta.b $3F
    rep #$20
    lda.b $2A
    sta.b $12
    ora.b $28
    ora.b $2C
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $3C
    lda.b $13
    sta.b $2C
    lda.b $10
    sta.b $3D
    lda.b $11
    sta.b $2D
    rep #$20
    lda.b $28
    sta.b $12
    ora.b $26
    ora.b $2A
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $3A
    lda.b $13
    sta.b $2A
    lda.b $10
    sta.b $3B
    lda.b $11
    sta.b $2B
    rep #$20
    lda.b $26
    sta.b $12
    ora.b $24
    ora.b $28
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $38
    lda.b $13
    sta.b $28
    lda.b $10
    sta.b $39
    lda.b $11
    sta.b $29
    rep #$20
    lda.b $24
    sta.b $12
    ora.b $22
    ora.b $26
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $36
    lda.b $13
    sta.b $26
    lda.b $10
    sta.b $37
    lda.b $11
    sta.b $27
    rep #$20
    lda.b $22
    sta.b $12
    ora.b $20
    ora.b $24
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $34
    lda.b $13
    sta.b $24
    lda.b $10
    sta.b $35
    lda.b $11
    sta.b $25
    rep #$20
    lda.b $20
    sta.b $12
    ora.b $1E
    ora.b $22
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $32
    lda.b $13
    sta.b $22
    lda.b $10
    sta.b $33
    lda.b $11
    sta.b $23
    rep #$20
    lda.b $1E
    sta.b $12
    ora.b $20
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $30
    lda.b $13
    sta.b $20
    lda.b $10
    sta.b $31
    lda.b $11
    sta.b $21
    rep #$20
    lda.w #$0000
    sta.b $12
    ora.b $1E
    sta.b $10
    lsr a
    ora.b $10
    sta.b $10
    asl a
    asl a
    ora.b $10
    sta.b $10
    sep #$20
    lda.b $12
    sta.b $2E
    lda.b $13
    sta.b $1E
    lda.b $10
    sta.b $2F
    lda.b $11
    sta.b $1F
    rep #$20
    sep #$20
    jml.l oregano_menu_edited_Call_C311CA
