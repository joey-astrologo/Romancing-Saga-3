; Disconnected path from the second pad check. Request
; 17/11 with no actor, which opens the cell inspection window.
.BANK 0 SLOT 0
.ORG $A89E
.SECTION "QueueInspectionAction" FORCE
QueueInspectionAction:
    ldy.w #$FFFF
    rep #$20
    lda.w #$1117
    jsr.w EnqueueFieldAction
    sep #$20
    rts
QueueInspectionActionEnd:
.ENDS

; Backward pad branch to the queue wrapper.
.BANK 0 SLOT 0
.ORG $A8AC
.SECTION "JumpInspectionAction" FORCE
JumpInspectionAction:
    jmp.w QueueInspectionAction
JumpInspectionActionEnd:
.ENDS

; Unconfirmed caller. B requests the inspection window.
; Start and Select enable and disable coordinates. Up and
; Down change the bypass byte. A and X toggle actor bit 20.
.BANK 0 SLOT 0
.ORG $A8AF
.SECTION "ReadFieldDiagnosticPad" FORCE
ReadFieldDiagnosticPad:
    lda.b dpPadTwoHigh
    bit.b #$80
    bne JumpInspectionAction
    bit.b #$10
    bne ReadFieldDiagnosticPadAt21
    bit.b #$20
    bne ReadFieldDiagnosticPadAt2A
    bit.b #$08
    bne ReadFieldDiagnosticPadAt2E
    bit.b #$04
    bne ReadFieldDiagnosticPadAt34
    lda.b dpPadTwoHeld
    bit.b #$80
    bne ReadFieldDiagnosticPadAt38
    bit.b #$40
    bne ReadFieldDiagnosticPadAt41
    rts
ReadFieldDiagnosticPadAt21:
    lda.b #$01
    sta.w wCoordinateDisplay
    jsr.w LoadDiagnosticDigits
    rts
ReadFieldDiagnosticPadAt2A:
    stz.w wCoordinateDisplay
    rts
ReadFieldDiagnosticPadAt2E:
    lda.b #$01
    sta.w wTileBypass
    rts
ReadFieldDiagnosticPadAt34:
    stz.w wTileBypass
    rts
ReadFieldDiagnosticPadAt38:
    lda.w wFieldObjects
    ora.b #$20
    sta.w wFieldObjects
    rts
ReadFieldDiagnosticPadAt41:
    lda.w wFieldObjects
    and.b #$DF
    sta.w wFieldObjects
    rts
ReadFieldDiagnosticPadEnd:
.ENDS

; 17/11. Queue digit graphics, sample the lead cell and
; supply eight bank 7E pointers, including the four terrain
; bytes, to text 0BFB.
.BANK 0 SLOT 0
.ORG $B7B1
.SECTION "InspectFieldCell" FORCE
InspectFieldCell:
    jsr.w LoadDiagnosticDigits
    rep #$20
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileX
    rep #$20
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.b dpTileY
    jsr.w ReadTerrainCell
    sta.w wCellDiagnostic
    lda.b #$7E
    sta.w $C83C
    lda.b #$7E
    sta.w $C842
    lda.b #$7E
    sta.w $C845
    lda.b #$7E
    sta.w $C848
    lda.b #$7E
    sta.w $C84B
    lda.b #$7E
    sta.w $C84E
    lda.b #$7E
    sta.w $C851
    lda.b #$7E
    sta.w $C854
    rep #$20
    lda.w #$D0A4
    sta.w $C83A
    lda.w #$D0A2
    sta.w $C840
    lda.w #$C837
    sta.w $C843
    lda.w #$D8FC
    sta.w $C846
    lda.w #$D8FD
    sta.w $C849
    lda.w #$D8FE
    sta.w $C84C
    lda.w #$D8FF
    sta.w $C84F
    lda.w #$D0A7
    sta.w $C852
    sep #$20
    jsl.l WaitForVBlank
    lda.b #$09
    sta.l BGMODE
    rep #$20
    lda.w #$0BFB
    sta.b $8D
    sep #$20
    jsr.w PushOrStartEvent
    jmp.w RemoveFieldAction
InspectFieldCellEnd:
.ENDS
