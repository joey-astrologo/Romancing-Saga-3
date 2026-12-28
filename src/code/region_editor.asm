; Reached from skipped code at 33FB. Clear the numeric selectors
; and initialize the leader from 7E:F000. No normal entry proved.
.BANK 3 SLOT 0
.ORG $3F3E
.SECTION "InitializeRegionDiagnostic" FORCE
InitializeRegionDiagnostic:
    lda.b #$04
    sta.w $0022
    sta.w $0023
    ldx.w #$4444
    stx.w wCaptionPalette
    inc.b captionPaletteDirty
    jsr.w WaitStrategyFrame
    jsr.w WaitStrategyFrame
    jsr.w WaitStrategyFrame
    ldx.w #$0000
    stx.b armyKeys
    stz.b regionTestPage
    stz.b $4B
    lda.l $7EF000
    sta.b regionTestLeader
    stz.b $4D
    stz.b $4E
    stz.b $4F
    stz.b regionTestFlag
    stz.b $51
    lda.b #$00
    sta.l $000400
    stz.w $0089
InitializeRegionDiagnosticEnd:
.ENDS

; Print the FA labels, test page, leader number, selected name
; and flag state. The current leader uses the live name at 7E:F300.
.BANK 3 SLOT 0
.ORG $3F79
.SECTION "DrawRegionDiagnostic" FORCE
DrawRegionDiagnostic:
    lda.b #$02
    sta.b regionColumn
    sta.b regionLeft
    lda.b #$04
    sta.b regionRow
    sta.b regionTop
    jsr.w ResetArmyTypesetter
    jsr.w EraseArmyPanel
    jsr.w TransferArmyPanel
    jsr.w WaitStrategyFrame
    rep #$20
    lda.w #$B204
    sta.b regionText
    sep #$20
    lda.b #$FA
    sta.b regionTextBank
    lda.b #$09
    jsr.w SetArmyTextLimit
    jsr.w DrawArmyText
    jsr.w WaitStrategyFrame
    lda.b #$02
    sta.b regionColumn
    lda.b #$07
    sta.b regionRow
    rep #$20
    lda.w #$B20E
    sta.b regionText
    sep #$20
    lda.b #$FA
    sta.b regionTextBank
    lda.b #$07
    jsr.w SetArmyTextLimit
    jsr.w DrawArmyText
    lda.b regionTestPage
    sta.b $3A
    stz.b $3B
    jsr.w PackArmyDigits
    jsr.w DrawArmyTriple
    jsr.w WaitStrategyFrame
    lda.b #$02
    sta.b regionColumn
    lda.b #$09
    sta.b regionRow
    rep #$20
    lda.w #$B218
    sta.b regionText
    sep #$20
    lda.b #$FA
    sta.b regionTextBank
    lda.b #$07
    jsr.w SetArmyTextLimit
    jsr.w DrawArmyText
    lda.b regionTestLeader
    sta.b $3A
    stz.b $3B
    jsr.w PackArmyDigits
    jsr.w DrawArmyTriple
    jsr.w WaitStrategyFrame
    lda.b #$0F
    sta.b regionColumn
    lda.b #$0B
    sta.b regionRow
    lda.b #$08
    sta.b $EC
    stz.b $DB
    lda.b #$FD
    sta.b regionTextBank
    ldx.w #$0000
    lda.l $7EF000,x
    cmp.b regionTestLeader
    bne DrawRegionDiagnosticAtB0
    lda.b #$7E
    sta.b regionTextBank
    rep #$20
    lda.w #$F300
    bra DrawRegionDiagnosticAtD1
DrawRegionDiagnosticAtB0:
    rep #$20
    lda.b regionTestLeader
    cmp.w #$00FF
    bne DrawRegionDiagnosticAtCA
    sep #$20
    lda.b #$05
    sta.b $EC
    lda.b #$FA
    sta.b regionTextBank
    rep #$20
    lda.w #$B226
    bra DrawRegionDiagnosticAtD1
DrawRegionDiagnosticAtCA:
    asl a
    asl a
    asl a
    clc
    adc.w #$1480
