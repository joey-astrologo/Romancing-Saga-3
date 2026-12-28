; Select the two-axis stepping direction from OBJ attributes.
.BANK 1 SLOT 0
.ORG $264C
.SECTION "DrawEnemyOverlay" FORCE
DrawEnemyOverlay:
    rep #$20
    lda.w wC1EnemyWidth,y
    sta.w $0D7C
    sta.w $0D79
    lda.w wC1EnemyX,y
    sta.w $0D64
    sta.w $0D6E
    lda.w wC1EnemyY,y
    dec a
    sta.w $0D66
    sep #$20
    lda.w wC1EnemyAttrs,y
    sta.w $0D69
    stz.w $0D68
    and.b #$C0
    beq DrawOverlayForward
    cmp.b #$40
    bne DrawEnemyOverlayAt31
    jmp.w DrawOverlayFlipX
DrawEnemyOverlayAt31:
    cmp.b #$80
    bne DrawEnemyOverlayAt38
    jmp.w DrawOverlayFlipY
DrawEnemyOverlayAt38:
    jmp.w DrawOverlayFlipXY
DrawEnemyOverlayEnd:
.ENDS

; Advance left to right in two 16-pixel subrows per block row.
.BANK 1 SLOT 0
.ORG $2687
.SECTION "DrawOverlayForward" FORCE
DrawOverlayForward:
    phy
    ldx.w #$0000
    ldy.w wC1OamOffset
DrawOverlayForwardLoop07:
    phx
    lda.w $0D7C
    sta.w $0D79
    jsr.w ClipOverlaySpriteY
DrawOverlayForwardLoop11:
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0010
    sta.w $0D64
    sep #$20
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0010
    sta.w $0D64
    sep #$20
    inx
    inx
    inx
    inx
    dec.w $0D79
    bne DrawOverlayForwardLoop11
    plx
    inx
    inx
    inx
    inx
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    clc
    adc.w #$0010
    sta.w $0D66
    sep #$20
    lda.w $0D7C
    sta.w $0D79
    jsr.w ClipOverlaySpriteY
DrawOverlayForwardLoop5E:
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0010
    sta.w $0D64
    sep #$20
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0010
    sta.w $0D64
    sep #$20
    inx
    inx
    inx
    inx
    dec.w $0D79
    bne DrawOverlayForwardLoop5E
    dex
    dex
    dex
    dex
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    clc
    adc.w #$0010
    sta.w $0D66
    sep #$20
    dec.w $0D7A
    beq DrawOverlayForwardAtA9
    jmp.w DrawOverlayForwardLoop07
DrawOverlayForwardAtA9:
    sty.w wC1OamOffset
    ply
    rts
DrawOverlayForwardEnd:
.ENDS

; Start at the right edge minus 16 and step left.
.BANK 1 SLOT 0
.ORG $2735
.SECTION "DrawOverlayFlipX" FORCE
DrawOverlayFlipX:
    phy
    lda.w $0D7C
    rep #$20
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0010
    clc
    adc.w $0D6E
    sta.w $0D6E
    sta.w $0D64
    sep #$20
    ldx.w #$0000
    ldy.w wC1OamOffset
DrawOverlayFlipXLoop25:
    phx
    lda.w $0D7C
    sta.w $0D79
    jsr.w ClipOverlaySpriteY
DrawOverlayFlipXLoop2F:
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0010
    sta.w $0D64
    sep #$20
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0010
    sta.w $0D64
    sep #$20
    inx
    inx
    inx
    inx
    dec.w $0D79
    bne DrawOverlayFlipXLoop2F
    plx
    inx
    inx
    inx
    inx
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    clc
    adc.w #$0010
    sta.w $0D66
    sep #$20
    lda.w $0D7C
    sta.w $0D79
    jsr.w ClipOverlaySpriteY
DrawOverlayFlipXLoop7C:
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0010
    sta.w $0D64
    sep #$20
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0010
    sta.w $0D64
    sep #$20
    inx
    inx
    inx
    inx
    dec.w $0D79
    bne DrawOverlayFlipXLoop7C
    dex
    dex
    dex
    dex
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    clc
    adc.w #$0010
    sta.w $0D66
    sep #$20
    dec.w $0D7A
    beq DrawOverlayFlipXAtC7
    jmp.w DrawOverlayFlipXLoop25
