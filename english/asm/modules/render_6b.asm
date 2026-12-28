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
.DEFINE primula_names_Call_542206 $542206
.DEFINE primula_names_Call_67A230 $67A230
.DEFINE oregano_menu_phase_Call_69C300 $69C300
.DEFINE primula_names_Call_6B0F00 $6B0F00
.DEFINE taftan_square_Call_6BCE00 $6BCE00

; primula_names   $6B0B00..$6B0B34
.ORG $0B00
primula_names_6B0B00:
    lda.b $7A
    cmp.b #$4F
    bne Path_6B0B1C
    rep #$20
    lda.b $78
    cmp.w #$85A2
    bne Path_6B0B1A
    lda.b $7B
    cmp.w #$861C
    bne Path_6B0B1A
    sep #$20
    bra Path_6B0B20
Path_6B0B1A:
    sep #$20
Path_6B0B1C:
    jml.l primula_names_Call_6B0F00
Path_6B0B20:
    jml.l primula_names_Call_542206
    pha
    rep #$20
    lda.b $78
    dec a
    and.w #$0007
    tax
    sep #$20
    pla
    jml.l primula_names_Call_67A230

; taftan_square   $6B0F00..$6B0F40
.ORG $0F00
taftan_square_6B0F00:
    php
    pha
    lda.b $7A
    cmp.b #$4F
    bne Path_6B0F3B
    phx
    rep #$20
    ldx.w #$0030
Path_6B0F0E:
    lda.b $78
    cmp.l $6B0F80,x
    bne Path_6B0F30
    lda.b $7B
    cmp.l $6B0F82,x
    bne Path_6B0F38
    lda.w $D51B
    cmp.l $6B0F84,x
    bne Path_6B0F38
    plx
    sep #$20
    pla
    plp
    jml.l primula_names_Call_542206
Path_6B0F30:
    txa
    sec
    sbc.w #$0006
    tax
    bpl Path_6B0F0E
Path_6B0F38:
    plx
    sep #$20
Path_6B0F3B:
    pla
    plp
    jml.l taftan_square_Call_6BCE00

; oregano_menu_phase   $6B1400..$6B1CAB
.ORG $1400
oregano_menu_phase_6B1400:
    phb
    phk
    plb
    lda.l $0003DB
    and.w #$00FF
    asl a
    tax
    lda.w $3000,x
    sta.b $07
    ldx.w #$0000
    lda.w #$3400
    sta.b $0B
    lda.w #$3400
    sta.b $0D
    lda.w #$3400
    sta.b $0F
    lda.w #$3400
    sta.b $11
    lda.w #$3400
    sta.b $13
    lda.l $7EF300
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_6B148D
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_6B146F
    lda.b $07
    cmp.w #$0188
    bpl Path_6B145A
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_6B14BD
Path_6B145A:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B14BD
Path_6B146F:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B14BD
Path_6B148D:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    bra Path_6B14BD
Path_6B14BD:
    lda.l $7EF301
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_6B151D
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_6B14FF
    lda.b $07
    cmp.w #$0188
    bpl Path_6B14EA
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_6B154D
Path_6B14EA:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B154D
Path_6B14FF:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B154D
Path_6B151D:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    bra Path_6B154D
Path_6B154D:
    lda.l $7EF302
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_6B15AD
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_6B158F
    lda.b $07
    cmp.w #$0188
    bpl Path_6B157A
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_6B15DD
Path_6B157A:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B15DD
Path_6B158F:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B15DD
Path_6B15AD:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    bra Path_6B15DD
Path_6B15DD:
    lda.l $7EF303
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_6B163D
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_6B161F
    lda.b $07
    cmp.w #$0188
    bpl Path_6B160A
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_6B166D
Path_6B160A:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B166D
Path_6B161F:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B166D
Path_6B163D:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    bra Path_6B166D
Path_6B166D:
    lda.l $7EF304
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_6B16CD
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_6B16AF
    lda.b $07
    cmp.w #$0188
    bpl Path_6B169A
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_6B16FD
Path_6B169A:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B16FD
Path_6B16AF:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B16FD
Path_6B16CD:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    bra Path_6B16FD
Path_6B16FD:
    lda.l $7EF305
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_6B175D
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_6B173F
    lda.b $07
    cmp.w #$0188
    bpl Path_6B172A
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_6B178D
Path_6B172A:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B178D
Path_6B173F:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B178D
Path_6B175D:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    bra Path_6B178D
Path_6B178D:
    lda.l $7EF306
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_6B17ED
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_6B17CF
    lda.b $07
    cmp.w #$0188
    bpl Path_6B17BA
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_6B181D
Path_6B17BA:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B181D
Path_6B17CF:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B181D
Path_6B17ED:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    bra Path_6B181D
Path_6B181D:
    lda.l $7EF307
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_6B187D
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_6B185F
    lda.b $07
    cmp.w #$0188
    bpl Path_6B184A
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_6B18AD
Path_6B184A:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B18AD
Path_6B185F:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6B18AD
Path_6B187D:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    bra Path_6B18AD
Path_6B18AD:
    lda.b $07
    cmp.w #$0134
    bpl Path_6B18BC
    clc
    adc.w #$BDEC
    sta.b $0B,x
    bra Path_6B18C6
