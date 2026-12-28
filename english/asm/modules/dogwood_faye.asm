; 5E:6C20. FF:ECDE arrives only with bank FD, index 1200 and Y = origin.
; The caller has already ruled out the existing 190B position.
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
.ORG $6c20
    cpy.w #$0a0b
    bne Native
    ldy.b $80
    cpy.w #4
    bne Native
    ldy.b $9e
    cpy.w #$15b5
    beq Draw
Native:
    jml $ffecc0
Draw:
; Python appends a verified copy of the installed upper Faye routine,
; changing only the two row destinations and the calibrated delay.
