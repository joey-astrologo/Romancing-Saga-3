; Clear records, tile pool and staging buffer. Convert six-byte packets
; at X into 36-byte records at Y and upload both tile copies.
.BANK 1 SLOT 0
.ORG $0F5E
.SECTION "InitializeEnemyImages" FORCE
InitializeEnemyImages:
    jsr.w ClearEnemyImageRecords
    jsr.w ClearEnemyBlockLists
    jsr.w ClearEnemyTileBuffer
    lda.w wBattleEnemySprites
    cmp.b #$00
    bne InitializeEnemyImagesAt11
    rts
InitializeEnemyImagesAt11:
    ldx.w #$FFFF
    stx.w wC1ColorKey5
    stx.w wC1ColorKey6
    stx.w wC1ColorKey7
    lda.w wBattleEnemySprites
    sta.w $0D7B
    ldx.w #$0000
    ldy.w #$0000
InitializeEnemyImagesLoop29:
    rep #$20
    lda.w $0F06,x
    sta.w wC1EnemyStatus,y
    sep #$20
    jsr.w SetEnemyImageRecord
    jsr.w AssignEnemyColors
    inx
    inx
    inx
    inx
    inx
    inx
    rep #$20
    tya
    clc
    adc.w #$0024
    tay
    sep #$20
    dec.w $0D7B
    bne InitializeEnemyImagesLoop29
    lda.w wBattleMessage
    dec a
    beq InitializeEnemyImagesAt57
    jsr.w LoadEnemyPalettes
InitializeEnemyImagesAt57:
    jsr.w CopyEnemyOverlayColors
    jmp.w UploadEnemyTiles
InitializeEnemyImagesEnd:
.ENDS

; Use packet byte 4 as an explicit slot instead of allocating sequentially.
.BANK 1 SLOT 0
.ORG $0FBB
.SECTION "AddEnemyImages" FORCE
AddEnemyImages:
    lda.w wBattleEnemySprites
    cmp.b #$00
    bne AddEnemyImagesAt08
    rts
AddEnemyImagesAt08:
    jsr.w ReleaseEnemyColors
    lda.w wBattleEnemySprites
    sta.w $0D7B
    ldx.w #$0000
AddEnemyImagesLoop14:
    lda.w $0F06,x
    sta.l WRMPYA
    lda.b #$24
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    tay
    lda.w #$0000
    sta.w wC1EnemyStatus,y
    sep #$20
    jsr.w SetEnemyImageRecord
    jsr.w AssignEnemyColors
    inx
    inx
    inx
    inx
    inx
    inx
    dec.w $0D7B
    bne AddEnemyImagesLoop14
    lda.w wBattleMessage
    dec a
    beq AddEnemyImagesAt4D
    jsr.w LoadEnemyPalettes
AddEnemyImagesAt4D:
    jsr.w CopyEnemyOverlayColors
    jmp.w QueueEnemyTiles
AddEnemyImagesEnd:
.ENDS

; Halve packet coordinates and scale to 16-pixel positions. Load packed
; dimensions by image ID. Special flags select fixed block layouts or suppress drawing.
.BANK 1 SLOT 0
.ORG $100E
.SECTION "SetEnemyImageRecord" FORCE
SetEnemyImageRecord:
    lda.b #$90
    sta.w wC1EnemyFlags,y
    lda.w $0F04,x
    lsr a
    sta.w wC1EnemyRow,y
    asl a
    asl a
    asl a
    asl a
    sta.w wC1EnemyY,y
    lda.w $0F05,x
    lsr a
    sta.w wC1EnemyCol,y
    asl a
    asl a
    asl a
    asl a
    sta.w wC1EnemyX,y
    lda.b #$FF
    sta.w wC1EnemyYHigh,y
    sta.w wC1EnemyXHigh,y
    lda.b #$00
    sta.w wC1EnemyFracX,y
    sta.w wC1EnemyFracY,y
    lda.b #$30
    sta.w wC1EnemyAttrs,y
    phx
    rep #$20
    lda.w wBattleEnemyList,x
    tax
    sep #$20
    lda.l romEnemyDimensions,x
    pha
    and.b #$0F
    sta.w wC1EnemyWidth,y
    pla
    lsr a
    lsr a
    lsr a
    lsr a
    sta.w wC1EnemyHeight,y
    plx
    lda.b #$00
    sta.w wC1EnemyLayout,y
    lda.w wC1SceneFlags
    bit.b #$10
    bne SetEnemyImageRecordAt95
SetEnemyImageRecordLoop5E:
    bit.b #$20
    bne SetEnemyImageRecordAtA1
SetEnemyImageRecordLoop62:
    lda.w $0F07,x
    and.b #$80
    ora.w wC1EnemyLayout,y
    sta.w wC1EnemyLayout,y
    bit.b #$80
    beq SetEnemyImageRecordAt72
    rts
SetEnemyImageRecordAt72:
    jsr.w AllocateEnemyBlocks
    phx
    rep #$20
    lda.w wBattleEnemyList,x
    asl a
    tax
    lda.l romEnemyCompositionIndex,x
    tax
    sep #$20
    lda.l romEnemyComposition+$3,x
    and.b #$40
    ora.w wC1EnemyLayout,y
    sta.w wC1EnemyLayout,y
    jsr.w ComposeEnemyImage
    plx
    rts
SetEnemyImageRecordAt95:
    cpy.w #$0024
    bne SetEnemyImageRecordLoop5E
    lda.b #$20
    sta.w wC1EnemyLayout,y
    bra SetEnemyImageRecordLoop62
SetEnemyImageRecordAtA1:
    cpy.w #$006C
    bne SetEnemyImageRecordLoop62
    lda.b #$10
    sta.w wC1EnemyLayout,y
    bra SetEnemyImageRecordLoop62
SetEnemyImageRecordEnd:
.ENDS

; Reuse the key for palette 5, 6 or 7. An unmatched key uses the first
; free slot of the first two or overwrites the third.
.BANK 1 SLOT 0
.ORG $10BB
.SECTION "AssignEnemyColors" FORCE
AssignEnemyColors:
    lda.w $0F07,x
    bit.b #$80
    beq AssignEnemyColorsAt08
    rts
AssignEnemyColorsAt08:
    rep #$20
    lda.w #$0005
    sta.w $0D64
    lda.w wBattleEnemyList,x
    cmp.w wC1ColorKey5
    beq AssignEnemyColorsAt4F
    inc.w $0D64
    cmp.w wC1ColorKey6
    beq AssignEnemyColorsAt4F
    inc.w $0D64
    cmp.w wC1ColorKey7
    beq AssignEnemyColorsAt4F
    phx
    pha
    lda.w #$0005
    sta.w $0D64
    lda.w #$FFFF
    ldx.w #$0000
    cmp.w wC1ColorKey5,x
    beq AssignEnemyColorsAt4A
    inc.w $0D64
    inx
    inx
    cmp.w wC1ColorKey5,x
    beq AssignEnemyColorsAt4A
    inc.w $0D64
    inx
    inx
