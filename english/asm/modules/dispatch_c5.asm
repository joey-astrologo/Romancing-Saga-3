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
.DEFINE field_build_Call_C53421_local $3421
.DEFINE Profile_Call_C5D209_local $D209
.DEFINE Profile_Call_C5F955_local $F955
.DEFINE sycamore_profile_fixed_Call_C5F96C_local $F96C
.DEFINE field_build_Call_C5F9D4_local $F9D4
.DEFINE field_build_Call_C5FAD0_local $FAD0
.DEFINE sycamore_profile_fixed_Call_5CF500 $5CF500
.DEFINE Profile_Call_C1D1A8 $C1D1A8
.DEFINE field_build_Call_E26000 $E26000
.DEFINE Profile_Call_E3FA00 $E3FA00
.DEFINE Profile_Call_E3FA37 $E3FA37
.DEFINE Profile_Call_FD9D40 $FD9D40

; field_build   $C529E0..$C529F9
.ORG $29E0
field_build_C529E0:
    jsr.w field_build_Call_C5F9D4_local
    lda.b #$26
    sta.b $06
    jsr.w Profile_C52AAA
    jmp.w field_build_Call_C53421_local
    php
    jsl.l field_build_Call_E26000
    bcs Path_C529F8
    plp
    jmp.w field_build_Call_C5FAD0_local
Path_C529F8:
    plp
    rts

; sycamore_profile_fixed   $C52A12..$C52A1F
.ORG $2A12
sycamore_profile_fixed_C52A12:
    jsl.l sycamore_profile_fixed_Call_5CF500
    rts
Path_C52A17:
    dex
    bne Path_C52A17
    ldx.w #$1B20
    jmp.w sycamore_profile_fixed_Call_C5F96C_local

; Profile   $C52A2A..$C52A2F
.ORG $2A2A
Profile_C52A2A:
    lda.w $F000
    and.w #$00FF

; Profile   $C52AAA..$C52AB9
.ORG $2AAA
Profile_C52AAA:
    php
    phx
    ldx.w #$19C0
    jmp.w sycamore_profile_fixed_Call_C5F96C_local
    php
    phx
    ldx.w #$1A8C
    jmp.w sycamore_profile_fixed_Call_C5F96C_local

; Profile   $C52AF8..$C52AFC
.ORG $2AF8
Profile_C52AF8:
    jsl.l Profile_Call_E3FA37
    rts

; Profile   $C52E45..$C52E7C
.ORG $2E45
Profile_C52E45:
    php
    sep #$20
    lda.b $06
    pha
    jsr.w Profile_Call_C5D209_local
    jsr.w Profile_Call_C5F955_local
    pla
    phx
    phy
    jsl.l Profile_Call_FD9D40
    bcc Path_C52E6C
    jsr.w Profile_Call_C5F955_local
    ldx.w #$0C00
    stx.w $2B26
    jsl.l Profile_Call_C1D1A8
    nop
    nop
    nop
    nop
    nop
Path_C52E6C:
    ply
    plx
    plp
    rts
    php
    jsl.l Profile_Call_E3FA00
    bcs Path_C52E7B
    plp
    jmp.w Profile_C52E45
Path_C52E7B:
    plp
    rts

; Profile   $C52E7F..$C52E7F
.ORG $2E7F
Profile_C52E7F:
    rtl
