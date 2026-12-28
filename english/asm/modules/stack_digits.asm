; Keep the shared shop branch and stock formatter for every other list.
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
.ORG 0
    lda.w $3d41
    cmp.b #$12
    bne Other
    jml $c5639f
Other:
    cmp.b #$14
    bne Fallback
    lda.b $00
    bne Fallback
    lda.b $0b
    cmp.b #$58
    bne Fallback
    lda.b $0e
    cmp.b #100
    bcs Fallback
    lda.b $45
    cmp.b #3
    bcc Fallback
    cmp.b #18
    bcc Render
Fallback:
    jml $c563d9
Render:
    lda.b $0e
    pha
    phk
    pea.w Formatted-1
    pea.w $2e7e
    jml $c5cba8
Formatted:
    pla
    php
    rep #$20
    phx
    phy
    phb
    and.w #255
    .REPT 7
        asl a
    .ENDR
    clc
    adc.w #$1000
    pha
    lda.b $45
    and.w #255
    sec
    sbc.w #3
    asl a
    asl a
    clc
    adc.w #$235c
    sta.w $3fd6,y
    inc a
    inc a
    sta.w $3fd8,y
    inc a
    inc a
    sta.w $3fda,y
    inc a
    inc a
    sta.w $3fdc,y
    lda.b $45
    and.w #255
    sec
    sbc.w #3
    and.w #6
    .REPT 6
        asl a
    .ENDR
    clc
    adc.w #$372c
    tay
    plx
    lda.w #127
    .db $54,$7e,$5e
    tya
    sec
    sbc.w #$372c
    sta.w $372a
    lda.b $45
    and.w #255
    cmp.w #11
    lda.w #$1ae0
    bcc First
    lda.w #$1be0
First:
    sta.w $3728
    plb
    ply
    plx
    plp
    jml $c563dc