AssignEnemyColorsAt4A:
    pla
    sta.w wC1ColorKey5,x
    plx
AssignEnemyColorsAt4F:
    sep #$20
    lda.w $0D64
    sta.w wC1EnemyPalette,y
    rts
AssignEnemyColorsEnd:
.ENDS

; Visit the three keys before adding more enemies.
.BANK 1 SLOT 0
.ORG $1113
.SECTION "ReleaseEnemyColors" FORCE
ReleaseEnemyColors:
    lda.b #$05
    ldx.w #$0000
    jsr.w CheckEnemyColorUsers
    lda.b #$06
    inx
    inx
    jsr.w CheckEnemyColorUsers
    lda.b #$07
    inx
    inx
ReleaseEnemyColorsEnd:
.ENDS

; A is the palette and X the key offset. Drop the key if no active record refers to it.
.BANK 1 SLOT 0
.ORG $1126
.SECTION "CheckEnemyColorUsers" FORCE
CheckEnemyColorUsers:
    sta.w $0D64
    ldy.w #$0000
CheckEnemyColorUsersLoop06:
    lda.w wC1EnemyFlags,y
    bit.b #$80
    beq CheckEnemyColorUsersAt16
    lda.w $0D64
    cmp.w wC1EnemyPalette,y
    bne CheckEnemyColorUsersAt16
    rts
CheckEnemyColorUsersAt16:
    rep #$20
    tya
    clc
    adc.w #$0024
    tay
    sep #$20
    cpy.w #$00B4
    bne CheckEnemyColorUsersLoop06
    rep #$20
    lda.w #$FFFF
    sta.w wC1ColorKey5,x
    sep #$20
    rts
CheckEnemyColorUsersEnd:
.ENDS

; Set five records inactive, palette 5, row and column FF.
.BANK 1 SLOT 0
.ORG $1156
.SECTION "ClearEnemyImageRecords" FORCE
ClearEnemyImageRecords:
    ldx.w #$0000
ClearEnemyImageRecordsLoop03:
    lda.b #$00
    sta.w wC1EnemyFlags,x
    lda.b #$05
    sta.w wC1EnemyPalette,x
    rep #$20
    lda.w #$FFFF
    sta.w wC1EnemyCol,x
    sep #$20
    rep #$20
    txa
    clc
    adc.w #$0024
    tax
    sep #$20
    cpx.w #$00B4
    bne ClearEnemyImageRecordsLoop03
    rts
ClearEnemyImageRecordsEnd:
.ENDS

; Initialize twenty entries per enemy and twenty shared pool flags to FF.
.BANK 1 SLOT 0
.ORG $117D
.SECTION "ClearEnemyBlockLists" FORCE
ClearEnemyBlockLists:
    lda.b #$FF
    ldx.w #$0000
ClearEnemyBlockListsLoop05:
    sta.w wC1EnemyBlocks,x
    sta.w $10A2,x
    sta.w $10C6,x
    sta.w $10EA,x
    sta.w $110E,x
    sta.w wC1Pool,x
    inx
    cpx.w #$0014
    bne ClearEnemyBlockListsLoop05
    rts
ClearEnemyBlockListsEnd:
.ENDS

; Zero 3800 bytes at 7E:3E00.
.BANK 1 SLOT 0
.ORG $119B
.SECTION "ClearEnemyTileBuffer" FORCE
ClearEnemyTileBuffer:
    rep #$20
    ldx.w #$0000
ClearEnemyTileBufferLoop05:
    stz.w wC1EnemyTiles,x
    inx
    inx
    cpx.w #$3800
    bne ClearEnemyTileBufferLoop05
    sep #$20
    rts
ClearEnemyTileBufferEnd:
.ENDS

; Reserve width times height free blocks in ascending order.
.BANK 1 SLOT 0
.ORG $11AD
.SECTION "AllocateEnemyBlocks" FORCE
AllocateEnemyBlocks:
    lda.w wC1EnemyLayout,y
    bit.b #$20
    bne AssignLargeEnemyBlocks
    bit.b #$10
    bne AssignFixedEnemyBlocks
    lda.w wC1EnemyWidth,y
    sta.l WRMPYA
    lda.w wC1EnemyHeight,y
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    lda.l RDMPYL
    sta.w $0D65
    phx
    phy
    ldx.w #$0000
AllocateEnemyBlocksLoop28:
    lda.w wC1Pool,x
    inx
    cmp.b #$FF
    bne AllocateEnemyBlocksLoop28
    dex
    stz.w wC1Pool,x
    rep #$20
    txa
    sep #$20
    sta.w wC1EnemyBlocks,y
    inx
    iny
    dec.w $0D65
    bne AllocateEnemyBlocksLoop28
    ply
    plx
    rts
AllocateEnemyBlocksEnd:
.ENDS

; Set the special 3 by 3 layout to blocks 10..13 and 15..19 hex.
.BANK 1 SLOT 0
.ORG $11F3
.SECTION "AssignLargeEnemyBlocks" FORCE
AssignLargeEnemyBlocks:
    lda.b #$03
    sta.w wC1EnemyWidth,y
    sta.w wC1EnemyHeight,y
    stz.w $1133
    stz.w $1134
    stz.w $1135
    stz.w $1136
    lda.b #$10
    sta.w wC1EnemyBlocks,y
    inc a
    sta.w $107F,y
    inc a
    sta.w $1080,y
    inc a
    sta.w $1081,y
    lda.b #$15
    sta.w $1082,y
    inc a
    sta.w $1083,y
    inc a
    sta.w $1084,y
    inc a
    sta.w $1085,y
    inc a
    sta.w $1086,y
    rts
AssignLargeEnemyBlocksEnd:
.ENDS

; Reserve the fixed range 0C..13.
.BANK 1 SLOT 0
.ORG $122E
.SECTION "AssignFixedEnemyBlocks" FORCE
AssignFixedEnemyBlocks:
    stz.w $112F
    stz.w $1130
    stz.w $1131
    stz.w $1132
    stz.w $1133
    stz.w $1134
    stz.w $1135
    stz.w $1136
    lda.b #$0C
    sta.w wC1EnemyBlocks,y
    inc a
    sta.w $107F,y
    inc a
    sta.w $1080,y
    inc a
    sta.w $1081,y
    inc a
    sta.w $1082,y
    inc a
    sta.w $1083,y
    inc a
    sta.w $1084,y
    inc a
    sta.w $1085,y
    rts
AssignFixedEnemyBlocksEnd:
.ENDS

; Release up to twenty entries, stopping at FF.
.BANK 1 SLOT 0
.ORG $1268
.SECTION "ReleaseEnemyBlocks" FORCE
ReleaseEnemyBlocks:
    lda.b #$14
    sta.w $0D65
    phx
    phy
