; D=0600 DBR=7E. Select active slot from 06, then FE:0600 + ID*48.
; Restore title, flags, maximum LP, two metadata bytes and traits.
; Refill current HP from the saved maximum before growth is applied.
; Slot zero substitutes two chosen traits and reindexes FE:96C1.
.BANK 5 SLOT 0
.ORG $E9FB
.SECTION "RestoreMemberTemplateFields" FORCE
RestoreMemberTemplateFields:
    php
    phx
    phy
    rep #$20
    lda.b rosterSlot
    and.w #$00FF
    xba
    lsr a
    tax
    lda.w wPartyMembers,x
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b rosterTemp
    asl a
    clc
    adc.b rosterTemp
    adc.w #$0600
    sta.b rosterTemplate
    sep #$20
    lda.b #$FE
    sta.b rosterTemplate+2
    ldy.w #$0001
    lda [rosterTemplate],y
    iny
    sta.w wMemberTitle,x
    lda [rosterTemplate],y
    iny
    sta.w wMemberFlags,x
    iny
    iny
    lda [rosterTemplate],y
    iny
    sta.w wMemberMaxLP,x
    rep #$20
    tya
    clc
    adc.w #$000F
    tay
    sep #$20
    lda [rosterTemplate],y
    iny
    sta.w wMemberField32,x
    lda [rosterTemplate],y
    iny
    sta.w wMemberField36,x
    rep #$20
    tya
    clc
    adc.w #$0010
    tay
    sep #$20
    lda [rosterTemplate],y
    iny
    sta.w wMemberTraits,x
    lda [rosterTemplate],y
    iny
    sta.w wMemberTraits+$1,x
    lda [rosterTemplate],y
    iny
    sta.w wMemberTraits+$2,x
    lda [rosterTemplate],y
    iny
    sta.w wMemberTraits+$3,x
    lda [rosterTemplate],y
    iny
    sta.w wMemberTraits+$4,x
    lda [rosterTemplate],y
    iny
    sta.w wMemberTraits+$5,x
    lda [rosterTemplate],y
    sta.w wMemberTraits+$6,x
    rep #$20
    lda.w wMemberMaxHP,x
    sta.w wMemberHP,x
    sep #$20
    lda.b rosterSlot
    bne ReturnTemplateFields
    lda.w wFirstTrait
    sta.w wMemberTraits+$1,x
    lda.w wSecondTrait
    sta.w wMemberTraits+$3,x
    phx
    lda.w wMemberTraits+$2,x
    sta.b rosterTemp
    asl a
    asl a
    asl a
    clc
    adc.b rosterTemp
    adc.w wMemberTraits+$3,x
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l $FE96C1,x
    plx
    sta.w wMemberField36,x
RestoreMemberTemplateFieldsEnd:
.ENDS

; Restore Y, X and status to the unpacker's values.
.BANK 5 SLOT 0
.ORG $EABC
.SECTION "ReturnTemplateFields" FORCE
ReturnTemplateFields:
    ply
    plx
    plp
    rts
ReturnTemplateFieldsEnd:
.ENDS

; Fill all 26 physical records with FF, reset count.
.BANK 5 SLOT 0
.ORG $EAC0
.SECTION "ClearReserveRoster" FORCE
ClearReserveRoster:
    sep #$20
    ldx.w #$0000
    lda.b #$FF
ClearReservePair:
    sta.w wReserveRoster,x
    inx
    sta.w wReserveRoster,x
    inx
    cpx.w #$04E0
    bne ClearReservePair
    stz.w wReserveCount
    rts
ClearReserveRosterEnd:
.ENDS

