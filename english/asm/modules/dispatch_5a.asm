; English rendering and dispatch routines, grouped by original program bank.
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
.DEFINE Camping_Call_5CCD00 $5CCD00

; Camping   $5A6000..$5A6027
.ORG $6000
Camping_5A6000:
    sep #$20
    lda.b $00
    bne Path_5A6025
    phb
    phx
    phy
    rep #$20
    ldx.w #$6100
    ldy.w #$30A8
    lda.w #$00BF
    mvn $5A,$7E
    ldy.w #$35A8
    lda.w #$003F
    mvn $5A,$7E
    jml.l Camping_Call_5CCD00
    nop
Path_5A6025:
    ; Taken before REP above, with an 8-bit accumulator.
    lda.b #$01
    rtl
