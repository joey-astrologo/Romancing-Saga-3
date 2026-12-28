; Replace two five-byte call sites in the field actor selector.
; A8 = slot. Keep original handler for other menu commands.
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
.ORG $FB00
Entry:
    sta.b $06
    php
    jsr Allowed
    bcc OriginalEntry
    sep #$20
    jsl $5DF95A
    jsr $F8C8
    jsr $F8C8
    plp
    rtl
OriginalEntry:
    plp
    pea.w $2E7E
    jml $C52E45
.ORG $FB20
Next:
    sta.b $06
    php
    jsr Allowed
    bcc OriginalSwitch
    plp
    jml $5DF95A
OriginalSwitch:
    plp
    pea.w $2E7E
    jml $C52E70
.ORG $FB40
Allowed:
    phx
    phy
    rep #$20
    lda.b $D6
    and.w #255
    bne Unsupported
    lda.l $7EF319
    and.w #255
    beq Unsupported
    cmp.w #7
    bcs Unsupported
    tay
    ldx.w #0
Loop:
    lda.l $7EF002,x
    and.w #255
    cmp.w #28
    bcs Unsupported
    txa
    clc
    adc.w #128
    tax
    dey
    bne Loop
    ply
    plx
    sec
    rts
Unsupported:
    ply
    plx
    clc
    rts