DrawRegionDiagnosticAtD1:
    sta.b regionText
    clc
    adc.w #$0008
    sta.b regionTextLimit
    sep #$20
    ldx.w #$2100
    stx.b $2E
    lda.b #$10
    tsb.b regionStyle
    jsr.w DrawArmyText
    jsr.w WaitStrategyFrame
    lda.b #$02
    sta.b regionColumn
    lda.b #$0D
    sta.b regionRow
    rep #$20
    lda.w #$B242
    sta.b regionText
    sep #$20
    lda.b #$FA
    sta.b regionTextBank
    lda.b #$07
    jsr.w SetArmyTextLimit
    jsr.w DrawArmyText
    lda.b regionTestFlag
    sta.b $3A
    stz.b $3B
    jsr.w PackArmyDigits
    jsr.w DrawArmyTriple
    jsr.w WaitStrategyFrame
    stz.b $3A
    stz.b $3B
    lda.b regionTestFlag
    jsr.w FindArmyByteBit
    ldx.b $2E
    lda.l wArmyFlags,x
    bit.b $2C
    beq DrawRegionDiagnosticAt12B
    inc.b $3A
DrawRegionDiagnosticAt12B:
    jsr.w PackArmyDigits
    jsr.w DrawArmyTriple
    jsr.w WaitStrategyFrame
    lda.b #$02
    sta.b regionColumn
    lda.b #$11
    sta.b regionRow
    rep #$20
    lda.w #$B22E
    sta.b regionText
    sep #$20
    lda.b #$FA
    sta.b regionTextBank
    lda.b #$08
    jsr.w SetArmyTextLimit
    jsr.w DrawArmyText
    jsr.w WaitStrategyFrame
    lda.b #$02
    sta.b regionColumn
    lda.b #$13
    sta.b regionRow
    rep #$20
    lda.w #$B23E
    sta.b regionText
    sep #$20
    lda.b #$FA
    sta.b regionTextBank
    lda.b #$04
    jsr.w SetArmyTextLimit
    jsr.w DrawArmyText
    jsr.w WaitStrategyFrame
    lda.b #$00
    xba
    lda.w $0089
    asl a
    tax
    jsr (RegionDiagnosticMarks,x)
    ldx.w #$0400
    stx.b $2E
    jsr.w HighlightArmyText
    lda.b #$01
    tsb.b regionStyle
    lda.b #$02
    trb.b regionStyle
    lda.b #$0F
    sta.w $0000
DrawRegionDiagnosticEnd:
.ENDS

; Five wrapping rows. Ignore editing while either guard is active.
.BANK 3 SLOT 0
.ORG $410D
.SECTION "PollRegionDiagnostic" FORCE
PollRegionDiagnostic:
    jsr.w WaitStrategyFrame
    jsr.w UpdateArmyKeys
    jsr.w PulseArmyColors
    lda.b $0F
    bne ApplyRegionDiagnostic
    lda.b $09
    bne ApplyRegionDiagnostic
    lda.b $27
    bne ApplyRegionDiagnosticAt32
    lda.b $21
    bne ApplyRegionDiagnosticAt32
    lda.b $18
    beq PollRegionDiagnosticAt2D
    inc.w $0089
    lda.w $0089
    cmp.b #$05
    bcc PollRegionDiagnosticAt2A
    stz.w $0089
PollRegionDiagnosticAt2A:
    jmp.w DrawRegionDiagnostic
PollRegionDiagnosticAt2D:
    lda.b $1B
    beq PollRegionDiagnosticAt3E
    lda.w $0089
    bne PollRegionDiagnosticAt38
    lda.b #$05
PollRegionDiagnosticAt38:
    dec a
    sta.w $0089
    bra PollRegionDiagnosticAt2A
PollRegionDiagnosticAt3E:
    lda.l $000400
    sta.b $2C
    lda.b #$00
    xba
    lda.w $0089
    asl a
    tax
    jmp (RegionDiagnosticActions,x)
PollRegionDiagnosticEnd:
.ENDS

; Commit the selected page and leader, send command 70 and
; transfer to the second C3 display setup.
.BANK 3 SLOT 0
.ORG $415C
.SECTION "ApplyRegionDiagnostic" FORCE
ApplyRegionDiagnostic:
    jsr.w DismissArmySelection
    stz.b armyRegionEdge
    jsr.w LeaveRegionTransition
    jsr.w BlankStrategyDisplay
    lda.b regionTestPage
    sta.l wStrategyIndex
    sta.b armyOrigin
    lda.b #$0F
    sta.l wStrategyEvent
    lda.b regionTestLeader
    sta.l $7EFAD8
    lda.b #$70
    sta.l cpuMailbox
    lda.b #$02
    sta.l cpuMailboxArg
    jsl.l ProcessSoundCommand
    jsr.w InstallSecondC3VBlank