DrawOverlayFlipXAtC7:
    sty.w wC1OamOffset
    ply
    rts
DrawOverlayFlipXEnd:
.ENDS

; Start at the lower edge minus 16 and step upward.
.BANK 1 SLOT 0
.ORG $2801
.SECTION "DrawOverlayFlipY" FORCE
DrawOverlayFlipY:
    phy
    lda.w $0D7D
    rep #$20
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0010
    clc
    adc.w $0D66
    sta.w $0D66
    sep #$20
    ldx.w #$0000
    ldy.w wC1OamOffset
DrawOverlayFlipYLoop22:
    phx
    lda.w $0D7C
    sta.w $0D79
    jsr.w ClipOverlaySpriteY
DrawOverlayFlipYLoop2C:
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0010
    sta.w $0D64
    sep #$20
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0010
    sta.w $0D64
    sep #$20
    inx
    inx
    inx
    inx
    dec.w $0D79
    bne DrawOverlayFlipYLoop2C
    plx
    inx
    inx
    inx
    inx
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    sec
    sbc.w #$0010
    sta.w $0D66
    sep #$20
    lda.w $0D7C
    sta.w $0D79
    jsr.w ClipOverlaySpriteY
DrawOverlayFlipYLoop79:
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0010
    sta.w $0D64
    sep #$20
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0010
    sta.w $0D64
    sep #$20
    inx
    inx
    inx
    inx
    dec.w $0D79
    bne DrawOverlayFlipYLoop79
    dex
    dex
    dex
    dex
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    sec
    sbc.w #$0010
    sta.w $0D66
    sep #$20
    dec.w $0D7A
    beq DrawOverlayFlipYAtC4
    jmp.w DrawOverlayFlipYLoop22
DrawOverlayFlipYAtC4:
    sty.w wC1OamOffset
    ply
    rts
DrawOverlayFlipYEnd:
.ENDS

; Start in the lower right and reverse both increments.
.BANK 1 SLOT 0
.ORG $28CA
.SECTION "DrawOverlayFlipXY" FORCE
DrawOverlayFlipXY:
    phy
    lda.w $0D7C
    rep #$20
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0010
    clc
    adc.w $0D6E
    sta.w $0D6E
    sta.w $0D64
    lda.w $0D7D
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0010
    clc
    adc.w $0D66
    sta.w $0D66
    sep #$20
    ldx.w #$0000
    ldy.w wC1OamOffset
DrawOverlayFlipXYLoop3C:
    phx
    lda.w $0D7C
    sta.w $0D79
    jsr.w ClipOverlaySpriteY
DrawOverlayFlipXYLoop46:
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0010
    sta.w $0D64
    sep #$20
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0010
    sta.w $0D64
    sep #$20
    inx
    inx
    inx
    inx
    dec.w $0D79
    bne DrawOverlayFlipXYLoop46
    plx
    inx
    inx
    inx
    inx
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    sec
    sbc.w #$0010
    sta.w $0D66
    sep #$20
    lda.w $0D7C
    sta.w $0D79
    jsr.w ClipOverlaySpriteY
DrawOverlayFlipXYLoop93:
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0010
    sta.w $0D64
    sep #$20
    jsr.w EmitOverlaySprite
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0010
    sta.w $0D64
    sep #$20
    inx
    inx
    inx
    inx
    dec.w $0D79
    bne DrawOverlayFlipXYLoop93
    dex
    dex
    dex
    dex
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    sec
    sbc.w #$0010
    sta.w $0D66
    sep #$20
    dec.w $0D7A
    beq DrawOverlayFlipXYAtDE
    jmp.w DrawOverlayFlipXYLoop3C
DrawOverlayFlipXYAtDE:
    sty.w wC1OamOffset
    ply
    rts
DrawOverlayFlipXYEnd:
.ENDS

