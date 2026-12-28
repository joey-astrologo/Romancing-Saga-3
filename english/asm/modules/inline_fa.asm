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
.DEFINE throne_farewell_Call_450000 $450000
.DEFINE dogwood_sylvan_Call_5E6C80 $5E6C80
.DEFINE bluebell_battle_Call_6E36A0 $6E36A0
.DEFINE bluebell_battle_Call_ED6090 $ED6090

; throne_farewell   $FA5B3A..$FA5B42
.ORG $5B3A
throne_farewell_FA5B3A:
    bne -52 ; to $FA5B08
    jml.l throne_farewell_Call_450000
    nop
    bne -63 ; to $FA5B04

; bluebell_battle   $FA5E16..$FA5E19
.ORG $5E16
bluebell_battle_FA5E16:
    jml.l bluebell_battle_Call_ED6090

; bluebell_battle   $FA5E55..$FA5E5E
.ORG $5E55
bluebell_battle_FA5E55:
    cpx.w #$2CE9
    bcc bluebell_battle_FA5E16
    cpx.w #$3274
    bcs dogwood_sylvan_FA5E7A

; bluebell_battle   $FA5E64..$FA5E71
.ORG $5E64
bluebell_battle_FA5E64:
    cpx.w #$2D9C
    beq Path_FA5E6E
    cpx.w #$2DC4
    bne -40 ; to $FA5E46
Path_FA5E6E:
    jml.l bluebell_battle_Call_6E36A0

; dogwood_sylvan   $FA5E7A..$FA5E7D
.ORG $5E7A
dogwood_sylvan_FA5E7A:
    jml.l dogwood_sylvan_Call_5E6C80
