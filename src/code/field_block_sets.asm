; Clear working storage and load the F7:0000 long pointer
; at 3*A. Read two cutoffs with optional remapped bases.
.BANK 63 SLOT 0
.ORG $0E44
.SECTION "ExpandMapBlockSet" FORCE
ExpandMapBlockSet:
    jsr.w ClearBlockPool
    rep #$20
    and.w #$00FF
    sta.b dpLayoutInput
    asl a
    clc
    adc.b dpLayoutInput
    tax
    lda.l $F70000,x
    sta.b dpLayoutInput
    lda.w #$2000
    sta.b dpBlockSlot
    sep #$20
    lda.l $F70002,x
    sta.b dpLayoutBank
    ldy.w #$0000
    stz.w wBlockBaseA
    stz.w wBlockBaseB
    lda [dpLayoutInput],y
    sta.w wBlockCutA
    beq ExpandMapBlockSetAt38
    iny
    lda [dpLayoutInput],y
    sta.w wBlockBaseA
ExpandMapBlockSetAt38:
    iny
    lda [dpLayoutInput],y
    sta.w wBlockCutB
    beq ExpandMapBlockSetAt46
    iny
    lda [dpLayoutInput],y
    sta.w wBlockBaseB
ExpandMapBlockSetAt46:
    iny
    ldx.w #$0000
ExpandMapBlockSetEnd:
.ENDS

; Count minus one and optional FF,width precede the tiles.
; Default width is sixteen. Recognize 00 FF FF at record
; boundaries before consuming the count.
.BANK 63 SLOT 0
.ORG $0E8E
.SECTION "BeginBlockRecord" FORCE
BeginBlockRecord:
    rep #$20
    lda [dpLayoutInput],y
    sta.b dpBlockCount
    cmp.w #$FF00
    sep #$20
    bne BeginBlockRecordAt19
    iny
    iny
    lda [dpLayoutInput],y
    cmp.b #$FF
    beq AllocateBlockRecordAt46
    dey
    dey
    lda.b dpBlockPrefix
BeginBlockRecordAt19:
    xba
    cmp.b #$FF
    beq BeginBlockRecordAt25
    iny
    lda.b #$10
    sta.b dpBlockWidth
    bra AllocateBlockRecord
BeginBlockRecordAt25:
    iny
    iny
    lda [dpLayoutInput],y
    sta.b dpBlockWidth
    iny
BeginBlockRecordEnd:
.ENDS

; Save the pool offset at 2000 and start with the count.
; Fixed-high mode changes the escape test from low two bits
; equal three to a full FF prefix.
.BANK 63 SLOT 0
.ORG $0EBA
.SECTION "AllocateBlockRecord" FORCE
AllocateBlockRecord:
    stz.b dpBlockX
    stz.b dpBlockY
    stz.b dpBlockFixed
    rep #$20
    txa
    sta (dpBlockSlot)
    inc.b dpBlockSlot
    inc.b dpBlockSlot
    sep #$20
    lda.b dpBlockCount
    sta.b dpBlockRemaining
    sta.w wBlockPool,x
    inx
ReadBlockToken:
    lda [dpLayoutInput],y
    sta.b dpBlockToken
    iny
    cmp.b #$FF
    beq AllocateBlockRecordAt2E
    and.b #$03
    cmp.b #$03
    bne EmitBlockLiteral
    lda.b dpBlockFixed
    bne EmitBlockLiteral
    bra AllocateBlockRecordAt37
AllocateBlockRecordAt2E:
    lda.b dpBlockFixed
    beq EmitBlockLiteral
    lda [dpLayoutInput],y
    sta.b dpBlockToken
    iny
AllocateBlockRecordAt37:
    lda.b dpBlockToken
    lsr a
    rep #$20
    and.w #$0006
    phx
    tax
    sep #$20
    jmp (BlockCommandJumps,x)
AllocateBlockRecordAt46:
    rts
