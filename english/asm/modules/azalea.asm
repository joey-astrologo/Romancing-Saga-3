; FE:B6F8 tests the fast text flag after one complete glyph. Only translate
; the FD:9B3C event reached from C2:D1DC and its nested attacker name.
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
.ORG $e100
    php
    rep #$20
    pha
    lda.b $80
    cmp.w #10
    bne Exit
    lda 11,s
    cmp.w #$b834
    beq Name
    cmp.w #$d1df
    bne Exit
    lda 12,s
    cmp.w #$c2d1
    bne Exit
    lda 8,s
    cmp.w #$3cfd
    bne Exit
    lda 9,s
    cmp.w #$9b3c
    bne Exit
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Exit
    lda.b $aa
    sec
    sbc.w #$9b41
    cmp.w #11
    bcs Exit
    phx
    asl a
    tax
    lda.l $62e480,x
    beq Pop
    jmp Phrase
Pop:
    plx
Exit:
    pla
    plp
    lda.b $22
    bit.b #$40
    rtl
Name:
    lda 12,s
    cmp.w #$feb8
    bne Exit
    lda 17,s
    cmp.w #$3dfd
    bne Exit
    lda 18,s
    cmp.w #$9b3d
    bne Exit
    lda 24,s
    cmp.w #$9b3c
    bne Exit
    lda 26,s
    cmp.w #$d1df
    bne Exit
    lda 27,s
    cmp.w #$c2d1
    bne Exit
    lda 9,s
    cmp.w #$f300
    beq Player
    sec
    sbc.w #$1480
    cmp.w #64
    bcs Exit
    bit.w #7
    bne Exit
    phx
    tax
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Pop
    bra Default
Player:
    lda.b $ac
    and.w #255
    cmp.w #$7e
    bne Exit
    lda.l $7ef300
    and.w #255
    cmp.w #$e6
    bcs Custom
    lda.l $7ef000
    and.w #255
    cmp.w #8
    bcs Exit
    asl a
    asl a
    asl a
    phx
    tax
    jsr IsDefault
    bcc Rejected
Default:
    lda.b $aa
    sec
    sbc 11,s
    dec a
    cmp.w #8
    bcs Rejected
    phx
    clc
    adc 1,s
    tax
    lda.l $62e4c0,x
    and.w #255
    plx
    beq Rejected
    bra First
Custom:
    phx
    ldx.w #0
Check:
    lda.l $7ef300,x
    and.w #255
    cmp.w #$50
    beq Pad
    cmp.w #$e6
    bcs Valid
    cmp.w #$51
    bcc Rejected
    cmp.w #$6b
    bcs Rejected
Valid:
    inx
    cpx.w #8
    bcc Check
    bra Ready
Pad:
    inx
    cpx.w #8
    beq Ready
    lda.l $7ef300,x
    and.w #255
    cmp.w #$50
    beq Pad
Rejected:
    jmp Pop
Ready:
    lda.b $aa
    sec
    sbc.w #$f300
    beq Rejected
    cmp.w #9
    bcs Rejected
    ldx.w #128
First:
    phy
    ldy.w #$0600
Render:
    phb
    pei ($62)
    pei ($64)
    pei ($66)
    pei ($68)
    pei ($6a)
    pei ($6c)
    pei ($6e)
    sta.b $6a
    stx.b $6c
    sty.b $6e
    stz.b $68
    ; Restore the two inner pixels in the left border tile as well.
    ; Some native first glyphs extend left of column 32.
    tya
    clc
    adc.w #$8430
    tay
    ldx.w #$e570
    lda.w #287
    .db $54,$7e,$62
    tya
    clc
    adc.w #224
    tay
    ldx.w #$e570
    lda.w #287
    .db $54,$7e,$62
Glyph:
    ldx.b $6c
    cpx.w #128
    bcc Static
    lda.l $7ef280,x
    and.w #255
    tax
    lda.l $c52d00,x
    bra Have
Static:
    lda.l $62e500,x
Have:
    and.w #255
    tax
    lda.b $68
    and.w #7
    sta.b $66
    lda.b $68
    and.w #$00f8
    asl a
    clc
    adc.b $6e
    tay
    lda.l $fa5a80,x
    and.w #255
    clc
    adc.b $68
    sta.b $68
    txa
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    jsr $e400
    tya
    clc
    adc.w #$01f0
    tay
    jsr $e400
    inc.b $6c
    dec.b $6a
    bne Glyph
    pla
    sta.b $6e
    pla
    sta.b $6c
    pla
    sta.b $6a
    pla
    sta.b $68
    pla
    sta.b $66
    pla
    sta.b $64
    pla
    sta.b $62
    plb
    ply
    jmp Pop
IsDefault:
    phx
    phy
    ldy.w #0
    sep #$20
Compare:
    lda.l $fd1480,x
    cmp.w $f300,y
    bne Different
    inx
    iny
    cpy.w #8
    bcc Compare
    sec
    bra Finish
Different:
    clc
Finish:
    rep #$20
    ply
    plx
    rts

; Replace the native line with the current prefix before the normal wait.
Phrase:
    phy
    phb
    tax
    ldy.w #$8e40
    lda.w #287
    .db $54,$7e,$62
    ldy.w #$9040
    lda.w #287
    .db $54,$7e,$62
    plb
    ply
    jmp Pop
