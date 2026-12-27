; FE:31AA indexes current score minus target, clamped to -10..10.
; Counts are thresholds compared against a table byte plus one.
.BANK 62 SLOT 0
.ORG $31AA
.SECTION "GrowthThresholds" FORCE
GrowthThresholds:
    .DB 100, 90, 80, 70, 60, 60, 50  ; -10 through -4
    .DB 40, 36, 32, 16, 8, 5, 3  ; -3 through 3
    .DB 2, 1, 1, 1, 1, 0, 0  ; 4 through 10
GrowthThresholdsEnd:
.ENDS

; One record per actor ID. Row break separates the five weapon
; and six school affinities from the other fields. 0B/0C are
; skipped by this award routine. 0D/0E enable WP/JP, 0F biases HP.
.DEFINE GrowthDisabled $FF
.BANK 62 SLOT 0
.ORG $31BF
.SECTION "GrowthAffinities" FORCE
GrowthAffinities:
; ID 00
    .DB 3, 1, 2, 1, 0, 0, 0, 0, 0, 2, 0
    .DB GrowthDisabled, 3, 3, 2, 3
; ID 01
    .DB 1, 3, 1, 0, 3, 0, 0, 1, 0, 0, 1
    .DB GrowthDisabled, 0, 4, 1, 3
; ID 02
    .DB 1, 1, 1, 2, 1, 2, 3, 2, 2, 1, 3
    .DB GrowthDisabled, 0, 3, 3, 0
; ID 03
    .DB 1, 1, 1, 1, 1, 0, 0, 1, 1, 3, 0
    .DB GrowthDisabled, 4, 1, 4, 2
; ID 04
    .DB 3, 1, 2, 0, 1, 3, 0, 0, 0, 1, 0
    .DB GrowthDisabled, 5, 2, 2, 3
; ID 05
    .DB 1, 0, 2, 1, 0, 0, 0, 0, 0, 4, 0
    .DB GrowthDisabled, 8, 3, 3, 2
; ID 06
    .DB 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 4
    .DB GrowthDisabled, 1, 4, 4, 1
; ID 07
    .DB 2, 1, 2, 1, 1, 0, 2, 0, 0, 0, 1
    .DB GrowthDisabled, 2, 3, 2, 2
; ID 08
    .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .DB GrowthDisabled, 0, 0, 0, GrowthDisabled
; ID 09
    .DB 3, 2, 3, 1, 1, 3, 1, 1, 1, 3, 0
    .DB GrowthDisabled, 0, 3, 3, 1
; ID 0A
    .DB 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 0
    .DB GrowthDisabled, 0, 0, 3, 0
; ID 0B
    .DB 3, 2, 1, 1, 1, 0, 0, 0, 0, 1, 0
    .DB GrowthDisabled, 0, 2, 1, 3
; ID 0C
    .DB 2, 0, 2, 2, 1, 0, 0, 1, 0, 2, 0
    .DB GrowthDisabled, 0, 3, 3, 2
; ID 0D
    .DB 2, 0, 3, 1, 1, 0, 0, 0, 0, 1, 0
    .DB GrowthDisabled, 0, 2, 2, 2
; ID 0E
    .DB 1, 0, 4, 0, 0, 1, 0, 1, 1, 3, 0
    .DB GrowthDisabled, 0, 1, 1, 3
; ID 0F
    .DB 0, 0, 0, 0, 0, 2, 1, 2, 1, 0, 4
    .DB GrowthDisabled, 0, 0, 1, 0
; ID 10
    .DB 2, 1, 2, 1, 0, 0, 0, 0, 0, 0, 0
    .DB GrowthDisabled, 2, 3, 2, 2
; ID 11
    .DB 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0
    .DB GrowthDisabled, 0, 1, 1, 2
; ID 12
    .DB 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 2
    .DB GrowthDisabled, 0, 4, 0, 0
; ID 13
    .DB 1, 1, 1, 1, 3, 2, 0, 2, 0, 0, 0
    .DB GrowthDisabled, 0, 4, 1, 3
; ID 14
    .DB 0, 0, 0, 0, 0, 0, 0, 0, 5, 0, 2
    .DB GrowthDisabled, 0, 0, 4, 0
; ID 15
    .DB 0, 1, 1, 4, 0, 0, 0, 0, 0, 0, 1
    .DB GrowthDisabled, 0, 2, 1, 2
; ID 16
    .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .DB GrowthDisabled, 3, 0, 0, 0
; ID 17
    .DB 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0
    .DB GrowthDisabled, 0, 0, 3, 1
; ID 18
    .DB 0, 0, 0, 0, 0, 3, 1, 1, 1, 0, 0
    .DB GrowthDisabled, 0, 0, 1, 1
