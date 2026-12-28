; Descend through active slots. Draw the portrait at
; OAM byte four plus 48 times the slot.
.BANK 5 SLOT 0
.ORG $DFF7
.SECTION "DrawMenuParty" FORCE
DrawMenuParty:
    php
    sep #$20
    lda.l wPartyCountLong
    sta.b menuPortraitCount
DrawMenuPartyLoop09:
    lda.b menuPortraitCount
    dec a
    sta.b menuPortraitSlot
    lda.b #$00
    sta.b menuPortraitFlags
    jsr.w DrawPartyPortrait
    dec.b menuPortraitCount
    bne DrawMenuPartyLoop09
    plp
    rts
DrawMenuPartyEnd:
.ENDS

; Three sprites across by four rows. Slide the selected
; member left by up to ten pixels. Apply a frame-dependent
; Y correction to the baseline at 16 plus 32 times slot.
.BANK 5 SLOT 0
.ORG $E012
.SECTION "DrawPartyPortrait" FORCE
DrawPartyPortrait:
    php
    sep #$20
    lda.b menuPortraitSlot
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    sta.b $3C
    rep #$20
    and.w #$00FF
    asl a
    asl a
    clc
    adc.w #$0004
    tax
    sep #$20
    lda.b $38
    asl a
    asl a
    asl a
    clc
    adc.b #$10
    sta.b $3D
    lda.b menuPortraitSlot
    and.b #$FF
    asl a
    asl a
    asl a
    tay
    sep #$20
    lda.b #$1C
    sta.b $42
    lda.w wMenuLayer
    cmp.b #$01
    beq DrawPartyPortraitAt60
    lda.b menuMember
    cmp.b menuPortraitSlot
    bne DrawPartyPortraitAt4F
    lda.w wMenuPoseShift,y
    cmp.b #$0A
    beq DrawPartyPortraitAt58
    inc a
    sta.w wMenuPoseShift,y
    bra DrawPartyPortraitAt58
DrawPartyPortraitAt4F:
    lda.w wMenuPoseShift,y
    beq DrawPartyPortraitAt58
    dec a
    sta.w wMenuPoseShift,y
DrawPartyPortraitAt58:
    lda.b #$1C
    sec
    sbc.w wMenuPoseShift,y
    sta.b $42
DrawPartyPortraitAt60:
    phx
    lda.w wMenuPoseFrame,y
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l MenuPoseY,x
    clc
    adc.b $3D
    sta.b $3D
    plx
    lda.b #$04
    sta.b $40
DrawPartyPortraitLoop7A:
    lda.b $42
    sta.w wMenuOam,x
    clc
    adc.b #$08
    sta.w $2004,x
    clc
    adc.b #$08
    sta.w $2008,x
    lda.b $3D
    sta.w $2001,x
    sta.w $2005,x
    sta.w $2009,x
    lda.b $3C
    sta.w $2002,x
    inc a
    sta.w $2006,x
    inc a
    sta.w $200A,x
    inc a
    sta.b $3C
    lda.b menuPortraitSlot
    asl a
    ora.b #$30
    ora.b menuPortraitFlags
    sta.w $2003,x
    sta.w $2007,x
    sta.w $200B,x
    lda.b $3D
    clc
    adc.b #$08
    sta.b $3D
    rep #$20
    txa
    adc.w #$000C
    tax
    sep #$20
    dec.b $40
    bne DrawPartyPortraitLoop7A
    plp
    rts
DrawPartyPortraitEnd:
.ENDS

; Use caller X and Y, frame and starting tile. Keep the
; same slot stride and draw twelve sprites.
.BANK 5 SLOT 0
.ORG $E0DE
.SECTION "DrawFixedPortrait" FORCE
DrawFixedPortrait:
    php
    rep #$20
    lda.b menuPortraitFrame
    and.w #$00FF
    tax
    sep #$20
    lda.l MenuPoseY,x
    clc
    adc.b menuPortraitY
    sta.b menuPortraitY
    lda.b menuPortraitSlot
    rep #$20
    and.w #$00FF
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    inc a
    asl a
    asl a
    tax
    sep #$20
    lda.b #$04
    sta.b $40
