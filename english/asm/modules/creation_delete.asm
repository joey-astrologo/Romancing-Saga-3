; Creation keyboard B, entered with A8, XY16 and DBR=7E.
; The caller decrements 3D89 and writes 50 to the vacated byte.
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
.ORG $ed08
    ldy.w #0
    lda.w $f300
    cmp.b #$50
    beq Done
    cmp.b #$e6
    bcs Done
    phx
    rep #$20
    lda.w $3d84
    and.w #255
    cmp.w #8
    bcs Exit
    asl a
    asl a
    asl a
    tax
    ; The first two bytes identify every original default. A manually
    ; entered name has an uppercase marker at the head of the field.
    lda.w $f300
    cmp.l $fd1480,x
    bne Exit
    sep #$20
Copy:
    lda.l $c529a0,x
    cmp.b #$50
    beq Save
    sta.w $f300,y
    inx
    iny
    cpy.w #8
    bcc Copy
Save:
    tya
    sta.w $3d89
Exit:
    sep #$20
    plx
    ldy.w #0
Done:
    sty.b $10
    rtl
