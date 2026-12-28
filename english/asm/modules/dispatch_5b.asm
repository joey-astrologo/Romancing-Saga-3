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
.DEFINE Jump_Call_5B5800_local $5800
.DEFINE magnolia_center_Call_5B59C2_local $59C2
.DEFINE Skill_Call_5B6300_local $6300
.DEFINE Skill_Call_5BDF98_local $DF98
.DEFINE Skill_Call_5BF430_local $F430
.DEFINE Skill_Call_6A9000 $6A9000
.DEFINE magnolia_center_Call_C2CC37 $C2CC37
.DEFINE magnolia_center_Call_FEAADA $FEAADA
.DEFINE Skill_Call_FFE140 $FFE140

; Skill   $5B5353..$5B5355
.ORG $5353
Skill_5B5353:
    ; The JML opcode at 5352 belongs to combat_next.
    .DL $5BDF80

; Jump   $5B5385..$5B538B
.ORG $5385
Jump_5B5385:
    ; Immediate operand for the word comparison at 5384.
    .DW $2E64
    bcc 54 ; to $5B53BF
    jmp.w Jump_Call_5B5800_local

; Skill   $5B53C8..$5B53CA
.ORG $53C8
Skill_5B53C8:
    jmp.w Skill_Call_5BF430_local

; Skill   $5B58A0..$5B58A2
.ORG $58A0
Skill_5B58A0:
    jmp.w Skill_Call_5B6300_local

; Skill   $5BDA80..$5BDA8E
.ORG $DA80
Skill_5BDA80:
    cmp.b #$0A
    bne 20 ; to $5BDA98
    rep #$20
    bit.b $AA
    bmi Skill_5BDA9A
    lda.b $AA
    jmp.w Skill_Call_5BDF98_local

; Skill   $5BDA9A..$5BDA9D
.ORG $DA9A
Skill_5BDA9A:
    sep #$20
    bra -6 ; to $5BDA98

; Skill   $5BDF80..$5BDF92
.ORG $DF80
Skill_5BDF80:
    bne 18 ; to $5BDF94
    lda.w $164E
    cmp.w #$180F
    sep #$20
    bne 8 ; to $5BDF94
    pla
    lda.b #$03
    sta.b $64
    lda.b #$04

; Skill   $5BF480..$5BF4E8 plus four bytes of own alignment on the new link.
.ORG $F480
Skill_5BF480:
    rep #$20
    lda.b $AA
    cmp.w #$2F40
    bne Path_5BF4E5
    lda.b $80
    cmp.w #$0005
    bne Path_5BF4E5
    lda.b $7E
    cmp.w #$0604
    bne Path_5BF4E5
    lda.b $9E
    cmp.w #$1579
    bne Path_5BF4E5
    lda.w $1672
    cmp.w #$1B15
    bne Path_5BF4E5
    lda.b $B8
    cmp.w #$2480
    bne Path_5BF4E5
    lda.w $14E2
    cmp.w #$C0BF
    bne Path_5BF4E5
    sep #$20
    lda.b $AC
    cmp.b #$FD
    .IFDEF GuardUnderlay
    bne ByteMiss
    .ELSE
    bne Path_5BF4E5
    .ENDIF
    lda.b $4B
    cmp.b #$0A
    .IFDEF GuardUnderlay
    bne ByteMiss
    .ELSE
    bne Path_5BF4E5
    .ENDIF
    rep #$20
    lda.w #$2F45
    sta.b $AA
    pla
    plp
    jsl.l Skill_Call_FFE140
    php
    rep #$20
    pha
    lda.w #$2F40
    sta.b $AA
    tax
    pla
    sep #$20
    inc.b $64
    inc.b $64
    inc.b $64
    plp
    rtl
Path_5BF4E5:
    jml.l Skill_Call_6A9000
    ; Caraway's first CMP is a word. All earlier failures are already
    ; A16. Restore M only on the two A8 failures to preserve their clocks
    ; on the common path and keep the original success path intact.
    .IFDEF GuardUnderlay
ByteMiss:
    rep #$20
    bra Path_5BF4E5
    .ENDIF

; magnolia_center   $5BF604..$5BF6B5
.ORG $F604
magnolia_center_5BF604:
    lda $06,s
    cmp.w #$E57F
    bne Path_5BF623
    lda $08,s
    cmp.w #$1DD9
    bne Path_5BF623
    lda $0A,s
    cmp.w #$C2CC
    bne Path_5BF623
    lda.w #$25D9
    sta $08,s
    lda.w #$5BF6
    sta $0A,s
