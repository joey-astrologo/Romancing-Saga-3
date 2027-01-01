; 8G1 private field extension. Enter in native mode with D=0, X=16, DB=7E.
; The map selector receives twice the room ID. Never index a table using
; an unvalidated save word, even if its top bit shifted out.
.MEMORYMAP
    DEFAULTSLOT 0
    SLOTSIZE $10000
    SLOT 0 $0000
.ENDME
.ROMBANKMAP
    BANKSTOTAL 1
    BANKSIZE $10000
    BANKS 1
.ENDRO
.BANK 0 SLOT 0
.ORG $0000
SelectRecord:
    php
    lda.w $D0A7
    cmp.w #RoomEnd
    bcs Recovery
    cpx.w #$0700
    bcc StockMap
    lda.l Directory,x
    cmp.l Directory+2,x
    bcc ExtendedMap
Recovery:
    ; An unknown extension or a hole returns a private test to the hub.
    ; Only the live position and WRAM snapshot change. No SRAM writes.
    lda.w #$0380
    sta.w $D0A7
    sta.w $F30F
    lda.w #$0100
    sta.w $D9AA
    lda.w #$00D0
    sta.w $D9AC
    lda.w #$1A20
    sta.w $FB05
    ldx.w #$0700
    lda.l Directory,x
ExtendedMap:
    sta.b $B7
    lda.l Directory+2,x
    sta.b $BA
    sep #$20
    lda.b #MapBank
.IFDEF ChapterThree
    brl Selected
.ELSE
    bra Selected
.ENDIF
StockMap:
.IFDEF GuardStart
    ; Both entrances use the same first treasure room. Keep the
    ; original map bank intact, including its compressed actor template.
    cpx.w #896
    beq FirstChest
    cpx.w #898
    bne OtherChest
FirstChest:
    lda.w #GuardStart
    sta.b $B7
    lda.w #GuardEnd
    sta.b $BA
    sep #$20
    lda.b #GuardBank
    brl Selected
OtherChest:
.ENDIF
.IFDEF ChapterThree
    ; A transfer retains its event owner through SelectRecord. The same
    ; map numbers reached by world travel always use their stock records.
    lda.w $D51B
.IFDEF Aftermath
    cmp.w #VisionCode
    bne OtherVision
    cpx.w #1188
    bne OtherVision
    lda.w #VisionStart
    sta.b $B7
    lda.w #VisionEnd
    sta.b $BA
    sep #$20
    lda.b #VisionBank
    brl Selected
OtherVision:
.ENDIF
.IFDEF Summit
    cmp.w #EclipseCode
    bne OtherStory
    cpx.w #82
    bne NativeMap
    lda.w #MemoryStart
    sta.b $B7
    lda.w #MemoryEnd
    sta.b $BA
    sep #$20
    lda.b #MemoryBank
    brl Selected
OtherStory:
.ENDIF
    cmp.w #outwardCode
    beq VoidMap
    cmp.w #recountCode
    beq VoidMap
    cmp.w #returningCode
    beq VoidMap
    cmp.w #harborCode
    beq PortMap
    cmp.w #villageCode
    beq TownMap
    bra NativeMap
VoidMap:
    cpx.w #1188
    bne NativeMap
    lda.w #VoidStart
    sta.b $B7
    lda.w #VoidEnd
    sta.b $BA
    sep #$20
    lda.b #VoidBank
    brl Selected
PortMap:
    cpx.w #1068
    bne NativeMap
    lda.w #PortStart
    sta.b $B7
    lda.w #PortEnd
    sta.b $BA
    sep #$20
    lda.b #PortBank
    brl Selected
TownMap:
    cpx.w #82
    bne NativeMap
    lda.w #TownStart
    sta.b $B7
    lda.w #TownEnd
    sta.b $BA
    sep #$20
    lda.b #TownBank
    brl Selected
NativeMap:
.ENDIF
    lda.l $F80500,x
    sta.b $B7
    lda.l $F80502,x
    sta.b $BA
    sep #$20
    lda.b #$F8
Selected:
    sta.b $B9
    plp
    rtl

; FF:15D4. Reuse seven consecutive row numbers from the stock table.
; Both immediate and queued CGRAM paths use the same palette pointer.
ColorSet:
    rep #$20
    and.w #$00FF
    pha
    lda.w $D0A7
    cmp.w #$0380
    bcs ExtendedColor
    pla
    jml $FF15D9
