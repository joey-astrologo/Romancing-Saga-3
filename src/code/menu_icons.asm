; Hide OAM entries 100..127 at Y=E0.
.BANK 5 SLOT 0
.ORG $E687
.SECTION "HideLateMenuSprites" FORCE
HideLateMenuSprites:
    sep #$20
    phx
    ldx.w #$0190
    lda.b #$E0
HideLateMenuSpritesLoop08:
    sta.w $2001,x
    inx
    inx
    inx
    inx
    cpx.w #$0200
    bne HideLateMenuSpritesLoop08
    plx
    rts
HideLateMenuSpritesEnd:
.ENDS

; First sprite at 24 plus the caller offset.
.BANK 5 SLOT 0
.ORG $E69D
.SECTION "DrawEarlyMenuBar" FORCE
DrawEarlyMenuBar:
    php
    phx
    sep #$20
    lda.b #$18
    clc
    adc.b menuBarOffset
    bra BuildMenuBar
DrawEarlyMenuBarEnd:
.ENDS

; First sprite at 100 plus the caller offset.
.BANK 5 SLOT 0
.ORG $E6A8
.SECTION "DrawLateMenuBar" FORCE
DrawLateMenuBar:
    php
    phx
    sep #$20
    lda.b #$64
    clc
    adc.b menuBarOffset
DrawLateMenuBarEnd:
.ENDS

; Convert cell coordinates to pixels. Draw a left cap,
; the requested number of centers and a right cap as
; two vertically adjacent sprites each.
.BANK 5 SLOT 0
.ORG $E6B1
.SECTION "BuildMenuBar" FORCE
BuildMenuBar:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.b menuBarX
    dec a
    asl a
    asl a
    asl a
    sta.b menuBarX
    sta.w wMenuOam,x
    sta.w $2004,x
    lda.b menuBarY
    asl a
    asl a
    asl a
    sta.b menuBarY
    sta.w $2001,x
    clc
    adc.b #$08
    sta.w $2005,x
    lda.b #$F0
    sta.w $2002,x
    inc a
    sta.w $2006,x
    lda.b #$1C
    sta.w $2003,x
    sta.w $2007,x
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    sep #$20
    lda.b menuBarX
    clc
    adc.b #$08
    sta.b menuBarX
BuildMenuBarLoop4A:
    lda.b menuBarX
    sta.w wMenuOam,x
    sta.w $2004,x
    lda.b menuBarY
    sta.w $2001,x
    clc
    adc.b #$08
    sta.w $2005,x
    lda.b #$F2
    sta.w $2002,x
    inc a
    sta.w $2006,x
    lda.b #$1C
    sta.w $2003,x
    sta.w $2007,x
    rep #$20
    txa
    clc
    adc.w #$0008
    tax
    sep #$20
    lda.b menuBarX
    clc
    adc.b #$08
    sta.b menuBarX
    dec.b menuBarWidth
    bne BuildMenuBarLoop4A
    lda.b menuBarX
    sta.w wMenuOam,x
    sta.w $2004,x
    lda.b menuBarY
    sta.w $2001,x
    clc
    adc.b #$08
    sta.w $2005,x
    lda.b #$F4
    sta.w $2002,x
    inc a
    sta.w $2006,x
    lda.b #$1C
    sta.w $2003,x
    sta.w $2007,x
    plx
    plp
    rts
BuildMenuBarEnd:
.ENDS

; Enter with the masked class already selected.
.BANK 5 SLOT 0
.ORG $E75B
.SECTION "LookupClassIcon" FORCE
LookupClassIcon:
    php
    phx
    phy
    sep #$20
    bra DrawEquipmentIconAt1D
LookupClassIconEnd:
.ENDS

; Use a four-byte weapon or nine-byte armor record.
; Scan 32 or eight FE pairs. A missing ID FF hides the
; sprite at E0. Write the icon in OAM starting at byte 128.
.BANK 5 SLOT 0
.ORG $E762
.SECTION "DrawEquipmentIcon" FORCE
DrawEquipmentIcon:
    php
    phx
    phy
    sep #$20
    lda.b menuIconID
    cmp.b #$60
    bcs DrawEquipmentIconAt3E
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    sep #$20
    lda.l $FE0000,x
    and.b #$F8
    sta.b menuIconID