; Combine the next map word at X with actor attributes and emit at OAM offset Y.
.BANK 1 SLOT 0
.ORG $29AD
.SECTION "EmitOverlaySprite" FORCE
EmitOverlaySprite:
    rep #$20
    lda.w wC1EnemyOverlay,x
    ora.w $0D68
    sta.w $CC02,y
    sep #$20
    lda.w $0D7F
    sta.w $CC01,y
    jsr.w EmitOverlayHighBit
    lda.w $0D64
    sta.w wC1Sprites,y
    iny
    iny
    iny
    iny
    inx
    inx
    rts
EmitOverlaySpriteEnd:
.ENDS

; Clamp nonvisible signed Y values to E0.
.BANK 1 SLOT 0
.ORG $29D0
.SECTION "ClipOverlaySpriteY" FORCE
ClipOverlaySpriteY:
    lda.w $0D66
    sta.w $0D7F
    lda.w $0D67
    bit.b #$01
    bne ClipOverlaySpriteYAt19
    lda.b #$E0
    cmp.w $0D66
    bcc ClipOverlaySpriteYAt15
    rts
ClipOverlaySpriteYAt15:
    sta.w $0D7F
    rts
ClipOverlaySpriteYAt19:
    lda.b #$E0
    cmp.w $0D66
    bcs ClipOverlaySpriteYAt21
    rts
ClipOverlaySpriteYAt21:
    sta.w $0D7F
    rts
ClipOverlaySpriteYEnd:
.ENDS

; Use the X extension mask only, leaving the size bit clear.
.BANK 1 SLOT 0
.ORG $29F5
.SECTION "EmitOverlayHighBit" FORCE
EmitOverlayHighBit:
    phx
    ldx.w wC1OamBits
    inx
    inx
    stx.w wC1OamBits
    stz.w $0D6C
    lda.w $0D65
    bit.b #$01
    beq EmitOverlayHighBitAt1A
    lda.l $E6BB3E,x
    sta.w $0D6C
EmitOverlayHighBitAt1A:
    rep #$20
    lda.l $E6BA3E,x
    tax
    sep #$20
    lda.w wC1HighOam,x
    ora.w $0D6C
    sta.w wC1HighOam,x
    plx
    rts
EmitOverlayHighBitEnd:
.ENDS

; Expand six-byte packets into sequential 19-byte records and prepare the colors.
.BANK 1 SLOT 0
.ORG $2A23
.SECTION "InitializePartyImages" FORCE
InitializePartyImages:
    jsr.w ClearPartyImages
    jsr.w AssignPartyTileWords
    lda.w wBattlePartySprites
    cmp.b #$00
    bne InitializePartyImagesAt0E
    rts
InitializePartyImagesAt0E:
    sta.w $0D7B
    ldx.w #$0000
    ldy.w #$0000
InitializePartyImagesLoop17:
    rep #$20
    lda.w wC1PartyPacketStatus,x
    sta.w wC1PartyStatus,y
    sep #$20
    jsr.w SetPartyImageRecord
    inx
    inx
    inx
    inx
    inx
    inx
    rep #$20
    tya
    clc
    adc.w #$0013
    tay
    sep #$20
    dec.w $0D7B
    bne InitializePartyImagesLoop17
    jsr.w LoadPartyBasePalettes
    jmp.w UploadPartyTiles
InitializePartyImagesEnd:
.ENDS

; Packet byte 4 selects both palette destination and actor index.
.BANK 1 SLOT 0
.ORG $2A62
.SECTION "AddPartyImages" FORCE
AddPartyImages:
    jsr.w AssignPartyTileWords
    lda.w wBattlePartySprites
    sta.w $0D7B
    ldx.w #$0000
AddPartyImagesLoop0C:
    rep #$20
    lda.w wC1PartyPacketImage,x
    sta.w $0D64
    lda.w wC1PartyPacketStatus,x
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tay
    sep #$20
    jsr.w CopyPartyBasePalette
    lda.w wC1PartyPacketStatus,x
    sta.l WRMPYA
    lda.b #$13
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    tay
    lda.w #$0000
    sta.w wC1PartyStatus,y
    sep #$20
    jsr.w SetPartyImageRecord
    inx
    inx
    inx
    inx
    inx
    inx
    dec.w $0D7B
    bne AddPartyImagesLoop0C
    jmp.w UploadPartyTiles