; Service 02. Search the first 27 minus party size records for
; an FF ID. Store active slot 01 and progress at offset 29 hex.
; Return status one if full.
.BANK 5 SLOT 0
.ORG $EAD8
.SECTION "SaveMemberToReserve" FORCE
SaveMemberToReserve:
    php
    sep #$20
    rep #$10
    ldx.w #$F561
    stx.b rosterPointer
    lda.b #$7E
    sta.b rosterPointer+2
    stz.b rosterStatus
    lda.b rosterLookup
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tax
    sep #$20
    lda.b #$1B
    sec
    sbc.w wPartyCount
    sta.b rosterTemp
FindEmptyReserve:
    lda [rosterPointer]
    cmp.b #$FF
    beq PackDepartingMember
    rep #$20
    lda.b rosterPointer
    clc
    adc.w #$0030
    sta.b rosterPointer
    sep #$20
    dec.b rosterTemp
    bne FindEmptyReserve
    lda.b #$01
    sta.b rosterStatus
    plp
    rts
PackDepartingMember:
    ldy.w #$0000
    jsr.w PackReserveMember
    lda.w wGrowthProgress
    ldy.w #$0029
    sta [rosterPointer],y
    jsr.w RecountReserve
    plp
    rts
SaveMemberToReserveEnd:
.ENDS

; Service 03. Find requested ID 01 within the same bound. Write
; to active slot 02 on success. Return status one if absent.
.BANK 5 SLOT 0
.ORG $EB2B
.SECTION "RestoreMemberFromReserve" FORCE
RestoreMemberFromReserve:
    php
    sep #$20
    rep #$10
    ldx.w #$F561
    stx.b rosterPointer
    lda.b #$7E
    sta.b rosterPointer+2
    stz.b rosterStatus
    lda.b rosterDestination
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tax
    sep #$20
    lda.b #$1B
    sec
    sbc.w wPartyCount
    sta.b rosterTemp
FindReserveID:
    lda [rosterPointer]
    cmp.b rosterLookup
    beq GrowReturningMember
    rep #$20
    lda.b rosterPointer
    clc
    adc.w #$0030
    sta.b rosterPointer
    sep #$20
    dec.b rosterTemp
    bne FindReserveID
    lda.b #$01
    sta.b rosterStatus
    plp
    rts
RestoreMemberFromReserveEnd:
.ENDS

; Restore compact state. If template byte 04 bit 7 is set, add
; 15 * floor(unsigned progress difference / 8) to maximum HP only.
.BANK 5 SLOT 0
.ORG $EB6B
.SECTION "GrowReturningMember" FORCE
GrowReturningMember:
    ldy.w #$0000
    phx
    jsr.w UnpackReserveMember
    plx
    txy
    lda.w wPartyMembers,y
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    sta.b rosterTemp
    asl a
    clc
    adc.b rosterTemp
    tax
    sep #$20
    lda.l MemberTemplates+4,x
    and.b #$80
    beq GrowReturningLevels
    phy
    ldy.w #$0029
    lda [rosterPointer],y
    sta.b rosterTemp
    ply
    lda.w wGrowthProgress
    sec
    sbc.b rosterTemp
    lsr a
    lsr a
    lsr a
    rep #$20
    and.w #$00FF
    sta.b rosterTemp
    asl a
    asl a
    asl a
    asl a
    sec
    sbc.b rosterTemp
    clc
    adc.w wMemberMaxHP,y
    sta.w wMemberMaxHP,y
    sep #$20
GrowReturningMemberEnd:
.ENDS

; Refill LP. Add floor(delta/16) for flagged weapon, school and
; level 30 fields. Skip school selectors whose low five bits are zero.
.BANK 5 SLOT 0
.ORG $EBBA
.SECTION "GrowReturningLevels" FORCE
GrowReturningLevels:
    lda.w wMemberMaxLP,y
    sta.w wMemberLP,y
    phy
    lda.b #$05
    sta.b rosterLength
CheckWeaponGrowth:
    lda.l MemberTemplates+13,x
    and.b #$80
    beq NextWeaponGrowth
    lda.w wWeaponLevels,y
    jsr.w ApplyReserveGrowth
    sta.w wWeaponLevels,y
