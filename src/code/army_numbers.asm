; Stop at name padding.
.BANK 3 SLOT 0
.ORG $1699
.SECTION "PrintArmyLeader" FORCE
PrintArmyLeader:
    jsr.w SelectArmyLeader
    lda.b #$10
    tsb.b armyTextStyle
    jsr.w PrintArmyText
    rts
PrintArmyLeaderEnd:
.ENDS

; Use 7E:F300 for the current hero, FA:B226 for FF and
; FD:1480 + eight times ID for the other leaders.
.BANK 3 SLOT 0
.ORG $16A4
.SECTION "SelectArmyLeader" FORCE
SelectArmyLeader:
    lda.b #$FD
    sta.b armyTextBank
    lda.b #$00
    xba
    lda.b armyOrderLock
    bit.b #$01
    bne SelectArmyLeaderAt12
    lda.w $6F04
    bra SelectArmyLeaderAt15
SelectArmyLeaderAt12:
    lda.w $7C59
SelectArmyLeaderAt15:
    ldx.w #$0000
    cmp.l $7EF000,x
    bne SelectArmyLeaderAt29
    lda.b #$7E
    sta.b armyTextBank
    rep #$20
    lda.w #$F300
    bra SelectArmyLeaderAt44
SelectArmyLeaderAt29:
    rep #$20
    cmp.w #$00FF
    bne SelectArmyLeaderAt3D
    sep #$20
    lda.b #$FA
    sta.b armyTextBank
    rep #$20
    lda.w #$B226
    bra SelectArmyLeaderAt44
SelectArmyLeaderAt3D:
    asl a
    asl a
    asl a
    clc
    adc.w #$1480
SelectArmyLeaderAt44:
    sta.b armyTextPtr
    clc
    adc.w #$0008
    sta.b armyTextEnd
    sep #$20
    lda.b #$7C
    trb.b armyTextStyle
    rts
SelectArmyLeaderEnd:
.ENDS

; One packed digit. Use FA:B225 for values ten or greater.
.BANK 3 SLOT 0
.ORG $16F7
.SECTION "DrawArmyDigit" FORCE
DrawArmyDigit:
    rep #$20
    lda.b armyPanelDigits
    cmp.w #$000A
    bcc DrawArmyDigitAt16
    sep #$20
    lda.b #$2E
    xba
    lda.l $FAB225
    rep #$20
    bra DrawArmyDigitAt20
DrawArmyDigitAt16:
    asl a
    clc
    adc.w #$B1EB
    tax
    lda.l $FA0000,x
DrawArmyDigitAt20:
    sta.w $009B
    lda.w #$009B
    sta.b armyTextPtr
    sep #$20
    lda.b #$7F
    sta.b armyTextBank
    lda.b #$7C
    trb.b armyTextStyle
    lda.b #$04
    tsb.b armyTextStyle
    lda.b #$01
    sta.b armyTextRemaining
    jsr.w DrawArmyText
    rts
DrawArmyDigitEnd:
.ENDS

; Print two digits, blanking a leading zero.
.BANK 3 SLOT 0
.ORG $1735
.SECTION "DrawArmyPair" FORCE
DrawArmyPair:
    ldy.w #$0000
    lda.b #$00
    xba
    lda.b armyPanelDigits
    rep #$20
    lsr a
    lsr a
    lsr a
    lsr a
    bne DrawArmyPairAt21
    ldx.w #$B1EA
    sep #$20
    lda.l $FA0000,x
    sta.w $0099,y
    iny
    bra DrawArmyPairAt30
    rep #$20
DrawArmyPairAt21:
    asl a
    clc
    adc.w #$B1EB
    tax
    lda.l $FA0000,x
    sta.w $0099,y
    iny
    iny
DrawArmyPairAt30:
    sep #$20
    lda.b armyPanelDigits
    rep #$20
    and.w #$000F
    asl a
    clc
    adc.w #$B1EB
    tax
    lda.l $FA0000,x
    sta.w $0099,y
    lda.w #$0099
    sta.b armyTextPtr
    sep #$20
    lda.b #$2E
    sta.w $009B,y
    lda.b #$7F
    sta.b armyTextBank
    ldx.w #$2100
    stx.b $2E
    lda.b #$7C
    trb.b armyTextStyle
    lda.b #$04
    tsb.b armyTextStyle
    lda.b #$02
    sta.b armyTextRemaining
    jsr.w DrawArmyText
    rts
DrawArmyPairEnd:
.ENDS