AddPartyImagesEnd:
.ENDS

; Temporarily use the sixth slot for image 0014, row 12 and column 8.
.BANK 1 SLOT 0
.ORG $2AB7
.SECTION "PrepareGuestImage" FORCE
PrepareGuestImage:
    ldy.w #$005F
    lda.b #$90
    sta.w wC1PartyFlags,y
    rep #$20
    lda.w #$0000
    sta.w wC1PartyStatus,y
    sep #$20
    lda.b #$0C
    sta.w wC1PartyRow,y
    lda.b #$60
    sta.w wC1PartyY,y
    lda.b #$08
    sta.w wC1PartyCol,y
    lda.b #$40
    sta.w wC1PartyX,y
    lda.b #$00
    sta.w wC1PartyFracX,y
    sta.w wC1PartyFracY,y
    sta.w wC1PartyYHigh,y
    lda.b #$FF
    sta.w wC1PartyXHigh,y
    lda.b #$04
    sta.w wC1PartyPose,y
    rep #$20
    lda.w #$0014
    sta.w wC1PartyImage,y
    asl a
    asl a
    tax
    lda.l romFieldActors+$1,x
    and.w #$FFE0
    sta.w wC1PartySource,y
    sep #$20
    lda.l romFieldActors+$1,x
    and.b #$1F
    clc
    adc.b #$DA
    sta.w wC1PartyBank,y
    jsr.w ComposePartyPose
    rep #$20
    lda.w #$0014
    sta.w $0D64
    sep #$20
    ldy.w #$00A0
    jmp.w CopyPartyBasePalette
PrepareGuestImageEnd:
.ENDS

; Reload packet six and its palette after the temporary image.
.BANK 1 SLOT 0
.ORG $2B28
.SECTION "RestoreSixthImage" FORCE
RestoreSixthImage:
    ldy.w #$005F
    ldx.w #$001E
    rep #$20
    lda.w wC1PartyPacketStatus,x
    sta.w wC1PartyStatus,y
    sep #$20
    jsr.w SetPartyImageRecord
    rep #$20
    lda.w wC1PartyPacketImage,x
    sta.w $0D64
    sep #$20
    ldy.w #$00A0
    jmp.w CopyPartyBasePalette
RestoreSixthImageEnd:
.ENDS

; Scale cell positions by eight. Split the F9 packed pointer into DA+bank and offset.
; Use initial pose 4 and positive offscreen X.
.BANK 1 SLOT 0
.ORG $2B4B
.SECTION "SetPartyImageRecord" FORCE
SetPartyImageRecord:
    lda.b #$90
    sta.w wC1PartyFlags,y
    lda.w wC1PartyPacketY,x
    sta.w wC1PartyRow,y
    asl a
    asl a
    asl a
    sta.w wC1PartyY,y
    lda.w wC1PartyPacketX,x
    sta.w wC1PartyCol,y
    asl a
    asl a
    asl a
    sta.w wC1PartyX,y
    lda.b #$00
    sta.w wC1PartyFracX,y
    sta.w wC1PartyFracY,y
    sta.w wC1PartyYHigh,y
    lda.b #$01
    sta.w wC1PartyXHigh,y
    lda.b #$04
    sta.w wC1PartyPose,y
    rep #$20
    phx
    lda.w wC1PartyPacketImage,x
    sta.w wC1PartyImage,y
    asl a
    asl a
    tax
    lda.l romFieldActors+$1,x
    and.w #$FFE0
    sta.w wC1PartySource,y
    sep #$20
    lda.l romFieldActors+$1,x
    and.b #$1F
    clc
    adc.b #$DA
    sta.w wC1PartyBank,y
    plx
    jmp.w ComposePartyPose
SetPartyImageRecordEnd:
.ENDS

; Disable six records and install the default tile source.
.BANK 1 SLOT 0
.ORG $2BA5
.SECTION "ClearPartyImages" FORCE
ClearPartyImages:
    ldx.w #$0000