Path_5BF623:
    jmp.w magnolia_center_Call_5B59C2_local
    lda.b #$28
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    lda.b $7E
    clc
    adc.b $82
    sta.b $7E
    jsl.l magnolia_center_Call_FEAADA
    php
    rep #$20
    pha
    lda.w #$FF00
    sta.l $7EA9B6
    sta.l $7EA9B8
    sta.l $7EA9BA
    sta.l $7EA9BC
    sta.l $7EA9BE
    sta.l $7EABB0
    sta.l $7EABB2
    sta.l $7EABB6
    sta.l $7EABB8
    lda.w #$F708
    sta.l $7EA9A6
    sta.l $7EA9AA
    sta.l $7EA9AC
    sta.l $7EA9AE
    sta.l $7EABA6
    sta.l $7EABA8
    lda.w #$7788
    sta.l $7EA9A8
    sta.l $7EABA0
    sta.l $7EABA2
    pla
    plp
    jml.l magnolia_center_Call_C2CC37

; magnolia_center   $5BF914..$5BF9C2
.ORG $F914
magnolia_center_5BF914:
    lda $06,s
    cmp.w #$E57F
    bne Path_5BF933
    lda $08,s
    cmp.w #$1DD9
    bne Path_5BF933
    lda $0A,s
    cmp.w #$C2CC
    bne Path_5BF933
    lda.w #$35D9
    sta $08,s
    lda.w #$5BF9
    sta $0A,s
Path_5BF933:
    jmp.w magnolia_center_Call_5B59C2_local
    lda.b #$28
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    lda.b $7E
    clc
    adc.b $82
    sta.b $7E
    jsl.l magnolia_center_Call_FEAADA
    php
    rep #$20
    pha
    lda.w #$FF00
    sta.l $7EA9B6
    sta.l $7EA9B8
    sta.l $7EA9BA
    sta.l $7EA9BC
    sta.l $7EA9BE
    sta.l $7EABB0
    sta.l $7EABB2
    sta.l $7EABB6
    sta.l $7EABB8
    lda.w #$DF20
    sta.l $7EA996
    sta.l $7EA998
    sta.l $7EA99A
    sta.l $7EA99C
    sta.l $7EA99E
    sta.l $7EAB90
    sta.l $7EAB92
    sta.l $7EAB96
    sta.l $7EAB98
    pla
    plp
    jml.l magnolia_center_Call_C2CC37

; magnolia_center   $5BFA9C..$5BFB4D
.ORG $FA9C
magnolia_center_5BFA9C:
    lda $06,s
    cmp.w #$E57F
    bne Path_5BFABB
    lda $08,s
    cmp.w #$1DD9
    bne Path_5BFABB
    lda $0A,s
    cmp.w #$C2CC
    bne Path_5BFABB
    lda.w #$BDD9
    sta $08,s
    lda.w #$5BFA
    sta $0A,s
Path_5BFABB:
    jmp.w magnolia_center_Call_5B59C2_local
    lda.b #$28
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    lda.b $7E
    clc
    adc.b $82
    sta.b $7E
    jsl.l magnolia_center_Call_FEAADA
    php
    rep #$20
    pha
    lda.w #$FF00
    sta.l $7EA9B6
    sta.l $7EA9B8
    sta.l $7EA9BA
    sta.l $7EA9BC
    sta.l $7EA9BE
    sta.l $7EABB0
    sta.l $7EABB2
    sta.l $7EABB6
    sta.l $7EABB8
    lda.w #$F708
    sta.l $7EA996
    sta.l $7EA99A
    sta.l $7EA99C
    sta.l $7EA99E
    sta.l $7EAB90
    sta.l $7EAB92
    sta.l $7EAB98
    lda.w #$7788
    sta.l $7EA998
    sta.l $7EAB96
    pla
    plp
    jml.l magnolia_center_Call_C2CC37

; magnolia_center   $5BFDAC..$5BFE5A
.ORG $FDAC
magnolia_center_5BFDAC:
    lda $06,s
    cmp.w #$E57F
    bne Path_5BFDCB
    lda $08,s
    cmp.w #$1DD9
    bne Path_5BFDCB
    lda $0A,s
    cmp.w #$C2CC
    bne Path_5BFDCB
    lda.w #$CDD9
    sta $08,s
    lda.w #$5BFD
    sta $0A,s
