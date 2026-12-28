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
.DEFINE throne_confession_Call_555F40_local $5F40
.DEFINE throne_hair_Call_557C00_local $7C00
.DEFINE camp_spaces_Call_55A35D_local $A35D
.DEFINE pidona_workshop_Call_55D180_local $D180
.DEFINE throne_exile_Call_537A10 $537A10
.DEFINE throne_farewell_Call_537B40 $537B40
.DEFINE camp_spaces_Call_542400 $542400
.DEFINE throne_sisters_Call_556D00 $556D00
.DEFINE throne_sisters_Call_556D60 $556D60
.DEFINE throne_farewell_Call_557800 $557800
.DEFINE throne_farewell_Call_557CA0 $557CA0

; throne_farewell   $550075..$55008A
.ORG $0075
throne_farewell_550075:
    cmp.w #$0B69
    bne Path_55007E
    jml.l throne_farewell_Call_557800
Path_55007E:
    cmp.w #$0B66
    bne Path_550087
    jml.l throne_farewell_Call_557CA0
Path_550087:
    jml.l throne_farewell_Call_537B40

; holly_monika   $555035..$555038
.ORG $5035
holly_monika_555035:
    lda.l $555100,x

; throne_sisters   $556034..$556038
.ORG $6034
throne_sisters_556034:
    jml.l throne_sisters_Call_556D00
    nop

; pidona_workshop   $556070..$556072
.ORG $6070
pidona_workshop_556070:
    jmp.w pidona_workshop_Call_55D180_local

; throne_sisters   $55619F..$5561A3
.ORG $619F
throne_sisters_55619F:
    jml.l throne_sisters_Call_556D60
    nop

; throne_exile   $55771B..$55771E
.ORG $771B
throne_exile_55771B:
    jml.l throne_exile_Call_537A10

; throne_hair   $5577F7..$5577F9
.ORG $77F7
throne_hair_5577F7:
    jmp.w throne_hair_Call_557C00_local

; throne_confession   $557BF0..$557BF2
.ORG $7BF0
throne_confession_557BF0:
    jmp.w throne_confession_Call_555F40_local

; camp_spaces   $55A26F..$55A275
.ORG $A26F
camp_spaces_55A26F:
    jsl.l camp_spaces_Call_542400
    nop
    nop
    nop

; camp_spaces   $55A311..$55A315
.ORG $A311
camp_spaces_55A311:
    jmp.w camp_spaces_Call_55A35D_local
    nop
    nop