DrawFixedPortraitLoop2D:
    lda.b menuPortraitX
    sta.w wMenuOam,x
    clc
    adc.b #$08
    sta.w $2004,x
    clc
    adc.b #$08
    sta.w $2008,x
    lda.b menuPortraitY
    sta.w $2001,x
    sta.w $2005,x
    sta.w $2009,x
    lda.b menuPortraitTile
    sta.w $2002,x
    inc a
    sta.w $2006,x
    inc a
    sta.w $200A,x
    inc a
    sta.b menuPortraitTile
    lda.b menuPortraitSlot
    asl a
    ora.b #$30
    ora.b menuPortraitFlags
    sta.w $2003,x
    sta.w $2007,x
    sta.w $200B,x
    lda.b menuPortraitY
    clc
    adc.b #$08
    sta.b menuPortraitY
    rep #$20
    txa
    adc.w #$000C
    tax
    sep #$20
    dec.b $40
    bne DrawFixedPortraitLoop2D
    plp
    rts
DrawFixedPortraitEnd:
.ENDS

; Select a row via F9:A003 plus four times the type.
; Append the EC:8000 colors with a two-byte header.
.BANK 5 SLOT 0
.ORG $E15D
.SECTION "QueuePortraitPalette" FORCE
QueuePortraitPalette:
    php
    sep #$20
    ldx.w #$8000
    stx.b $7E
    lda.b #$EC
    sta.b $80
    rep #$20
    lda.b menuPortraitSlot
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l romFieldActors+$3,x
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    tay
    sep #$20
    ldx.b $0E
    lda.b $0A
    sta.w wMenuColors,x
    inx
    lda.b #$10
    sta.w wMenuColors,x
    inx
    lda.b #$10
    sta.b $38
QueuePortraitPaletteLoop36:
    lda [$7E],y
    sta.w wMenuColors,x
    inx
    iny
    lda [$7E],y
    sta.w wMenuColors,x
    inx
    iny
    dec.b $38
    bne QueuePortraitPaletteLoop36
    lda.b #$FF
    sta.w wMenuColors,x
    plp
    rts
QueuePortraitPaletteEnd:
.ENDS

; Directly copy sixteen colors per slot to CGRAM starting
; at 80, including reserved slots.
.BANK 5 SLOT 0
.ORG $E1AC
.SECTION "LoadPortraitPalettes" FORCE
LoadPortraitPalettes:
    php
    rep #$20
    lda.w #$8000
    sta.b $7E
    sep #$20
    lda.b #$EC
    sta.b $80
    lda.b #$80
    sta.l CGADD
    ldx.w #$0000
    stx.b $0A
    lda.b #$06
    sta.b menuPaletteRows
LoadPortraitPalettesLoop1D:
    lda.b $0A
    xba
    lda.b #$00
    rep #$20
    lsr a
    tax
    lda.l $7EF001,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l romFieldActors+$3,x
    and.w #$00FF
    xba
    lsr a
    lsr a
    lsr a
    tay
    sep #$20
    lda.b #$10
    sta.b $38
LoadPortraitPalettesLoop44:
    lda [$7E],y
    sta.l CGDATA
    iny
    lda [$7E],y
    sta.l CGDATA
    iny
    dec.b $38
    bne LoadPortraitPalettesLoop44
    inc.b $0A
    dec.b menuPaletteRows
    bne LoadPortraitPalettesLoop1D
    plp
    rts
LoadPortraitPalettesEnd:
.ENDS

; Input A is the actor type. Skip the lookup by party slot.
.BANK 5 SLOT 0
.ORG $E20A
.SECTION "LoadPortraitByType" FORCE
LoadPortraitByType:
    php
    rep #$20
    bra LoadPortraitBySlotAt0F
LoadPortraitByTypeEnd:
.ENDS

; Classify type. 6C and 9B bypass remapping. Other
; large IDs use alternate frame numbers and lock command five.
.BANK 5 SLOT 0
.ORG $E20F
.SECTION "LoadPortraitBySlot" FORCE
LoadPortraitBySlot:
    php
    rep #$20
    lda.b menuPortraitSlot
    and.w #$00FF
    xba
    lsr a
    tax
    lda.l $7EF001,x
LoadPortraitBySlotAt0F:
    sep #$20
    cmp.b #$1F
    bcc AssemblePortrait
    cmp.b #$6C
    beq AssemblePortrait
    cmp.b #$9B
    beq AssemblePortrait
    cmp.b #$64
    bcc LoadPortraitBySlotAt3A
    pha
    lda.b menuPortraitPose
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l MenuPoseMap,x
    sta.b menuPortraitPose
    lda.b #$01
    sta.w wMenuRowLock
    pla
    bra AssemblePortrait
LoadPortraitBySlotAt3A:
    brl AssembleReflectedPortrait
LoadPortraitBySlotEnd:
.ENDS

