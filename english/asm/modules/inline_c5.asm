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
.DEFINE party_maple_Call_C52A95_local $2A95
.DEFINE help_merge_Call_C52FEE_local $2FEE
.DEFINE help_merge_Call_456000 $456000
.DEFINE party_maple_Call_5D9000 $5D9000
.DEFINE party_maple_Call_EF3280 $EF3280
.DEFINE creation_maple_Call_EF33F0 $EF33F0
.DEFINE party_maple_Call_EF3B40 $EF3B40

; creation_maple   $C52963..$C52968
.ORG $2963
creation_maple_C52963:
    jsl.l creation_maple_Call_EF33F0
    plp
    rts

; creation_maple   $C52979..$C5297A
.ORG $2979
creation_maple_C52979:
    bra creation_maple_C52963

; help_merge   $C52993..$C5299C
.ORG $2993
help_merge_C52993:
    jsl.l help_merge_Call_456000
    bcc Path_C5299A
    rts
Path_C5299A:
    jmp.w help_merge_Call_C52FEE_local

; party_maple   $C52A50..$C52A55
.ORG $2A50
party_maple_C52A50:
    jsl.l party_maple_Call_EF3B40
    bra 54 ; to $C52A8C

; party_maple   $C52A84..$C52A8B
.ORG $2A84
party_maple_C52A84:
    jsr.w party_maple_C52A90
    bra 3 ; to $C52A8C
    jsr.w party_maple_Call_C52A95_local

; party_maple   $C52A90..$C52A99
.ORG $2A90
party_maple_C52A90:
    jsl.l party_maple_Call_EF3280
    rts
    jsl.l party_maple_Call_5D9000
    rts

; field_build   $C5F9C7..$C5F9D5
.ORG $F9C7
field_build_C5F9C7:
    lda.b #$01
    sta.l $00420B
    lda.b $00
    beq Path_C5F9D4
    lda.b #$01
    rts
Path_C5F9D4:
    rep #$20

; field_build   $C5FFB4..$C5FFB7
.ORG $FFB4
field_build_C5FFB4:
    lda.l $D7EE10,x
