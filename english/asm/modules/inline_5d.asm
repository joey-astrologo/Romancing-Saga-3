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
.DEFINE chervil_julian_Call_5DC00F_local $C00F
.DEFINE anise_menu_Call_4B8000 $4B8000
.DEFINE saffron_pidona_Call_5D1A30 $5D1A30
.DEFINE basil_sinon_Call_5D3040 $5D3040
.DEFINE basil_sinon_Call_5D3100 $5D3100
.DEFINE pidona_home_Call_5D5403 $5D5403
.DEFINE thyme_kitchen_Call_5D6040 $5D6040
.DEFINE thyme_kitchen_Call_5D60C0 $5D60C0
.DEFINE thyme_kitchen_Call_5D60C3 $5D60C3
.DEFINE catalpa_Call_5DE600 $5DE600
.DEFINE saffron_Call_5E4200 $5E4200
.DEFINE clove_Call_5EC000 $5EC000
.DEFINE dill_Call_674400 $674400
.DEFINE dill_Call_679040 $679040
.DEFINE dill_Call_679600 $679600
.DEFINE fennel_rows_Call_688600 $688600
.DEFINE pidona_home_Call_6B0460 $6B0460
.DEFINE thyme_kitchen_Call_6B0500 $6B0500

; saffron   $5D1067..$5D106A
.ORG $1067
saffron_5D1067:
    jml.l saffron_Call_5E4200

; saffron_pidona   $5D10D5..$5D10D8
.ORG $10D5
saffron_pidona_5D10D5:
    jml.l saffron_pidona_Call_5D1A30

; pidona_home   $5D1A22..$5D1A2E
.ORG $1A22
pidona_home_5D1A22:
    bit.w #$B8BF
    beq Path_5D1A2B
    jml.l pidona_home_Call_5D5403
Path_5D1A2B:
    jml.l pidona_home_Call_6B0460

; basil_sinon   $5D1A97..$5D1A9A
.ORG $1A97
basil_sinon_5D1A97:
    jml.l basil_sinon_Call_5D3100

; thyme_kitchen   $5D3068..$5D306B
.ORG $3068
thyme_kitchen_5D3068:
    jml.l thyme_kitchen_Call_5D6040

; thyme_kitchen   $5D30ED..$5D30FD
.ORG $30ED
thyme_kitchen_5D30ED:
    jml.l thyme_kitchen_Call_5D60C0
    bit.w #$B8BF
    beq Path_5D30FA
    jml.l thyme_kitchen_Call_5D60C3
Path_5D30FA:
    jml.l thyme_kitchen_Call_6B0500

; dill   $5D33C3..$5D33C6
.ORG $33C3
dill_5D33C3:
    jml.l dill_Call_679600

; fennel_rows   $5D4177..$5D417A
.ORG $4177
fennel_rows_5D4177:
    jml.l fennel_rows_Call_688600

; basil_sinon   $5D5476..$5D5479
.ORG $5476
basil_sinon_5D5476:
    jml.l basil_sinon_Call_5D3040

; dill   $5D60B0..$5D60B3
.ORG $60B0
dill_5D60B0:
    jml.l dill_Call_679040

; dill   $5D7AB1..$5D7AB4
.ORG $7AB1
dill_5D7AB1:
    jml.l dill_Call_674400

; chervil_julian   $5D80C6..$5D80C8
.ORG $80C6
chervil_julian_5D80C6:
    jmp.w chervil_julian_Call_5DC00F_local

; anise_menu   $5D905A..$5D905D
.ORG $905A
anise_menu_5D905A:
    jml.l anise_menu_Call_4B8000

; sequoia_formations   $5DA36B..$5DA36F
.ORG $A36B
sequoia_formations_5DA36B:
    and.w #$00FF
    dec a
    dec a

; catalpa   $5DD01F..$5DD022
.ORG $D01F
catalpa_5DD01F:
    jml.l catalpa_Call_5DE600

; clove   $5DE675..$5DE678
.ORG $E675
clove_5DE675:
    jml.l clove_Call_5EC000

; hawthorn_selector   $5DFB42..$5DFB4B
.ORG $FB42
hawthorn_selector_5DFB42:
    lda.b $D6
    cmp.b #$03
    bit.b #$00
    rep #$20
    bcs 43 ; to $5DFB77
