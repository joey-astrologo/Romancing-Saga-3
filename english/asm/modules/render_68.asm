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
.DEFINE jasmine_Call_68733B_local $733B
.DEFINE jasmine_Call_68743B_local $743B
.DEFINE balsam_exact_Call_68C740_local $C740
.DEFINE oregano_menu_formation_Call_69A200 $69A200
.DEFINE buckthorn_arms_Call_6AE8D4 $6AE8D4
.DEFINE buckthorn_arms_Call_6ECAD8 $6ECAD8
.DEFINE army_forms_Call_C30FAD $C30FAD
.DEFINE balsam_exact_Call_EA0F55 $EA0F55
.DEFINE balsam_ten_Call_FEAADA $FEAADA

; army_forms   $681000..$681052
.ORG $1000
army_forms_681000:
    tay
    lda.w $C95B
    cmp.w #$A525
    beq Path_681035
    cmp.w #$A5A5
    beq Path_681035
    tya
    bit.w #$4000
    beq Path_681022
    sty.b $0C
    lda.w #$6800
    sta.b $08
    stz.b $07
    nop
    jml.l army_forms_Call_C30FAD
Path_681022:
    sty.b $0C
    lda.w #$6800
    sta.b $08
    stz.b $07
    bit.w #$0000
    bra Path_681030
Path_681030:
    nop
    jml.l army_forms_Call_C30FAD
Path_681035:
    lda.l $695000,x
    tay
    sty.b $0C
    lda.w #$6900
    sta.b $08
    stz.b $07
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    bit.w #$0000
    jml.l army_forms_Call_C30FAD

; jasmine   $687300..$68730D
.ORG $7300
jasmine_687300:
    and.w #$00FF
    cmp.w #$0025
    bcs Path_68730B
    jmp.w jasmine_Call_68743B_local
Path_68730B:
    jmp.w jasmine_Call_68733B_local

; balsam_exact   $689B70..$689B7D
.ORG $9B70
balsam_exact_689B70:
    lda.b $7E
    cmp.w #$0404
    beq Path_689B7B
    jml.l balsam_exact_Call_EA0F55
Path_689B7B:
    jmp.w balsam_ten_689B80

; balsam_ten   $689B80..$689BCE
.ORG $9B80
balsam_ten_689B80:
    phx
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    ldx.w #$05C7
Path_689B8E:
    dex
    bne Path_689B8E
    sep #$20
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l balsam_ten_Call_FEAADA
    dec.b $7E
    dec.b $7E
    inc.b $64
    dec.b $AA
    rep #$30
    pha
    phy
    phb
    ldx.w #$4780
    ldy.w #$8A30
    lda.w #$00DF
    mvn $6D,$7E
    ldx.w #$7410
    ldy.w #$8C30
    lda.w #$00DF
    mvn $6E,$7E
    nop
    nop
    plb
    ply
    pla
    plx
    sta $01,s
    pla
    plp
    ldx.b $AA
    rtl

; balsam_exact   $68C700..$68C78D
.ORG $C700
balsam_exact_68C700:
    lda.w $D51B
    cmp.w #$0B3C
    beq Path_68C735
    lda.b $AA
    cmp.w #$02C8
    bne Path_68C73E
    lda.b $7E
    cmp.w #$0404
    bne Path_68C735
    lda.b $80
    cmp.w #$0007
    bne Path_68C735
    sep #$20
    lda.b $2A
    bne Path_68C735
    lda.b $4B
    cmp.b #$08
    bne Path_68C735
    lda.b $AC
    cmp.b #$FD
    bne Path_68C735
    rep #$20
    plx
    jmp.w balsam_exact_Call_68C740_local
Path_68C735:
    rep #$20
    plx
    pla
    plp
    jml.l balsam_ten_Call_FEAADA
Path_68C73E:
    bra buckthorn_arms_68C796
    phx
    bra Path_68C743
Path_68C743:
    ldx.w #$059B
Path_68C746:
    dex
    bne Path_68C746
    sep #$20
    inc.b $AA
    inc.b $7E
    inc.b $7E
    jsl.l balsam_ten_Call_FEAADA
    dec.b $7E
    dec.b $7E
    inc.b $64
    dec.b $AA
    rep #$30
    pha
    phy
    phb
    ldx.w #$4780
    ldy.w #$8A30
    lda.w #$00DF
    mvn $6D,$7E
    ldx.w #$7410
    ldy.w #$8C30
    lda.w #$00DF
    mvn $6E,$7E
    nop
    nop
    nop
    bra Path_68C77F
Path_68C77F:
    bra Path_68C781
Path_68C781:
    bra Path_68C783
Path_68C783:
    plb
    ply
    pla
    plx
    sta $01,s
    pla
    plp
    ldx.b $AA
    rtl

; buckthorn_arms   $68C796..$68C7FA
.ORG $C796
buckthorn_arms_68C796:
    lda.l $7ED51B
    cmp.w #$04A1
    bne Path_68C7F4
    lda.b $80
    cmp.w #$0004
    bne Path_68C7F4
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_68C7F4
    lda.b $AA
    cmp.w #$9A0D
    bne Path_68C7C9
    lda.b $7E
    cmp.w #$0404
    bne Path_68C7F4
    lda.b $2A
    and.w #$00FF
    bne Path_68C7F4
    jml.l buckthorn_arms_Call_6ECAD8
Path_68C7C9:
    cmp.w #$2DA6
    bne Path_68C7F4
    lda.b $4B
    and.w #$00FF
    cmp.w #$000A
    bne Path_68C7F4
    lda.b $7E
    cmp.w #$0604
    bne Path_68C7F4
    lda.b $2A
    and.w #$00FF
    cmp.w #$0001
    bne Path_68C7F4
    bra Path_68C7EB
Path_68C7EB:
    bra Path_68C7ED
Path_68C7ED:
    ldx.w #$06AA
    jml.l buckthorn_arms_Call_6AE8D4
Path_68C7F4:
    plx
    pla
    plp
    jml.l balsam_ten_Call_FEAADA

; oregano_menu_formation   $68D000..$68D04A
.ORG $D000
oregano_menu_formation_68D000:
    tay
    lda.l $0003ED
    and.w #$00FF
    cmp.w #$0001
    bne Path_68D026
    sty.b $0C
    lda.w #$6800
    sta.b $08
    stz.b $07
    ldx.w #$0006
Path_68D019:
    dex
    bne Path_68D019
    bit.w #$0000
    bit.w #$0000
    jml.l army_forms_Call_C30FAD
Path_68D026:
    jml.l oregano_menu_formation_Call_69A200
    tax
    lda.l $68A800,x
    tay
    sty.b $0C
    lda.w #$EC00
    sta.b $08
    stz.b $07
    ldx.w #$0003
Path_68D03C:
    dex
    bne Path_68D03C
    nop
    nop
    bit.w #$0000
    bit.w #$0000
    jml.l army_forms_Call_C30FAD
