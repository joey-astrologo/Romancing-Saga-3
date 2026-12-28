; Entry at 67:A330. A16 holds a template byte compared with FE.
; FE keeps the edited-name loop. Its first byte is always a letter.
; Match the original 21 slow ROM reads, 2 RAM reads and 1 internal
; cycle through A276, including the entry JMP. The NOP supplies
; the internal cycle previously used by BRA.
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
.ORG $a330
    bne Leader
Custom:
    ldy.w #0
    lda.w $f300,y
    and.w #$00ff
    nop
    cmp.w #$0050
    jmp $a277

; FF inside a variable row is the protagonist in the first party slot.
; Y is 8 outside a name. Hold the script cursor on FF until the end
; of the selected eight-byte English row. The next glyph uses the same
; pen as the rest of the line, including the final period.
Leader:
    lda.w $f300
    and.w #$00ff
    cmp.w #$00e6
    bcs Custom
    cpy.w #16
    bcs Done
    lda.w $f000
    and.w #$00ff
    cmp.w #8
    bcs Done
    asl a
    asl a
    asl a
    pha
    tya
    clc
    adc.b $01,s
    tax
    pla
    lda.l $69a5f8,x
    and.w #$00ff
    cmp.w #$00ff
    beq Done
    iny
    dec.b $78
    jmp $a2a2
Done:
    jmp $a282