; Twelve offsets per pose at E496. FF clears a complete
; tile. Pattern base and bank delta share the F9 word.
.BANK 5 SLOT 0
.ORG $E24C
.SECTION "AssemblePortrait" FORCE
AssemblePortrait:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l romFieldActors+$1,x
    sta.b $40
    and.w #$FFE0
    sta.b menuPortraitPattern
    lda.b $10
    tax
    lda.b menuPortraitPose
    and.w #$00FF
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    sta.b menuPortraitOffset
    lda.w #MenuPoses
    sta.b menuPortraitLayout
    lda.b $0E
    sta.w wMenuTransferA
    lda.w #$0180
    sta.w $2222
    sep #$20
    lda.b $40
    and.b #$1F
    clc
    adc.b #$DA
    sta.b menuPortraitBank
    lda.b #$C5
    sta.b menuPortraitLayoutBank
    lda.b #$0C
    sta.b $3E
AssemblePortraitLoop48:
    ldy.b menuPortraitOffset
    lda [menuPortraitLayout],y
    cmp.b #$FF
    bne AssemblePortraitAt6F
    iny
    sty.b menuPortraitOffset
    lda.b #$08
    sta.b $40
    lda.b #$00
AssemblePortraitLoop59:
    sta.w $2224,x
    inx
    sta.w $2224,x
    inx
    sta.w $2224,x
    inx
    sta.w $2224,x
    inx
    dec.b $40
    bne AssemblePortraitLoop59
    bra AssemblePortraitAt97
AssemblePortraitAt6F:
    xba
    lda.b #$00
    rep #$20
    inc.b menuPortraitOffset
    lsr a
    lsr a
    lsr a
    tay
    lda.w #$0008
    sta.b $40
AssemblePortraitLoop7F:
    lda [menuPortraitPattern],y
    iny
    iny
    sta.w $2224,x
    inx
    inx
    lda [menuPortraitPattern],y
    iny
    iny
    sta.w $2224,x
    inx
    inx
    dec.b $40
    bne AssemblePortraitLoop7F
    sep #$20
AssemblePortraitAt97:
    dec.b $3E
    bne AssemblePortraitLoop48
    plp
    rts
AssemblePortraitEnd:
.ENDS

; Use E5E6. Bit seven requests a bit reversal of each
; plane byte by rotating the word and swapping halves.
.BANK 5 SLOT 0
.ORG $E2E9
.SECTION "AssembleReflectedPortrait" FORCE
AssembleReflectedPortrait:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l romFieldActors+$1,x
    sta.b $40
    and.w #$FFE0
    sta.b menuPortraitPattern
    lda.b $10
    tax
    lda.b menuPortraitPose
    and.w #$00FF
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    sta.b menuPortraitOffset
    lda.w #MirrorPoses
    sta.b menuPortraitLayout
    lda.b $0E
    sta.w wMenuTransferA
    lda.w #$0180
    sta.w $2222
    sep #$20
    lda.b $40
    and.b #$1F
    clc
    adc.b #$DA
    sta.b menuPortraitBank
    lda.b #$C5
    sta.b menuPortraitLayoutBank
    lda.b #$0C
    sta.b $3E
AssembleReflectedPortraitLoop48:
    ldy.b menuPortraitOffset
    lda [menuPortraitLayout],y
    and.b #$80
    sta.b $42
    stz.b $43
    lda [menuPortraitLayout],y
    and.b #$7F
    xba
    lda.b #$00
    rep #$20
    inc.b menuPortraitOffset
    lsr a
    lsr a
    lsr a
    tay
    lda.w #$0010
    sta.b $40
AssembleReflectedPortraitLoop66:
    lda.b $42
    beq AssembleReflectedPortraitAt7F
    lda.w #$0010
    sta.b $38
    stz.b $3A
    lda [menuPortraitPattern],y
AssembleReflectedPortraitLoop73:
    asl a
    ror.b $3A
    dec.b $38
    bne AssembleReflectedPortraitLoop73
    lda.b $3A
    xba
    bra AssembleReflectedPortraitAt81
AssembleReflectedPortraitAt7F:
    lda [menuPortraitPattern],y
AssembleReflectedPortraitAt81:
    iny
    iny
    sta.w $2224,x
    inx
    inx
    dec.b $40
    bne AssembleReflectedPortraitLoop66
    sep #$20
    dec.b $3E
    bne AssembleReflectedPortraitLoop48
    plp
    rts
AssembleReflectedPortraitEnd:
.ENDS

; Concatenate each 0180-byte update in transfer A.
; Submit the combined size at VRAM 6000.
.BANK 5 SLOT 0
.ORG $E37D
.SECTION "QueuePartyPortraits" FORCE
QueuePartyPortraits:
    php
    rep #$20
    stz.b $18
    sep #$20
    lda.l wPartyCountLong
    sta.b $17
    stz.b $16
