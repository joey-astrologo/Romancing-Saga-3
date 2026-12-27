; Service 08 uses ten IDs per selector. FF terminates a short offer list.
; Selectors 20..27 additionally require recipe unlocks.
.DEFINE NoOffer $FF
.BANK 62 SLOT 0
.ORG $97C8
.SECTION "ShopStock" FORCE
ShopStock:
    .DB $1E, $43, $90, $A8, $C0, $00, $E0, $E5, NoOffer, NoOffer  ; selector 00
    .DB $1E, $43, $90, $A8, $AB, $C0, $58, $00, NoOffer, NoOffer  ; selector 01
    .DB $09, $14, $30, $31, $32, $60, $B0, $B8, $50, $00  ; selector 02
    .DB $09, $15, $31, $44, $61, $52, $01, $04, $EC, NoOffer  ; selector 03
    .DB $1F, $32, $3A, $61, $52, $E2, NoOffer, NoOffer, NoOffer, NoOffer  ; selector 04
    .DB $15, $3A, $44, $60, $B1, $B8, $A0, $51, $01, $03  ; selector 05
    .DB $43, $91, $AB, $C0, $00, $E0, NoOffer, NoOffer, NoOffer, NoOffer  ; selector 06
    .DB $08, $1E, $43, $98, $A8, $59, $00, $E0, $E5, NoOffer  ; selector 07
    .DB $3E, $44, $92, $98, $E6, $01, $03, NoOffer, NoOffer, NoOffer  ; selector 08
    .DB $E1, $E7, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer  ; selector 09
    .DB $98, $E5, $E6, $06, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer  ; selector 0A
    .DB $09, $15, $3A, $90, $50, $C0, $CF, $00, NoOffer, NoOffer  ; selector 0B
    .DB $0A, $3A, $44, $62, $BA, $01, $03, NoOffer, NoOffer, NoOffer  ; selector 0C
    .DB $1F, $32, $3A, $61, $52, $E2, $D7, NoOffer, NoOffer, NoOffer  ; selector 0D
    .DB $0A, $32, $61, $52, $01, $03, NoOffer, NoOffer, NoOffer, NoOffer  ; selector 0E
    .DB $08, $14, $39, $60, $61, $B1, $B8, $51, $01, NoOffer  ; selector 0F
    .DB $29, $97, $04, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer  ; selector 10
    .DB $0B, $1E, $44, $91, $B3, $C0, $58, $00, $01, NoOffer  ; selector 11
    .DB $08, $09, $0A, $14, $15, $30, $31, $32, NoOffer, NoOffer  ; selector 12
    .DB $60, $61, $62, $50, $51, $52, $B1, $B9, NoOffer, NoOffer  ; selector 13
    .DB $58, $59, $99, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer  ; selector 14
    .DB $43, $44, $45, $0B, $90, $92, $00, $E0, $E5, $04  ; selector 15
    .DB $19, $1F, $45, $60, $B3, $C0, $01, $04, $E0, $E1  ; selector 16
    .DB $19, $69, $99, $AA, $E2, $01, $04, NoOffer, NoOffer, NoOffer  ; selector 17
    .DB $1F, $32, $3A, $61, $52, $E2, $94, NoOffer, NoOffer, NoOffer  ; selector 18
    .DB $00, $01, $03, $04, $E0, $E1, $E5, $E6, NoOffer, NoOffer  ; selector 19
    .DB $00, $08, $14, $1E, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer, NoOffer  ; selector 1A
    .DB $00, $08, $14, $1E, $30, $3A, $44, $50, NoOffer, NoOffer  ; selector 1B
    .DB $00, $08, $14, $1E, $30, $3A, $44, $50, NoOffer, NoOffer  ; selector 1C
    .DB $00, $08, $14, $1E, $30, $3A, $44, $50, NoOffer, NoOffer  ; selector 1D
    .DB $00, $08, $14, $1E, $30, $3A, $44, $50, NoOffer, NoOffer  ; selector 1E
    .DB $00, $08, $14, $1E, $30, $3A, $44, $50, NoOffer, NoOffer  ; selector 1F
    .DB $3B, $17, $35, $0C, $1C, $3C, $49, $21, $2B, NoOffer  ; selector 20
    .DB $33, $10, $37, $47, $18, $3D, $20, $4A, $11, NoOffer  ; selector 21
    .DB $B4, $C5, $64, $A1, $D9, $B5, $5D, $CB, NoOffer, NoOffer  ; selector 22
    .DB $95, $BB, $B6, $AF, $54, $5A, $65, $C6, NoOffer, NoOffer  ; selector 23
    .DB $A6, $96, $63, $CC, $59, $6A, $A3, NoOffer, NoOffer, NoOffer  ; selector 24
    .DB $00, $08, $14, $1E, $30, $3A, $44, $50, NoOffer, NoOffer  ; selector 25
    .DB $00, $08, $14, $1E, $30, $3A, $44, $50, NoOffer, NoOffer  ; selector 26
    .DB $00, $08, $14, $1E, $30, $3A, $44, $50, NoOffer, NoOffer  ; selector 27
