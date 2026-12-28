; Reuse the six shop phases. C5:2e7f returns from the native wait.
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
.MACRO ReadDigit
    lda.w $3fde-\1,y
    and.w #$00ff
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
.ENDM
.MACRO Paint
    .REPT 16 INDEX row
        lda.l $5c4000+\1*$600+row*2,x
        .IF \3 == 1
            ora.w $372c+\5+\2+(row&8)*2+row*2
        .ENDIF
        sta.w $372c+\5+\2+(row&8)*2+row*2
        lda.l $5c4020+\1*$600+row*2,x
        sta.w $372c+\5+\4+(row&8)*2+row*2
    .ENDR
.ENDM
.MACRO Tile
    lda.w #$2000+\2
    sta.w $3fde-\1,y
    inc a
    inc a
    sta.w $3fe0-\1,y
.ENDM
.MACRO Pair
    .REPT 8 INDEX row
        stz.w $372c+\1+2*row
        stz.w $374c+\1+2*row
    .ENDR
    ReadDigit 8
    Paint 4 16 0 64 \1
    ReadDigit 4
    Paint 5 64 1 80 \1
    Tile 8 \2
    Tile 4 \2+4
.ENDM
.MACRO Wait
    phk
    pea.w \1-1
    pea.w $2e7e
    jml $c5f955
.ENDM

.ORG $e000
    jsr Capture
    Wait Attack
Attack:
    ldy.w #0
    rtl
.ORG $e020
    jsr Capture
    Wait Armor
Armor:
    ldx.w #0
    rtl

.ORG $e040
    jsr Capture
    Wait Shield
Shield:
    lda.b #$18
    rtl

Capture:
    php
    rep #$20
    pha
    phx
    phy
    lda.b $00
    and.w #255
    cmp.w #8
    bne Skip
    lda.w $3728
    and.w #255
    cmp.w #255
    bne Skip
    cpy.w #$40
    beq Weapon
    cpy.w #$7d
    bne Defense
    ; Shields without a defense value have a literal dash pair.
    lda.w $3fd6-$40,y
    and.w #$03ff
    cmp.w #$28
    bcs Weapon
    jsr Magic
    ldy.w #$3d
    bra Two
Defense:
    cpy.w #$5a
    bne Skip
    jsr Magic
    ldy.w #$4f
Two:
    jsr Main
    lda.w #256
    bra Send
Weapon:
    jsr Main
    lda.w #128
Send:
    sta.w $372a
    lda.w #$3880
    sta.w $3728
Skip:
    ply
    plx
    pla
    plp
    rts
Main:
    Pair 0 $310
    rts
Magic:
    Pair 128 $318
    rts
