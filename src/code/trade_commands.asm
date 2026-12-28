; Skip if the mailbox is busy. Otherwise submit A, X and Y low bytes and
; invoke the CPU sound service, preserving A and flags.
.BANK 4 SLOT 0
.ORG $3622
.SECTION "SendTradeCommand" FORCE
SendTradeCommand:
    php
    sep #$30
    pha
    lda.w wSoundCommand
    bne SendTradeCommandAt18
    pla
    pha
    sta.w wSoundCommand
    stx.w wSoundArgument
    sty.w wTradeCommandY
    jsl.l ProcessSoundCommand
SendTradeCommandAt18:
    pla
    plp
    rts
SendTradeCommandEnd:
.ENDS

; Submit command 18, argument 10 with Y=80.
.BANK 4 SLOT 0
.ORG $363D
.SECTION "TradeCue1810" FORCE
TradeCue1810:
    php
    sep #$30
    lda.b #$18
    ldx.b #$10
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue1810End:
.ENDS

; Submit command 18, argument 01 with Y=80.
.BANK 4 SLOT 0
.ORG $364B
.SECTION "TradeCue1801" FORCE
TradeCue1801:
    php
    sep #$30
    lda.b #$18
    ldx.b #$01
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue1801End:
.ENDS

; Submit command 18, argument 02 with Y=80.
.BANK 4 SLOT 0
.ORG $3659
.SECTION "TradeCue1802" FORCE
TradeCue1802:
    php
    sep #$30
    lda.b #$18
    ldx.b #$02
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue1802End:
.ENDS

; Submit command 18, argument 04 with Y=80.
.BANK 4 SLOT 0
.ORG $3667
.SECTION "TradeCue1804" FORCE
TradeCue1804:
    php
    sep #$30
    lda.b #$18
    ldx.b #$04
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue1804End:
.ENDS

; Submit command 18, argument 05 with Y=80.
.BANK 4 SLOT 0
.ORG $3675
.SECTION "TradeCue1805" FORCE
TradeCue1805:
    php
    sep #$30
    lda.b #$18
    ldx.b #$05
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue1805End:
.ENDS

; Submit command 18, argument 06 with Y=80.
.BANK 4 SLOT 0
.ORG $3683
.SECTION "TradeCue1806" FORCE
TradeCue1806:
    php
    sep #$30
    lda.b #$18
    ldx.b #$06
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue1806End:
.ENDS

; Submit command 18, argument 07 with Y=80.
.BANK 4 SLOT 0
.ORG $3691
.SECTION "TradeCue1807" FORCE
TradeCue1807:
    php
    sep #$30
    lda.b #$18
    ldx.b #$07
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue1807End:
.ENDS

; Submit command 19, argument 7A with Y=80.
.BANK 4 SLOT 0
.ORG $369F
.SECTION "TradeCue197A" FORCE
TradeCue197A:
    php
    sep #$30
    lda.b #$19
    ldx.b #$7A
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue197AEnd:
.ENDS

; Submit command 19, argument 7C with Y=80.
.BANK 4 SLOT 0
.ORG $36AD
.SECTION "TradeCue197C" FORCE
TradeCue197C:
    php
    sep #$30
    lda.b #$19
    ldx.b #$7C
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue197CEnd:
.ENDS

; Submit command 19, argument 7E with Y=80.
.BANK 4 SLOT 0
.ORG $36BB
.SECTION "TradeCue197E" FORCE
TradeCue197E:
    php
    sep #$30
    lda.b #$19
    ldx.b #$7E
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue197EEnd:
.ENDS

; Submit command 19, argument 7D with Y=80.
.BANK 4 SLOT 0
.ORG $36C9
.SECTION "TradeCue197D" FORCE
TradeCue197D:
    php
    sep #$30
    lda.b #$19
    ldx.b #$7D
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue197DEnd:
.ENDS

; Submit command 19, argument 7F with Y=80.
.BANK 4 SLOT 0
.ORG $36D7
.SECTION "TradeCue197F" FORCE
TradeCue197F:
    php
    sep #$30
    lda.b #$19
    ldx.b #$7F
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue197FEnd:
.ENDS

; Submit command 19, argument 80 with Y=80.
.BANK 4 SLOT 0
.ORG $36E5
.SECTION "TradeCue1980" FORCE
TradeCue1980:
    php
    sep #$30
    lda.b #$19
    ldx.b #$80
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue1980End:
.ENDS

; Submit command 19, argument 81 with Y=80.
.BANK 4 SLOT 0
.ORG $36F3
.SECTION "TradeCue1981" FORCE
TradeCue1981:
    php
    sep #$30
    lda.b #$19
    ldx.b #$81
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue1981End:
.ENDS

; Submit command 19, argument 82 with Y=80.
.BANK 4 SLOT 0
.ORG $3701
.SECTION "TradeCue1982" FORCE
TradeCue1982:
    php
    sep #$30
    lda.b #$19
    ldx.b #$82
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue1982End:
.ENDS

; Submit command 19, argument 83 with Y=80.
.BANK 4 SLOT 0
.ORG $370F
.SECTION "TradeCue1983" FORCE
TradeCue1983:
    php
    sep #$30
    lda.b #$19
    ldx.b #$83
    ldy.b #$80
    jsr.w SendTradeCommand
    plp
    rts
TradeCue1983End:
.ENDS