ReleaseEnemyBlocksLoop07:
    lda.w wC1EnemyBlocks,y
    cmp.b #$FF
    beq ReleaseEnemyBlocksAt11
    jsr.w ReleaseEnemyBlock
ReleaseEnemyBlocksAt11:
    iny
    dec.w $0D65
    bne ReleaseEnemyBlocksLoop07
    ply
    plx
    rts
ReleaseEnemyBlocksEnd:
.ENDS

; A indexes the shared pool, Y selects the record entry. Mark both free.
.BANK 1 SLOT 0
.ORG $1282
.SECTION "ReleaseEnemyBlock" FORCE
ReleaseEnemyBlock:
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b #$FF
    sta.w wC1EnemyBlocks,y
    sta.w wC1Pool,x
    rts
ReleaseEnemyBlockEnd:
.ENDS

; Write 2800 bytes to each of VRAM 0400 and 4400 unless adding a new enemy.
.BANK 1 SLOT 0
.ORG $1293
.SECTION "UploadEnemyTiles" FORCE
UploadEnemyTiles:
    lda.w wBattleMessage
    cmp.b #$0C
    beq QueueEnemyTiles
    rep #$20
    lda.w #$0400
    sta.l VMADDL
    ldx.w #$0000
UploadEnemyTilesLoop13:
    lda.w wC1EnemyTiles,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$2800
    bne UploadEnemyTilesLoop13
    lda.w #$4400
    sta.l VMADDL
    ldx.w #$0000
UploadEnemyTilesLoop2B:
    lda.w wC1EnemyTiles,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$2800
    bne UploadEnemyTilesLoop2B
    sep #$20
    rts
UploadEnemyTilesEnd:
.ENDS

; Split the 4400 copy into 0E00, 0E00 and 0C00 bytes for the NMI service.
.BANK 1 SLOT 0
.ORG $12CF
.SECTION "QueueEnemyTiles" FORCE
QueueEnemyTiles:
    jsr.w UploadFullEnemyPage
    ldx.w #$3E00
    stx.w wC1DmaSource
    ldx.w #$4400
    stx.w wC1DmaVram
    ldx.w #$0E00
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    jsr.w TransferBattleFrame
    ldx.w #$4C00
    stx.w wC1DmaSource
    ldx.w #$4B00
    stx.w wC1DmaVram
    jsr.w TransferBattleFrame
    ldx.w #$5A00
    stx.w wC1DmaSource
    ldx.w #$5200
    stx.w wC1DmaVram
    ldx.w #$0C00
    stx.w wC1DmaBytes
    jmp.w TransferBattleFrame
QueueEnemyTilesEnd:
.ENDS

; Write 0400 bytes from 7E:3A00 to VRAM 7C00.
.BANK 1 SLOT 0
.ORG $1310
.SECTION "UploadEnemyMap" FORCE
UploadEnemyMap:
    rep #$20
    lda.w #$7C00
    sta.l VMADDL
    ldx.w #$0000
UploadEnemyMapLoop0C:
    lda.w wC1EnemyMap,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0400
    bne UploadEnemyMapLoop0C
    sep #$20
    rts
UploadEnemyMapEnd:
.ENDS

; Layer base tiles, additions and blank cells, then resolve palette overrides.
.BANK 1 SLOT 0
.ORG $132D
.SECTION "ComposeEnemyImage" FORCE
ComposeEnemyImage:
    jsr.w LoadEnemyBaseTiles
    jsr.w LoadEnemyOverlays
    jsr.w ClearEnemyHoles
    jmp.w ResolveEnemyOverlay
ComposeEnemyImageEnd:
.ENDS

; Follow the E6:E580 offset into the image header and locate its base stream.
.BANK 1 SLOT 0
.ORG $1339
.SECTION "LoadEnemyBaseTiles" FORCE
LoadEnemyBaseTiles:
    phx
    lda.l romEnemyComposition,x
    sta.l WRMPYA
    lda.b #$03
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    tax
    lda.l $E6FA01,x
    sta.w wC1Source
    sep #$20
    lda.l $E6FA00,x
    sta.w $1049
    plx
    rep #$20
    lda.l romEnemyComposition+$1,x
    sta.w $0D7E
    sep #$20
    lda.l romEnemyComposition+$3,x
    sta.w $0D6C
    jmp.w ExpandEnemyLayer
LoadEnemyBaseTilesEnd:
.ENDS

; Use E6:FD00 offsets for overlay sources in E7.
.BANK 1 SLOT 0
.ORG $1378
.SECTION "LoadEnemyOverlays" FORCE
LoadEnemyOverlays:
    lda.l romEnemyComposition+$4,x
    cmp.b #$00
    bne LoadEnemyOverlaysAt09
    rts
LoadEnemyOverlaysAt09:
    phx
LoadEnemyOverlaysLoop0A:
    pha
    phx
    lda.l romEnemyComposition+$6,x
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $E6FD00,x
    sta.w wC1Source
    sep #$20
    lda.b #$E7
    sta.w $1049
    plx
    rep #$20
    lda.l romEnemyComposition+$7,x
    sta.w $0D7E
    sep #$20
    stz.w $0D6C
    jsr.w ExpandEnemyLayer
    inx
    inx
    inx
    pla
    dec a
    bne LoadEnemyOverlaysLoop0A
    plx
    rts
LoadEnemyOverlaysEnd:
.ENDS

; Process the image's explicit blank cell pairs.
.BANK 1 SLOT 0
.ORG $13B8
.SECTION "ClearEnemyHoles" FORCE
ClearEnemyHoles:
    lda.l romEnemyComposition+$5,x
    cmp.b #$00
    bne ClearEnemyHolesAt09
    rts
ClearEnemyHolesAt09:
    phx
    sty.w $0D66
    stz.w $0D79
    stz.w $0D7A
    pha
    lda.l romEnemyComposition+$4,x
    sta.l WRMPYA
    lda.b #$03
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    txa
    clc
    adc.l RDMPYL
    tax
    sep #$20
    pla
ClearEnemyHolesLoop31:
    pha
    rep #$20
    lda.l romEnemyComposition+$6,x
    sta.w $0D7E
    sep #$20
    jsr.w BlankEnemyTile
    inx
    inx
    pla
    dec a
    bne ClearEnemyHolesLoop31
    plx
    rts
ClearEnemyHolesEnd:
.ENDS

; Read the layer through D=1000 and the long source at 1047.
.BANK 1 SLOT 0
.ORG $1400
.SECTION "ExpandEnemyLayer" FORCE
ExpandEnemyLayer:
    phx
    phy
    sty.w $0D66
    ldx.w #$1000
    phx
    pld
    ldy.w #$0000
    lda [c1Source],y
    sta.w $0D7C
    iny
    lda [c1Source],y
    sta.w $0D7D
    iny
    stz.w $0D7A
ExpandEnemyLayerLoop1C:
    stz.w $0D79
