; Private English corrections. Only the two C2 command-header calls enter
; Measure/Draw. A8, X/Y16, D=$0900. Leave all unrelated text readers alone.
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
.ORG $1000
Measure:
    phx
    jsr Lookup
    plx
    bcc OriginalWidth
    rtl
OriginalWidth:
    jml $FFF800

; The native pointer selects a name record, not a party slot or a
; character graphic. Include Tatyana's aliases. The remaster's second
; Charl (41) is unrelated on SFC. Never reinterpret that record.
; The existing header already handles 0..7 and renamed protagonists.
Lookup:
    lda.b $4B
    cmp.b #8
    bne Miss
    lda.b $AC
    cmp.b #$FD
    bne Miss
    rep #$20
    lda.b $AA
    sec
    sbc.w #$1480
    cmp.w #8*8
    bcc Miss
    cmp.w #41*8
    bcs Miss
    bit.w #7
    bne Miss
    asl a
    tax
    sep #$20
    lda.l $69120C,x
    sec
    rts
Miss:
    sep #$20
    clc
    rts

Draw:
    php
    pha
    phx
    phy
    ldy.b $7E
    cpy.w #$0105
    bne Fallback
    jsr Lookup
    bcc Fallback
    cmp.b $80
    bne Fallback
    phb
    asl a
    pha
    lda.b #$7E
    pha
    plb
    rep #$20
    lda.l $691208,x
    tax
    sep #$20
    ldy.w #0
    jmp Column
Fallback:
    ply
    plx
    pla
    plp
    jml $D890C0

Column:
    ; Pub art stores a column as sixteen pairs (coverage, ink). The
    ; command window wants coverage, then a checker with outline set
    ; and ink clear. Ink is always a subset of coverage. Draw directly
    ; into the two pixel rows, leaving both edges of DrawBattleBox alone.
    .REPT 2 INDEX half
        .REPT 4 INDEX line
            lda.l $690000+half*16+line*4,x
            sta.w $8440+half*$200+line*4,y
            ora.b #$55
            eor.l $690001+half*16+line*4,x
            sta.w $8441+half*$200+line*4,y
            lda.l $690002+half*16+line*4,x
            sta.w $8442+half*$200+line*4,y
            ora.b #$AA
            eor.l $690003+half*16+line*4,x
            sta.w $8443+half*$200+line*4,y
        .ENDR
    .ENDR
    rep #$20
    txa
    clc
    adc.w #32
    tax
    tya
    clc
    adc.w #16
    tay
    sep #$20
    pla
    dec a
    beq Finished
    pha
    jmp Column
Finished:
    plb
    ply
    plx
    pla
    plp
    rtl

; Entry after $69:100B checks the expanded name in WRAM and its FC
; parent. Stay on the previous pub/final gate path outside this picker.
OtherGlyph:
    lda.w $D524
    jml $6911B1

; Charl's picker calls B2F (including the leader) and B2E (companions
; only). The parent of the expanded name holds the return after 39 nn.
; Pass the live party offset to the English pub renderer. Let the
; existing player-name reader handle names entered on the keyboard.
DreamRoster:
    lda.b $7A
    cmp.b #$7E
    bne OtherGlyph
    lda.b $77
    cmp.b #3
    bne OtherGlyph
    lda.w $D529
    cmp.b #$FC
    bne OtherGlyph
    rep #$20
    lda.w $D51B
    and.w #$FFFE
    cmp.w #$0B2E
    bne OtherRoster
    lda.w $D0A7
    cmp.w #769
    bne OtherRoster
    phx
    ldx.w $D527
    lda.l $FBFFFE,x
    plx
    cmp.w #$0600
    bcs OtherRoster
    sep #$20
    cmp.b #$39
    bne OtherGlyph
    rep #$20
    and.w #$FF00
    bne RosterMember
    lda.w $F300
    and.w #$00FF
    cmp.w #$00E6
    bcs OtherRoster
    lda.w #0
RosterMember:
    lsr a
    phx
    tax
    lda.w $F000,x
    and.w #$00FF
    cmp.w #41
    bcs Unsupported
    pla
    jml PubMember
Unsupported:
    plx
OtherRoster:
    sep #$20
    bra OtherGlyph
