; Inventory target values. Native formatter computes both digits, leaves
; Y beyond its eight-byte pair and terminates the pending packet.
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
.ORG $FA00
Attributes:
    jsr $F8EC
    php
    rep #$20
    lda.w $3FD6,y
    cmp.w #$2000
    beq TensBlank
    clc
    adc.w #$024E
    sta.w $3FD6,y
    inc a
    inc a
    sta.w $3FD8,y
TensBlank:
    lda.w $3FDA,y
    clc
    adc.w #$0276
    sta.w $3FDA,y
    inc a
    inc a
    sta.w $3FDC,y
    plp
    rts
.ORG $FA40
Switch:
    sta.b $06
    jml $5DF95A
.ORG $FA50
Refresh:
    jsl $5DF95A
    jml $C57789

.ORG $FA60
; The second packet carries both the map and more graphics. Put 19 numeral
; cells with the points transfer so neither packet reaches three KiB.
First:
    lda.b 6,s
    cmp.w #$FA53
    beq Dynamic
    phx
    phy
    phb
    ldx.w #$B6C0
    ldy.w #$3068
    lda.w #$04BF
    .DB $54,$7E,$5D
    plb
    ply
    plx
    lda.w #$0A00
    bra Publish
Dynamic:
    lda.w #$0540
Publish:
    sta.w $2B26
    rts

.ORG $FAA0
Static:
    php
    rep #$20
    lda.b 5,s
    cmp.w #$FA53
    beq Ready
    plp
    jmp $F980
Ready:
    plp
    ldx.w #0
    stx.b $10
    rts