ExpandEnemyLayerLoop1F:
    jsr.w DecodeEnemyTile
    inc.w $0D79
    lda.w $0D79
    cmp.w $0D7C
    bne ExpandEnemyLayerLoop1F
    inc.w $0D7A
    lda.w $0D7A
    cmp.w $0D7D
    bne ExpandEnemyLayerLoop1C
    ldx.w #$0000
    phx
    pld
    ply
    plx
    rts
ExpandEnemyLayerEnd:
.ENDS

; The word 2000 consumes two bytes without replacing the destination tile.
.BANK 1 SLOT 0
.ORG $1440
.SECTION "DecodeEnemyTile" FORCE
DecodeEnemyTile:
    rep #$20
    lda [c1Source],y
    tax
    sep #$20
    iny
    iny
    cpx.w #$2000
    bne DecodeEnemyTileAt0F
    rts
DecodeEnemyTileAt0F:
    dey
    dey
    jsr.w UnpackEnemyTile
    jsr.w InterleaveEnemyPlanes
    jmp.w StoreEnemyTile
DecodeEnemyTileEnd:
.ENDS

; Expand to 32 bytes of plane data at 0A00.
.BANK 1 SLOT 0
.ORG $145A
.SECTION "UnpackEnemyTile" FORCE
UnpackEnemyTile:
    ldx.w #$0000
UnpackEnemyTileLoop03:
    lda [c1Source],y
    iny
    cmp.b #$00
    bne UnpackEnemyTileAt0D
    jsr.w UnpackEnemyZeros
UnpackEnemyTileAt0D:
    sta.w wC1PlanarBytes,x
    inx
    cpx.w #$0020
    bne UnpackEnemyTileLoop03
    rts
UnpackEnemyTileEnd:
.ENDS

; A zero introduces the run length. Leave the last zero to the calling store.
.BANK 1 SLOT 0
.ORG $1471
.SECTION "UnpackEnemyZeros" FORCE
UnpackEnemyZeros:
    lda [c1Source],y
    iny
    dec a
    bne UnpackEnemyZerosAt07
    rts
UnpackEnemyZerosAt07:
    sta.w $0D65
UnpackEnemyZerosLoop0A:
    stz.w wC1PlanarBytes,x
    inx
    dec.w $0D65
    bne UnpackEnemyZerosLoop0A
    lda.b #$00
    rts
UnpackEnemyZerosEnd:
.ENDS

; Place four eight-row planes at offsets 0, 1, 16 and 17.
.BANK 1 SLOT 0
.ORG $1487
.SECTION "InterleaveEnemyPlanes" FORCE
InterleaveEnemyPlanes:
    lda.w $0D6C
    bit.b #$80
    bne MirrorEnemyPlanes
    phy
    ldx.w #$0000
    ldy.w #$0000
    jsr.w CopyEnemyPlane
    ldy.w #$0001
    jsr.w CopyEnemyPlane
    ldy.w #$0010
    jsr.w CopyEnemyPlane
    ldy.w #$0011
    jsr.w CopyEnemyPlane
    ply
    rts
InterleaveEnemyPlanesEnd:
.ENDS

; Copy eight bytes into alternate output bytes.
.BANK 1 SLOT 0
.ORG $14AC
.SECTION "CopyEnemyPlane" FORCE
CopyEnemyPlane:
    lda.b #$08
    sta.w $0D65
CopyEnemyPlaneLoop05:
    lda.w wC1PlanarBytes,x
    sta.w wC1InterleavedTile,y
    inx
    iny
    iny
    dec.w $0D65
    bne CopyEnemyPlaneLoop05
    rts
CopyEnemyPlaneEnd:
.ENDS

; Mirror all four planes when the layer X flip is set.
.BANK 1 SLOT 0
.ORG $14C0
.SECTION "MirrorEnemyPlanes" FORCE
MirrorEnemyPlanes:
    phy
    ldx.w #$0000
    ldy.w #$0000
    jsr.w MirrorEnemyPlane
    ldy.w #$0001
    jsr.w MirrorEnemyPlane
    ldy.w #$0010
    jsr.w MirrorEnemyPlane
    ldy.w #$0011
    jsr.w MirrorEnemyPlane
    ply
    rts
MirrorEnemyPlanesEnd:
.ENDS

; Reverse the bits of each of eight rows before storing.
.BANK 1 SLOT 0
.ORG $14DE
.SECTION "MirrorEnemyPlane" FORCE
MirrorEnemyPlane:
    lda.b #$08
    sta.w $0D65
MirrorEnemyPlaneLoop05:
    lda.b #$00
    asl.w wC1PlanarBytes,x
    bcc MirrorEnemyPlaneAt0E
    ora.b #$01
MirrorEnemyPlaneAt0E:
    asl.w wC1PlanarBytes,x
    bcc MirrorEnemyPlaneAt15
    ora.b #$02
MirrorEnemyPlaneAt15:
    asl.w wC1PlanarBytes,x
    bcc MirrorEnemyPlaneAt1C
    ora.b #$04
MirrorEnemyPlaneAt1C:
    asl.w wC1PlanarBytes,x
    bcc MirrorEnemyPlaneAt23
    ora.b #$08
MirrorEnemyPlaneAt23:
    asl.w wC1PlanarBytes,x
    bcc MirrorEnemyPlaneAt2A
    ora.b #$10
MirrorEnemyPlaneAt2A:
    asl.w wC1PlanarBytes,x
    bcc MirrorEnemyPlaneAt31
    ora.b #$20
MirrorEnemyPlaneAt31:
    asl.w wC1PlanarBytes,x
    bcc MirrorEnemyPlaneAt38
    ora.b #$40
MirrorEnemyPlaneAt38:
    asl.w wC1PlanarBytes,x
    bcc MirrorEnemyPlaneAt3F
    ora.b #$80
MirrorEnemyPlaneAt3F:
    sta.w wC1InterleavedTile,y
    inx
    iny
    iny
    dec.w $0D65
    bne MirrorEnemyPlaneLoop05
    rts
MirrorEnemyPlaneEnd:
.ENDS

; Choose a forward or mirrored tile address, then store 32 bytes.
.BANK 1 SLOT 0
.ORG $1529
.SECTION "StoreEnemyTile" FORCE
StoreEnemyTile:
    phy
    lda.w $0D6C
    bit.b #$80
    bne StoreEnemyTileAt0D
    jsr.w LocateEnemyTile
    bra StoreEnemyTileAt10
StoreEnemyTileAt0D:
    jsr.w LocateMirroredEnemyTile
StoreEnemyTileAt10:
    rep #$20
    ldy.w #$0000
StoreEnemyTileLoop15:
    lda.w wC1InterleavedTile,y
    sta.w wC1EnemyTiles,x
    inx
    inx
    iny
    iny
    cpy.w #$0020
    bne StoreEnemyTileLoop15
    sep #$20
    ply
    rts
StoreEnemyTileEnd:
.ENDS

