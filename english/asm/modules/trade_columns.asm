; Reassign the existing 16-pixel pairs on the static table heading row.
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
.ORG $3f00
Map:
    lda.b $2a
    and.w #255
    beq Business
    cmp.w #5
    beq Items
    bra Upload
Business:
    phx
    ldx.w #60
Loop:
    lda.l $6c3f80,x
    sta.w $65c2,x
    dex
    dex
    bpl Loop
    plx
    bra Upload
Items:
    phx
    ldx.w #26
ItemLoop:
    lda.l $6c3fc0,x
    sta.w $65ca,x
    dex
    dex
    bpl ItemLoop
    plx
Upload:
    lda.w #$6400
    sta.b $dc
    jml $c49921

.ORG $3f50
Highlight:
    lda.l $c49a0b,x
    asl a
    tay
    and.w #$3f
    ldx.w #5
    cmp.w #$24
    bne Set
    inx
Set:
    jml $c497b5
.ORG $3f68
; Message 137 includes its own word boundary. Other effects still use
; the original particle helper until their individual speakers are mapped.
Meeting:
    lda.b $4f
    and.w #255
    cmp.w #12
    bne Other
    jml $c44cc8
Other:
    lda.w #59
    pea $4cc1
    jml $c43aa8
