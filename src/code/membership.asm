; Action 68. Retire the queue word before resetting persistent data.
.BANK 0 SLOT 0
.ORG $D494
.SECTION "InitializePartyAction" FORCE
InitializePartyAction:
    ply
    jsr.w RemoveActionAtY
    jsr.w InitializeFixedLeader
    rts
InitializePartyActionEnd:
.ENDS

; Action 23. EF00 selects a template. EF01 replaces an existing
; slot or appends at count if space remains. No reserve lookup.
.BANK 0 SLOT 0
.ORG $D49C
.SECTION "SetMemberAtSlot" FORCE
SetMemberAtSlot:
    lda.w wEventScratch+1
    cmp.w wPartyCount
    bcc ChooseMemberOffset
    lda.w wPartyCount
    cmp.b #$06
    bcs FinishSetMember
    sta.w wEventScratch+1
ChooseMemberOffset:
    lda.w wEventScratch+1
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tax
    sep #$20
    lda.w wEventScratch
    pha
    jsl.l InitializeMember
    pla
    jsr.w MarkActiveMember
    lda.w wEventScratch+1
    cmp.w wPartyCount
    bcc FinishSetMember
    inc a
    cmp.b #$07
    bcs FinishSetMember
    sta.w wPartyCount
FinishSetMember:
    jmp.w RemoveFieldAction
SetMemberAtSlotEnd:
.ENDS

; Action 26. Reject a seventh member and IDs >= 2F. Map IDs
; 21..28 to reserve ID 12. Append at the existing count using
; service 03, which clears 0600 on success.
.BANK 0 SLOT 0
.ORG $D4DA
.SECTION "RecruitMember" FORCE
RecruitMember:
    lda.w wPartyCount
    cmp.b #$06
    bcs FinishRecruit
    lda.w wEventScratch
    cmp.b #$2F
    bcs FinishRecruit
    lda.w wPartyCount
    sta.l wRosterDestination
    sta.b $93
    lda.w wEventScratch
    cmp.b #$21
    bcc RequestReserveRead
    cmp.b #$29
    bcs RequestReserveRead
    lda.b #$12
RequestReserveRead:
    sta.l wRosterLookup
    lda.b #$03
    sta.l wRosterService
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.l wRosterService
    beq RecruitFromReserve
RecruitMemberEnd:
.ENDS

; Reserve miss. Use the original ID, initialize from FE:0600,
; mark membership and set a bit in the known-member array.
.BANK 0 SLOT 0
.ORG $D51F
.SECTION "RecruitNewMember" FORCE
RecruitNewMember:
    lda.w wPartyCount
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tax
    sep #$20
    lda.w wEventScratch
    pha
    jsl.l InitializeMember
    pla
    pha
    jsr.w MarkActiveMember
    pla
    jsr.w RecordMemberSeen
    inc.w wPartyCount
FinishRecruit:
    jmp.w RemoveFieldAction
RecruitNewMemberEnd:
.ENDS

; Recount reserve via service 04. Restore the exact variant ID
; for 21..28 before marking membership and increasing party size.
.BANK 0 SLOT 0
.ORG $D543
.SECTION "RecruitFromReserve" FORCE
RecruitFromReserve:
    lda.b #$04
    sta.l wRosterService
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.w wEventScratch
    cmp.b #$21
    bcc CountRestoredMember
    cmp.b #$29
    bcs CountRestoredMember
    lda.b $93
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tax
    sep #$20
    lda.w wEventScratch
    sta.w wPartyMembers,x
CountRestoredMember:
    lda.w wEventScratch
    jsr.w MarkActiveMember
    inc.w wPartyCount
    jmp.w RemoveFieldAction
RecruitFromReserveEnd:
.ENDS

; A = party slot. Replace variant IDs 21..28 in place before
; serialization. This happens even if service 02 later fails.
.BANK 0 SLOT 0
.ORG $D583
.SECTION "NormalizeReserveID" FORCE
NormalizeReserveID:
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tax
    sep #$20
    lda.w wPartyMembers,x
    cmp.b #$21
    bcc EndReserveNormalization
    cmp.b #$29
    bcs EndReserveNormalization
    lda.b #$12
    sta.w wPartyMembers,x
EndReserveNormalization:
    rts
NormalizeReserveIDEnd:
.ENDS

; Action 27. Require at least two party members. Protect slot
; zero and reject absent IDs. Only compact if service 02 succeeds.
.BANK 0 SLOT 0
.ORG $D59E
.SECTION "ReserveMemberByID" FORCE
ReserveMemberByID:
    lda.w wPartyCount
    cmp.b #$02
    bcc FinishReserveByID
    lda.w wEventScratch
    sta.b dpRecruitID
    jsr.w FindActiveMember
    bcs FinishReserveByID
    lda.b dpPartySlot
    beq FinishReserveByID
    sta.l wRosterLookup
    jsr.w NormalizeReserveID
    lda.b #$02
    sta.l wRosterService
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.l wRosterService
    bne FinishReserveByID
    lda.b #$04
    sta.l wRosterService
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w CompactParty
    dec.w wPartyCount
    lda.b dpDepartingID
    jsr.w ClearMembershipFlag