Path_6B18BC:
    bit.w #$0000
    bit.w #$0000
    bra Path_6B18C4
Path_6B18C4:
    bra Path_6B18C6
Path_6B18C6:
    ldx.b $0B
    lda.w $0000,x
    sta.b $1E
    lda.w $0002,x
    sta.b $20
    lda.w $0004,x
    sta.b $22
    lda.w $0006,x
    sta.b $24
    lda.w $0008,x
    sta.b $26
    lda.w $000A,x
    sta.b $28
    lda.w $000C,x
    sta.b $2A
    lda.w $000E,x
    sta.b $2C
    lda.w $0010,x
    sta.b $2E
    lda.w $0012,x
    sta.b $30
    lda.w $0014,x
    sta.b $32
    lda.w $0016,x
    sta.b $34
    lda.w $0018,x
    sta.b $36
    lda.w $001A,x
    sta.b $38
    ldx.b $0D
    lda.w $0000,x
    ora.b $1E
    sta.b $1E
    lda.w $0002,x
    ora.b $20
    sta.b $20
    lda.w $0004,x
    ora.b $22
    sta.b $22
    lda.w $0006,x
    ora.b $24
    sta.b $24
    lda.w $0008,x
    ora.b $26
    sta.b $26
    lda.w $000A,x
    ora.b $28
    sta.b $28
    lda.w $000C,x
    ora.b $2A
    sta.b $2A
    lda.w $000E,x
    ora.b $2C
    sta.b $2C
    lda.w $0010,x
    ora.b $2E
    sta.b $2E
    lda.w $0012,x
    ora.b $30
    sta.b $30
    lda.w $0014,x
    ora.b $32
    sta.b $32
    lda.w $0016,x
    ora.b $34
    sta.b $34
    lda.w $0018,x
    ora.b $36
    sta.b $36
    lda.w $001A,x
    ora.b $38
    sta.b $38
    ldx.b $0F
    lda.w $0000,x
    ora.b $1E
    sta.b $1E
    lda.w $0002,x
    ora.b $20
    sta.b $20
    lda.w $0004,x
    ora.b $22
    sta.b $22
    lda.w $0006,x
    ora.b $24
    sta.b $24
    lda.w $0008,x
    ora.b $26
    sta.b $26
    lda.w $000A,x
    ora.b $28
    sta.b $28
    lda.w $000C,x
    ora.b $2A
    sta.b $2A
    lda.w $000E,x
    ora.b $2C
    sta.b $2C
    lda.w $0010,x
    ora.b $2E
    sta.b $2E
    lda.w $0012,x
    ora.b $30
    sta.b $30
    lda.w $0014,x
    ora.b $32
    sta.b $32
    lda.w $0016,x
    ora.b $34
    sta.b $34
    lda.w $0018,x
    ora.b $36
    sta.b $36
    lda.w $001A,x
    ora.b $38
    sta.b $38
    ldx.b $11
    lda.w $0000,x
    ora.b $1E
    sta.b $1E
    lda.w $0002,x
    ora.b $20
    sta.b $20
    lda.w $0004,x
    ora.b $22
    sta.b $22
    lda.w $0006,x
    ora.b $24
    sta.b $24
    lda.w $0008,x
    ora.b $26
    sta.b $26
    lda.w $000A,x
    ora.b $28
    sta.b $28
    lda.w $000C,x
    ora.b $2A
    sta.b $2A
    lda.w $000E,x
    ora.b $2C
    sta.b $2C
    lda.w $0010,x
    ora.b $2E
    sta.b $2E
    lda.w $0012,x
    ora.b $30
    sta.b $30
    lda.w $0014,x
    ora.b $32
    sta.b $32
    lda.w $0016,x
    ora.b $34
    sta.b $34
    lda.w $0018,x
    ora.b $36
    sta.b $36
    lda.w $001A,x
    ora.b $38
    sta.b $38
    ldx.b $13
    lda.w $0000,x
    ora.b $1E
    sta.b $1E
    lda.w $0002,x
    ora.b $20
    sta.b $20
    lda.w $0004,x
    ora.b $22
    sta.b $22
    lda.w $0006,x
    ora.b $24
    sta.b $24
    lda.w $0008,x
    ora.b $26
    sta.b $26
    lda.w $000A,x
    ora.b $28
    sta.b $28
    lda.w $000C,x
    ora.b $2A
    sta.b $2A
    lda.w $000E,x
    ora.b $2C
    sta.b $2C
    lda.w $0010,x
    ora.b $2E
    sta.b $2E
    lda.w $0012,x
    ora.b $30
    sta.b $30
    lda.w $0014,x
    ora.b $32
    sta.b $32
    lda.w $0016,x
    ora.b $34
    sta.b $34
    lda.w $0018,x
    ora.b $36
    sta.b $36
    lda.w $001A,x
    ora.b $38
    sta.b $38
    lda.l $0003D8
    and.w #$00FF
    cmp.w #$0069
    beq Path_6B1ABA
    ldx.w #$0018