ExtendedColor:
    pla
    lda.w $D0A7
    sec
    sbc.w #$0380
    asl a
    asl a
    tax
    lda.l Palettes,x
    sta.b $90
    sep #$20
    lda.l Palettes+2,x
    sta.b $92
    ldx.w #$020D
    jml $FF15FA

; FF:1249 and FF:1340. Preserve the original five-page decoder, VRAM
; destination, direct/queued dispatch and the loader's outer loop.
PageBank:
    rep #$20
    lda.w $D0A7
    cmp.w #$0380
    bcs StagePage
    sep #$20
    lda.l $F9AD02,x
    rtl
StagePage:
    phx
    phy
    phb
    ; Count low byte only. $94 holds the previous half counter.
    lda.b $93
    and.w #$00FF
    asl a
    sta.b $96
    lda.w $D0A7
    sec
    sbc.w #$0380
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #10
    sec
    sbc.b $96
    tax
.ifdef PatchTable
    phx
.endif
    .db $FC
    .dw Vectors
.ifdef PatchTable
    ; The block move leaves DB=7F. Patch only literal bytes in each
    ; 1033-byte lane. The list ends at a zero destination offset.
    plx
    txa
    asl a
    tax
    lda.l PatchTable+1,x
    bne HasPatterns
    brl NoPatterns
HasPatterns:
    sta.b $97
    lda.l PatchTable,x
    sta.b $96
NextPattern:
    lda [$96]
    bne ApplyPattern
    brl NoPatterns
ApplyPattern:
    tay
    inc.b $96
    inc.b $96
    lda [$96]
    tax
    inc.b $96
    inc.b $96
    lda.l TilePool+0,x
    sta.w $E000,y
    lda.l TilePool+2,x
    sta.w $E002,y
    lda.l TilePool+4,x
    sta.w $E004,y
    lda.l TilePool+6,x
    sta.w $E006,y
    lda.l TilePool+8,x
    sta.w $E409,y
    lda.l TilePool+10,x
    sta.w $E40B,y
    lda.l TilePool+12,x
    sta.w $E40D,y
    lda.l TilePool+14,x
    sta.w $E40F,y
    lda.l TilePool+16,x
    sta.w $E812,y
    lda.l TilePool+18,x
    sta.w $E814,y
    lda.l TilePool+20,x
    sta.w $E816,y
    lda.l TilePool+22,x
    sta.w $E818,y
    lda.l TilePool+24,x
    sta.w $EC1B,y
    lda.l TilePool+26,x
    sta.w $EC1D,y
    lda.l TilePool+28,x
    sta.w $EC1F,y
    lda.l TilePool+30,x
    sta.w $EC21,y
    brl NextPattern
NoPatterns:
.endif
    plb
    ply
    plx
    lda.w #$E000
    sta.b $96
    sep #$20
    lda.b #$7F
    rtl

; Each descriptor points at the staged WRAM stream. The terrain reader
; defers its second pass, so reserve room-specific space throughout both layers.
Dimensions:
    php
    rep #$20
    pha
    lda.w #10
    .db $20
    .dw Origin+Gather
    pla
    plp
    jml $FF0688
Flags:
    php
    rep #$20
    pha
    lda.w #14
    .db $20
    .dw Origin+Gather
    pla
    plp
    jml $FF0674
Secondary:
    php
    rep #$20
    pha
    lda.w #12
    bra Render
Primary:
    php
    rep #$20
    pha
    lda.w #10
Render:
    .db $20
    .dw Origin+Gather
    pla
    plp
    jml $FF066C
Gather:
    phx
    phy
    phb
    pha
    lda.w $D0A7
    cmp.w #$0380
    bcc Original
    sec
    sbc.w #$0380
    asl a
    asl a
    asl a
    asl a
    clc
    adc $01,s
    tax
    .db $FC
    .dw Vectors
Original:
    pla
    plb
    ply
    plx
    rts

; C0:B083 selects reserved action $0C via a trampoline in the bank
; selector padding. Preserve the stacked Y expected by RemoveFieldAction.
; Outside these rooms this slot keeps the original invalid-action behavior.
Reserved16:
    sep #$20
Reserved:
    jml $C0B1B3
Event:
.ifdef WorldEntry
    lda.w $D6BD,y
    cmp.b #$0E
    bne MaybeStoryAction
    jml WorldEntry