; Clear one tile at the forward destination.
.BANK 1 SLOT 0
.ORG $1551
.SECTION "BlankEnemyTile" FORCE
BlankEnemyTile:
    phx
    phy
    jsr.w LocateEnemyTile
    rep #$20
    lda.w #$0000
    ldy.w #$0010
BlankEnemyTileLoop0D:
    sta.w wC1EnemyTiles,x
    inx
    inx
    dey
    bne BlankEnemyTileLoop0D
    sep #$20
    ply
    plx
    rts
BlankEnemyTileEnd:
.ENDS

; Convert cell to block-list position, then add in-block row and column offsets.
.BANK 1 SLOT 0
.ORG $156B
.SECTION "LocateEnemyTile" FORCE
LocateEnemyTile:
    lda.w $0D7F
    clc
    adc.w $0D7A
    lsr a
    lsr a
    sta.l WRMPYA
    ldx.w $0D66
    lda.w wC1EnemyWidth,x
    sta.l WRMPYB
    lda.w $0D7E
    clc
    adc.w $0D79
    lsr a
    lsr a
    rep #$20
    and.w #$00FF
    clc
    adc.l RDMPYL
    clc
    adc.w $0D66
    tax
    sep #$20
    lda.w wC1EnemyBlocks,x
    rep #$20
    pha
    and.w #$001C
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D68
    pla
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w $0D68
    sta.w $0D68
    sep #$20
    lda.w $0D7F
    clc
    adc.w $0D7A
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D6A
    sep #$20
    lda.w $0D7E
    clc
    adc.w $0D79
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w $0D68
    clc
    adc.w $0D6A
    tax
    sep #$20
    rts
LocateEnemyTileEnd:
.ENDS

; Reflect the column before applying the same block and tile arithmetic.
.BANK 1 SLOT 0
.ORG $15FC
.SECTION "LocateMirroredEnemyTile" FORCE
LocateMirroredEnemyTile:
    lda.w $0D7F
    clc
    adc.w $0D7A
    lsr a
    lsr a
    sta.l WRMPYA
    ldx.w $0D66
    lda.w wC1EnemyWidth,x
    sta.l WRMPYB
    lda.w $0D7C
    sec
    sbc.w $0D79
    dec a
    clc
    adc.w $0D7E
    lsr a
    lsr a
    rep #$20
    and.w #$00FF
    clc
    adc.l RDMPYL
    clc
    adc.w $0D66
    tax
    sep #$20
    lda.w wC1EnemyBlocks,x
    rep #$20
    pha
    and.w #$001C
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D68
    pla
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w $0D68
    sta.w $0D68
    sep #$20
    lda.w $0D7F
    clc
    adc.w $0D7A
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D6A
    sep #$20
    lda.w $0D7C
    sec
    sbc.w $0D79
    dec a
    clc
    adc.w $0D7E
    rep #$20
    and.w #$0003
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w $0D68
    clc
    adc.w $0D6A
    tax
    sep #$20
    rts
LocateMirroredEnemyTileEnd:
.ENDS

; Clear all tiles covered by this record.
.BANK 1 SLOT 0
.ORG $1697
.SECTION "EraseEnemyImage" FORCE
EraseEnemyImage:
    phx
    phy
    rep #$20
    stz.w $0D7E
    sep #$20
    lda.w wC1EnemyWidth,y
    asl a
    asl a
    sta.w $0D7C
    lda.w wC1EnemyHeight,y
    asl a
    asl a
    sta.w $0D7D
    sty.w $0D66
    ldx.w #$1000
    phx
    pld
    ldy.w #$0000
    stz.w $0D7A
EraseEnemyImageLoop27:
    stz.w $0D79
EraseEnemyImageLoop2A:
    jsr.w BlankEnemyTile
    inc.w $0D79
    lda.w $0D79
    cmp.w $0D7C
    bne EraseEnemyImageLoop2A
    inc.w $0D7A
    lda.w $0D7A
    cmp.w $0D7D
    bne EraseEnemyImageLoop27
    ldx.w #$0000
    phx
    pld
    ply
    plx
    rts
EraseEnemyImageEnd:
.ENDS

; For layout bit 6 follow the descriptor tail to the per-block palette override.
.BANK 1 SLOT 0
.ORG $16E2
.SECTION "ResolveEnemyOverlay" FORCE
ResolveEnemyOverlay:
    lda.l romEnemyComposition+$3,x
    bit.b #$40
    bne ResolveEnemyOverlayAt09
    rts
ResolveEnemyOverlayAt09:
    phx
    phy
    lda.l romEnemyComposition+$4,x
    sta.l WRMPYA
    lda.b #$03
    sta.l WRMPYB
    lda.l romEnemyComposition+$5,x
    rep #$20
    and.w #$00FF
    asl a
    sta.w $0D64
    txa
    clc
    adc.w $0D64
    clc
    adc.l RDMPYL
    tax
    sep #$20
    lda.l romEnemyComposition+$7,x
    sta.w wC1OverlayPalette
    lda.l romEnemyComposition+$6,x
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $E6FF00,x
    tax
    stz.w $0D64
    ldy.w #$0000
ResolveEnemyOverlayEnd:
.ENDS

; Build the per-cell map words in 7600 from the E6 lookup.
.BANK 1 SLOT 0
.ORG $1732
.SECTION "ExpandEnemyOverlay" FORCE
ExpandEnemyOverlay:
    lda.w $0D64
    asl a
    asl a
    pha
    asl a
    asl a
    and.w #$01C0
    sta.w $0D66
    pla
    and.w #$000C
    ora.w $0D66
    clc
    adc.w #$0A40
    sta.w $0D66
    inc.w $0D64
    lda.l $E6E801,x
    pha
    and.w #$FF00
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    and.w #$0600
    clc
    adc.w $0D66
    sta.w wC1EnemyOverlay,y
    pla
    inc.w $0D66
    inc.w $0D66
    pha
    and.w #$FF00
    lsr a
    lsr a
    lsr a
    and.w #$0600
    clc
    adc.w $0D66
    sta.w $7602,y
    lda.w $0D66
    clc
    adc.w #$001E
    sta.w $0D66
    pla
    pha
    and.w #$FF00
    lsr a
    and.w #$0600
    clc
    adc.w $0D66
    sta.w $7604,y
    pla
    inc.w $0D66
    inc.w $0D66
    and.w #$FF00
    asl a
    and.w #$0600
    clc
    adc.w $0D66
    sta.w $7606,y
    inx
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    cpy.w #$00A0
    beq ExpandEnemyOverlayAt8E
    jmp.w ExpandEnemyOverlay
ExpandEnemyOverlayAt8E:
    sep #$20
    ply
    plx
    rts
ExpandEnemyOverlayEnd:
.ENDS