NextWeaponGrowth:
    inx
    iny
    dec.b rosterLength
    bne CheckWeaponGrowth
    ply
    phy
    lda.b #$02
    sta.b rosterLength
CheckSchoolGrowth:
    lda.l MemberTemplates+13,x
    inx
    bit.b #$80
    beq NextSchoolGrowth
    bit.b #$1F
    beq NextSchoolGrowth
    phy
    and.b #$60
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    rep #$20
    and.w #$00FF
    sta.b rosterTemp
    tya
    clc
    adc.b rosterTemp
    tay
    sep #$20
    lda.w wSchoolLevels,y
    jsr.w ApplyReserveGrowth
    sta.w wSchoolLevels,y
    ply
NextSchoolGrowth:
    iny
    iny
    iny
    iny
    dec.b rosterLength
    bne CheckSchoolGrowth
    ply
    lda.l MemberTemplates+13,x
    and.b #$80
    beq RemoveReserveRecord
    lda.w wMemberLevel30,y
    jsr.w ApplyReserveGrowth
    sta.w wMemberLevel30,y
GrowReturningLevelsEnd:
.ENDS

; Find the last consecutive entry by testing the following ID.
; Fill the hole from that entry and clear only the vacated ID.
; At the last physical slot the look-ahead reads FA41.
.BANK 5 SLOT 0
.ORG $EC29
.SECTION "RemoveReserveRecord" FORCE
RemoveReserveRecord:
    lda.b #$1B
    sec
    sbc.w wPartyCount
    sta.b rosterTemp
    ldx.w #$F561
CheckNextReserve:
    lda.w $0030,x
    cmp.b #$FF
    beq CheckReserveHole
    dec.b rosterTemp
    beq CheckReserveHole
    rep #$20
    txa
    clc
    adc.w #$0030
    tax
    sep #$20
    bra CheckNextReserve
CheckReserveHole:
    cpx.b rosterPointer
    bne FillReserveHole
    lda.b #$FF
    sta [rosterPointer]
    bra RecountAfterRestore
FillReserveHole:
    phx
    lda.b #$30
    sta.b rosterTemp
    ldy.w #$0000
CopyLastReserve:
    lda.w $0000,x
    sta [rosterPointer],y
    inx
    iny
    dec.b rosterTemp
    bne CopyLastReserve
    plx
    lda.b #$FF
    sta.w $0000,x
RecountAfterRestore:
    jsr.w RecountReserve
    plp
    rts
RemoveReserveRecordEnd:
.ENDS

; A = level. Subtract the saved progress byte modulo 256, then
; add the high nibble of the difference. Preserve Y.
.BANK 5 SLOT 0
.ORG $EC73
.SECTION "ApplyReserveGrowth" FORCE
ApplyReserveGrowth:
    sep #$20
    pha
    phy
    ldy.w #$0029
    lda [rosterPointer],y
    sta.b rosterTemp
    ply
    lda.w wGrowthProgress
    sec
    sbc.b rosterTemp
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b rosterTemp
    pla
    clc
    adc.b rosterTemp
    rts
ApplyReserveGrowthEnd:
.ENDS

; Service 04. Scan the whole currently allowed prefix, counting
; every non-FF ID even beyond holes. Return zero in 0600.
.BANK 5 SLOT 0
.ORG $EC90
.SECTION "RecountReserve" FORCE
RecountReserve:
    php
    sep #$20
    rep #$10
    ldx.w #$F561
    stx.b rosterPointer
    lda.b #$7E
    sta.b rosterPointer+2
    stz.b rosterStatus
    stz.b rosterCount
    lda.b #$1B
    sec
    sbc.w wPartyCount
    sta.b rosterTemp
    ldy.w #$0000
CountReserveSlot:
    lda [rosterPointer],y
    cmp.b #$FF
    beq NextReserveSlot
    inc.b rosterCount
