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
.DEFINE Strategy_Call_69BE50 $69BE50
.DEFINE Strategy_Call_69BE61 $69BE61
.DEFINE hibiscus_shadow_Call_6B0B00 $6B0B00
.DEFINE hibiscus_shadow_Call_C02095 $C02095

; hibiscus_shadow   $6B0A30..$6B0A8A
.ORG $0A30
hibiscus_shadow_6B0A30:
    lda.b $7A
    cmp.b #$FB
    bne Path_6B0A87
    lda.b $77
    bne Path_6B0A87
    rep #$20
    lda.b $78
    cmp.w #$1EE1
    beq Path_6B0A5F
    cmp.w #$1F59
    bne Path_6B0A85
    lda.b $7B
    cmp.w #$1F7B
    bne Path_6B0A85
    lda.w $D51B
    cmp.w #$0453
    bne Path_6B0A85
    lda.w #$9E22
    ldx.w #$9E67
    bra Path_6B0A74
Path_6B0A5F:
    lda.b $7B
    cmp.w #$1F3B
    bne Path_6B0A85
    lda.w $D51B
    cmp.w #$0452
    bne Path_6B0A85
    lda.w #$9D66
    ldx.w #$9E04
Path_6B0A74:
    sta.b $78
    stx.b $7B
    ldx.w #$0056
    sep #$20
    lda.b #$4D
    sta.b $7A
    jml.l hibiscus_shadow_Call_C02095
Path_6B0A85:
    sep #$20
Path_6B0A87:
    jml.l hibiscus_shadow_Call_6B0B00

; Strategy   $6BC000..$6BC00B
.ORG $C000
Strategy_6BC000:
    tax
    lda.l $695000,x
    and.w #$00FF
    beq Path_6BC01D
    bra Strategy_6BC011

; Strategy   $6BC011..$6BC0C2
.ORG $C011
Strategy_6BC011:
    lda.l $7EF300
    and.w #$00FF
    cmp.w #$00E6
    bcs Path_6BC021
Path_6BC01D:
    jml.l Strategy_Call_69BE61
Path_6BC021:
    lda.l $7EF301
    and.w #$00FF
    tax
    lda.l $6BCC00,x
    and.w #$00FF
    bne Path_6BC036
    jml.l Strategy_Call_69BE61
Path_6BC036:
    lda.l $7EF302
    and.w #$00FF
    tax
    lda.l $6BCC00,x
    and.w #$00FF
    bne Path_6BC04B
    jml.l Strategy_Call_69BE61
Path_6BC04B:
    lda.l $7EF303
    and.w #$00FF
    tax
    lda.l $6BCC00,x
    and.w #$00FF
    bne Path_6BC060
    jml.l Strategy_Call_69BE61
Path_6BC060:
    lda.l $7EF304
    and.w #$00FF
    tax
    lda.l $6BCC00,x
    and.w #$00FF
    bne Path_6BC075
    jml.l Strategy_Call_69BE61
Path_6BC075:
    lda.l $7EF305
    and.w #$00FF
    tax
    lda.l $6BCC00,x
    and.w #$00FF
    bne Path_6BC08A
    jml.l Strategy_Call_69BE61
Path_6BC08A:
    lda.l $7EF306
    and.w #$00FF
    tax
    lda.l $6BCC00,x
    and.w #$00FF
    bne Path_6BC09F
    jml.l Strategy_Call_69BE61
Path_6BC09F:
    lda.l $7EF307
    and.w #$00FF
    tax
    lda.l $6BCC00,x
    and.w #$00FF
    bne Path_6BC0B4
    jml.l Strategy_Call_69BE61
Path_6BC0B4:
    bit.w #$0000
    bit.w #$0000
    nop
    nop
    nop
    sep #$20
    jml.l Strategy_Call_69BE50
