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
.DEFINE chive_commands_Call_6AA400_local $A400
.DEFINE chive_commands_Call_6AA420_local $A420
.DEFINE mint_commands_Call_6AA5AC_local $A5AC
.DEFINE jasmine_cancel_Call_687200 $687200
.DEFINE chervil_julian_Call_6A2590 $6A2590
.DEFINE chervil_julian_Call_6A25F0 $6A25F0
.DEFINE cumin_sisters_Call_6A3640 $6A3640

; cumin_sisters   $6A33A9..$6A33AC
.ORG $33A9
cumin_sisters_6A33A9:
    jml.l cumin_sisters_Call_6A3640

; chive_commands   $6A9023..$6A9031
.ORG $9023
chive_commands_6A9023:
    beq Path_6A9028
    jmp.w chive_commands_Call_6AA400_local
Path_6A9028:
    nop
    phx
    ldx.w #$9870
    bra 21 ; to $6A9044
    jmp.w chive_commands_Call_6AA420_local

; mint_commands   $6A9150..$6A9152
.ORG $9150
mint_commands_6A9150:
    jmp.w mint_commands_Call_6AA5AC_local

; jasmine_cancel   $6A915A..$6A915D
.ORG $915A
jasmine_cancel_6A915A:
    jml.l jasmine_cancel_Call_687200

; chervil_julian   $6AA930..$6AA937
.ORG $A930
chervil_julian_6AA930:
    cmp.w #$0481
    bne chervil_julian_6AA9B2
    lda.w $D51B

; chervil_julian   $6AA9B2..$6AA9B5
.ORG $A9B2
chervil_julian_6AA9B2:
    jml.l chervil_julian_Call_6A2590

; chervil_julian   $6AA9B8..$6AA9BB
.ORG $A9B8
chervil_julian_6AA9B8:
    jml.l chervil_julian_Call_6A25F0
