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
.DEFINE throne_farewell_Call_557B0A_local $7B0A
.DEFINE throne_farewell_Call_557B18_local $7B18
.DEFINE throne_hair_Call_557CE0_local $7CE0
.DEFINE throne_hair_Call_557D0A_local $7D0A
.DEFINE throne_hair_Call_557D18_local $7D18
.DEFINE Camping_Call_55A287_local $A287
.DEFINE Camping_Call_55A31C_local $A31C
.DEFINE throne_hair_Call_542400 $542400
.DEFINE Camping_Call_550100 $550100
.DEFINE throne_farewell_Call_557880 $557880
.DEFINE throne_farewell_Call_FF282C $FF282C

; throne_farewell   $557B00..$557BCB
.ORG $7B00
throne_farewell_557B00:
    jsl.l throne_farewell_Call_557880
    nop
    nop
    nop
    ldy.w #$0000
    lda.w $D56D,y
    and.w #$00FF
    tax
    lda.l $C52D00,x
    and.w #$00FF
    tax
    lda.l $FA5A80,x
    and.w #$00FF
    sta.b $96
    clc
    adc.b $93
    bmi Path_557B8A
    phy
    txa
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #$0000
Path_557B33:
    lda.l $EDD000,x
    sta.b $8D
    lda.l $EDD002,x
    phx
    ldx.b $93
    bmi Path_557B4C
    beq Path_557B52
Path_557B44:
    lsr a
    lsr.b $8D
    dex
    bne Path_557B44
    bra Path_557B52
Path_557B4C:
    asl a
    asl.b $8D
    inx
    bne Path_557B4C
Path_557B52:
    plx
    sta.b $90
    sep #$20
    lda.b $8E
    ora.w $D33F,y
    sta.w $D33F,y
    lda.b $91
    ora.w $D340,y
    sta.w $D340,y
    lda.b $8D
    ora.w $D35F,y
    sta.w $D35F,y
    lda.b $90
    ora.w $D360,y
    sta.w $D360,y
    rep #$20
    inx
    inx
    inx
    inx
    iny
    iny
    cpy.w #$0020
    bne Path_557B33
    ply
    lda.b $93
    clc
    adc.b $96
Path_557B8A:
    sta.b $93
    bmi Path_557B93
    cmp.w #$0010
    bcs 57 ; to $557BCC
Path_557B93:
    iny
    tya
    clc
    adc.w #$D56D
    cmp.b $7B
    bcc Path_557BAA
    bne Path_557BAD
    lda.w #$001C
    jmp.w throne_farewell_Call_557B18_local
    nop
    nop
    jmp.w throne_farewell_Call_557B18_local
Path_557BAA:
    jmp.w throne_farewell_Call_557B0A_local
Path_557BAD:
    lda.b $78
    cmp.b $7B
    bne Path_557BBE
    clc
    nop
    nop
    bcc Path_557BBE
    inc.w $D51D
    inc.w $D51D
Path_557BBE:
    lda.b $93
    bpl 10 ; to $557BCC
    plx
    ldy.w $D5A5
    sep #$20
    jml.l throne_farewell_Call_FF282C

; throne_hair   $557D00..$557DCB
.ORG $7D00
throne_hair_557D00:
    jsl.l throne_hair_Call_542400
    nop
    nop
    nop
    ldy.w #$0000
    lda.w $D56D,y
    and.w #$00FF
    tax
    lda.l $C52D00,x
    and.w #$00FF
    tax
    lda.l $FA5A80,x
    and.w #$00FF
    sta.b $96
    clc
    adc.b $93
    bmi Path_557D8A
    phy
    txa
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #$0000
Path_557D33:
    lda.l $EDD000,x
    sta.b $8D
    lda.l $EDD002,x
    phx
    ldx.b $93
    bmi Path_557D4C
    beq Path_557D52
Path_557D44:
    lsr a
    lsr.b $8D
    dex
    bne Path_557D44
    bra Path_557D52
Path_557D4C:
    asl a
    asl.b $8D
    inx
    bne Path_557D4C
Path_557D52:
    plx
    sta.b $90
    sep #$20
    lda.b $8E
    ora.w $D33F,y
    sta.w $D33F,y
    lda.b $91
    ora.w $D340,y
    sta.w $D340,y
    lda.b $8D
    ora.w $D35F,y
    sta.w $D35F,y
    lda.b $90
    ora.w $D360,y
    sta.w $D360,y
    rep #$20
    inx
    inx
    inx
    inx
    iny
    iny
    cpy.w #$0020
    bne Path_557D33
    ply
    lda.b $93
    clc
    adc.b $96
Path_557D8A:
    sta.b $93
    bmi Path_557D93
    cmp.w #$0010
    bcs 57 ; to $557DCC
Path_557D93:
    iny
    tya
    clc
    adc.w #$D56D
    cmp.b $7B
    bcc Path_557DAA
    jmp.w throne_hair_Call_557CE0_local
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    jmp.w throne_hair_Call_557D18_local
Path_557DAA:
    jmp.w throne_hair_Call_557D0A_local
    lda.b $78
    cmp.b $7B
    bne Path_557DBE
    clc
    nop
    nop
    bcc Path_557DBE
    inc.w $D51D
    inc.w $D51D
Path_557DBE:
    lda.b $93
    bpl 10 ; to $557DCC
    plx
    ldy.w $D5A5
    sep #$20
    jml.l throne_farewell_Call_FF282C

; Camping   $55A33B..$55A33E
.ORG $A33B
Camping_55A33B:
    jml.l Camping_Call_550100

; Camping   $55A35B..$55A370
.ORG $A35B
Camping_55A35B:
    clc
    rts
    lda.w $D51D
    and.w #$7FFF
    cmp.w #$04F7
    bne Path_55A36E
    lda.w #$001C
    jmp.w Camping_Call_55A287_local
Path_55A36E:
    jmp.w Camping_Call_55A31C_local
