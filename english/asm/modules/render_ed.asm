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
.DEFINE balsam_exact_Call_5B65A0 $5B65A0
.DEFINE campanula_Call_5BA3E8 $5BA3E8
.DEFINE campanula_palace_Call_5BDE00 $5BDE00
.DEFINE haworthia_Call_5ECB1F $5ECB1F
.DEFINE haworthia_Call_5ECB37 $5ECB37
.DEFINE haworthia_Call_5ED305 $5ED305
.DEFINE haworthia_Call_5EDE91 $5EDE91
.DEFINE haworthia_Call_5EF8F0 $5EF8F0
.DEFINE haworthia_Call_5EF90F $5EF90F
.DEFINE sorrel_targets_Call_618272 $618272
.DEFINE buckthorn_arms_Call_688211 $688211
.DEFINE buckthorn_arms_Call_68861C $68861C
.DEFINE balsam_exact_Call_689B70 $689B70
.DEFINE campanula_Call_6A903B $6A903B
.DEFINE campanula_Call_6AA540 $6AA540
.DEFINE buckthorn_arms_Call_6AC728 $6AC728
.DEFINE buckthorn_arms_Call_6AE888 $6AE888
.DEFINE campanula_Call_6D8114 $6D8114
.DEFINE dogrose_Call_6DA6F0 $6DA6F0
.DEFINE bluebell_battle_Call_6DA815 $6DA815
.DEFINE dogrose_Call_6DA90C $6DA90C
.DEFINE haworthia_Call_6DB210 $6DB210
.DEFINE haworthia_Call_6E1600 $6E1600
.DEFINE bluebell_battle_Call_6E3580 $6E3580
.DEFINE haworthia_Call_6E5440 $6E5440
.DEFINE balsam_exact_Call_D9E503 $D9E503
.DEFINE haworthia_Call_D9E54B $D9E54B
.DEFINE haworthia_Call_D9E57A $D9E57A
.DEFINE buckthorn_arms_Call_EA0EE9 $EA0EE9
.DEFINE campanula_Call_EA0EEB $EA0EEB
.DEFINE balsam_exact_Call_EA0F01 $EA0F01
.DEFINE balsam_exact_Call_EA0F22 $EA0F22
.DEFINE buckthorn_arms_Call_ED6290 $ED6290
.DEFINE campanula_palace_Call_ED6350 $ED6350
.DEFINE dogrose_Call_FEAADA $FEAADA
.DEFINE bluebell_battle_Call_FEAADC $FEAADC
.DEFINE sorrel_targets_Call_FEAAEE $FEAAEE
.DEFINE campanula_Call_FFE146 $FFE146

; sorrel_targets   $ED6070..$ED608B
.ORG $6070
sorrel_targets_ED6070:
    phx
    pha
    lda.b $AB
    sbc.b #$0B
    cmp.b #$07
    bcc Path_ED6088
    lda.b $1D
    and.b #$FB
    sta.b $1D
    ldx.b $7E
    stx.b $72
    jml.l sorrel_targets_Call_FEAAEE
Path_ED6088:
    jml.l sorrel_targets_Call_618272

; bluebell_battle   $ED6168..$ED6181
.ORG $6168
bluebell_battle_ED6168:
    cpx.w #$32F6
    beq Path_ED6179
    cpx.w #$3300
    beq Path_ED617D
    nop
    nop
    plp
    jml.l bluebell_battle_Call_FEAADC
Path_ED6179:
    jml.l bluebell_battle_Call_6DA815
Path_ED617D:
    plp
    jml.l bluebell_battle_Call_6E3580

; dogrose   $ED6188..$ED61AE
.ORG $6188
dogrose_ED6188:
    cpx.w #$379C
    bne Path_ED619F
    cmp.b #$FD
    bne Path_ED6198
    rep #$30
    pha
    jml.l dogrose_Call_6DA90C
Path_ED6198:
    ldx.b $AA
    plp
    jml.l dogrose_Call_FEAADA
Path_ED619F:
    cpx.w #$3850
    beq Path_ED61AB
    bra Path_ED61A6
Path_ED61A6:
    plp
    jml.l bluebell_battle_Call_FEAADC
