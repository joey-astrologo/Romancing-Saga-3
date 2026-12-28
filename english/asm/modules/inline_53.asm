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
.DEFINE throne_resolve_Call_536F80_local $6F80
.DEFINE throne_farewell_Call_537A00_local $7A00
.DEFINE throne_promise_Call_537AC0_local $7AC0
.DEFINE army_next_Call_533800 $533800
.DEFINE army_next_Call_533900 $533900
.DEFINE juniper_merge_Call_534600 $534600
.DEFINE parsley_dialogue_Call_536D80 $536D80
.DEFINE juniper_merge_Call_537000 $537000
.DEFINE rosemary_cry_Call_53CA00 $53CA00
.DEFINE throne_farewell_Call_557700 $557700
.DEFINE hibiscus_Call_5D31F0 $5D31F0
.DEFINE catalpa_Call_5D8000 $5D8000
.DEFINE clove_Call_5EC100 $5EC100
.DEFINE rosemary_pub_party_Call_691000 $691000
.DEFINE huang_Call_691194 $691194
.DEFINE pidona_home_Call_6B0800 $6B0800

; army_next   $532C55..$532C58
.ORG $2C55
army_next_532C55:
    jml.l army_next_Call_533900

; army_next   $532D3D..$532D40
.ORG $2D3D
army_next_532D3D:
    jml.l army_next_Call_533800

; parsley_dialogue   $53383B..$53383E
.ORG $383B
parsley_dialogue_53383B:
    jml.l parsley_dialogue_Call_536D80

; juniper_merge   $533978..$53397B
.ORG $3978
juniper_merge_533978:
    jml.l juniper_merge_Call_534600

; juniper_merge   $534627..$53462A
.ORG $4627
juniper_merge_534627:
    jml.l juniper_merge_Call_537000

; clove   $53471C..$53471F
.ORG $471C
clove_53471C:
    jml.l clove_Call_5EC100

; throne_farewell   $536070..$536076
.ORG $6070
throne_farewell_536070:
    jml.l throne_farewell_Call_557700
    jmp.w throne_farewell_Call_537A00_local

; rosemary_cry   $536DE5..$536DE8
.ORG $6DE5
rosemary_cry_536DE5:
    jml.l rosemary_cry_Call_53CA00

; hibiscus   $536FBD..$536FC2
.ORG $6FBD
hibiscus_536FBD:
    jml.l hibiscus_Call_5D31F0
    ; Last two bytes of the old JML $5D8090, superseded by Lobelia.
    .DW $5D80

; catalpa   $537027..$53702A
.ORG $7027
catalpa_537027:
    jml.l catalpa_Call_5D8000

; huang   $537A05..$537A08
.ORG $7A05
huang_537A05:
    jml.l huang_Call_691194

; rosemary_pub_party   $537A1D..$537A20
.ORG $7A1D
rosemary_pub_party_537A1D:
    jml.l rosemary_pub_party_Call_691000

; throne_promise   $537A2E..$537A31
.ORG $7A2E
throne_promise_537A2E:
    jmp.w throne_promise_Call_537AC0_local
    nop

; throne_resolve   $537AFF..$537B01
.ORG $7AFF
throne_resolve_537AFF:
    jmp.w throne_resolve_Call_536F80_local

; pidona_home   $53CA3F..$53CA42
.ORG $CA3F
pidona_home_53CA3F:
    jml.l pidona_home_Call_6B0800
