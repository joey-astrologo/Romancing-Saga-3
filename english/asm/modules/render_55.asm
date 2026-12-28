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
.DEFINE sycamore_Call_556180_local $6180
.DEFINE holly_monika_Call_555009 $555009

; holly_monika   $555080..$55508A
.ORG $5080
holly_monika_555080:
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    jml.l holly_monika_Call_555009

; sycamore   $556A40..$556A60
.ORG $6A40
sycamore_556A40:
    stz.w $D363
    stz.w $D361
    ldx.w #$0020
Path_556A49:
    stz.w $D33F,x
    dex
    dex
    bpl Path_556A49
    cmp.w #$0055
    beq Path_556A5E
    cmp.w #$0053
    bra Path_556A5A
Path_556A5A:
    bra Path_556A5C
Path_556A5C:
    nop
    rtl
Path_556A5E:
    jmp.w sycamore_Call_556180_local