ClearPartyImagesLoop03:
    stz.w wC1PartyFlags,x
    rep #$20
    lda.l romFieldActors+$1
    and.w #$FFE0
    sta.w wC1PartySource,x
    sep #$20
    lda.b #$DA
    sta.w wC1PartyBank,x
    rep #$20
    txa
    clc
    adc.w #$0013
    tax
    sep #$20
    cpx.w #$0072
    bne ClearPartyImagesLoop03
    rts
ClearPartyImagesEnd:
.ENDS

; Set the six fixed OBJ tile, page and palette combinations.
.BANK 1 SLOT 0
.ORG $2BCE
.SECTION "AssignPartyTileWords" FORCE
AssignPartyTileWords:
    rep #$20
    lda.w #$3180
    sta.w wC1PartyTile
    lda.w #$3384
    sta.w $115C
    lda.w #$3588
    sta.w $116F
    lda.w #$378C
    sta.w $1182
    lda.w #$39C0
    sta.w $1195
    lda.w #$3BC4
    sta.w $11A8
    sep #$20
    rts
AssignPartyTileWordsEnd:
.ENDS

; Write 1000 bytes to VRAM 5800 directly except for the incoming-member path.
.BANK 1 SLOT 0
.ORG $2BF7
.SECTION "UploadPartyTiles" FORCE
UploadPartyTiles:
    lda.w wBattleMessage
    cmp.b #$0B
    beq QueuePartyTiles
    rep #$20
    lda.w #$5800
    sta.l VMADDL
    ldx.w #$0000
UploadPartyTilesLoop13:
    lda.w wC1PartyTiles,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$1000
    bne UploadPartyTilesLoop13
    sep #$20
    rts
UploadPartyTilesEnd:
.ENDS

; Message 0B schedules only the first 0800 bytes.
.BANK 1 SLOT 0
.ORG $2C1B
.SECTION "QueuePartyTiles" FORCE
QueuePartyTiles:
    ldx.w #$6600
    stx.w wC1DmaSource
    ldx.w #$5800
    stx.w wC1DmaVram
    ldx.w #$0800
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    jmp.w TransferBattleFrame
QueuePartyTilesEnd:
.ENDS

; D=1000 for the long tile pointer. Pose index times 32 selects sixteen entries.
; Flag 40 uses rotated composition. Restore D to zero.
.BANK 1 SLOT 0
.ORG $2C35
.SECTION "ComposePartyPose" FORCE
ComposePartyPose:
    phx
    phy
    ldx.w #$1000
    phx
    pld
    lda.w wC1PartyBank,y
    sta.w $1049
    rep #$20
    lda.w wC1PartySource,y
    sta.w wC1Source
    lda.w wC1PartyPose,y
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w wC1PartyTile,y
    and.w #$007F
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D64
    sep #$20
    lda.w wC1PartyFlags,y
    bit.b #$40
    bne ComposePartyPoseAt3D
    jsr.w ComposeUprightPose
    bra ComposePartyPoseAt40
ComposePartyPoseAt3D:
    jsr.w ComposeRotatedPose
ComposePartyPoseAt40:
    ldx.w #$0000
    phx
    pld
    ply
    plx
    rts
ComposePartyPoseEnd:
.ENDS

; Traverse the output by columns, rotating each tile after decoding.
.BANK 1 SLOT 0
.ORG $2C7D
.SECTION "ComposeRotatedPose" FORCE
ComposeRotatedPose:
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0060
    sta.w $0D64
    sep #$20
    lda.b #$04
    sta.w $0D79
ComposeRotatedPoseLoop13:
    lda.b #$04
    sta.w $0D7A
ComposeRotatedPoseLoop18:
    phx
    jsr.w DecodePartyPoseTile
    jsr.w RotatePartyPoseTile
    plx
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0200
    sta.w $0D64
    sep #$20
    inx
    inx
    dec.w $0D7A
    bne ComposeRotatedPoseLoop18
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0820
    sta.w $0D64
    sep #$20
    dec.w $0D79
    bne ComposeRotatedPoseLoop13
    rts
ComposeRotatedPoseEnd:
.ENDS

; Traverse four rows of four tiles with a 0200-byte row stride.
.BANK 1 SLOT 0
.ORG $2CC6
.SECTION "ComposeUprightPose" FORCE
ComposeUprightPose:
    lda.b #$04
    sta.w $0D7A
