; Spare end of the former fixed bid renderer. DB = 7E, AXY16.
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
.ORG $3c0d
Town:
    cmp.w #523
    beq LongHelp
    jmp $3aa8
LongHelp:
    jsr $3aa8
    lda.w #$300
    sta.b $bf
    ldx.w #$8c50
    jml $6c20c0
.ORG $3c25
CallGroup:
    pha
    ldx.w #$8c68
    jsr $3be5
    pla
    and.w #255
    clc
    rts
