; Same-cycle misses at the two dispatch ranges used in the forest and Loanne.
; First 100 bytes go at FA:5E16, last two routines at 5E:62C0 and 5E:62D0.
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
Small:
    cpx.w #$2860
    beq Linden
    plp
    jml $feaada
; Original entry at FA:5E20.
Entry:
    php
    cpx.w #$3616
    bcc Low
    beq Wide
    cpx.w #$3846
    beq Wide
    cpx.w #$3828
    beq Wide
    cpx.w #$37a6
    beq Wide
    cpx.w #$3788
    beq Willow
    cpx.w #$363e
    beq Willow
    ; Formerly CPX #$380A / BEQ. Keep $3738 on a five-cycle miss.
    cpx.w #$3792
    bcs Extended
Native:
    plp
    jml $feaada
Wide:
    plp
    jml $ffe013
Willow:
    plp
    jml $f99f15
Low:
    cpx.w #$28b0
    beq Wide
    cpx.w #$34cc
    beq Linden
    cpx.w #$3260
    beq Linden
    ; Both nonmatching paths take eleven cycles across the last two pairs.
    cpx.w #$2cd4
    bcc Small
    cpx.w #$2cdf
    bcs Native
    jml $5e62d0
Linden:
    jml $ed5e7d
Extended:
    jml $5e62c0

.ORG $80
    cpx.w #$380a
    bne New
    plp
    jml $f99f15
New:
    ; Status is already pushed. Skip the PHP in battle_response.
    jmp $6201
.ORG $90
    cpx.w #$2cd4
    bne Last
    jml $ed5e7d
Last:
    cpx.w #$2cde
    beq Draw
    jmp $6210
Draw:
    jmp $6215