DrawEquipmentIconAt1D:
    lda.b #$20
    sta.b $0C
    ldx.w #$0000
DrawEquipmentIconLoop24:
    lda.l $FE95CB,x
    cmp.b menuIconID
    beq DrawEquipmentIconAt36
    inx
    inx
    dec.b $0C
    bne DrawEquipmentIconLoop24
    stz.b menuIconID
    bra DrawEquipmentIconAt3C
DrawEquipmentIconAt36:
    lda.l $FE95CC,x
    sta.b menuIconID
DrawEquipmentIconAt3C:
    bra DrawEquipmentIconAt88
DrawEquipmentIconAt3E:
    cmp.b #$E0
    bcs DrawEquipmentIconAt7E
    sec
    sbc.b #$60
    rep #$20
    and.w #$00FF
    sta.b $0C
    asl a
    asl a
    asl a
    clc
    adc.b $0C
    tax
    sep #$20
    lda.l romArmor+$5,x
    and.b #$7F
    sta.b menuIconID
    lda.b #$08
    sta.b $0C
    ldx.w #$0000
DrawEquipmentIconLoop64:
    lda.l $FE960B,x
    cmp.b menuIconID
    beq DrawEquipmentIconAt76
    inx
    inx
    dec.b $0C
    bne DrawEquipmentIconLoop64
    stz.b menuIconID
    bra DrawEquipmentIconAt7C
DrawEquipmentIconAt76:
    lda.l $FE960C,x
    sta.b menuIconID
DrawEquipmentIconAt7C:
    bra DrawEquipmentIconAt88
DrawEquipmentIconAt7E:
    stz.b menuIconID
    cmp.b #$FF
    bne DrawEquipmentIconAt88
    lda.b #$E0
    sta.b menuIconY
DrawEquipmentIconAt88:
    rep #$20
    lda.b menuIconIndex
    and.w #$00FF
    asl a
    asl a
    tay
    lda.b menuIconX
    dec a
    sta.w $2128,y
    lda.b menuIconID
    clc
    adc.w #$000C
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.l MenuIcons,x
    sta.w $212A,y
    lda.l MenuIcons+1,x
    asl a
    ora.b #$20
    sta.w $212B,y
    ply
    plx
    plp
    rts
DrawEquipmentIconEnd:
.ENDS

; Apply seven adjustments to all occupied slots.
; Leave both HP fields alone using mode zero.
.BANK 5 SLOT 0
.ORG $E89B
.SECTION "RefreshPartyTraits" FORCE
RefreshPartyTraits:
    php
    sep #$20
    lda.l wPartyCountLong
    sta.b $4C
    stz.b menuTraitSlot
RefreshPartyTraitsLoop0B:
    stz.b menuTraitMode
    jsr.w ApplyMemberTraits
    inc.b menuTraitSlot
    dec.b $4C
    bne RefreshPartyTraitsLoop0B
    plp
    rts
RefreshPartyTraitsEnd:
.ENDS

; Take seven base bytes from FE:0606 at stride 48.
; Use two sign-magnitude adjustment vectors. Slot zero
; uses the selected star and weapon. If 08 is nonzero,
; also recalculate both HP words using component eight.
.BANK 5 SLOT 0
.ORG $E8B3
.SECTION "ApplyMemberTraits" FORCE
ApplyMemberTraits:
    php
    phx
    phy
    rep #$20
    lda.b menuTraitSlot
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
    sta.b menuTraitOffset
    asl a
    clc
    adc.b menuTraitOffset
    adc.w #$0606
    sta.b menuTraitTemplate
    sep #$20
    lda.b #$FE
    sta.b $80
    ldy.w #$0000
    lda.w $F051,x
    sta.b menuTraitType
    lda.b menuTraitSlot
    bne ApplyMemberTraitsAt39
    lda.w wFirstTrait
    sta.b menuTraitType
ApplyMemberTraitsAt39:
    lda.w $F053,x
    sta.b menuTraitSchool
    lda.b menuTraitSlot
    bne ApplyMemberTraitsAt47
    lda.w wSecondTrait
    sta.b menuTraitSchool