Path_ED61AB:
    jml.l dogrose_Call_6DA6F0

; haworthia   $ED61B0..$ED625E
.ORG $61B0
haworthia_ED61B0:
    cmp.w #$2BD0
    beq Path_ED61D2
    cmp.w #$2B94
    beq Path_ED61D6
    bit.w #$D411
    beq Path_ED61F0
    cmp.w #$287E
    beq Path_ED61F5
    and.w #$FF3D
    cmp.w #$2C28
    beq Path_ED61FD
    lda $04,s
    jml.l haworthia_Call_D9E57A
Path_ED61D2:
    jml.l haworthia_Call_5EF8F0
Path_ED61D6:
    lda.l $7ED51B
    cmp.w #$0B3C
    bne Path_ED61EA
    nop
    nop
    nop
    cmp.b $AA
    lda.b $AA
    jml.l haworthia_Call_6DB210
Path_ED61EA:
    cmp.b $AA
    jml.l haworthia_Call_5EDE91
Path_ED61F0:
    nop
    jml.l haworthia_Call_5EF90F
Path_ED61F5:
    nop
    nop
    cmp.b $AA
    jml.l haworthia_Call_D9E54B
Path_ED61FD:
    jml.l haworthia_Call_6E5440
    cpx.w #$1080
    beq Path_ED6216
    cmp.b $AC
    cmp.b $AC
    cmp.b $AC
    cmp.b $AC
    cmp.b $AC
    bra Path_ED6212
Path_ED6212:
    jml.l haworthia_Call_5ECB37
Path_ED6216:
    nop
    nop
    nop
    nop
    nop
    nop
    jml.l haworthia_Call_5ECB1F
    cpx.w #$3738
    bne Path_ED6229
    jml.l haworthia_Call_5ED305
Path_ED6229:
    cpx.w #$379C
    beq Path_ED623F
    cpx.w #$3850
    beq Path_ED6253
    cpx.w #$38BE
    beq Path_ED625B
    cpx.b $AA
    plp
    jml.l bluebell_battle_Call_FEAADC
Path_ED623F:
    cpx.b $AA
    cmp.b #$FD
    bne Path_ED624C
    rep #$30
    pha
    jml.l dogrose_Call_6DA90C
Path_ED624C:
    ldx.b $AA
    plp
    jml.l dogrose_Call_FEAADA
Path_ED6253:
    cmp.b $AA
    cmp.b $AA
    jml.l dogrose_Call_6DA6F0
Path_ED625B:
    jml.l haworthia_Call_6E1600

; campanula   $ED6270..$ED62AC
.ORG $6270
campanula_ED6270:
    rep #$20
    lda.b $80
    cmp.w #$0007
    bne Path_ED627D
    jml.l campanula_Call_EA0EEB
Path_ED627D:
    bcc Path_ED6285
    nop
    nop
    jml.l campanula_Call_5BA3E8
Path_ED6285:
    lda.b $AA
    cmp.w #$2CD4
    bcs Path_ED62A7
    nop
    nop
    nop
    nop
    cmp.w #$2C2A
    beq Path_ED62A3
    cmp.w #$2860
    beq Path_ED629F
    nop
    jml.l campanula_Call_FFE146
Path_ED629F:
    jml.l campanula_Call_6A903B
Path_ED62A3:
    jml.l campanula_Call_6D8114
Path_ED62A7:
    nop
    nop
    jml.l campanula_Call_6AA540

; campanula_palace   $ED6350..$ED6366
.ORG $6350
campanula_palace_ED6350:
    cmp.w #$2C2A
    beq Path_ED6363
    cmp.w #$2860
    beq Path_ED635F
    nop
    jml.l campanula_Call_FFE146
Path_ED635F:
    jml.l campanula_Call_6A903B
Path_ED6363:
    jml.l campanula_Call_6D8114

; campanula_palace   $ED6B28..$ED6B40
.ORG $6B28
campanula_palace_ED6B28:
    bcc Path_ED6B2E
    jml.l campanula_Call_5BA3E8
Path_ED6B2E:
    lda.b $AA
    cmp.w #$2CD4
    bcs Path_ED6B3D
    jml.l campanula_palace_Call_ED6350
    jml.l campanula_palace_Call_5BDE00