ApplyRegionDiagnosticAt32:
    rts
ApplyRegionDiagnosticEnd:
.ENDS

; Select the three digits at column 14, row seven.
.BANK 3 SLOT 0
.ORG $4199
.SECTION "MarkRegionTestPage" FORCE
MarkRegionTestPage:
    lda.b #$0E
    sta.b regionLeft
    lda.b #$07
    sta.b regionTop
    lda.b #$03
    sta.b regionLength
    rts
MarkRegionTestPageEnd:
.ENDS

; Select row nine.
.BANK 3 SLOT 0
.ORG $41A6
.SECTION "MarkRegionTestLeader" FORCE
MarkRegionTestLeader:
    lda.b #$0E
    sta.b regionLeft
    lda.b #$09
    sta.b regionTop
    lda.b #$03
    sta.b regionLength
    rts
MarkRegionTestLeaderEnd:
.ENDS

; Select row thirteen.
.BANK 3 SLOT 0
.ORG $41B3
.SECTION "MarkRegionTestFlag" FORCE
MarkRegionTestFlag:
    lda.b #$0E
    sta.b regionLeft
    lda.b #$0D
    sta.b regionTop
    lda.b #$03
    sta.b regionLength
    rts
MarkRegionTestFlagEnd:
.ENDS

; Select the eight-cell first service label.
.BANK 3 SLOT 0
.ORG $41C0
.SECTION "MarkRegionTestMenu" FORCE
MarkRegionTestMenu:
    lda.b #$02
    sta.b regionLeft
    lda.b #$11
    sta.b regionTop
    lda.b #$08
    sta.b regionLength
    rts
MarkRegionTestMenuEnd:
.ENDS

; Select the four-cell last label.
.BANK 3 SLOT 0
.ORG $41CD
.SECTION "MarkRegionTestExit" FORCE
MarkRegionTestExit:
    lda.b #$02
    sta.b regionLeft
    lda.b #$13
    sta.b regionTop
    lda.b #$04
    sta.b regionLength
    rts
MarkRegionTestExitEnd:
.ENDS

; Adjust the page byte by one or ten without bounds checks.
.BANK 3 SLOT 0
.ORG $41E4
.SECTION "EditRegionTestPage" FORCE
EditRegionTestPage:
    lda.b $12
    beq EditRegionTestPageAt17
    inc.b regionTestPage
    lda.b armyKeyHigh
    bit.b #$40
    beq EditRegionTestPageAt14
    lda.b regionTestPage
    dec a
    clc
    adc.b #$0A
    sta.b regionTestPage
EditRegionTestPageAt14:
    jmp.w DrawRegionDiagnostic
EditRegionTestPageAt17:
    lda.b $15
    beq EditRegionTestPageAt2E
    dec.b regionTestPage
    lda.b armyKeyHigh
    bit.b #$40
    beq EditRegionTestPageAt2B
    lda.b regionTestPage
    inc a
    sec
    sbc.b #$0A
    sta.b regionTestPage
EditRegionTestPageAt2B:
    jmp.w DrawRegionDiagnostic
EditRegionTestPageAt2E:
    jmp.w PollRegionDiagnostic
EditRegionTestPageEnd:
.ENDS

; Same arithmetic for the character ID.
.BANK 3 SLOT 0
.ORG $4215
.SECTION "EditRegionTestLeader" FORCE
EditRegionTestLeader:
    lda.b $12
    beq EditRegionTestLeaderAt17
    inc.b regionTestLeader
    lda.b armyKeyHigh
    bit.b #$40
    beq EditRegionTestLeaderAt14
    lda.b regionTestLeader
    dec a
    clc
    adc.b #$0A
    sta.b regionTestLeader
EditRegionTestLeaderAt14:
    jmp.w DrawRegionDiagnostic
EditRegionTestLeaderAt17:
    lda.b $15
    beq EditRegionTestLeaderAt2E
    dec.b regionTestLeader
    lda.b armyKeyHigh
    bit.b #$40
    beq EditRegionTestLeaderAt2B
    lda.b regionTestLeader
    inc a
    sec
    sbc.b #$0A
    sta.b regionTestLeader
