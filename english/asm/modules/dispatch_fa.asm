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
.DEFINE thyme_aligned_Call_5EDB80 $5EDB80
.DEFINE thyme_aligned_Call_FFE0CB $FFE0CB

; thyme_aligned   $FA57E0..$FA5828
.ORG $57E0
thyme_aligned_FA57E0:
    rep #$20
    lda.b $AA
    cmp.w #$2CD4
    bne Path_FA581C
    lda.b $9E
    cmp.w #$156A
    bne Path_FA5810
Path_FA57F0:
    lda.b $AC
    and.w #$00FF
    cmp.w #$00FD
    bne Path_FA580C
    lda.b $7E
    cmp.w #$0105
    bne Path_FA580C
    lda.b $80
    cmp.w #$0003
    bne Path_FA580C
    lda.w #$0005
    rtl
Path_FA580C:
    jml.l thyme_aligned_Call_FFE0CB
Path_FA5810:
    cmp.w #$1579
    beq Path_FA57F0
    cmp.w #$154C
    bne Path_FA580C
    bra Path_FA57F0
Path_FA581C:
    jml.l thyme_aligned_Call_5EDB80
Path_FA5820:
    dex
    bne Path_FA5820
    plb
    ply
    plx
    pla
    plp
    rtl
