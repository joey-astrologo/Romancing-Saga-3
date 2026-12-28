; Item targeting uses the field panel graphics with the native three waits.
; The first transfer supplies the dynamic tiles. Reuse the original second
; transfer for the 27 static label cells and the tile-map references.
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
.ORG $F950
First:
    stz.b $06
    bra Guard
.ORG $F958
Group:
    sta.b $A4
Guard:
    php
    rep #$20
    lda.b $06
    and.w #255
    xba
    lsr a
    tax
    lda.l $7EF002,x
    and.w #255
    cmp.w #28
    bcs Native
    plp
    jmp $F460
Native:
    plp
    pea.w $2E7E
    jml $C5D209

.ORG $F980
Static:
    php
    rep #$30
    phx
    phy
    phb
    ldx.w #$B000
    ldy.w #$2B28
    lda.w #$06BF
    .DB $54,$7E,$5D
    ldx.w #$B6C1
    ldy.w #$3FDF
    lda.w #$00DD
    .DB $54,$7E,$5D
    plb
    lda.w #$00DD
    sta.b $10
    lda.w #$06C0
    sta.w $2B26
    lda.w #$12A0
    sta.w $2B24
    ply
    plx
    plp
    lda.b #$91
    sta.w $3FDE
    rts