EditRegionTestLeaderAt2B:
    jmp.w DrawRegionDiagnostic
EditRegionTestLeaderAt2E:
    jmp.w PollRegionDiagnostic
EditRegionTestLeaderEnd:
.ENDS

; Toggle a bit of 7E:FAD9 or change the selected flag.
.BANK 3 SLOT 0
.ORG $4246
.SECTION "EditRegionTestFlag" FORCE
EditRegionTestFlag:
    lda.b regionTestFlag
    jsr.w FindArmyByteBit
    ldx.b $2E
    lda.b #$40
    bit.b armyKeys
    beq EditRegionTestFlagAt28
    lda.l wArmyFlags,x
    bit.b $2C
    bne EditRegionTestFlagAt19
    ora.b $2C
    bra EditRegionTestFlagAt22
EditRegionTestFlagAt19:
    lda.b #$FF
    sec
    sbc.b $2C
    and.l wArmyFlags,x
EditRegionTestFlagAt22:
    sta.l wArmyFlags,x
    bra EditRegionTestFlagAt3C
EditRegionTestFlagAt28:
    lda.b $12
    beq EditRegionTestFlagAt3F
    inc.b regionTestFlag
    lda.b armyKeyHigh
    bit.b #$40
    beq EditRegionTestFlagAt3C
    lda.b regionTestFlag
    dec a
    clc
    adc.b #$0A
    sta.b regionTestFlag
EditRegionTestFlagAt3C:
    jmp.w DrawRegionDiagnostic
EditRegionTestFlagAt3F:
    lda.b $15
    beq EditRegionTestFlagAt56
    dec.b regionTestFlag
    lda.b armyKeyHigh
    bit.b #$40
    beq EditRegionTestFlagAt53
    lda.b regionTestFlag
    inc a
    sec
    sbc.b #$0A
    sta.b regionTestFlag
EditRegionTestFlagAt53:
    jmp.w DrawRegionDiagnostic
EditRegionTestFlagAt56:
    jmp.w PollRegionDiagnostic
EditRegionTestFlagEnd:
.ENDS

; Pass the selected leader to service 0A and reload the map.
.BANK 3 SLOT 0
.ORG $429F
.SECTION "TestRegionServiceTen" FORCE
TestRegionServiceTen:
    lda.b #$40
    bit.b armyKeys
    bne TestRegionServiceTenAt09
    jmp.w PollRegionDiagnostic
TestRegionServiceTenAt09:
    jsr.w BlankStrategyDisplay
    lda.b regionTestLeader
    sta.l $7EFAD8
    lda.b #$0F
    sta.l $7E0601
    lda.b #$0A
    sta.l $7E0600
    jsl.l CallMenuService
TestRegionServiceTenLoop22:
    stz.b armyOptions
    lda.b #$40
    tsb.b armyOptions
    stz.b armyRegionEdge
    jsr.w InitializeArmyScreen
    lda.b #$FF
    sta.b armyCursor
    jsr.w LoadRegionView
    lda.b #$80
    tsb.b armyOptions
    lda.b #$04
    sta.w $0022
    sta.w $0023
    ldx.w #$4444
    stx.w wCaptionPalette
    inc.b captionPaletteDirty
    jsr.w EnableStrategyDisplay
    jsr.w WaitStrategyFrame
    jsr.w WaitStrategyFrame
    jsr.w WaitStrategyFrame
    ldx.w #$0000
    stx.b armyKeys
    jmp.w DrawRegionDiagnostic
TestRegionServiceTenEnd:
.ENDS

; Invoke service 00 and reuse the map reload path.
.BANK 3 SLOT 0
.ORG $42FB
.SECTION "TestRegionServiceZero" FORCE
TestRegionServiceZero:
    lda.b #$40
    bit.b armyKeys
    bne TestRegionServiceZeroAt09
    jmp.w PollRegionDiagnostic
TestRegionServiceZeroAt09:
    jsr.w BlankStrategyDisplay
    lda.b #$00
    sta.l $7E0600
    sta.l $7E0601
    jsl.l CallMenuService
    bra TestRegionServiceTenLoop22
TestRegionServiceZeroEnd:
.ENDS