ComposeUprightPoseLoop05:
    lda.b #$04
    sta.w $0D79
ComposeUprightPoseLoop0A:
    phx
    jsr.w DecodePartyPoseTile
    plx
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0020
    sta.w $0D64
    sep #$20
    inx
    inx
    dec.w $0D79
    bne ComposeUprightPoseLoop0A
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0180
    sta.w $0D64
    sep #$20
    dec.w $0D7A
    bne ComposeUprightPoseLoop05
    rts
ComposeUprightPoseEnd:
.ENDS

; Check mirror bit before blank sentinel FF. Copy sixteen words for a normal tile.
.BANK 1 SLOT 0
.ORG $2CFE
.SECTION "DecodePartyPoseTile" FORCE
DecodePartyPoseTile:
    lda.l $E6B701,x
    and.b #$01
    beq DecodePartyPoseTileAt0B
    jmp.w MirrorPartyPoseTile
DecodePartyPoseTileAt0B:
    lda.l $E6B700,x
    cmp.b #$FF
    bne DecodePartyPoseTileAt16
    jmp.w ClearPartyPoseTile
DecodePartyPoseTileAt16:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tay
    ldx.w $0D64
    lda [c1Source],y
    sta.w wC1PartyTiles,x
    iny
    iny
    lda [c1Source],y
    sta.w $6602,x
    iny
    iny
    lda [c1Source],y
    sta.w $6604,x
    iny
    iny
    lda [c1Source],y
    sta.w $6606,x
    iny
    iny
    lda [c1Source],y
    sta.w $6608,x
    iny
    iny
    lda [c1Source],y
    sta.w $660A,x
    iny
    iny
    lda [c1Source],y
    sta.w $660C,x
    iny
    iny
    lda [c1Source],y
    sta.w $660E,x
    iny
    iny
    lda [c1Source],y
    sta.w $6610,x
    iny
    iny
    lda [c1Source],y
    sta.w $6612,x
    iny
    iny
    lda [c1Source],y
    sta.w $6614,x
    iny
    iny
    lda [c1Source],y
    sta.w $6616,x
    iny
    iny
    lda [c1Source],y
    sta.w $6618,x
    iny
    iny
    lda [c1Source],y
    sta.w $661A,x
    iny
    iny
    lda [c1Source],y
    sta.w $661C,x
    iny
    iny
    lda [c1Source],y
    sta.w $661E,x
    sep #$20
    rts
DecodePartyPoseTileEnd:
.ENDS

; Write zero to all four tile planes.
.BANK 1 SLOT 0
.ORG $2D93
.SECTION "ClearPartyPoseTile" FORCE
ClearPartyPoseTile:
    rep #$20
    ldx.w $0D64
    stz.w wC1PartyTiles,x
    stz.w $6602,x
    stz.w $6604,x
    stz.w $6606,x
    stz.w $6608,x
    stz.w $660A,x
    stz.w $660C,x
    stz.w $660E,x
    stz.w $6610,x
    stz.w $6612,x
    stz.w $6614,x
    stz.w $6616,x
    stz.w $6618,x
    stz.w $661A,x
    stz.w $661C,x
    stz.w $661E,x
    sep #$20
    rts
ClearPartyPoseTileEnd:
.ENDS

; Reverse the bit order of each source byte independently.
.BANK 1 SLOT 0
.ORG $2DCB
.SECTION "MirrorPartyPoseTile" FORCE
MirrorPartyPoseTile:
    lda.l $E6B700,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tay
    sep #$20
    ldx.w $0D64
    lda.b #$20
    sta.w $0D68
MirrorPartyPoseTileLoop19:
    stz.w $0D69
    lda [c1Source],y
    rol a
    ror.w $0D69
    rol a
    ror.w $0D69
    rol a
    ror.w $0D69
    rol a
    ror.w $0D69
    rol a
    ror.w $0D69
    rol a
    ror.w $0D69
    rol a
    ror.w $0D69
    rol a
    ror.w $0D69
    lda.w $0D69
    sta.w wC1PartyTiles,x
    inx
    iny
    dec.w $0D68
    bne MirrorPartyPoseTileLoop19
    rts