MaybeStoryAction:
    cmp.b #$0D
    bne RoomGate
    rep #$20
    lda.w $D0A7
.IFDEF Aftermath
    ; The isolated review save gives Anna just this one action.
    cmp.w #144
    bne CheckMaze
    lda.w $D6BD,y
    cmp.w #PlansCode
    bne Reserved16
    bra StoryAction
CheckMaze:
.ENDIF
    cmp.w #$0396
    beq StoryAction
    cmp.w #$0380
    bcc Reserved16
.IFDEF ChapterTwo
    cmp.w #$0397
    beq StoryAction
.IFDEF ChapterThree
    cmp.w #$0398
    beq StoryAction
    cmp.w #$0399
    beq StoryAction
.IFDEF ChapterFour
    cmp.w #922
    beq StoryAction
.IFDEF Summit
    cmp.w #918
.ELSE
    cmp.w #917
.ENDIF
.ELSE
    cmp.w #$0390
.ENDIF
.ELSE
    cmp.w #$038B
.ENDIF
.ELSE
    cmp.w #$0386
.ENDIF
    bcs Reserved16
StoryAction:
    sep #$20
    jml $C0B847
RoomGate:
.endif
    lda.b $76
    bne Reserved
    rep #$20
    lda.w $D0A7
    cmp.w #$0380
    bcc Reserved16
    cmp.w #RoomEnd
    bcs Reserved16
    lda.w $D6BD,y
    xba
    sec
    sbc.w #FirstEvent
    cmp.w #GateCount
    bcs Reserved16
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l Gates,x
    cmp.w $D0A7
    bne Reserved16
    lda.w $D6BD,y
    xba
    sta.w $D51B
    sep #$20
    lda.w $D6CD,y
    sta.w $D519
    phx
    jsl.l $FF1F80
    plx
    rep #$20
    lda.l Gates+2,x
    tay
    phb
    sep #$20
    lda.b #MapBank
    pha
    plb
    rep #$20
    lda.w $0000,y
    cmp.l Gates+4,x
    bne Reject
    lda.w $0002,y
    cmp.l Gates+6,x
    bne Reject
    sep #$20
    lda.w $0004,y
    cmp.l Gates+8,x
    bne Reject
    plb
    rep #$20
    lda.l Gates+10,x
    sta.b $78
    lda.l Gates+12,x
    bra EventEnd
Reject:
    plb
    rep #$20
    lda.w #StopScript
    sta.b $78
    inc a
EventEnd:
    sta.b $7B
    sep #$20
    lda.b #ScriptBank
    sta.b $7A
    lda.b #$01
    sta.b $76
    jml $C0B02F

.ifdef RowPacking
; DB=7F. Expand forward in the final WRAM program extent. The packed
; header is at X, the end at Y. Each row saves at least zero bytes,
; so the write cursor can never overtake unread input. No extra page.
ExpandRows:
    lda.b $96
    pha
    lda.b $98
    pha
    lda.b $9A
    pha
    sty.b $9A
    tya
    sec
    sbc.w $0003,x
    tay
    lda.w $0000,x
    sta.w $0000,y
    lda.w $0002,x
    sta.w $0002,y
    sep #$20
    lda.w $0004,x
    sta.w $0004,y
    rep #$20
    txa
    clc
    adc.w #5
    tax
    tya
    clc
    adc.w #5
    tay
NextStrip:
    cpx.b $9A
    beq StripDone
    lda.w $0000,x
    inx
    inx
    sta.b $96
    sep #$20
    lda.b $96
    bpl SingleStrip
    and.b #$7F
    sta.b $96
    lda.w $0000,x
    inx
    bra StripCount
SingleStrip:
    lda.b #1
StripCount:
    sta.b $98
StripTile:
    rep #$20
    lda.b $96
    sta.w $0000,y
    inc.b $96
    iny
    iny
    lda.w $0000,x
    inx
    inx
    bit.w #$0001
    beq StripWord
    bit.w #$0002
    beq StripWord
    pha
    lda.w #$002B
    sta.w $0000,y
    iny
    iny
    pla
StripWord:
    sta.w $0000,y
    iny
    iny
    sep #$20
    dec.b $98
    bne StripTile
    rep #$20
    bra NextStrip
StripDone:
    pla
    sta.b $9A
    pla
    sta.b $98
    pla
    sta.b $96
    rts
.endif