FinishReserveByID:
    jmp.w RemoveFieldAction
ReserveMemberByIDEnd:
.ENDS

; Action 28. EF00 is a nonzero slot. The code trusts its upper
; bound. Service 02 packs, service 04 recounts before removal.
.BANK 0 SLOT 0
.ORG $D5FC
.SECTION "ReserveMemberBySlot" FORCE
ReserveMemberBySlot:
    lda.w wPartyCount
    cmp.b #$02
    bcc FinishReserveBySlot
    lda.w wEventScratch
    beq FinishReserveBySlot
    sta.l wRosterLookup
    jsr.w NormalizeReserveID
    lda.b #$02
    sta.l wRosterService
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.l wRosterService
    bne FinishReserveBySlot
    lda.b #$04
    sta.l wRosterService
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.w wEventScratch
    sta.b dpPartySlot
    jsr.w CompactParty
    dec.w wPartyCount
    lda.b dpDepartingID
    jsr.w ClearMembershipFlag
FinishReserveBySlot:
    jmp.w RemoveFieldAction
ReserveMemberBySlotEnd:
.ENDS

; Action 29. Bypass serialization. Lookup can match slot zero.
.BANK 0 SLOT 0
.ORG $D656
.SECTION "DismissMemberByID" FORCE
DismissMemberByID:
    lda.w wPartyCount
    cmp.b #$02
    bcc FinishDismissByID
    lda.w wEventScratch
    sta.b dpRecruitID
    jsr.w FindActiveMember
    bcs FinishDismissByID
    jsr.w CompactParty
    dec.w wPartyCount
    lda.b dpDepartingID
    jsr.w ClearMembershipFlag
FinishDismissByID:
    jmp.w RemoveFieldAction
DismissMemberByIDEnd:
.ENDS

; Action 2A. Caller must supply an active slot in EF00.
; The count check alone protects a one-member party.
.BANK 0 SLOT 0
.ORG $D675
.SECTION "DismissMemberBySlot" FORCE
DismissMemberBySlot:
    lda.w wPartyCount
    cmp.b #$02
    bcc FinishDismissBySlot
    lda.w wEventScratch
    sta.b dpPartySlot
    jsr.w CompactParty
    dec.w wPartyCount
    lda.b dpDepartingID
    jsr.w ClearMembershipFlag
FinishDismissBySlot:
    jmp.w RemoveFieldAction
DismissMemberBySlotEnd:
.ENDS

; Action 2B. Repeatedly move slot one to reserve. Stop at one
; member or on a failed allocation.
.BANK 0 SLOT 0
.ORG $D9F7
.SECTION "ReserveCompanions" FORCE
ReserveCompanions:
    lda.w wPartyCount
    cmp.b #$02
    bcc FinishReserveCompanions
    lda.b #$01
    sta.l wRosterLookup
    jsr.w NormalizeReserveID
    lda.b #$02
    sta.l wRosterService
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.l wRosterService
    bne FinishReserveCompanions
    lda.b #$04
    sta.l wRosterService
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.b #$01
    sta.b dpPartySlot
    jsr.w CompactParty
    dec.w wPartyCount
    lda.b dpDepartingID
    jsr.w ClearMembershipFlag
    bra ReserveCompanions
FinishReserveCompanions:
    jmp.w RemoveFieldAction
ReserveCompanionsEnd:
.ENDS

; Action 62. For each member with zero LP attempt serialization.
; On success mark flag F and retest the same offset after shifting.
.BANK 0 SLOT 0
.ORG $DA4F
.SECTION "ReserveDepletedMembers" FORCE
ReserveDepletedMembers:
    lda.w wPartyCount
    cmp.b #$02
    bcc FinishReserveDepleted
    stz.b dpLoopIndex
    ldx.w #$0000
CheckMemberLP:
    lda.b dpLoopIndex
    cmp.w wPartyCount
    bcs FinishReserveDepleted
    phx
    lda.w wMemberLP,x
    bne NextMemberLP
    lda.b dpLoopIndex
    sta.l wRosterLookup
    jsr.w NormalizeReserveID
    lda.b #$02
    sta.l wRosterService
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.l wRosterService
    bne NextMemberLP
    lda.b #$04
    sta.l wRosterService
    jsl.l CallMenuService
    sep #$20
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    lda.b dpLoopIndex
    sta.b dpPartySlot
    jsr.w CompactParty
    dec.w wPartyCount
    lda.b dpDepartingID
    jsr.w MarkDepletedMember
    plx
    bra CheckMemberLP
