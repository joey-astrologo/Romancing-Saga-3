; Companion code for the relocated Chestnut packet builder.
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
.ORG $D180
Render:
    phk
    pea.w Back-1
    pea.w $2e7e
    jml $c5cba8
Back:
    rts

; Shield previews start one cell left of the weapon/armor rows.
; The dash path skips numeric defense, so a lone Evade packet has
; to occupy the first cache record or the terminator hides it.
.ORG $D190
Shield:
    cmp.w #$56b5
    beq First
    cmp.w #$56f5
    bne None
    lda.w $3c02
    and.w #$00ff
    cmp.w #$00ff
    beq First
    jmp $d12f
First:
    jmp $d135
None:
    rts