QueuePartyPortraitsLoop0F:
    lda.b $16
    sta.b menuPortraitSlot
    stz.b menuPortraitPose
    rep #$20
    lda.b $18
    sta.b $10
    jsr.w LoadPortraitBySlot
    lda.b $18
    clc
    adc.w #$0180
    sta.b $18
    sep #$20
    inc.b $16
    dec.b $17
    bne QueuePartyPortraitsLoop0F
    rep #$20
    lda.b $18
    sta.w $2222
    lda.w #$6000
    sta.w wMenuTransferA
    sep #$20
    plp
    rts
QueuePartyPortraitsEnd:
.ENDS

; Advance one slot per frame. Use the layer and menu
; command to select the pose for highlighted members.
.BANK 5 SLOT 0
.ORG $E3BC
.SECTION "StepPortraitAnimation" FORCE
StepPortraitAnimation:
    php
    lda.w wMenuMemberSprites
    sta.b menuPortraitSlot
    asl a
    asl a
    asl a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    inc.w wMenuPoseTick,x
    lda.w wMenuPoseTick,x
    sta.b $38
    and.b #$07
    lsr a
    sta.b menuPortraitPose
    lda.w wMenuLayer
    cmp.b #$3E
    beq StepPortraitAnimationAt55
    cmp.b #$01
    bne StepPortraitAnimationAt2C
    brl StepPortraitAnimationAt9F
StepPortraitAnimationAt2C:
    lda.w wMenuPoseShift,x
    beq StepPortraitAnimationAt9F
    lda.b $38
    and.b #$03
    clc
    adc.b #$04
    sta.b menuPortraitPose
    lda.w wMenuPoseShift,x
    cmp.b #$0A
    bne StepPortraitAnimationAt9F
    lda.w wMenuLayer
    cmp.b #$3D
    bne StepPortraitAnimationAt4E
    lda.b #$12
    sta.b menuPortraitPose
    bra StepPortraitAnimationAt9F
StepPortraitAnimationAt4E:
    lda.w wMenuLayer
    cmp.b #$06
    bne StepPortraitAnimationAt67
StepPortraitAnimationAt55:
    lda.b #$04
    sta.b menuPortraitPose
    lda.b $38
    and.b #$07
    cmp.b #$04
    bcc StepPortraitAnimationAt9F
    lda.b #$12
    sta.b menuPortraitPose
    bra StepPortraitAnimationAt9F
StepPortraitAnimationAt67:
    lda.w wMenuLayer
    cmp.b #$02
    bne StepPortraitAnimationAt9F
    lda.b menuCommand
    bne StepPortraitAnimationAt7B
    lda.b menuPortraitPose
    clc
    adc.b #$04
    sta.b menuPortraitPose
    bra StepPortraitAnimationAt9F
StepPortraitAnimationAt7B:
    dec a
    bne StepPortraitAnimationAt8A
    lda.b $38
    and.b #$07
    lsr a
    clc
    adc.b #$0C
    sta.b menuPortraitPose
    bra StepPortraitAnimationAt9F
StepPortraitAnimationAt8A:
    lda.b $38
    and.b #$07
    cmp.b #$05
    bcc StepPortraitAnimationAt98
    lda.b #$12
    sta.b menuPortraitPose
    bra StepPortraitAnimationAt9F
StepPortraitAnimationAt98:
    and.b #$01
    clc
    adc.b #$10
    sta.b menuPortraitPose
StepPortraitAnimationAt9F:
    lda.b menuPortraitPose
    sta.w wMenuPoseFrame,x
    lda.b menuPortraitSlot
    cmp.w wPartyCount
    bcs StepPortraitAnimationAtAE
    jsr.w QueuePortraitFrame
StepPortraitAnimationAtAE:
    lda.w wMenuMemberSprites
    inc a
    cmp.b #$06
    bne StepPortraitAnimationAtB8
    lda.b #$00
StepPortraitAnimationAtB8:
    sta.w wMenuMemberSprites
    plp
    rts
StepPortraitAnimationEnd:
.ENDS

; Convert the active slot to a VRAM displacement of
; 00C0 words and issue one pose.
.BANK 5 SLOT 0
.ORG $E479
.SECTION "QueuePortraitFrame" FORCE
QueuePortraitFrame:
    php
    lda.b menuPortraitSlot
    rep #$20
    and.w #$00FF
    xba
    lsr a
    tax
    sta.b $38
    lsr a
    clc
    adc.b $38
    adc.w #$6000
    sta.b menuPortraitX
    stz.b $10
    jsr.w LoadPortraitBySlot
    plp
    rts
QueuePortraitFrameEnd:
.ENDS
