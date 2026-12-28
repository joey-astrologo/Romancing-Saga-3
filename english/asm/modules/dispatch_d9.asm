; English rendering and dispatch routines, grouped by original program bank.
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
.DEFINE ash_spells_Call_5B5300 $5B5300
.DEFINE ash_spells_Call_5B5720 $5B5720
.DEFINE ash_spells_Call_FEA4D0 $FEA4D0
.DEFINE ash_spells_Call_FEA504 $FEA504
.DEFINE ash_spells_Call_FEA633 $FEA633
.DEFINE ash_spells_Call_FEA7AF $FEA7AF
.DEFINE ash_spells_Call_FFE100 $FFE100

; ash_spells   $D9FAA2..$D9FACA
.ORG $FAA2
ash_spells_D9FAA2:
    pha
    lda.b $AC
    cmp.b #$FD
    bne Path_D9FAC6
    lda.b $2A
    bne Path_D9FAC6
    lda.b $4B
    cmp.b #$08
    bcc Path_D9FAC6
    rep #$20
    lda.b $AA
    bit.w #$D0B7
    sep #$20
    bne Path_D9FAC6
    jml.l ash_spells_Call_5B5300
    ; Cedar's STA $64 lost its opcode to the Azalea JML.
    .DB $64
    lda.b #$07
    rtl
Path_D9FAC6:
    pla
    jml.l ash_spells_Call_FFE100

; ash_spells   $D9FAD0..$D9FB3D
.ORG $FAD0
ash_spells_D9FAD0:
    rep #$20
    lda.b $AA
    bit.w #$D031
    bne Path_D9FB38
    jml.l ash_spells_Call_5B5720
    ; High byte of Maple's original CMP #$0D13. combat_next
    ; now performs the comparison and returns to its branch.
    .DB $0D
SpellResume_D9FADE:
    bne Path_D9FB38
    lda.b $80
    cmp.w #$0006
    bne Path_D9FB38
    lda.b $7C
    cmp.w #$0209
    bne Path_D9FB38
    sep #$20
    lda.b $AC
    cmp.b #$FD
    bne Path_D9FB38
    inc.b $7C
    lda.b $7A
    pha
    sta.b $7E
    lda.b $7B
    pha
    sta.b $7F
    lda.b $1E
    bit.b #$40
    bne Path_D9FB0C
    ora.b #$20
    sta.b $1E
Path_D9FB0C:
    phk
    pea.w $FB1C
    pea.w $A50F
    pea.w $A712
    pea.w $A686
    jml.l ash_spells_Call_FEA633
    lda.b #$04
    sta.b $7C
    lda.b #$19
    sta.b $7A
    phk
    pea.w $FB2F
    pea.w $A50F
    jml.l ash_spells_Call_FEA7AF
    lda.b #$0A
    sta.b $7C
    jml.l ash_spells_Call_FEA504
Path_D9FB38:
    sep #$20
    jml.l ash_spells_Call_FEA4D0