NextReserveSlot:
    rep #$20
    tya
    clc
    adc.w #$0030
    tay
    sep #$20
    dec.b rosterTemp
    bne CountReserveSlot
    lda.b rosterCount
    sta.w wReserveCount
    plp
    rts
RecountReserveEnd:
.ENDS

; X = member offset. Copy 3C bytes at member offset 3E to the
; reserve cursor [75],Y. Preserve X, advance Y and consume count.
.BANK 5 SLOT 0
.ORG $EF17
.SECTION "PackMemberRun" FORCE
PackMemberRun:
    phx
    rep #$20
    stz.b rosterField+1
    txa
    clc
    adc.b rosterField
    tax
    sep #$20
PackNextByte:
    lda.w wPartyMembers,x
    inx
    sta [rosterPointer],y
    iny
    dec.b rosterLength
    bne PackNextByte
    plx
    rts
PackMemberRunEnd:
.ENDS

; Reverse direction with the same contract.
.BANK 5 SLOT 0
.ORG $EF30
.SECTION "UnpackMemberRun" FORCE
UnpackMemberRun:
    phx
    rep #$20
    stz.b rosterField+1
    txa
    clc
    adc.b rosterField
    tax
    sep #$20
UnpackNextByte:
    lda [rosterPointer],y
    sta.w wPartyMembers,x
    inx
    iny
    dec.b rosterLength
    bne UnpackNextByte
    plx
    rts
UnpackMemberRunEnd:
.ENDS

; Write ID, type, max HP, current LP, WP and JP pairs. Bit 7 of
; state 07 shares the first weapon byte. The other four levels
; occupy three bytes as little-endian six-bit values.
.BANK 5 SLOT 0
.ORG $EF49
.SECTION "PackReserveMember" FORCE
PackReserveMember:
    lda.w wPartyMembers,x
    sta [rosterPointer],y
    iny
    lda.w wMemberType,x
    sta [rosterPointer],y
    iny
    lda.b #$03
    sta.b rosterLength
    lda.b #$16
    sta.b rosterField
    jsr.w PackMemberRun
    lda.b #$04
    sta.b rosterLength
    lda.b #$1A
    sta.b rosterField
    jsr.w PackMemberRun
    lda.w wMemberState+$3,x
    and.b #$80
    ora.w wWeaponLevels,x
    sta [rosterPointer],y
    iny
    lda.w wWeaponLevels+$1,x
    sta.b rosterTemp
    stz.b rosterCount
    stz.b rosterCarry
    rep #$20
    lda.w wWeaponLevels+$2,x
    and.w #$003F
    xba
    lsr a
    lsr a
    ora.b rosterTemp
    sta.b rosterTemp
    lda.w wWeaponLevels+$3,x
    and.w #$003F
    xba
    lsr a
    lsr a
    lsr a
    lsr a
    ora.b rosterCount
    sta.b rosterCount
    lda.b rosterTemp
    sta [rosterPointer],y
    iny
    iny
    sep #$20
    lda.w wWeaponLevels+$4,x
    asl a
    asl a
    ora.b rosterCarry
    sta [rosterPointer],y
    iny
    phx
    stz.b rosterCount
    lda.b #$04
    sta.b rosterTemp
PackReserveMemberEnd:
.ENDS

; Select first nonzero school of four, defaulting to index three.
; Prefer 2E over 2F if both are set. Copy offsets 30..31 then
; the 24 technique, spell and equipment bytes.
.BANK 5 SLOT 0
.ORG $EFB6
.SECTION "PackReserveSchools" FORCE
PackReserveSchools:
    lda.w wSchoolLevels,x
    bne SaveSchoolSelector
    inx
    inc.b rosterCount
    dec.b rosterTemp
    bne PackReserveSchools
    dec.b rosterCount