; Print three digits. Keep a zero in the tens position when
; the hundreds digit was nonzero.
.BANK 3 SLOT 0
.ORG $17A0
.SECTION "DrawArmyTriple" FORCE
DrawArmyTriple:
    ldy.w #$0000
    lda.b #$00
    sta.b armyPanelInput
    sta.b $3B
    inc.b armyPanelInput
    xba
    lda.b $3D
    rep #$20
    and.w #$000F
    bne DrawArmyTripleAt26
    ldx.w #$B1EA
    sep #$20
    lda.l $FA0000,x
    sta.w $0097,y
    iny
    bra DrawArmyTripleAt37
    rep #$20
DrawArmyTripleAt26:
    asl a
    clc
    adc.w #$B1EB
    stz.b armyPanelInput
    tax
    lda.l $FA0000,x
    sta.w $0097,y
    iny
    iny
DrawArmyTripleAt37:
    sep #$20
    lda.b #$00
    xba
    lda.b armyPanelDigits
    rep #$20
    lsr a
    lsr a
    lsr a
    lsr a
    bne DrawArmyTripleAt5B
    lda.b armyPanelInput
    beq DrawArmyTripleAt5B
    ldx.w #$B1EA
    sep #$20
    lda.l $FA0000,x
    sta.w $0097,y
    iny
    bra DrawArmyTripleAt6A
    rep #$20
DrawArmyTripleAt5B:
    asl a
    clc
    adc.w #$B1EB
    tax
    lda.l $FA0000,x
    sta.w $0097,y
    iny
    iny
DrawArmyTripleAt6A:
    sep #$20
    lda.b armyPanelDigits
    rep #$20
    and.w #$000F
    asl a
    clc
    adc.w #$B1EB
    tax
    lda.l $FA0000,x
    sta.w $0097,y
    lda.w #$0097
    sta.b armyTextPtr
    sep #$20
    lda.b #$2E
    sta.w $0099,y
    lda.b #$7F
    sta.b armyTextBank
    ldx.w #$2100
    stx.b $2E
    lda.b #$7C
    trb.b armyTextStyle
    lda.b #$04
    tsb.b armyTextStyle
    lda.b #$03
    sta.b armyTextRemaining
    jsr.w DrawArmyText
    rts
DrawArmyTripleEnd:
.ENDS

; Fill A characters with FA:B1EA and append stop code 2E.
.BANK 3 SLOT 0
.ORG $1845
.SECTION "DrawArmySpaces" FORCE
DrawArmySpaces:
    sta.b armyPanelInput
    sta.b $3B
    ldy.w #$0000
    ldx.w #$B1EA
    lda.l $FA0000,x
DrawArmySpacesLoop0E:
    sta.w $0097,y
    iny
    dec.b armyPanelInput
    bne DrawArmySpacesLoop0E
    ldx.w #$0097
    stx.b armyTextPtr
    lda.b #$2E
    sta.w $0097,y
    lda.b #$7F
    sta.b armyTextBank
    ldx.w #$2100
    stx.b $2E
    lda.b #$7C
    trb.b armyTextStyle
    lda.b #$04
    tsb.b armyTextStyle
    lda.b $3B
    sta.b armyTextRemaining
    jsr.w DrawArmyText
    rts
DrawArmySpacesEnd:
.ENDS

; Set attributes for three successive OAM slots. Skip leading
; zeros using a zero attribute word.
.BANK 3 SLOT 0
.ORG $187E
.SECTION "SetArmyObjectDigits" FORCE
SetArmyObjectDigits:
    lda.b #$00
    sta.b armyPanelInput
    sta.b $3B
    inc.b armyPanelInput
    xba
    lda.b armyOamIndex
    rep #$20
    asl a
    asl a
    tay
    sep #$20
    lda.b #$00
    xba
    lda.b $3D
    rep #$20
    and.w #$000F
    bne SetArmyObjectDigitsAt23
    lda.w #$0000
    bra SetArmyObjectDigitsAt2B
SetArmyObjectDigitsAt23:
    asl a
    tax
    stz.b armyPanelInput
    lda.l $FAB24C,x
SetArmyObjectDigitsAt2B:
    sta.w $3E27,y
    sep #$20
    lda.b #$00
    xba
    lda.b armyPanelDigits
    rep #$20
    lsr a
    lsr a
    lsr a
    lsr a
    bne SetArmyObjectDigitsAt46
    lda.b armyPanelInput
    beq SetArmyObjectDigitsAt46
    lda.w #$0000
    bra SetArmyObjectDigitsAt4C
SetArmyObjectDigitsAt46:
    asl a
    tax
    lda.l $FAB24C,x
SetArmyObjectDigitsAt4C:
    sta.w $3E2B,y
    lda.b armyPanelDigits
    and.w #$000F
    asl a
    tax
    lda.l $FAB24C,x
    sta.w $3E2F,y
    sep #$20
    rts
SetArmyObjectDigitsEnd:
.ENDS