; ID 19
    .DB 0, 3, 2, 0, 1, 0, 0, 2, 0, 0, 0
    .DB GrowthDisabled, 0, 4, 0, 3
; ID 1A
    .DB 1, 2, 1, 2, 1, 0, 0, 0, 2, 0, 2
    .DB GrowthDisabled, 3, 1, 0, 2
; ID 1B
    .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .DB GrowthDisabled, 0, 0, 0, 0
; ID 1C
    .DB 1, 1, 4, 3, 1, 0, 0, 0, 0, 1, 1
    .DB GrowthDisabled, 0, 0, 0, 1
; ID 1D
    .DB 1, 1, 0, 0, 0, 0, 0, 0, 3, 0, 0
    .DB GrowthDisabled, 0, 0, 3, 2
; ID 1E
    .DB 1, 1, 1, 0, 4, 0, 0, 0, 0, 0, 0
    .DB GrowthDisabled, 0, 2, 0, 4
; ID 1F
    .DB 0, 2, 0, 0, 1, 0, 0, 0, 4, 0, 0
    .DB GrowthDisabled, 0, 1, 4, 2
; ID 20
    .DB 3, 2, 3, 1, 1, 3, 1, 1, 1, 3, 0
    .DB GrowthDisabled, 0, 3, 3, 1
; ID 21
    .DB 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 2
    .DB GrowthDisabled, 0, 4, 0, 1
; ID 22
    .DB 0, 1, 1, 1, 1, 0, 0, 0, 0, 2, 0
    .DB GrowthDisabled, 0, 4, 0, 1
; ID 23
    .DB 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 4
    .DB GrowthDisabled, 0, 4, 0, 1
; ID 24
    .DB 0, 1, 1, 1, 1, 0, 0, 0, 0, 2, 0
    .DB GrowthDisabled, 0, 4, 0, 1
; ID 25
    .DB 0, 1, 1, 1, 1, 0, 0, 0, 0, 2, 0
    .DB GrowthDisabled, 0, 4, 0, 1
; ID 26
    .DB 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 2
    .DB GrowthDisabled, 0, 4, 0, 1
; ID 27
    .DB 0, 1, 1, 1, 1, 0, 0, 0, 0, 2, 0
    .DB GrowthDisabled, 0, 4, 0, 1
; ID 28
    .DB 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 2
    .DB GrowthDisabled, 0, 4, 0, 1
; ID 29
    .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .DB GrowthDisabled, 0, 0, 0, 0
; ID 2A
    .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .DB GrowthDisabled, 0, 0, 0, 0
; ID 2B
    .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .DB GrowthDisabled, 0, 0, 0, 0
; ID 2C
    .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .DB GrowthDisabled, 0, 0, 0, 0
; ID 2D
    .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .DB GrowthDisabled, 0, 0, 0, 0
; ID 2E
    .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .DB GrowthDisabled, 0, 0, 0, 0
; ID 2F
    .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .DB GrowthDisabled, 0, 0, 0, 0
GrowthAffinitiesEnd:
.ENDS

; Actor field 32 selects a permutation. Apply in order with
; threshold deductions after qualifying gains.
.DEFINE GrowHP 15
.DEFINE GrowJP 14
.DEFINE GrowWP 13
.BANK 62 SLOT 0
.ORG $34BF
.SECTION "GrowthOrders" FORCE
GrowthOrders:
; Order 0
    .DB 0, GrowHP, GrowWP, 2, 1, GrowJP, 3, 4
    .DB 9, 10, 5, 6, 7, 8, 12, 11
; Order 1
    .DB GrowHP, 2, 0, GrowWP, 3, 9, 10, 1
    .DB 4, GrowJP, 5, 6, 7, 8, 12, 11
; Order 2
    .DB 9, 10, GrowHP, 2, 12, GrowJP, GrowWP, 0
    .DB 5, 6, 7, 8, 3, 4, 1, 11
; Order 3
    .DB GrowHP, 4, GrowWP, 1, 2, GrowJP, 0, 3
    .DB 5, 6, 7, 8, 9, 10, 12, 11
; Order 4
    .DB 3, GrowWP, GrowJP, GrowHP, 2, 9, 10, 5
    .DB 6, 7, 8, 0, 12, 4, 1, 11
; Order 5
    .DB GrowJP, 5, 6, 7, 8, 3, GrowHP, 9
    .DB 10, GrowWP, 2, 12, 0, 1, 4, 11
; Order 6
    .DB 12, GrowHP, GrowWP, 2, 0, GrowJP, 3, 9
    .DB 10, 1, 4, 5, 6, 7, 8, 11
; Order 7
    .DB GrowWP, GrowJP, 0, GrowHP, 5, 6, 7, 8
    .DB 3, 9, 10, 2, 1, 4, 12, 11
GrowthOrdersEnd:
.ENDS
