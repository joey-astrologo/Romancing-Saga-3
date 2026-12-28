; Two bank-local menu hooks and one far battle hook. The packer extracts
; each fragment separately and checks the unused gap between them.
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
.ORG $2E80
Help:
    ; The Commands shop reader indexes a table relative to D6:A400.
    ; Enter it only on the expected source address and measured row length.
    php
    phx
    lda.b $77
    cmp.b #$fd
    bne NativeHelp
    rep #$20
    lda.b $75
    cmp.w #$64e8
    beq First
    cmp.w #$64f5
    bne NativeHelp
    sep #$20
    lda.b $06
    cmp.b #7
    bne NativeHelp
    ldx.w #$0a16
    jmp $f96c
First:
    sep #$20
    lda.b $06
    cmp.b #11
    bne NativeHelp
    ldx.w #$0a00
    jmp $f96c
NativeHelp:
    plx
    plp
    jmp $de03

.ORG $2EC0
Name:
    ; D7A3 draws ten cells for each fixed-length technique name record.
    php
    phx
    rep #$20
    lda.b $75
    cmp.w #$29f0
    bne NativeName
    sep #$20
    lda.b $77
    cmp.b #$fd
    bne NativeName
    ldx.w #$0a24
    jmp $f96c
NativeName:
    plx
    plp
    jmp $de2d

.ORG $EE40
Call:
    ; Match the original five-glyph bubble after its width is established.
    ; Reserve enough time for the English tile copy by skipping the first
    ; one-byte glyph during temporary staging. Restore the pointer afterward.
    php
    rep #$20
    pha
    lda.b $aa
    cmp.w #$29f0
    bne Original
    lda.b $7e
    cmp.w #$0f15
    bne Original
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Original
    lda.b $80
    cmp.b #7
    bne Original
    rep #$20
    inc.b $aa
    pla
    plp
    jsl $feaada
    php
    rep #$20
    pha
    dec.b $aa
    phx
    ldx.w #158
Copy:
    lda.l $ffeec0,x
    sta.l $7ea110,x
    lda.l $ffef60,x
    sta.l $7ea310,x
    dex
    dex
    bpl Copy
    plx
    pla
    plp
    rtl
Original:
    rep #$20
    pla
    plp
    jml $feaada
