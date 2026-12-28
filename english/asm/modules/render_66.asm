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
.DEFINE army_match_Call_5616A2 $5616A2
.DEFINE army_match_Call_580FC2 $580FC2

; army_match   $661820..$661CD3
.ORG $1820
army_match_661820:
    phb
    pea.w $6B6B
    plb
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
    beq Path_6618B0
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_661892
    lda.b $07
    cmp.w #$0188
    bpl Path_66187D
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_6618E0
Path_66187D:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_6618E0
Path_661892:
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
    bra Path_6618E0
Path_6618B0:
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
    bra Path_6618E0
Path_6618E0:
    lda.l $7EF301
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_661940
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_661922
    lda.b $07
    cmp.w #$0188
    bpl Path_66190D
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_661970
Path_66190D:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_661970
Path_661922:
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
    bra Path_661970
Path_661940:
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
    bra Path_661970
Path_661970:
    lda.l $7EF302
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_6619D0
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_6619B2
    lda.b $07
    cmp.w #$0188
    bpl Path_66199D
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_661A00
Path_66199D:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_661A00
Path_6619B2:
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
    bra Path_661A00
Path_6619D0:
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
    bra Path_661A00
Path_661A00:
    lda.l $7EF303
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_661A60
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_661A42
    lda.b $07
    cmp.w #$0188
    bpl Path_661A2D
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_661A90
Path_661A2D:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_661A90
Path_661A42:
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
    bra Path_661A90
Path_661A60:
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
    bra Path_661A90
Path_661A90:
    lda.l $7EF304
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_661AF0
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_661AD2
    lda.b $07
    cmp.w #$0188
    bpl Path_661ABD
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_661B20
Path_661ABD:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_661B20
Path_661AD2:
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
    bra Path_661B20
Path_661AF0:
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
    bra Path_661B20
Path_661B20:
    lda.l $7EF305
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_661B80
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_661B62
    lda.b $07
    cmp.w #$0188
    bpl Path_661B4D
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_661BB0
Path_661B4D:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_661BB0
Path_661B62:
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
    bra Path_661BB0
Path_661B80:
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
    bra Path_661BB0
Path_661BB0:
    lda.l $7EF306
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_661C10
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_661BF2
    lda.b $07
    cmp.w #$0188
    bpl Path_661BDD
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_661C40
Path_661BDD:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_661C40
Path_661BF2:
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
    bra Path_661C40
Path_661C10:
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
    bra Path_661C40
Path_661C40:
    lda.l $7EF307
    and.w #$00FF
    asl a
    tay
    lda.w $2800,y
    beq Path_661CA0
    clc
    adc.b $07
    sta.b $09
    cmp.w #$0038
    bmi Path_661C82
    lda.b $07
    cmp.w #$0188
    bpl Path_661C6D
    clc
    adc.w $2C00,y
    sta.b $0B,x
    inx
    inx
    lda.b $09
    sta.b $07
    bra Path_661CD0
Path_661C6D:
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    lda.b $09
    sta.b $07
    bra Path_661CD0
Path_661C82:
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
    bra Path_661CD0
Path_661CA0:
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
    bra Path_661CD0
Path_661CD0:
    jml.l army_match_Call_580FC2

; army_match   $662300..$6624DB
.ORG $2300
army_match_662300:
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
    jml.l army_match_Call_5616A2
