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
.DEFINE Strategy_Call_695600_local $5600
.DEFINE Strategy_Call_69BE00_local $BE00
.DEFINE Strategy_Call_C30FAD $C30FAD

; Strategy   $69A100..$69A125
.ORG $A100
Strategy_69A100:
    lda.w $C95B
    cmp.w #$C6C9
    bne Path_69A15F
    lda.w $C959
    and.w #$00FF
    cmp.w #$00FD
    bne Path_69A15F
    lda.l $00034A
    and.w #$00FF
    tax
    lda.l $695000,x
    and.w #$00FF
    beq Path_69A15F
    bra 7 ; to $69A12D

; Strategy   $69A15D..$69A168
.ORG $A15D
Strategy_69A15D:
    bra Path_69A161
Path_69A15F:
    clc
    rts
Path_69A161:
    ldx.w #$0005
Path_69A164:
    dex
    bne Path_69A164
    sec
    rts

; Strategy   $69A200..$69A234
.ORG $A200
Strategy_69A200:
    lda.w $C95B
    cmp.w #$A525
    beq Path_69A228
    cmp.w #$A5A5
    beq Path_69A228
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
    nop
    bra Path_69A224
Path_69A224:
    jml.l Strategy_Call_C30FAD
Path_69A228:
    lda.l $0003D6
    asl a
    tax
    lda.l $68B400,x
    jmp.w Path_69A38D

; Strategy   $69A300..$69A338
.ORG $A300
Strategy_69A300:
    cmp.w #$6C53
    beq Path_69A374
    cmp.w #$81A1
    bne Strategy_69A33C
    lda.w $C95B
    cmp.w #$A500
    beq Path_69A364
    cmp.w #$C6C9
    beq Path_69A32C
    cmp.w #$A580
    bne Path_69A332
    bne Path_69A31E
Path_69A31E:
    bne Path_69A320
Path_69A320:
    lda.l $7EF2FF
    cmp.w #$E600
    bcc Path_69A35F
    jmp.w Strategy_Call_69BE00_local
Path_69A32C:
    bra Path_69A32E
Path_69A32E:
    bra Path_69A330
Path_69A330:
    bra Path_69A320
Path_69A332:
    beq Path_69A334
Path_69A334:
    beq Path_69A336
Path_69A336:
    jmp.w Strategy_69A400

; Strategy   $69A33C..$69A382
.ORG $A33C
Strategy_69A33C:
    jmp.w Strategy_Call_695600_local
    asl a
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    ldx.w #$0005
Path_69A352:
    dex
    bne Path_69A352
    bit.w #$0000
    bra Path_69A35A
Path_69A35A:
    nop
    jml.l Strategy_Call_C30FAD
Path_69A35F:
    jsr.w Strategy_69A100
    bcc Strategy_69A33C
Path_69A364:
    lda.l $0003D6
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    adc.w #$A8F0
    bra Path_69A38D
Path_69A374:
    lda.l $0003D6
    and.w #$00FF
    asl a
    tax
    lda.l $69A700,x
    beq Path_69A39B

; Strategy   $69A386..$69A3B8
.ORG $A386
Strategy_69A386:
    dex
    bne Strategy_69A386
    bit.w #$0000
    nop
Path_69A38D:
    tay
    sty.b $0C
    lda.w #$6900
    sta.b $08
    stz.b $07
    jml.l Strategy_Call_C30FAD
Path_69A39B:
    ldy.w #$AD10
    lda.w #$C6FC
    sta.l $0003D6
    lda.w #$FDC6
    sta.l $0003D7
    sty.b $0C
    lda.w #$6900
    sta.b $08
    stz.b $07
    jml.l Strategy_Call_C30FAD

; Strategy   $69A400..$69A41D
.ORG $A400
Strategy_69A400:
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
    nop
    nop
    jml.l Strategy_Call_C30FAD
    jml.l Strategy_Call_C30FAD

; Strategy   $69A440..$69A45E
.ORG $A440
Strategy_69A440:
    bpl Path_69A45C
    cmp.w #$FFFF
    beq Path_69A44C
    nop
    nop
    jmp.w Path_69A38D
Path_69A44C:
    lda.l $00034A
    and.w #$00FF
    asl a
    tax
    lda.l $696E00,x
    jmp.w Path_69A38D
Path_69A45C:
    jmp.w Strategy_Call_69BE00_local