Path_ED6B3D:
    jml.l campanula_Call_6AA540

; balsam_exact   $ED7048..$ED709E
.ORG $7048
balsam_exact_ED7048:
    bne Path_ED7086
    lda.b $AA
    cmp.w #$0308
    beq Path_ED7070
    cmp.w #$28CE
    bne Path_ED705E
    bit.b $80
    bit.b $80
    jml.l balsam_exact_Call_EA0F01
Path_ED705E:
    cmp.w #$2F72
    beq Path_ED7078
    cmp.w #$02C8
    beq Path_ED7082
    bit.b $80
    bit.b $80
    jml.l campanula_palace_Call_5BDE00
Path_ED7070:
    bit.b $80
    bit.b $80
    jml.l balsam_exact_Call_EA0F22
Path_ED7078:
    bit.b $80
    bit.b $80
    bra Path_ED707E
Path_ED707E:
    jml.l balsam_exact_Call_5B65A0
Path_ED7082:
    jml.l balsam_exact_Call_689B70
Path_ED7086:
    bcc Path_ED708C
    jml.l campanula_Call_5BA3E8
Path_ED708C:
    lda.b $AA
    cmp.w #$2CD4
    bcs Path_ED709B
    jml.l balsam_exact_Call_D9E503
    jml.l campanula_palace_Call_5BDE00
Path_ED709B:
    jml.l campanula_Call_6AA540

; buckthorn_arms   $ED7180..$ED71B3
.ORG $7180
buckthorn_arms_ED7180:
    lda.l $7ED51B
    cmp.b #$4A
    bne Path_ED7194
    lda.l $7ED51C
    cmp.b #$0B
    rep #$20
    beq Path_ED71A5
    bra Path_ED719C
Path_ED7194:
    cmp.b #$A1
    beq Path_ED71AE
    rep #$20
    nop
    nop
Path_ED719C:
    lda.b $80
    cmp.w #$0007
    jml.l buckthorn_arms_Call_EA0EE9
Path_ED71A5:
    bit.b $80
    bit.w $0080
    jml.l buckthorn_arms_Call_68861C
Path_ED71AE:
    rep #$20
    jml.l buckthorn_arms_Call_6AC728

; buckthorn_arms   $ED771C..$ED77A0
.ORG $771C
buckthorn_arms_ED771C:
    lda.l $7ED51B
    cmp.b #$4A
    beq Path_ED773D
    bcc Path_ED772D
    cmp.b #$A1
    beq Path_ED7776
    jmp.w campanula_ED6270
Path_ED772D:
    cmp.b #$3C
    beq Path_ED775B
    nop
    rep #$20
    lda.b $80
    cmp.w #$0007
    jml.l buckthorn_arms_Call_EA0EE9
Path_ED773D:
    rep #$20
    lda.l $7ED51B
    cmp.w #$0B4A
    bne Path_ED7750
    nop
    nop
    nop
    nop
    jml.l buckthorn_arms_Call_68861C
Path_ED7750:
    nop
    nop
    lda.b $80
    cmp.w #$0007
    jml.l buckthorn_arms_Call_EA0EE9
Path_ED775B:
    lda.l $7ED51C
    cmp.b #$0B
    rep #$20
    bne Path_ED776B
    phx
    nop
    jml.l buckthorn_arms_Call_688211
Path_ED776B:
    bit.b $80
    lda.b $80
    cmp.w #$0007
    jml.l buckthorn_arms_Call_EA0EE9
Path_ED7776:
    rep #$20
    lda.b $80
    cmp.w #$0007
    bne Path_ED7784
    nop
    jml.l campanula_Call_EA0EEB
Path_ED7784:
    bcc Path_ED778D
    nop
    nop
    nop
    jml.l campanula_Call_5BA3E8
Path_ED778D:
    lda.b $AA
    cmp.w #$2CD4
    bcs Path_ED779B
    nop
    nop
    nop
    jml.l buckthorn_arms_Call_ED6290
Path_ED779B:
    bra Path_ED779D
Path_ED779D:
    jml.l buckthorn_arms_Call_6AE888