MirrorPartyPoseTileEnd:
.ENDS

; Rotate four planes into scratch before writing the tile back.
.BANK 1 SLOT 0
.ORG $2E17
.SECTION "RotatePartyPoseTile" FORCE
RotatePartyPoseTile:
    ldx.w #$0000
    ldy.w $0D64
    phy
    jsr.w RotatePartyPlane
    inx
    iny
    jsr.w RotatePartyPlane
    rep #$20
    tya
    clc
    adc.w #$000F
    tay
    sep #$20
    rep #$20
    txa
    clc
    adc.w #$000F
    tax
    sep #$20
    jsr.w RotatePartyPlane
    inx
    iny
    jsr.w RotatePartyPlane
    ply
    ldx.w #$0000
    rep #$20
RotatePartyPoseTileLoop31:
    lda.w wC1InterleavedTile,x
    sta.w wC1PartyTiles,y
    inx
    inx
    iny
    iny
    cpx.w #$0020
    bne RotatePartyPoseTileLoop31
    sep #$20
    rts
RotatePartyPoseTileEnd:
.ENDS

; Feed eight source rows into eight destination bytes through carry.
.BANK 1 SLOT 0
.ORG $2E5A
.SECTION "RotatePartyPlane" FORCE
RotatePartyPlane:
    phy
    phx
    lda.b #$08
    sta.w $0D69
RotatePartyPlaneLoop07:
    lda.w wC1PartyTiles,y
    asl a
    ror.w wC1InterleavedTile,x
    asl a
    ror.w $0A22,x
    asl a
    ror.w $0A24,x
    asl a
    ror.w $0A26,x
    asl a
    ror.w $0A28,x
    asl a
    ror.w $0A2A,x
    asl a
    ror.w $0A2C,x
    asl a
    ror.w $0A2E,x
    iny
    iny
    dec.w $0D69
    bne RotatePartyPlaneLoop07
    plx
    ply
    rts
RotatePartyPlaneEnd:
.ENDS

; Load absolute position and tile attributes from the actor record at Y.
.BANK 1 SLOT 0
.ORG $2E8E
.SECTION "DrawPartyImage" FORCE
DrawPartyImage:
    phx
    rep #$20
    lda.w wC1PartyX,y
    sta.w $0D64
    lda.w wC1PartyY,y
    sta.w $0D66
    lda.w wC1PartyTile,y
    sta.w $0D68
    sep #$20
    jsr.w EmitPartySprite
    plx
    rts
DrawPartyImageEnd:
.ENDS

; Center on the track position minus (12,16), overriding priority and flip flags.
.BANK 1 SLOT 0
.ORG $2EAA
.SECTION "DrawTrackedPartyImage" FORCE
DrawTrackedPartyImage:
    phy
    tyx
    lda.w wC1TrackActor,y
    jsr.w LocatePartyImage
    ldy.w $0D64
    rep #$20
    lda.w wC1TrackX,x
    sec
    sbc.w #$000C
    sta.w $0D64
    lda.w wC1TrackY,x
    sec
    sbc.w #$0010
    sta.w $0D66
    lda.w wC1PartyTile,y
    and.w #$CFFF
    sta.w $0D68
    sep #$20
    lda.w wC1TrackAttrs,x
    pha
    and.b #$30
    tsb.w $0D69
    pla
    and.b #$40
    eor.w $0D69
    sta.w $0D69
    lda.w wC1TrackFlip,x
    and.b #$80
    eor.w $0D69
    sta.w $0D69
    jsr.w EmitPartySprite
    ply
    rts
DrawTrackedPartyImageEnd:
.ENDS

; The status high byte can substitute tile 1EE with a position adjustment.
; Mirrored normal sprites shift left eight pixels.
.BANK 1 SLOT 0
.ORG $2EF8
.SECTION "EmitPartySprite" FORCE
EmitPartySprite:
    ldx.w wC1OamBits
    lda.l $E6BB41,x
    sta.w $0D6C
    lda.w $1140,y
    bit.b #$10
    beq EmitPartySpriteAt38
    stz.w $0D6C
    lda.b #$EE
    sta.w $0D68
    lda.b #$01
    tsb.w $0D69
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0004
    sta.w $0D64
    lda.w $0D66
    clc
    adc.w #$0010
    sta.w $0D66
    sep #$20
    bra EmitPartySpriteAt4D