NextMemberLP:
    rep #$20
    pla
    clc
    adc.w #$0080
    tax
    sep #$20
    inc.b dpLoopIndex
    lda.b dpLoopIndex
    cmp.w wPartyCount
    bcc CheckMemberLP
FinishReserveDepleted:
    jmp.w RemoveFieldAction
ReserveDepletedMembersEnd:
.ENDS

; Last physical slot needs no shifting. Save its ID before clear.
.BANK 0 SLOT 0
.ORG $DACD
.SECTION "RememberLastMember" FORCE
RememberLastMember:
    lda.w wLastMember
    sta.b dpDepartingID
    bra ClearLastPartySlot
RememberLastMemberEnd:
.ENDS

; Preserve X. Input 8E = slot, output 8F = removed ID. Move
; every later physical record down by 80 hex even when inactive.
; Clear the last record. Caller adjusts the count and flags.
.BANK 0 SLOT 0
.ORG $DAD4
.SECTION "CompactParty" FORCE
CompactParty:
    phx
    lda.b dpPartySlot
    cmp.b #$05
    beq RememberLastMember
    bcs ReturnPartyX
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tax
    sep #$20
    lda.w wPartyMembers,x
    sta.b dpDepartingID
    lda.b #$05
    sec
    sbc.b dpPartySlot
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
ShiftMemberWord:
    pha
    lda.w wPartyMembers+$80,x
    sta.w wPartyMembers,x
    inx
    inx
    pla
    dec a
    bne ShiftMemberWord
    sep #$20
ClearLastPartySlot:
    ldx.w #$0000
    lda.b #$00
ClearMemberByte:
    sta.w wLastMember,x
    inx
    cpx.w #$0080
    bne ClearMemberByte
ReturnPartyX:
    plx
    rts
CompactPartyEnd:
.ENDS

; 8D = ID. Return slot in 8E and record offset in X on carry
; clear. Request 12 also matches 21..28. Assumes count > 0.
.BANK 0 SLOT 0
.ORG $DB18
.SECTION "FindActiveMember" FORCE
FindActiveMember:
    ldx.w #$0000
    stz.b dpPartySlot
CheckActiveID:
    lda.w wPartyMembers,x
    cmp.b dpRecruitID
    beq ReturnActiveID
    lda.b dpRecruitID
    cmp.b #$12
    bne NextActiveID
    lda.w wPartyMembers,x
    cmp.b #$21
    bcc NextActiveID
    cmp.b #$29
    bcc ReturnActiveID
NextActiveID:
    rep #$20
    txa
    clc
    adc.w #$0080
    tax
    sep #$20
    inc.b dpPartySlot
    lda.b dpPartySlot
    cmp.w wPartyCount
    bne CheckActiveID
    sec
    rts
ReturnActiveID:
    clc
    rts
FindActiveMemberEnd:
.ENDS

; Reset F30E..FAC8 from zero and the two default blocks.
; Use FF:6A33 to retain the selected leader's custom fields.
.BANK 0 SLOT 0
.ORG $EDE4
.SECTION "InitializeChosenLeader" FORCE
InitializeChosenLeader:
    ldx.w #$F30E
    lda.b #$00
ClearChosenSaveArea:
    sta.w $0000,x
    inx
    cpx.w #$FAC9
    bne ClearChosenSaveArea
    rep #$20
    ldx.w #$0000
CopyChosenDefaults:
    lda.l $FDEE00,x
    sta.w wStoryDefaults,x
    inx
    inx
    cpx.w #$0280
    bne CopyChosenDefaults
    sep #$20
    ldx.w #$0000
CopyChosenExtra:
    lda.l $EF0000,x
    sta.w $FA49,x
    inx
    cpx.w #$0080
    bne CopyChosenExtra
    lda.b #$0D
    sta.w $F313
    sta.w $F314
    lda.b #$60
    sta.w $F317
    sta.w $F318
    rep #$20
    lda.w #$C1F0
    sta.w $F315
    sep #$20
    lda.w wPartyMembers
    ldx.w #$0000
    pha
    jsl.l InitializeSelectedLeader
    pla
    jsr.w MarkActiveMember
    ldx.w #$0000
ClearChosenReserve:
    lda.b #$FF
    sta.w wReserveRoster,x
    inx
    cpx.w #$04E0
    bne ClearChosenReserve
    stz.w wReserveCount
    rts
InitializeChosenLeaderEnd:
.ENDS

; As above with the EF00 member template and full initialization.
.BANK 0 SLOT 0
.ORG $EE52
.SECTION "InitializeFixedLeader" FORCE
InitializeFixedLeader:
    ldx.w #$F30E
    lda.b #$00
