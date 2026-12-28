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
.DEFINE party_maple_Call_452A30_local $2A30
.DEFINE party_maple_Call_452A90_local $2A90
.DEFINE party_maple_Call_45DE2D_local $DE2D
.DEFINE shop_prompts_Call_45F960_local $F960
.DEFINE camp_supplies_Call_4515A0 $4515A0
.DEFINE camp_council_Call_453000 $453000
.DEFINE camp_elm_Call_454000 $454000
.DEFINE camp_elm_Call_454050 $454050
.DEFINE juniper_names_Call_455000 $455000
.DEFINE tavern_84c_Call_542300 $542300
.DEFINE camp_spaces_Call_550000 $550000
.DEFINE holly_monika_Call_555080 $555080
.DEFINE larch_levels_Call_5DFCBA $5DFCBA
.DEFINE party_maple_Call_EF3280 $EF3280

; camp_council   $45024E..$450253
.ORG $024E
camp_council_45024E:
    jml.l camp_council_Call_453000
    nop
    nop

; camp_supplies   $451060..$451065
.ORG $1060
camp_supplies_451060:
    jml.l camp_supplies_Call_4515A0
    nop
    nop

; juniper_names   $4510B4..$4510B7
.ORG $10B4
juniper_names_4510B4:
    jml.l juniper_names_Call_455000

; camp_elm   $451163..$451168
.ORG $1163
camp_elm_451163:
    jml.l camp_elm_Call_454050
    nop
    nop

; party_maple   $452A7C..$452A94
.ORG $2A7C
party_maple_452A7C:
    and.w #$00FF
    cmp.w #$00E6
    bcc Path_452A89
    jsr.w party_maple_Call_452A90_local
    bra Path_452A8C
Path_452A89:
    jsr.w party_maple_Call_45DE2D_local
Path_452A8C:
    ply
    plx
    plp
    rts
    jsl.l party_maple_Call_EF3280
    rts

; party_maple   $452AA0..$452AA9
.ORG $2AA0
party_maple_452AA0:
    lda.l $7EF000,x
    and.w #$00FF
    jmp.w party_maple_Call_452A30_local

; camp_elm   $453006..$45300F
.ORG $3006
camp_elm_453006:
    bcc 8 ; to $453010
    jml.l camp_elm_Call_454000
    nop
    nop
    nop
    nop

; holly_monika   $45305D..$453060
.ORG $305D
holly_monika_45305D:
    jml.l holly_monika_Call_555080

; tavern_84c   $455047..$45504A
.ORG $5047
tavern_84c_455047:
    jml.l tavern_84c_Call_542300

; camp_spaces   $455085..$45508E
.ORG $5085
camp_spaces_455085:
    cmp.w #$0852
    bcc 45 ; to $4550B7
    jml.l camp_spaces_Call_550000
    nop

; larch_levels   $45630A..$45630D
.ORG $630A
larch_levels_45630A:
    jml.l larch_levels_Call_5DFCBA

; shop_prompts   $45A69E..$45A6A0
.ORG $A69E
shop_prompts_45A69E:
    jsr.w shop_prompts_Call_45F960_local