EmitPartySpriteAt38:
    lda.w $0D69
    and.b #$40
    beq EmitPartySpriteAt4D
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0008
    sta.w $0D64
    sep #$20
EmitPartySpriteAt4D:
    jsr.w ClipPartySpriteY
    jsr.w EmitPartyHighBits
    ldx.w wC1OamOffset
    rep #$20
    lda.w $0D68
    sta.w $CC02,x
    sep #$20
    lda.w $0D64
    sta.w wC1Sprites,x
    lda.w $0D7F
    sta.w $CC01,x
    inx
    inx
    inx
    inx
    stx.w wC1OamOffset
    rts
EmitPartySpriteEnd:
.ENDS

; Hide clipped sprites at E0.
.BANK 1 SLOT 0
.ORG $2F6C
.SECTION "ClipPartySpriteY" FORCE
ClipPartySpriteY:
    lda.w $0D66
    sta.w $0D7F
    lda.w $0D67
    bit.b #$01
    bne ClipPartySpriteYAt1B
    lda.w $0D66
    cmp.b #$E0
    bcs ClipPartySpriteYAt15
    rts
ClipPartySpriteYAt15:
    lda.b #$E0
    sta.w $0D7F
    rts
ClipPartySpriteYAt1B:
    lda.w $0D66
    cmp.b #$E0
    bcc ClipPartySpriteYAt23
    rts
ClipPartySpriteYAt23:
    lda.b #$E0
    sta.w $0D7F
    rts
ClipPartySpriteYEnd:
.ENDS

; Merge the size and ninth X bit at the next packed OAM position.
.BANK 1 SLOT 0
.ORG $2F95
.SECTION "EmitPartyHighBits" FORCE
EmitPartyHighBits:
    ldx.w wC1OamBits
    inx
    inx
    stx.w wC1OamBits
    lda.w $0D65
    bit.b #$01
    beq EmitPartyHighBitsAt19
    lda.l $E6BB3E,x
    ora.w $0D6C
    sta.w $0D6C
EmitPartyHighBitsAt19:
    rep #$20
    lda.l $E6BA3E,x
    tax
    sep #$20
    lda.w wC1HighOam,x
    ora.w $0D6C
    sta.w wC1HighOam,x
    rts
EmitPartyHighBitsEnd:
.ENDS

; Advance six bytes per packet and 32 per palette.
.BANK 1 SLOT 0
.ORG $2FC1
.SECTION "LoadPartyBasePalettes" FORCE
LoadPartyBasePalettes:
    lda.w wBattlePartySprites
    sta.w $0D6F
    ldx.w #$0000
    ldy.w #$0000
LoadPartyBasePalettesLoop0C:
    rep #$20
    lda.w wC1PartyPacketImage,x
    sta.w $0D64
    sep #$20
    jsr.w CopyPartyBasePalette
    rep #$20
    rep #$20
    txa
    clc
    adc.w #$0006
    tax
    sep #$20
    rep #$20
    tya
    clc
    adc.w #$0020
    tay
    sep #$20
    sep #$20
    dec.w $0D6F
    bne LoadPartyBasePalettesLoop0C
    rts
LoadPartyBasePalettesEnd:
.ENDS

; Resolve the palette selector from F9:A003 by image ID. Copy EC:8000 colors into CB00+Y.
.BANK 1 SLOT 0
.ORG $2FF8
.SECTION "CopyPartyBasePalette" FORCE
CopyPartyBasePalette:
    phx
    phy
    rep #$20
    lda.w $0D64
    asl a
    asl a
    tax
    lda.l romFieldActors+$3,x
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.b #$20
    sta.w $0D65
CopyPartyBasePaletteLoop1E:
    lda.l $EC8000,x
    sta.w wC1BasePalette,y
    inx
    iny
    dec.w $0D65
    bne CopyPartyBasePaletteLoop1E
    ply
    plx
    rts
CopyPartyBasePaletteEnd:
.ENDS