AllocateBlockRecordEnd:
.ENDS

; Store low then high. Use fixed high when enabled and add
; the packed XY byte. Wrap X at the current block width.
.BANK 63 SLOT 0
.ORG $0F09
.SECTION "EmitBlockLiteral" FORCE
EmitBlockLiteral:
    lda.b dpBlockFixed
    bne EmitBlockLiteralAt11
    lda.b dpBlockToken
    sta.w wBlockHigh,x
    lda [dpLayoutInput],y
    sta.w wBlockPool,x
    iny
    bra EmitBlockPosition
EmitBlockLiteralAt11:
    lda.b dpBlockValue
    sta.w wBlockHigh,x
    lda.b dpBlockToken
    sta.w wBlockPool,x
EmitBlockPosition:
    lda.b dpBlockX
    asl a
    asl a
    asl a
    asl a
    ora.b dpBlockY
    sta.w wBlockPosition,x
    inx
    inx
    inx
    inc.b dpBlockX
    lda.b dpBlockX
    cmp.b dpBlockWidth
    bne EmitBlockLiteralAt35
    stz.b dpBlockX
    inc.b dpBlockY
EmitBlockLiteralAt35:
    lda.b dpBlockCount
    beq EmitBlockLiteralAt3D
    dec.b dpBlockCount
    bra ReadBlockToken
EmitBlockLiteralAt3D:
    jmp.w ExpandBlockTerrain
EmitBlockLiteralEnd:
.ENDS

; Add high nibble plus one to X and carry into Y. This
; changes neither the output pointer nor remaining count.
.BANK 63 SLOT 0
.ORG $0F49
.SECTION "SkipBlockPositions" FORCE
SkipBlockPositions:
    plx
    lda.b dpBlockToken
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.b dpBlockX
    inc a
SkipBlockPositionsLoop0B:
    inc.b dpBlockY
    sec
    sbc.b dpBlockWidth
    bcs SkipBlockPositionsLoop0B
    clc
    adc.b dpBlockWidth
    sta.b dpBlockX
    dec.b dpBlockY
    jmp.w ReadBlockToken
SkipBlockPositionsEnd:
.ENDS

; Read a full word or just its low byte. Emit one through
; sixteen copies, stopping at the record limit.
.BANK 63 SLOT 0
.ORG $0F65
.SECTION "RepeatBlockWord" FORCE
RepeatBlockWord:
    plx
    lda.b dpBlockFixed
    bne RepeatBlockWordAt11
    lda [dpLayoutInput],y
    sta.b dpBlockHigh
    iny
    lda [dpLayoutInput],y
    sta.b dpBlockLow
    iny
    bra RepeatBlockWordAt1A
RepeatBlockWordAt11:
    lda.b dpBlockValue
    sta.b dpBlockHigh
    lda [dpLayoutInput],y
    sta.b dpBlockLow
    iny
RepeatBlockWordAt1A:
    lsr.b dpBlockToken
    lsr.b dpBlockToken
    lsr.b dpBlockToken
    lsr.b dpBlockToken
    inc.b dpBlockToken
RepeatBlockWordLoop24:
    lda.b dpBlockHigh
    sta.w wBlockHigh,x
    lda.b dpBlockLow
    sta.w wBlockPool,x
    lda.b dpBlockX
    asl a
    asl a
    asl a
    asl a
    ora.b dpBlockY
    sta.w wBlockPosition,x
    inx
    inx
    inx
    inc.b dpBlockX
    lda.b dpBlockX
    cmp.b dpBlockWidth
    bne RepeatBlockWordAt48
    stz.b dpBlockX
    inc.b dpBlockY
RepeatBlockWordAt48:
    lda.b dpBlockCount
    beq ExpandBlockTerrain
    dec.b dpBlockCount
    dec.b dpBlockToken
    bne RepeatBlockWordLoop24
    jmp.w ReadBlockToken
RepeatBlockWordEnd:
.ENDS