; Derive palette and priority. Layout bit 6 selects precomputed overlay words.
.BANK 1 SLOT 0
.ORG $17C5
.SECTION "MapEnemyImage" FORCE
MapEnemyImage:
    lda.w wC1EnemyPalette,y
    asl a
    asl a
    ora.b #$20
    sta.w $0D67
    lda.w wC1EnemyLayout,y
    bit.b #$40
    beq MapEnemyBlocks
    jmp.w MapEnemyOverlay
MapEnemyImageEnd:
.ENDS

; Skip hidden records. Each allocation contributes four map words across two rows.
.BANK 1 SLOT 0
.ORG $17D9
.SECTION "MapEnemyBlocks" FORCE
MapEnemyBlocks:
    lda.w wC1EnemyLayout,y
    bit.b #$80
    beq MapEnemyBlocksAt08
    rts
MapEnemyBlocksAt08:
    phx
    phy
    stz.w $0D66
    rep #$20
    lda.w wC1EnemyWidth,y
    sta.w $0D7C
    sta.w $0D79
    lda.w wC1EnemyRow,y
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D64
    lda.w wC1EnemyCol,y
    and.w #$00FF
    asl a
    clc
    adc.w $0D64
    tax
    sep #$20
MapEnemyBlocksLoop35:
    lda.w $0D7C
    sta.w $0D79
    phx
MapEnemyBlocksLoop3C:
    lda.w wC1EnemyBlocks,y
    rep #$20
    asl a
    asl a
    pha
    asl a
    asl a
    and.w #$01C0
    sta.w $0D64
    pla
    and.w #$000C
    ora.w $0D64
    clc
    adc.w #$0040
    ora.w $0D66
    sta.l wC1EnemyMapLong,x
    inc a
    inc a
    sta.l $7E3A02,x
    clc
    adc.w #$001E
    sta.l $7E3A40,x
    inc a
    inc a
    sta.l $7E3A42,x
    sep #$20
    iny
    inx
    inx
    inx
    inx
    dec.w $0D79
    bne MapEnemyBlocksLoop3C
    plx
    rep #$20
    txa
    clc
    adc.w #$0080
    tax
    sep #$20
    dec.w $0D7A
    bne MapEnemyBlocksLoop35
    ply
    plx
    rts
MapEnemyBlocksEnd:
.ENDS

; Apply the alternate map with its per-block attributes and the same stride.
.BANK 1 SLOT 0
.ORG $186A
.SECTION "MapEnemyOverlay" FORCE
MapEnemyOverlay:
    phx
    phy
    lda.b #$34
    sta.w $0D67
    stz.w $0D66
    rep #$20
    lda.w wC1EnemyWidth,y
    sta.w $0D7C
    sta.w $0D79
    lda.w wC1EnemyRow,y
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.w $0D64
    lda.w wC1EnemyCol,y
    and.w #$00FF
    asl a
    clc
    adc.w $0D64
    tax
    sep #$20
    ldy.w #$0000
MapEnemyOverlayLoop35:
    lda.w $0D7C
    sta.w $0D79
    phx
MapEnemyOverlayLoop3C:
    rep #$20
    lda.w wC1EnemyOverlay,y
    pha
    and.w #$01FF
    sta.l wC1EnemyMapLong,x
    pla
    asl a
    and.w #$1C00
    ora.w #$2000
    ora.l wC1EnemyMapLong,x
    sta.l wC1EnemyMapLong,x
    lda.w $7602,y
    pha
    and.w #$01FF
    sta.l $7E3A02,x
    pla
    asl a
    and.w #$1C00
    ora.w #$2000
    ora.l $7E3A02,x
    sta.l $7E3A02,x
    lda.w $7604,y
    pha
    and.w #$01FF
    sta.l $7E3A40,x
    pla
    asl a
    and.w #$1C00
    ora.w #$2000
    ora.l $7E3A40,x
    sta.l $7E3A40,x
    lda.w $7606,y
    pha
    and.w #$01FF
    sta.l $7E3A42,x
    pla
    asl a
    and.w #$1C00
    ora.w #$2000
    ora.l $7E3A42,x
    sta.l $7E3A42,x
    sep #$20
    inx
    inx
    inx
    inx
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    iny
    dec.w $0D79
    beq MapEnemyOverlayAtC0
    jmp.w MapEnemyOverlayLoop3C
MapEnemyOverlayAtC0:
    plx
    rep #$20
    txa
    clc
    adc.w #$0080
    tax
    sep #$20
    dec.w $0D7A
    beq MapEnemyOverlayAtD3
    jmp.w MapEnemyOverlayLoop35
MapEnemyOverlayAtD3:
    ply
    plx
    rts
MapEnemyOverlayEnd:
.ENDS

; Clear the 0400-byte map at 3A00.
.BANK 1 SLOT 0
.ORG $1940
.SECTION "ClearEnemyMap" FORCE
ClearEnemyMap:
    rep #$20
    lda.w #$0000
    ldx.w #$0000
ClearEnemyMapLoop08:
    sta.w wC1EnemyMap,x
    inx
    inx
    cpx.w #$0400
    bne ClearEnemyMapLoop08
    sep #$20
    rts
ClearEnemyMapEnd:
.ENDS

; Skip hidden records and route overlay layouts through the special renderer.
.BANK 1 SLOT 0
.ORG $1955
.SECTION "DrawEnemySprites" FORCE
DrawEnemySprites:
    lda.w wC1EnemyLayout,y
    bit.b #$80
    beq DrawEnemySpritesAt08
    rts
DrawEnemySpritesAt08:
    bit.b #$40
    beq DrawEnemySpritesAt0F
    jmp.w DrawEnemyOverlay
DrawEnemySpritesAt0F:
    phy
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
    lda.w wC1EnemyPalette,y
    asl a
    ora.w wC1EnemyAttrs,y
    sta.w $0D69
    stz.w $0D68
    lda.w wC1EnemyLayout,y
    bit.b #$20
    beq SelectEnemyOrientation
    jmp.w DrawLargeEnemy
DrawEnemySpritesEnd:
.ENDS

; Bits 6 and 7 encode the two axis reflections.
.BANK 1 SLOT 0
.ORG $1999
.SECTION "SelectEnemyOrientation" FORCE
SelectEnemyOrientation:
    lda.w wC1EnemyAttrs,y
    and.b #$C0
    beq DrawEnemyForward
    cmp.b #$40
    beq DrawEnemyFlipX
    cmp.b #$80
    bne SelectEnemyOrientationAt12
    jmp.w DrawEnemyFlipY
SelectEnemyOrientationAt12:
    jmp.w DrawEnemyFlipXY
SelectEnemyOrientationEnd:
.ENDS

; Emit normal rows in allocation order.
.BANK 1 SLOT 0
.ORG $19AE
.SECTION "DrawEnemyForward" FORCE
DrawEnemyForward:
    lda.w $0D7C
    sta.w $0D79
    jsr.w ClipEnemySpriteY