ClearFixedSaveArea:
    sta.w $0000,x
    inx
    cpx.w #$FAC9
    bne ClearFixedSaveArea
    rep #$20
    ldx.w #$0000
CopyFixedDefaults:
    lda.l $FDEE00,x
    sta.w wStoryDefaults,x
    inx
    inx
    cpx.w #$0280
    bne CopyFixedDefaults
    sep #$20
    ldx.w #$0000
CopyFixedExtra:
    lda.l $EF0000,x
    sta.w $FA49,x
    inx
    cpx.w #$0080
    bne CopyFixedExtra
    lda.b #$0D
    sta.w $F313
    sta.w $F314
    lda.b #$60
    sta.w $F317
    sta.w $F318
    rep #$20
    lda.w #$C1F0
    sta.w $F315
    sep #$20
    lda.w wEventScratch
    sta.w wPartyMembers
    ldx.w #$0000
    pha
    jsl.l InitializeMember
    pla
    jsr.w MarkActiveMember
    ldx.w #$0000
ClearFixedReserve:
    lda.b #$FF
    sta.w wReserveRoster,x
    inx
    cpx.w #$04E0
    bne ClearFixedReserve
    stz.w wReserveCount
    rts
InitializeFixedLeaderEnd:
.ENDS

; Zero the story nibble. 20 aliases 09 and 21..28 alias 12.
; IDs from 29 onward have no corresponding flag here.
.BANK 0 SLOT 0
.ORG $EEC3
.SECTION "ClearMembershipFlag" FORCE
ClearMembershipFlag:
    cmp.b #$29
    bcs EndMemberFlag
    cmp.b #$20
    beq ClearAliasNine
    cmp.b #$21
    bcc ClearDirectID
    lda.b #$42
    bra WriteClearFlag
ClearAliasNine:
    lda.b #$39
    bra WriteClearFlag
ClearDirectID:
    clc
    adc.b #$30
WriteClearFlag:
    sta.b dpRecruitID
    lda.b #$00
    jsr.w WriteEventFlag
    rts
ClearMembershipFlagEnd:
.ENDS

; Store F rather than zero when the member is out of LP.
.BANK 0 SLOT 0
.ORG $EEE2
.SECTION "MarkDepletedMember" FORCE
MarkDepletedMember:
    cmp.b #$29
    bcs EndMemberFlag
    cmp.b #$20
    beq DepleteAliasNine
    cmp.b #$21
    bcc DepleteDirectID
    lda.b #$42
    bra WriteDepletedFlag
DepleteAliasNine:
    lda.b #$39
    bra WriteDepletedFlag
DepleteDirectID:
    clc
    adc.b #$30
WriteDepletedFlag:
    sta.b dpRecruitID
    lda.b #$0F
    jsr.w WriteEventFlag
    rts
MarkDepletedMemberEnd:
.ENDS

; Store A hex in the membership nibble. Same alias rule.
.BANK 0 SLOT 0
.ORG $EF01
.SECTION "MarkActiveMember" FORCE
MarkActiveMember:
    cmp.b #$29
    bcs EndMemberFlag
    cmp.b #$20
    beq JoinAliasNine
    cmp.b #$21
    bcc JoinDirectID
    lda.b #$42
    bra WriteActiveFlag
JoinAliasNine:
    lda.b #$39
    bra WriteActiveFlag
JoinDirectID:
    clc
    adc.b #$30
WriteActiveFlag:
    sta.b dpRecruitID
    lda.b #$0A
    jsr.w WriteEventFlag
EndMemberFlag:
    rts
MarkActiveMemberEnd:
.ENDS

; Normalize ID for a packed bit set at F4D2 + (ID >> 3).
.BANK 0 SLOT 0
.ORG $EF20
.SECTION "RecordMemberSeen" FORCE
RecordMemberSeen:
    cmp.b #$29
    bcs EndMemberFlag
    cmp.b #$20
    beq SeenAliasNine
    cmp.b #$21
    bcc BuildSeenBit
    lda.b #$12
    bra BuildSeenBit
SeenAliasNine:
    lda.b #$09
    bra BuildSeenBit
BuildSeenBit:
    phx
    pha
    lda.b #$01
    sta.b dpPartyMask
    pla
    pha
    and.b #$07
    beq SelectSeenByte
ShiftSeenBit:
    asl.b dpPartyMask
    dec a
    bne ShiftSeenBit
SelectSeenByte:
    pla
    rep #$20
    and.w #$00FF
    lsr a
    lsr a
    lsr a
    tax
    sep #$20
    lda.w wKnownMembers,x
    ora.b dpPartyMask
    sta.w wKnownMembers,x
    plx
    rts
RecordMemberSeenEnd:
.ENDS