ApplyMemberTraitsAt47:
    lda.b menuTraitType
    asl a
    asl a
    asl a
    rep #$20
    and.w #$00FF
    clc
    adc.w #$9649
    sta.b menuTraitStar
    sep #$20
    lda.b #$FE
    sta.b $83
    lda.b menuTraitSchool
    asl a
    asl a
    asl a
    rep #$20
    and.w #$00FF
    clc
    adc.w #$9679
    sta.b menuTraitWeapon
    sep #$20
    lda.b #$FE
    sta.b $86
    phx
    ldy.w #$0000
    lda.b #$07
    sta.b menuTraitCount
ApplyMemberTraitsLoop7B:
    lda [menuTraitTemplate],y
    sta.b menuTraitSchool
    lda [menuTraitStar],y
    pha
    and.b #$7F
    sta.b menuTraitSign
    pla
    and.b #$80
    bne ApplyMemberTraitsAt94
    lda.b menuTraitSchool
    clc
    adc.b menuTraitSign
    sta.b menuTraitSchool
    bra ApplyMemberTraitsAt9B
ApplyMemberTraitsAt94:
    lda.b menuTraitSchool
    sec
    sbc.b menuTraitSign
    sta.b menuTraitSchool
ApplyMemberTraitsAt9B:
    lda [menuTraitWeapon],y
    pha
    and.b #$7F
    sta.b menuTraitSign
    pla
    and.b #$80
    bne ApplyMemberTraitsAtB0
    lda.b menuTraitSchool
    clc
    adc.b menuTraitSign
    sta.b menuTraitSchool
    bra ApplyMemberTraitsAtB7
ApplyMemberTraitsAtB0:
    lda.b menuTraitSchool
    sec
    sbc.b menuTraitSign
    sta.b menuTraitSchool
ApplyMemberTraitsAtB7:
    sta.w wMemberStats,x
    inx
    iny
    dec.b menuTraitCount
    bne ApplyMemberTraitsLoop7B
    plx
    lda.b menuTraitMode
    beq ApplyMemberTraitsAt144
    rep #$20
    ldy.w #$0000
    lda.b menuTraitTemplate
    sec
    sbc.w #$0003
    sta.b menuTraitTemplate
    lda [menuTraitTemplate],y
    and.w #$7FFF
    sta.w wMemberMaxHP,x
    sta.w wMemberHP,x
    sta.b menuTraitSchool
    sep #$20
    ldy.w #$0007
    lda [menuTraitStar],y
    sta.b menuTraitSign
    and.b #$80
    bne ApplyMemberTraitsAtFC
    lda.b menuTraitSign
    rep #$20
    and.w #$007F
    clc
    adc.b menuTraitSchool
    sta.b menuTraitSchool
    sep #$20
    bra ApplyMemberTraitsAt10E
ApplyMemberTraitsAtFC:
    lda.b menuTraitSign
    rep #$20
    and.w #$007F
    sta.b menuTraitSign
    lda.b menuTraitSchool
    sec
    sbc.b menuTraitSign
    sta.b menuTraitSchool
    sep #$20
ApplyMemberTraitsAt10E:
    lda [menuTraitWeapon],y
    sta.b menuTraitSign
    and.b #$80
    bne ApplyMemberTraitsAt126
    lda.b menuTraitSign
    rep #$20
    and.w #$007F
    clc
    adc.b menuTraitSchool
    sta.b menuTraitSchool
    sep #$20
    bra ApplyMemberTraitsAt138
ApplyMemberTraitsAt126:
    lda.b menuTraitSign
    rep #$20
    and.w #$007F
    sta.b menuTraitSign
    lda.b menuTraitSchool
    sec
    sbc.b menuTraitSign
    sta.b menuTraitSchool
    sep #$20
ApplyMemberTraitsAt138:
    rep #$20
    lda.b menuTraitSchool
    sta.w wMemberMaxHP,x
    sta.w wMemberHP,x
    sep #$20
ApplyMemberTraitsAt144:
    ply
    plx
    plp
    rts
ApplyMemberTraitsEnd:
.ENDS