DrawEnemyForwardLoop09:
    jsr.w EmitEnemySprite
    jsr.w EmitEnemyHighBits
    iny
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0020
    sta.w $0D64
    sep #$20
    dec.w $0D79
    bne DrawEnemyForwardLoop09
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    clc
    adc.w #$0020
    sta.w $0D66
    sep #$20
    dec.w $0D7A
    bne DrawEnemyForward
    ply
    rts
DrawEnemyForwardEnd:
.ENDS

; Reverse horizontal placement.
.BANK 1 SLOT 0
.ORG $19EC
.SECTION "DrawEnemyFlipX" FORCE
DrawEnemyFlipX:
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
    adc.w $0D6E
    sta.w $0D6E
    sta.w $0D64
    sep #$20
DrawEnemyFlipXLoop1A:
    lda.w $0D7C
    sta.w $0D79
    jsr.w ClipEnemySpriteY
DrawEnemyFlipXLoop23:
    jsr.w EmitEnemySprite
    jsr.w EmitEnemyHighBits
    iny
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0020
    sta.w $0D64
    sep #$20
    dec.w $0D79
    bne DrawEnemyFlipXLoop23
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    clc
    adc.w #$0020
    sta.w $0D66
    sep #$20
    dec.w $0D7A
    bne DrawEnemyFlipXLoop1A
    ply
    rts
DrawEnemyFlipXEnd:
.ENDS

; Reverse vertical placement.
.BANK 1 SLOT 0
.ORG $1A44
.SECTION "DrawEnemyFlipY" FORCE
DrawEnemyFlipY:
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
    adc.w $0D66
    sta.w $0D66
    sep #$20
DrawEnemyFlipYLoop17:
    lda.w $0D7C
    sta.w $0D79
    jsr.w ClipEnemySpriteY
DrawEnemyFlipYLoop20:
    jsr.w EmitEnemySprite
    jsr.w EmitEnemyHighBits
    iny
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0020
    sta.w $0D64
    sep #$20
    dec.w $0D79
    bne DrawEnemyFlipYLoop20
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    sec
    sbc.w #$0020
    sta.w $0D66
    sep #$20
    dec.w $0D7A
    bne DrawEnemyFlipYLoop17
    ply
    rts
DrawEnemyFlipYEnd:
.ENDS

; Reverse placement along both axes.
.BANK 1 SLOT 0
.ORG $1A99
.SECTION "DrawEnemyFlipXY" FORCE
DrawEnemyFlipXY:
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
    adc.w $0D66
    sta.w $0D66
    sep #$20
DrawEnemyFlipXYLoop2D:
    lda.w $0D7C
    sta.w $0D79
    jsr.w ClipEnemySpriteY
DrawEnemyFlipXYLoop36:
    jsr.w EmitEnemySprite
    jsr.w EmitEnemyHighBits
    iny
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0020
    sta.w $0D64
    sep #$20
    dec.w $0D79
    bne DrawEnemyFlipXYLoop36
    rep #$20
    lda.w $0D6E
    sta.w $0D64
    lda.w $0D66
    sec
    sbc.w #$0020
    sta.w $0D66
    sep #$20
    dec.w $0D7A
    bne DrawEnemyFlipXYLoop2D
    ply
    rts
DrawEnemyFlipXYEnd:
.ENDS

; Use the irregular nine-block arrangement.
.BANK 1 SLOT 0
.ORG $1B04
.SECTION "DrawLargeEnemy" FORCE
DrawLargeEnemy:
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0040
    sta.w $0D64
    lda.w $0D66
    sec
    sbc.w #$0010
    sta.w $0D66
    sep #$20
    lda.b #$C0
    trb.w $0D69
    lda.b #$03
    jsr.w DrawLargeEnemyRow
    lda.b #$03
    jsr.w DrawLargeEnemyRow
    lda.b #$02
    jsr.w DrawLargeEnemyRow
    rep #$20
    lda.w $0D64
    clc
    adc.w #$0018
    sta.w $0D64
    lda.w $0D66
    clc
    adc.w #$0050
    sta.w $0D66
    sep #$20
    lda.b #$01
    jsr.w DrawLargeEnemyRow
    ply
    rts
DrawLargeEnemyEnd:
.ENDS

; Emit one segment of the large layout.
.BANK 1 SLOT 0
.ORG $1B4F
.SECTION "DrawLargeEnemyRow" FORCE
DrawLargeEnemyRow:
    pha
    jsr.w ClipEnemySpriteY
    jsr.w EmitEnemySprite
    jsr.w EmitEnemyHighBits
    iny
    rep #$20
    lda.w $0D66
    clc
    adc.w #$0020
    sta.w $0D66
    sep #$20
    pla
    dec a
    bne DrawLargeEnemyRow
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$0020
    sta.w $0D64
    lda.w $0D66
    sec
    sbc.w #$0050
    sta.w $0D66
    sep #$20
    rts
DrawLargeEnemyRowEnd:
.ENDS

; Convert a block ID to an OBJ tile word and emit four low-table bytes.
.BANK 1 SLOT 0
.ORG $1B85
.SECTION "EmitEnemySprite" FORCE
EmitEnemySprite:
    ldx.w wC1OamOffset
    lda.w wC1EnemyBlocks,y
    rep #$20
    asl a
    asl a
    pha
    and.w #$000C
    sta.w $0D6A
    pla
    asl a
    asl a
    and.w #$01C0
    ora.w $0D6A
    clc
    adc.w #$0040
    ora.w $0D68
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
EmitEnemySpriteEnd:
.ENDS

; Use E0 for a sprite outside the accepted wrapped Y interval.
.BANK 1 SLOT 0
.ORG $1BBF
.SECTION "ClipEnemySpriteY" FORCE
ClipEnemySpriteY:
    lda.w $0D66
    sta.w $0D7F
    lda.w $0D67
    bit.b #$01
    bne ClipEnemySpriteYAt19
    lda.b #$E0
    cmp.w $0D66
    bcc ClipEnemySpriteYAt15
    rts
ClipEnemySpriteYAt15:
    sta.w $0D7F
    rts
ClipEnemySpriteYAt19:
    lda.b #$E0
    cmp.w $0D66
    bcs ClipEnemySpriteYAt21
    rts
ClipEnemySpriteYAt21:
    sta.w $0D7F
    rts
ClipEnemySpriteYEnd:
.ENDS

; Merge size and the ninth X bit into the packed high table via E6 masks.
.BANK 1 SLOT 0
.ORG $1BE4
.SECTION "EmitEnemyHighBits" FORCE
EmitEnemyHighBits:
    ldx.w wC1OamBits
    inx
    inx
    stx.w wC1OamBits
    lda.l $E6BB3F,x
    sta.w $0D6C
    lda.w $0D65
    bit.b #$01
    beq EmitEnemyHighBitsAt20
    lda.l $E6BB3E,x
    ora.w $0D6C
    sta.w $0D6C
EmitEnemyHighBitsAt20:
    rep #$20
    lda.l $E6BA3E,x
    tax
    sep #$20
    lda.w wC1HighOam,x
    ora.w $0D6C
    sta.w wC1HighOam,x
    rts
