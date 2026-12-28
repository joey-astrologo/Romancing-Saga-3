; Commander Mode uses FD addresses for both the list and the Flee redraw.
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
.ORG $8100
List:
    php
    rep #$20
    pha
    phx
    lda.b $aa
    cmp.w #$0140
    bcc Formation
    cmp.w #$9ad4
    beq Fusion
    plx
    pla
    plp
    jml $642c00
Fusion:
    ldx.w #$01b8
    bra Paint
Formation:
    tax
    bra Paint
.ORG $8140
Order:
    php
    rep #$20
    pha
    phx
    lda.b $aa
    sec
    sbc.w #$5780
    tax
    bra Paint
.ORG $8160
Heading:
    php
    rep #$20
    pha
    phx
    ldx.w #$0190
    lda.b $aa
    cmp.w #$9aef
    beq Paint
    ldx.w #$0198
    cmp.w #$9af5
    beq Paint
    ldx.w #$01a0
    cmp.w #$9afb
    beq Paint
    ldx.w #$01a8
Paint:
    lda.l $708404,x
    bne Known
    plx
    pla
    plp
    jml $feaada
Known:
    phy
    phb
    lda.l $708406,x
    pha
    lda.b $7e
    and.w #$ff00
    asl a
    clc
    adc.w #$8240
    tay
    clc
    adc.w #$0200
    pha
    lda.l $708402,x
    pha
    lda.l $708404,x
    pha
    pha
    lda.l $708400,x
    tax
    pla
    .db $54,$7e,$70
    pla
    plx
    ply
    .db $54,$7e,$70
    plx
Wait:
    dex
    bne Wait
    plb
    ply
    plx
    pla
    plp
    ; C2:E843 branches on the zero flag left by the native final PLX.
    ; Formation 0 must return zero when cancelling the Flee shortcut.
    lda.b $ac
    ldx.b $aa
    rtl

; The battle item table already has complete English rows for all 256 IDs.
.ORG $8200
ItemSize:
    jsl $feb585
    rep #$20
    pha
    phx
    jsr ItemIndex
    sep #$20
    lda.l $638200,x
    inc a
    cmp 3,s
    bcc SizeOK
    sta 3,s
SizeOK:
    plx
    rep #$20
    pla
    sep #$20
    rtl
ItemIndex:
    lda.b $46
    and.w #255
    asl a
    asl a
    asl a
    tax
    rts
.ORG $8240
Item:
    php
    rep #$20
    pha
    phx
    phy
    phb
    jsr ItemIndex
    lda.b $7e
    and.w #$ff00
    asl a
    clc
    adc.w #$8240
    tay
    lda.l $638204,x
    jsr Row
    lda.b $46
    and.w #255
    asl a
    tax
    lda.l $708600,x
    tax
ItemWait:
    dex
    bne ItemWait
    plb
    ply
    plx
    pla
    plp
    rtl
; Copy one tile pair at a time from the existing item notification font.
Row:
    tax
Loop:
    lda.l $630000,x
    beq End
    phx
    tax
    phy
    lda.w #15
    .db $54,$7e,$63
    tya
    clc
    adc.w #$01f0
    tay
    lda.w #15
    .db $54,$7e,$63
    pla
    clc
    adc.w #16
    tay
    plx
    inx
    inx
    bra Loop
End:
    rts

; The earlier shortcut only handles rows zero through four. Strategy also
; needs a faster draw to offset the wider window when R is pressed.
.ORG $8300
Flee:
    php
    rep #$20
    pha
    phx
    lda 9,s
    cmp.w #$35ba
    beq Quick
    lda.b $2a
    and.w #255
    cmp.w #5
    bcc Standard
    cmp.w #11
    bcs Standard
    xba
    asl a
    clc
    adc.w #$0404
    cmp.b $7e
    bne Standard
    ldx.w #3550
    bra Copy
Standard:
    plx
    pla
    plp
    jml $5e6800
Quick:
    ldx.w #700
Copy:
    phy
    phb
    lda.b $2a
    and.w #255
    xba
    asl a
    asl a
    clc
    adc.w #$8a30
    tay
Delay:
    dex
    bne Delay
    ldx.w #$6ac0
    lda.w #95
    .db $54,$7e,$5e
    tya
    clc
    adc.w #$01a0
    tay
    lda.w #95
    .db $54,$7e,$5e
    plb
    ply
    plx
    pla
    plp
    rtl
