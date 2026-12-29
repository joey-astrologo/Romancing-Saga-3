; Preview only the six packed party records. Never unpack into the live
; roster. Like C5:D9E7, use the saved hero name and FD:1480 for allies.
.DEFINE PartyIndex $1fa7
.DEFINE PartyLeft  $1fa8
.DEFINE PartyType  $1fa9
.DEFINE PartyArt   $1faa
.DEFINE PartyRow   $1faf
.DEFINE PartyPos   $1fbc
DrawParty:
    ; Copy only the displayed part into C5's disposable save buffer.
    ; Name decoding uses $78 and accepts customized names from bank 7E.
    phd
    ldx.w #DP
    phx
    pld
    rep #$20
    ldy.w #58
CopyPreview:
    lda [Ptr],y
    sta.w BaseIn,y
    iny
    iny
    cpy.w #58+$112
    bcc CopyPreview
    sep #$20
    pld
    lda.w Buffer+$110
    sta.w PartyLeft
    stz.w PartyIndex
    lda.b #2
    sta.w PartyRow
    ldy.w #2
NextPartyMember:
    sty.w PartyPos
    lda.w Buffer,y
    sta.w PartyType
    iny
    lda.w Buffer,y
    sta.w PartyArt
    jsr.w ShowMemberName
    jsr.w ShowMemberVitals
    jsr.w ShowMemberSprite
    inc.w PartyIndex
    lda.w PartyRow
    clc
    adc.b #4
    sta.w PartyRow
    rep #$20
    lda.w PartyPos
    clc
    adc.w #41
    tay
    sep #$20
    dec.w PartyLeft
    bne NextPartyMember
    ldy.w #$0813
    ldx.w #TextConfirm
    lda.b #8
    jsr.w NewLine
    ldy.w #$0c16
    jsr.w DrawAnswers
    ; Identify the source even if two adventures have the same party.
    lda.w SourceSlot
    asl a
    jsr.w IndexA
    rep #$20
    lda.l $4d0000+SlotTitles,x
    tax
    sep #$20
    ldy.w #$1516
    lda.b #3
    jsr.w NewLine
    ldy.w #$60a0
    sty.b $06
    rts

SlotTitles:
    .DW TextSlot1, TextSlot2, TextSlot3

ShowMemberName:
    lda.w PartyIndex
    bne AllyName
    lda.b #$7e
    sta.b $77
    rep #$20
    lda.w #Buffer+$00f8
    bra PartyName
AllyName:
    lda.b #$fd
    sta.b $77
    rep #$20
    lda.w PartyType
    and.w #$00ff
    asl a
    asl a
    asl a
    clc
    adc.w #$1480
PartyName:
    sta.b $75
    stz.b $0a
    lda.w #8
    sta.b $06
    lda.w PartyType
    and.w #$00ff
    jsl.l NativeName
    rep #$20
    lda.w #$0200
    sta.w $2b26
    lda.w PartyIndex
    and.w #$00ff
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0280
    sta.b $0e
    asl a
    asl a
    asl a
    sta.w $2b24
    sep #$20
    jsr.w AwaitText
    lda.b #6
    sta.b $06
    lda.w PartyRow
    sta.b $08
    lda.b #8
    sta.b $0c
    ldy.w InkTile
    phy
    jsr.w MapText
    ply
    sty.w InkTile
    rts

ShowMemberVitals:
    ldy.w PartyPos
    iny
    iny
    rep #$20
    lda.w Buffer,y
    sta.b $0e
    iny
    iny
    sep #$20
    lda.w Buffer,y
    sta.b $12
    rep #$20
    lda.w PartyType
    and.w #$00ff
    asl a
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    asl a
    tax
    sep #$20
    lda.l $fe0605,x
    sta.b $13
    rep #$20
    lda.w PartyRow
    and.w #$00ff
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$5c46
    sta.b $06
    stz.b $0a
    sep #$20
    ; Use the English compact digit masks just like Continue. Keep a
    ; separate four-cell block per member so long names remain intact.
    rep #$20
    lda.b $0e
    cmp.w #1000
    bcc CompactDigits
    brl NativeDigits
CompactDigits:
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
CopyHP:
    lda.l $5f0000,x
    sta.w $2b28,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne CopyHP
    lda.b $12
    and.w #127
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
CopyLP:
    lda.l $5e8000,x
    sta.w $2b28,y
    inx
    inx
    iny
    iny
    cpy.w #128
    bne CopyLP
    sty.w $2b26
    lda.w PartyIndex
    and.w #255
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$340
    pha
    asl a
    asl a
    asl a
    sta.w $2b24
    sep #$20
    jsr.w AwaitText
    jsl.l NativeVitals
    ; Keep the stock LP warning palette. The NMI just completed.
    rep #$20
    pla
    ora.w #$2000
    sta.w $3fe5
    inc a
    inc a
    sta.w $3fe9
    inc a
    inc a
    pha
    lda.w $3ff5
    sta.w $3ff1
    and.w #$0c00
    ora.b 1,s
    sta.w $3ff5
    inc a
    inc a
    sta.w $3ff9
    pla
    lda.w #$2000
    sta.w $3fed
    sta.w $3ffd
    sep #$20
    bra WaitVitals
NativeDigits:
    sep #$20
    jsl.l NativeVitals
WaitVitals:
    jsl.l NativeWait
    rts

; One standing pose per actor, 12 OBJ tiles and a separate palette each.
; Leave the hand cursor and the late frame sprites in their native slots.
ShowMemberSprite:
    lda.w PartyArt
    sta.b $06
    lda.w PartyIndex
    clc
    adc.b #8
    asl a
    asl a
    asl a
    asl a
    sta.b $0a
    ldy.w #0
    sty.b $0e
    jsl.l NativePalette
    lda.w PartyIndex
    sta.b $06
    asl a
    asl a
    sta.b $38
    asl a
    clc
    adc.b $38
    sta.b $12
    pha
    stz.b $13
    stz.b $0a
    stz.b $0b
    lda.b #$14
    sta.b $0e
    lda.w PartyRow
    asl a
    asl a
    asl a
    sta.b $0f
    jsl.l NativeSprite
    jsl.l NativeWait
    pla
    rep #$20
    and.w #$00ff
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$6000
    sta.b $0e
    stz.b $10
    sep #$20
    stz.b $0a
    lda.w PartyArt
    jsl.l NativePose
    jsl.l NativeWait
    rts
