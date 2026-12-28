; C2:D1DC battle script. Leave the existing Evil Ogre reader intact.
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
.ORG $b960
    lda.b $65
    cmp.b #$32
    beq Existing
    cmp.b #$15
    beq Start
    cmp.b #$33
    bcc Existing
    cmp.b #$46
    bcc Start
Existing:
    jml $feb6a5
Start:
    php
    rep #$20
    pha
    phx
    phy
    phb
    pei ($62)
    pei ($64)
    pei ($66)
    pei ($68)
    pei ($6a)
    pei ($6c)
    pei ($6e)
    pei ($aa)
    pei ($ac)
    pei ($b8)
    pei ($4b)
    and.w #255
    asl a
    tax
    lda.l $60b300,x
    tax
    lda.w #$0600
    sta.b $6e
    stz.b $68
    sep #$20
    lda.b #$7e
    pha
    plb
Read:
    rep #$20
    lda.l $600000,x
    and.w #255
    inx
    cmp.w #249
    bcs Command
    jsr Glyph
    jmp Read
Command:
    cmp.w #255
    bne More
    jmp Finish
More:
    cmp.w #254
    beq Wait
    cmp.w #253
    beq Hold
    cmp.w #252
    beq Next
    phx
    cmp.w #249
    bne Dynamic
    lda.w #$f300
    sta.b $aa
    sep #$20
    lda.b #$7e
    sta.b $ac
    lda.b #8
    sta.b $4b
    rep #$20
    jsr Hero
    bra Resume
Dynamic:
    jsr Name
Resume:
    ; Keep the variable name's original number of text ticks. The native
    ; counter measures from $AA in fixed-record mode.
    sep #$20
    lda.b $1e
    pha
    and.b #$ef
    sta.b $1e
    jsl $feb585
    rep #$20
    and.w #255
    tax
    sep #$20
    pla
    sta.b $1e
    cpx.w #0
    beq Counted
NameTick:
    jsr Tick
    dex
    bne NameTick
Counted:
    plx
    jmp Read
Next:
    lda.b $6e
    clc
    adc.w #$0400
    sta.b $6e
    stz.b $68
    jmp Read
Hold:
    sep #$20
    lda.l $600000,x
    inx
    sta.b $16
    phx
    jsl $fec17a
    plx
    jmp Read
Wait:
    jsr Tick
    jmp Read
Finish:
    pla
    sta.b $4b
    pla
    sta.b $b8
    pla
    sta.b $ac
    pla
    sta.b $aa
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
    plx
    pla
    plp
    rtl
Tick:
    sep #$20
    lda.b $22
    bit.b #$40
    bne Fast
    phx
    jsl $fec14e
    plx
Fast:
    rep #$20
    rts
Hero:
    lda.l $7ef300
    and.w #255
    cmp.w #$e6
    bcs Typed
    lda.l $7ef000
    and.w #7
    asl a
    asl a
    asl a
    tax
Default:
    lda.l $62e500,x
    and.w #255
    beq EndName
    jsr Glyph
    inx
    txa
    bit.w #7
    bne Default
    rts
Typed:
    ldx.w #0
Letter:
    lda.l $7ef300,x
    and.w #255
    cmp.w #$50
    beq EndName
    phx
    tax
    lda.l $c52d00,x
    and.w #255
    plx
    jsr Glyph
    inx
    cpx.w #8
    bcc Letter
EndName:
    rts
; Resolve the action or monster through the native substitution first.
Name:
    eor.w #251
    asl a
    sep #$20
    sta.w $0a3c
    jsl $c20943
    rep #$20
    lda.b $aa
    and.w #255
    asl a
    tax
    lda.l $60b100,x
    tax
Search:
    lda.l $600000,x
    and.w #255
    beq EndName
    sep #$20
    cmp.b $ab
    rep #$20
    beq Located
    inx
    inx
    inx
    bra Search
Located:
    lda.l $600001,x
    tax
Write:
    lda.l $600000,x
    and.w #255
    cmp.w #255
    beq EndName
    jsr Glyph
    inx
    bra Write
Glyph:
    phx
    tax
    lda.b $68
    and.w #7
    sta.b $66
    lda.b $68
    and.w #$f8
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
    jsr $be60
    tya
    clc
    adc.w #$01f0
    tay
    jsr $be60
    plx
    rts

; C2:CA85 presents the two Dream Eater replies in party balloons.
.ORG $bc00
    php
    rep #$20
    pha
    phx
    phy
    ldx.w #0
    lda.b $65
    and.w #255
    cmp.w #$36
    beq Paint
    ldx.w #8
Paint:
    phb
    rep #$20
    phx
    lda.b $7e
    and.w #$fe
    pha
    asl a
    asl a
    asl a
    sec
    sbc 1,s
    sta 1,s
    lda.l $60b401,x
    and.w #$ff
    clc
    adc 1,s
    and.w #$f8
    sta 1,s
    lda.b $7e
    and.w #$ff00
    ora 1,s
    asl a
    clc
    adc.w #$8200
    tay
    clc
    adc.w #$0200
    sta 1,s
    lda.l $60b404,x
    pha
    lda.l $60b406,x
    pha
    pha
    lda.l $60b402,x
    tax
    pla
    .db $54,$7e,$60
    pla
    plx
    ply
    .db $54,$7e,$60
    plx
    plb
    cpx.w #0
    bne Second
    ldx.w #3825
    bra Pace
Second:
    ldx.w #7810
Pace:
    dex
    bne Pace
    ply
    plx
    pla
    plp
    rtl