Path_5BFDCB:
    jmp.w magnolia_center_Call_5B59C2_local
    lda.b #$28
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    lda.b $7E
    clc
    adc.b $82
    sta.b $7E
    jsl.l magnolia_center_Call_FEAADA
    php
    rep #$20
    pha
    lda.w #$FF00
    sta.l $7EA9B6
    sta.l $7EA9B8
    sta.l $7EA9BA
    sta.l $7EA9BC
    sta.l $7EA9BE
    sta.l $7EABB0
    sta.l $7EABB2
    sta.l $7EABB6
    sta.l $7EABB8
    lda.w #$EF10
    sta.l $7EA996
    sta.l $7EA998
    sta.l $7EA99A
    sta.l $7EA99C
    sta.l $7EA99E
    sta.l $7EAB90
    sta.l $7EAB92
    sta.l $7EAB96
    sta.l $7EAB98
    pla
    plp
    jml.l magnolia_center_Call_C2CC37

; magnolia_center   $5BFE70..$5BFF27
.ORG $FE70
magnolia_center_5BFE70:
    lda $06,s
    cmp.w #$E57F
    bne Path_5BFE8F
    lda $08,s
    cmp.w #$1DD9
    bne Path_5BFE8F
    lda $0A,s
    cmp.w #$C2CC
    bne Path_5BFE8F
    lda.w #$91D9
    sta $08,s
    lda.w #$5BFE
    sta $0A,s
Path_5BFE8F:
    jmp.w magnolia_center_Call_5B59C2_local
    lda.b #$28
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    lda.b $7E
    clc
    adc.b $82
    sta.b $7E
    jsl.l magnolia_center_Call_FEAADA
    php
    rep #$20
    pha
    lda.w #$FF00
    sta.l $7EA9B6
    sta.l $7EA9B8
    sta.l $7EA9BA
    sta.l $7EA9BC
    sta.l $7EA9BE
    sta.l $7EABB0
    sta.l $7EABB2
    sta.l $7EABB6
    sta.l $7EABB8
    lda.w #$FD02
    sta.l $7EA986
    sta.l $7EAB88
    lda.w #$5DA2
    sta.l $7EA988
    lda.w #$1DE2
    sta.l $7EA98A
    lda.w #$7D82
    sta.l $7EA98C
    sta.l $7EA98E
    sta.l $7EAB80
    sta.l $7EAB82
    sta.l $7EAB86
    pla
    plp
    jml.l magnolia_center_Call_C2CC37

; magnolia_center   $5BFF34..$5BFFE5
.ORG $FF34
magnolia_center_5BFF34:
    lda $06,s
    cmp.w #$E57F
    bne Path_5BFF53
    lda $08,s
    cmp.w #$1DD9
    bne Path_5BFF53
    lda $0A,s
    cmp.w #$C2CC
    bne Path_5BFF53
    lda.w #$55D9
    sta $08,s
    lda.w #$5BFF
    sta $0A,s
Path_5BFF53:
    jmp.w magnolia_center_Call_5B59C2_local
    lda.b #$28
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FD9800,x
    clc
    adc.w #$9A00
    sta.b $AA
    sep #$20
    lda.b #$FD
    sta.b $AC
    lda.b $1E
    ora.b #$10
    sta.b $1E
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    lda.b $7E
    clc
    adc.b $82
    sta.b $7E
    jsl.l magnolia_center_Call_FEAADA
    php
    rep #$20
    pha
    lda.w #$FF00
    sta.l $7EA9D6
    sta.l $7EA9D8
    sta.l $7EA9DA
    sta.l $7EA9DC
    sta.l $7EA9DE
    sta.l $7EABD0
    sta.l $7EABD2
    sta.l $7EABD6
    sta.l $7EABD8
    lda.w #$F708
    sta.l $7EA9B6
    sta.l $7EA9BA
    sta.l $7EA9BC
    sta.l $7EA9BE
    sta.l $7EABB0
    sta.l $7EABB2
    sta.l $7EABB8
    lda.w #$7788
    sta.l $7EA9B8
    sta.l $7EABB6
    pla
    plp
    jml.l magnolia_center_Call_C2CC37