Path_6B1AAD:
    dex
    bne Path_6B1AAD
    bra Path_6B1AB2
Path_6B1AB2:
    bit.w #$0000
    bit.w #$0000
    bra Path_6B1ADE
Path_6B1ABA:
    lda.l $0003D6
    cmp.w #$A584
    beq Path_6B1AD2
    ldx.w #$000C
Path_6B1AC6:
    dex
    bne Path_6B1AC6
    nop
    bit.w #$0000
    bit.w #$0000
    bra Path_6B1ADE
Path_6B1AD2:
    lda.l $0003DB
    and.w #$00FF
    asl a
    tax
    jmp ($C400,x)
Path_6B1ADE:
    plb
    jml.l oregano_menu_phase_Call_69C300
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    jmp.w Path_6B1ADE
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    nop
    nop
    nop
    jmp.w Path_6B1ADE
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bra Path_6B1B46
Path_6B1B46:
    nop
    nop
    nop
    jmp.w Path_6B1ADE
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    nop
    nop
    nop
    jmp.w Path_6B1ADE
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bra Path_6B1C09
Path_6B1C09:
    nop
    nop
    nop
    jmp.w Path_6B1ADE
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    jmp.w Path_6B1ADE
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    jmp.w Path_6B1ADE
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    nop
    nop
    nop
    nop
    jmp.w Path_6B1ADE
