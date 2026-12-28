; Birch action dispatch. Each linked segment uses only relative branches.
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
.IFNDEF FirstPierce
    .DEFINE FirstPierce $FFA0
    .DEFINE LastPierce $FFA0
    .DEFINE FirstBank $DA
    .DEFINE LastBank $DF
.ENDIF
.BANK 0 SLOT 0
.ORG 0
    php
    rep #$30
    pha
    phx
    phy
    phb
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Native
    lda.b $7e
    cmp.w #$0105
    bne Native
    ldx.b $9e
    ldy.b $80
    lda.b $aa
    cpx.w #$1597
    bne Second
    cpy.w #2
    bne Native
    cmp.w #$3846
    bne Tail
    jml $fa592f
Tail:
    cmp.w #$3616
    bne Native
    bra Swipe
Second:
    cpx.w #$15a6
    bne Player
    cmp.w #$3828
    bne Wave
    cpy.w #4
    bne Native
    jml $fa5983
Wave:
    cmp.w #$37a6
    bne Native
    cpy.w #3
    bne Native
    jml $e6ed55
Player:
    cpx.w #$153d
    bne Native
    cmp.w #$28b0
    bne Native
    cpy.w #3
    bne Native
    jml $e6eda9
Native:
    plb
    ply
    plx
    pla
    plp
    jml $f99f15
Swipe:
    ldx.w #$a362
    ldy.w #$8440
    lda.w #143
    .db $54,$7e,$d6
    ldx.w #$fb65
    ldy.w #$8640
    lda.w #143
    .db $54,$7e,$e3
    ldx.w #$2f70
    ldy.w #$8280
    lda.w #79
    .db $54,$7e,$ef
    ldx.w #$4830
    ldy.w #$8880
    lda.w #79
    .db $54,$7e,$ef
    ldx.w #4300
WaitSwipe:
    dex
    bne WaitSwipe
    plb
    ply
    plx
    pla
    plp
    rtl
.ORG $00b8
; Replace LDA $80 / REP #$20 for the right-hand anchor only.
    rep #$20
    lda.b $aa
    cmp.w #$28b0
    bne Stock
    lda.b $9e
    cmp.w #$153d
    bne Stock
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Stock
    lda.b $7e
    cmp.w #$0105
    bne Stock
    lda.b $80
    cmp.w #3
    bne Stock
    lda.w #5
    rtl
Stock:
    lda.b $80
    rtl
.ORG $0100
Lightning:
    ldx.w #FirstPierce
    ldy.w #$8440
    lda.w #95
    .db $54,$7e,FirstBank
    ldx.w #LastPierce
    lda.w #95
    .db $54,$7e,LastBank
    ldx.w #$ffa0
    ldy.w #$8640
    lda.w #95
    .db $54,$7e,$e1
    ldx.w #$6727
    lda.w #95
    .db $54,$7e,$e3
    ldx.w #$2f40
    ldy.w #$8280
    lda.w #127
    .db $54,$7e,$ef
    ldx.w #$4800
    ldy.w #$8880
    lda.w #127
    .db $54,$7e,$ef
    ldx.w #4250
WaitLightning:
    dex
    bne WaitLightning
    plb
    ply
    plx
    pla
    plp
    rtl
.ORG $0154
Fumes:
    ldx.w #$ce96
    ldy.w #$8440
    lda.w #95
    .db $54,$7e,$e3
    ldx.w #$fc90
    lda.w #79
    .db $54,$7e,$e3
    ldx.w #$bf82
    ldy.w #$8640
    lda.w #95
    .db $54,$7e,$d6
    ldx.w #$f58a
    lda.w #79
    .db $54,$7e,$d7
    ldx.w #$2f90
    ldy.w #$82c0
    lda.w #47
    .db $54,$7e,$ef
    ldx.w #$4850
    ldy.w #$88c0
    lda.w #47
    .db $54,$7e,$ef
    ldx.w #8150
WaitFumes:
    dex
    bne WaitFumes
    plb
    ply
    plx
    pla
    plp
    rtl
.ORG $0200
Ultrasonic:
    ldx.w #$e689
    ldy.w #$8440
    lda.w #95
    .db $54,$7e,$d9
    ldx.w #$607a
    lda.w #95
    .db $54,$7e,$e2
    ldx.w #$716c
    ldy.w #$8640
    lda.w #95
    .db $54,$7e,$e2
    ldx.w #$528b
    lda.w #95
    .db $54,$7e,$ef
    ldx.w #$2f60
    ldy.w #$82a0
    lda.w #95
    .db $54,$7e,$ef
    ldx.w #$4820
    ldy.w #$88a0
    lda.w #95
    .db $54,$7e,$ef
    ldx.w #6600
WaitUltrasonic:
    dex
    bne WaitUltrasonic
    plb
    ply
    plx
    pla
    plp
    rtl
.ORG $0254
Mirage:
    ldx.w #$ff6e
    ldy.w #$8440
    lda.w #95
    .db $54,$7e,$c2
    ldx.w #$e369
    lda.w #79
    .db $54,$7e,$e6
    ldx.w #$000a
    ldy.w #$8640
    lda.w #95
    .db $54,$7e,$ea
    ldx.w #$e5a0
    lda.w #79
    .db $54,$7e,$ff
    ldx.w #$2f70
    ldy.w #$82a0
    lda.w #79
    .db $54,$7e,$ef
    ldx.w #$4830
    ldy.w #$88a0
    lda.w #79
    .db $54,$7e,$ef
    ldx.w #6500
WaitMirage:
    dex
    bne WaitMirage
    plb
    ply
    plx
    pla
    plp
    rtl

; C2:CC76 stores the 16-bit source from X immediately before this call.
; Keep unrelated draws on the short native path, including the forest battle.
.ORG $0300
    php
    cpx.w #$3846
    beq Wide
    cpx.w #$3828
    beq Wide
    cpx.w #$3616
    beq Wide
    cpx.w #$37a6
    beq Wide
    cpx.w #$28b0
    beq Wide
    cpx.w #$3788
    beq Willow
    cpx.w #$363e
    beq Willow
    cpx.w #$380a
    beq Willow
    plp
    jml $feaada
Wide:
    plp
    jml $ffe013
Willow:
    plp
    jml $f99f15