ShopStockEnd:
.ENDS

; Purchase price by item ID. Sales use the integer part of half.
; The FF position contains FFFF and is outside the offered list.
.DEFINE NoShopPrice $FFFF
.BANK 62 SLOT 0
.ORG $9958
.SECTION "ShopPrices" FORCE
ShopPrices:
    .DW 30, 200, 500, 250, 150, 500, 250, 9999  ; IDs 00..07
    .DW 100, 600, 4000, 400, 2000, 1000, 2000, 5000  ; IDs 08..0F
    .DW 9999, 9999, 8000, 10, 200, 850, 9999, 500  ; IDs 10..17
    .DW 4500, 2000, 7000, 10, 600, 6660, 85, 1600  ; IDs 18..1F
    .DW 6400, 4000, 800, 4800, 4600, 1332, 80, 1800  ; IDs 20..27
    .DW 770, 20, 2700, 4000, 10, 2000, 2000, 5000  ; IDs 28..2F
    .DW 90, 450, 5000, 2300, 10, 1000, 1400, 9999  ; IDs 30..37
    .DW 10, 250, 4600, 500, 1000, 7000, 2400, 8000  ; IDs 38..3F
    .DW 9000, 10, 9999, 55, 580, 3900, 2000, 2400  ; IDs 40..47
    .DW 3600, 1600, 8600, 8400, 10, 10, 10, 1000  ; IDs 48..4F
    .DW 80, 300, 1200, 450, 1600, 6000, 9999, 1332  ; IDs 50..57
    .DW 60, 240, 1000, 40, 120, 2000, 3000, 1800  ; IDs 58..5F
    .DW 550, 1000, 2200, 6000, 1800, 5500, 1332, 9000  ; IDs 60..67
    .DW 3000, 9999, 9999, 10, 10, 10, 10, 10  ; IDs 68..6F
    .DW 10, 10, 10, 500, 750, 1500, 100, 2  ; IDs 70..77
    .DW 10, 10, 10, 10, 10, 10, 10, 10  ; IDs 78..7F
    .DW 10, 10, 10, 10, 10, 10, 10, 10  ; IDs 80..87
    .DW 3000, 10, 10, 10, 10, 10, 10, 10  ; IDs 88..8F
    .DW 180, 430, 2400, 10, 10, 2000, 8000, 1400  ; IDs 90..97
    .DW 1200, 2600, 4100, 4400, 4300, 4200, 10, 10  ; IDs 98..9F
    .DW 2700, 4000, 3500, 9999, 9000, 6000, 7000, 10  ; IDs A0..A7
    .DW 70, 90, 380, 440, 10, 1000, 640, 1800  ; IDs A8..AF
    .DW 150, 560, 1, 240, 400, 1000, 1500, 10  ; IDs B0..B7
    .DW 200, 900, 800, 1200, 1600, 1800, 10, 10  ; IDs B8..BF
    .DW 80, 980, 100, 2000, 2600, 800, 3000, 10  ; IDs C0..C7
    .DW 10, 10, 10, 3000, 8000, 10, 10, 2500  ; IDs C8..CF
    .DW 20, 10, 10, 10, 10, 10, 10, 9999  ; IDs D0..D7
    .DW 5000, 10, 10, 10, 500, 1000, 1, 800  ; IDs D8..DF
    .DW 200, 500, 1200, 400, 700, 240, 380, 980  ; IDs E0..E7
    .DW 1000, 4000, 10, 10, 500, 10, 10, 10  ; IDs E8..EF
    .DW 20, 20, 20, 1600, 1, 1, 10, 10  ; IDs F0..F7
    .DW 10, 10, 10, 10, 10, 10, 10, NoShopPrice  ; IDs F8..FF
ShopPricesEnd:
.ENDS