; Enter fixed-high mode and read the shared attribute byte.
.BANK 63 SLOT 0
.ORG $0FBA
.SECTION "SetBlockHigh" FORCE
SetBlockHigh:
    plx
    lda.b #$01
    sta.b dpBlockFixed
    lda [dpLayoutInput],y
    sta.b dpBlockValue
    iny
    jmp.w ReadBlockToken
SetBlockHighEnd:
.ENDS

; Zero upper nibble leaves fixed-high mode. Otherwise
; emit FF as a literal low byte with the current high byte.
.BANK 63 SLOT 0
.ORG $0FC7
.SECTION "EscapeBlockLow" FORCE
EscapeBlockLow:
    plx
    lda.b dpBlockToken
    and.b #$F0
    beq EscapeBlockLowAt34
    lda.b dpBlockValue
    sta.w wBlockHigh,x
    lda.b #$FF
    sta.w wBlockPool,x
    lda.b dpBlockX
    asl a
    asl a
    asl a
    asl a
    ora.b dpBlockY
    sta.w wBlockPosition,x
    inx
    inx
    inx
    inc.b dpBlockX
    lda.b dpBlockX
    cmp.b dpBlockWidth
    bne EscapeBlockLowAt2B
    stz.b dpBlockX
    inc.b dpBlockY
EscapeBlockLowAt2B:
    lda.b dpBlockCount
    beq ExpandBlockTerrain
    dec.b dpBlockCount
    jmp.w ReadBlockToken
EscapeBlockLowAt34:
    stz.b dpBlockFixed
    jmp.w ReadBlockToken
EscapeBlockLowEnd:
.ENDS

; Store a second offset at 2200 for the parallel terrain
; plane. A literal FF begins a run whose length is the next
; byte plus one. Limit writes by the original tile count.
.BANK 63 SLOT 0
.ORG $1000
.SECTION "ExpandBlockTerrain" FORCE
ExpandBlockTerrain:
    rep #$20
    phy
    ldy.w #$01FE
    txa
    sta (dpBlockSlot),y
    ply
    sep #$20
ExpandBlockTerrainLoop0C:
    lda [dpLayoutInput],y
    iny
    cmp.b #$FF
    beq ExpandBlockTerrainAt1F
    sta.w wBlockPool,x
    inx
    lda.b dpBlockRemaining
    beq ExpandBlockTerrainAt38
    dec.b dpBlockRemaining
    bra ExpandBlockTerrainLoop0C
ExpandBlockTerrainAt1F:
    lda [dpLayoutInput],y
    sta.b dpBlockToken
    iny
ExpandBlockTerrainLoop24:
    lda.b #$FF
    sta.w wBlockPool,x
    inx
    lda.b dpBlockRemaining
    beq ExpandBlockTerrainAt38
    dec.b dpBlockRemaining
    lda.b dpBlockToken
    beq ExpandBlockTerrainLoop0C
    dec.b dpBlockToken
    bra ExpandBlockTerrainLoop24
ExpandBlockTerrainAt38:
    jmp.w BeginBlockRecord
ExpandBlockTerrainEnd:
.ENDS

; Fill the 256 tile offsets with FFFF. Seed the pool with
; FFFF, then propagate through 8BFF using a 7E block move.
.BANK 63 SLOT 0
.ORG $103B
.SECTION "ClearBlockPool" FORCE
ClearBlockPool:
    pha
    rep #$20
    lda.w #$FFFF
    ldx.w #$0000
ClearBlockPoolLoop09:
    sta.w wBlockDirectory,x
    inx
    inx
    cpx.w #$0200
    bne ClearBlockPoolLoop09
    phy
    ldx.w #$2400
    ldy.w #$2402
    sta.w wBlockPool
    lda.w #$67FD
    phb
    mvn $7E,$7E
    plb
    ply
    sep #$20
    pla
    rts
ClearBlockPoolEnd:
.ENDS