SaveSchoolSelector:
    and.b #$3F
    sta.b rosterTemp
    lda.b rosterCount
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    ora.b rosterTemp
    sta [rosterPointer],y
    iny
    plx
    stz.b rosterTemp
    lda.w wOpposedLevels,x
    bne SaveOpposedSelector
    lda.b #$40
    sta.b rosterTemp
    lda.w wOpposedLevels+$1,x
SaveOpposedSelector:
    and.b #$3F
    ora.b rosterTemp
    sta [rosterPointer],y
    iny
    lda.b #$02
    sta.b rosterLength
    lda.b #$30
    sta.b rosterField
    jsr.w PackMemberRun
    lda.b #$18
    sta.b rosterLength
    lda.b #$37
    sta.b rosterField
    jsr.w PackMemberRun
    rts
PackReserveSchoolsEnd:
.ENDS

; Zero the full active record. Expand levels from packed fields.
; Restore the selected school and the first or second opposed level.
.BANK 5 SLOT 0
.ORG $F002
.SECTION "UnpackReserveMember" FORCE
UnpackReserveMember:
    phx
    lda.b #$40
    sta.b rosterTemp
    lda.b #$00
ClearRestoredWord:
    sta.w wPartyMembers,x
    inx
    sta.w wPartyMembers,x
    inx
    dec.b rosterTemp
    bne ClearRestoredWord
    plx
    lda [rosterPointer],y
    iny
    sta.w wPartyMembers,x
    lda [rosterPointer],y
    iny
    sta.w wMemberType,x
    lda.b #$03
    sta.b rosterLength
    lda.b #$16
    sta.b rosterField
    jsr.w UnpackMemberRun
    lda.b #$04
    sta.b rosterLength
    lda.b #$1A
    sta.b rosterField
    jsr.w UnpackMemberRun
    lda [rosterPointer],y
    iny
    pha
    and.b #$80
    sta.w wMemberState+$3,x
    pla
    and.b #$3F
    sta.w wWeaponLevels,x
    lda [rosterPointer],y
    and.b #$3F
    sta.w wWeaponLevels+$1,x
    rep #$20
    lda [rosterPointer],y
    iny
    and.w #$0FC0
    asl a
    asl a
    sep #$20
    xba
    sta.w wWeaponLevels+$2,x
    rep #$20
    lda [rosterPointer],y
    iny
    and.w #$03F0
    lsr a
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wWeaponLevels+$3,x
    lda [rosterPointer],y
    iny
    lsr a
    lsr a
    sta.w wWeaponLevels+$4,x
    phx
    lda [rosterPointer],y
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    rep #$20
    and.w #$0003
    sta.b rosterTemp
    txa
    clc
    adc.b rosterTemp
    tax
    sep #$20
    lda [rosterPointer],y
    iny
    and.b #$3F
    sta.w wSchoolLevels,x
    plx
    lda [rosterPointer],y
    iny
    sta.b rosterTemp
    and.b #$40
    bne UnpackSecondOpposed
    lda.b rosterTemp
    and.b #$3F
    sta.w wOpposedLevels,x
    bra RestoreReserveTail
UnpackReserveMemberEnd:
.ENDS

; Finish restoring the common ranges. Convert X/128 to active
; slot number and recover the fixed template fields.
.BANK 5 SLOT 0
.ORG $F0A9
.SECTION "UnpackSecondOpposed" FORCE
UnpackSecondOpposed:
    lda.b rosterTemp
    and.b #$3F
    sta.w wOpposedLevels+$1,x
RestoreReserveTail:
    lda.b #$02
    sta.b rosterLength
    lda.b #$30
    sta.b rosterField
    jsr.w UnpackMemberRun
    lda.b #$18
    sta.b rosterLength
    lda.b #$37
    sta.b rosterField
    jsr.w UnpackMemberRun
    rep #$20
    txa
    asl a
    xba
    sep #$20
    sta.b rosterSlot
    jsr.w RestoreMemberTemplateFields
    rts
UnpackSecondOpposedEnd:
.ENDS