EmitEnemyHighBitsEnd:
.ENDS

; Copy the keys to color offsets A0, C0 and E0.
.BANK 1 SLOT 0
.ORG $1C17
.SECTION "LoadEnemyPalettes" FORCE
LoadEnemyPalettes:
    rep #$20
    lda.w wC1ColorKey5
    ldy.w #$00A0
    jsr.w CopyEnemyPalette
    lda.w wC1ColorKey6
    ldy.w #$00C0
    jsr.w CopyEnemyPalette
    lda.w wC1ColorKey7
    ldy.w #$00E0
    jsr.w CopyEnemyPalette
    sep #$20
    rts
LoadEnemyPalettesEnd:
.ENDS

; A16. Skip FFFF or copy 16 words to both working and base palettes.
.BANK 1 SLOT 0
.ORG $1C37
.SECTION "CopyEnemyPalette" FORCE
CopyEnemyPalette:
    cmp.w #$FFFF
    bne CopyEnemyPaletteAt06
    rts
CopyEnemyPaletteAt06:
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w #$0010
    sta.w $0D6A
CopyEnemyPaletteLoop12:
    lda.l $C1D400,x
    sta.w wC1Palette,y
    sta.w wC1BasePalette,y
    inx
    inx
    iny
    iny
    dec.w $0D6A
    bne CopyEnemyPaletteLoop12
    rts
CopyEnemyPaletteEnd:
.ENDS

; Layout bit 6 overrides the final two palettes with a C1:FC00 pair.
.BANK 1 SLOT 0
.ORG $1C5D
.SECTION "CopyEnemyOverlayColors" FORCE
CopyEnemyOverlayColors:
    lda.w wC1EnemyLayout
    bit.b #$40
    bne CopyEnemyOverlayColorsAt08
    rts
CopyEnemyOverlayColorsAt08:
    lda.w wC1OverlayPalette
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #$00C0
CopyEnemyOverlayColorsLoop1A:
    lda.l $C1FC00,x
    sta.w wC1Palette,y
    sta.w wC1BasePalette,y
    inx
    inx
    iny
    iny
    cpy.w #$0100
    bne CopyEnemyOverlayColorsLoop1A
    sep #$20
    rts
CopyEnemyOverlayColorsEnd:
.ENDS

; Upload initial tiles, collect removed images and animate if the count is nonzero.
.BANK 1 SLOT 0
.ORG $1C8D
.SECTION "PresentEnemyRemovals" FORCE
PresentEnemyRemovals:
    jsr.w QueueRemovalTiles
    jsr.w RetireEnemyImages
    lda.w wC1EffectScratch
    cmp.b #$00
    bne PresentEnemyRemovalsAt0E
    rts
PresentEnemyRemovalsAt0E:
    jsr.w QueueRemovalMap
    jsr.w RefreshBattleActors
    rep #$20
    lda.w #$1517
    sta.w $100A
    lda.w #$0202
    sta.w $100E
    lda.w #$0010
    sta.w $11B4
    sep #$20
    jsr.w FxLoadSixteenColors
    jsr.w AnimateRemovedColors
    jsr.w RestoreEnemyColors
    rep #$20
    stz.w $100E
    sep #$20
    ldx.w #$7C00
    jmp.w ClearBattleMap
PresentEnemyRemovalsEnd:
.ENDS

; Scan 14-byte results. Require both the removal flag and an enemy target.
; Save its map before erasing tiles, releasing blocks and deactivating the record.
.BANK 1 SLOT 0
.ORG $1CCD
.SECTION "RetireEnemyImages" FORCE
RetireEnemyImages:
    stz.w wC1EffectScratch
    lda.w wC1Results
    cmp.b #$00
    bne RetireEnemyImagesAt0B
    rts
RetireEnemyImagesAt0B:
    sta.w $0D7B
    jsr.w ClearEnemyMap
    ldx.w #$0000
RetireEnemyImagesLoop14:
    lda.w wC1ResultFlags,x
    bit.b #$80
    beq RetireEnemyImagesAt52
    lda.w wC1ResultTarget,x
    bit.b #$80
    beq RetireEnemyImagesAt52
    and.b #$0F
    sta.l WRMPYA
    lda.b #$24
    sta.l WRMPYB
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDMPYL
    tay
    sep #$20
    jsr.w MapEnemyImage
    jsr.w EraseEnemyImage
    jsr.w ReleaseEnemyBlocks
    lda.w wC1EnemyFlags,y
    bit.b #$80
    beq RetireEnemyImagesAt52
    lda.b #$00
    sta.w wC1EnemyFlags,y
    inc.w wC1EffectScratch
RetireEnemyImagesAt52:
    rep #$20
    txa
    clc
    adc.w #$000E
    tax
    sep #$20
    dec.w $0D7B
    bne RetireEnemyImagesLoop14
    rts
RetireEnemyImagesEnd:
.ENDS

; Transfer 1000 bytes from 3E00 to VRAM 0400.
.BANK 1 SLOT 0
.ORG $1D2F
.SECTION "QueueRemovalTiles" FORCE
QueueRemovalTiles:
    rep #$20
    lda.w #$3E00
    sta.w wC1DmaSource
    lda.w #$0400
    sta.w wC1DmaVram
    lda.w #$1000
    sta.w wC1DmaBytes
    sep #$20
    lda.b #$7E
    sta.w wC1DmaBank
    jmp.w TransferBattleFrame
QueueRemovalTilesEnd:
.ENDS

; Transfer the saved map to VRAM 7C00.
.BANK 1 SLOT 0
.ORG $1D4D
.SECTION "QueueRemovalMap" FORCE
QueueRemovalMap:
    rep #$20
    lda.w #$3A00
    sta.w wC1DmaSource
    lda.w #$7C00
    sta.w wC1DmaVram
    lda.w #$0400
    sta.w wC1DmaBytes
    sep #$20
    jmp.w TransferBattleFrame
QueueRemovalMapEnd:
.ENDS

; Cycle through palettes 5..7 for 32 iterations with two waits apiece.
.BANK 1 SLOT 0
.ORG $1D66
.SECTION "AnimateRemovedColors" FORCE
AnimateRemovedColors:
    lda.b #$BD
    jsr.w SendBattleCue18
    lda.b #$C1
    jsr.w SendBattleCue19
    rep #$20
    stz.w $0D89
    sep #$20
    lda.b #$20
AnimateRemovedColorsLoop13:
    pha
    lda.b #$05
    jsr.w ApproachPalette
    lda.b #$06
    jsr.w ApproachPalette
    lda.b #$07
    jsr.w ApproachPalette
    jsr.w WaitPresentationFrame
    jsr.w WaitPresentationFrame
    pla
    dec a
    bne AnimateRemovedColorsLoop13
    rts
AnimateRemovedColorsEnd:
.ENDS
