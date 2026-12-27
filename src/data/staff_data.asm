; Staff interludes and cards. D7 relative addresses are always words.
.DEFINE StaffEmptyEnemy $FFFF
.DEFINE StaffUnusedSlot $FF
.DEFINE StaffCardEnd $FF
.BANK 23 SLOT 0

; Five six-byte party objects are created from each record.
.ORG $EA3C
.SECTION "StaffDemos" FORCE
StaffDemos:
; Interlude 1
    .DW 0  ; scene
    .DB 1, 66  ; formation, backdrop
    .DB 12, 3, 28, 8, 21  ; actor IDs
    .DB 0  ; option
    .DW 143, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 2
    .DW 0  ; scene
    .DB 2, 16  ; formation, backdrop
    .DB 3, 23, 18, 19, 20  ; actor IDs
    .DB 0  ; option
    .DW 201, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 3
    .DW 0  ; scene
    .DB 0, 1  ; formation, backdrop
    .DB 8, 5, 10, 17, 29  ; actor IDs
    .DB 0  ; option
    .DW 43, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 4
    .DW 0  ; scene
    .DB 5, 45  ; formation, backdrop
    .DB 28, 10, 17, 1, 0  ; actor IDs
    .DB 0  ; option
    .DW 263, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 5
    .DW 0  ; scene
    .DB 7, 69  ; formation, backdrop
    .DB 21, 26, 17, 27, 29  ; actor IDs
    .DB 0  ; option
    .DW 107, 108, 109, 110, 111  ; enemy IDs
; Interlude 6
    .DW 0  ; scene
    .DB 10, 66  ; formation, backdrop
    .DB 1, 0, 4, 5, 18  ; actor IDs
    .DB 8  ; option
    .DW 11, 11, 11, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 7
    .DW 0  ; scene
    .DB 6, 24  ; formation, backdrop
    .DB 11, 26, 24, 6, 18  ; actor IDs
    .DB 5  ; option
    .DW 121, 120, 120, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 8
    .DW 0  ; scene
    .DB 3, 18  ; formation, backdrop
    .DB 2, 12, 3, 23, 18  ; actor IDs
    .DB 0  ; option
    .DW 158, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 9
    .DW 0  ; scene
    .DB 2, 31  ; formation, backdrop
    .DB 23, 7, 20, 4, 22  ; actor IDs
    .DB 8  ; option
    .DW 255, 253, 254, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 10
    .DW 0  ; scene
    .DB 3, 22  ; formation, backdrop
    .DB 4, 20, 25, 0, 1  ; actor IDs
    .DB 0  ; option
    .DW 289, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 11
    .DW 0  ; scene
    .DB 1, 29  ; formation, backdrop
    .DB 7, 2, 0, 9, 20  ; actor IDs
    .DB 0  ; option
    .DW 28, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 12
    .DW 0  ; scene
    .DB 3, 10  ; formation, backdrop
    .DB 28, 8, 7, 9, 26  ; actor IDs
    .DB 5  ; option
    .DW 202, 200, 196, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 13
    .DW 0  ; scene
    .DB 10, 0  ; formation, backdrop
    .DB 155, 18, 16, 22, 19  ; actor IDs
    .DB 0  ; option
    .DW 15, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 14
    .DW 0  ; scene
    .DB 6, 9  ; formation, backdrop
    .DB 16, 15, 10, 2, 7  ; actor IDs
    .DB 0  ; option
    .DW 292, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 15
    .DW 0  ; scene
    .DB 8, 25  ; formation, backdrop
    .DB 10, 23, 20, 19, 8  ; actor IDs
    .DB 0  ; option
    .DW 251, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 16
    .DW 0  ; scene
    .DB 6, 4  ; formation, backdrop
    .DB 18, 5, 0, 15, 25  ; actor IDs
    .DB 5  ; option
    .DW 234, 235, 233, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
; Interlude 17
    .DW 0  ; scene
    .DB 5, 65  ; formation, backdrop
    .DB 25, 18, 3, 24, 15  ; actor IDs
    .DB 0  ; option
    .DW 169, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy, StaffEmptyEnemy  ; enemy IDs
StaffDemosEnd:
.ENDS

; Commands for the same seventeen scenes.
.ORG $EB90
.SECTION "StaffActions" FORCE
StaffActions:
; Interlude 1
    .DB 2  ; command
    .DB 0, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 1, 160  ; count, argument
    .DB 48, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 2
    .DB 4  ; command
    .DB 0, 1, 2, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 3, 4  ; count, argument
    .DB 8, 30, 57, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 3
    .DB 2  ; command
    .DB 0, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 1, 101  ; count, argument
    .DB 25, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 4
    .DB 2  ; command
    .DB 0, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 1, 185  ; count, argument
    .DB 66, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 5
    .DB 5  ; command
    .DB 0, 3, 4, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 3, 0  ; count, argument
    .DB 128, 129, 131, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 1  ; all enemies
; Interlude 6
    .DB 2  ; command
    .DB 0, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 1, 205  ; count, argument
    .DB StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 7
    .DB 4  ; command
    .DB 0, 1, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 2, 25  ; count, argument
    .DB StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 8
    .DB 4  ; command
    .DB 1, 2, 3, 4, StaffUnusedSlot  ; sources
    .DB 4, 8  ; count, argument
    .DB StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 9
    .DB 2  ; command
    .DB 0, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 1, 180  ; count, argument
    .DB 62, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 10
    .DB 2  ; command
    .DB 0, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 1, 124  ; count, argument
    .DB 35, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 11
    .DB 2  ; command
    .DB 0, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 1, 84  ; count, argument
    .DB 8, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 12
    .DB 4  ; command
    .DB 1, 2, 3, 4, StaffUnusedSlot  ; sources
    .DB 4, 9  ; count, argument
    .DB 22, 22, 22, 22, StaffUnusedSlot  ; per-source fields
    .DB 1  ; all enemies
; Interlude 13
    .DB 2  ; command
    .DB 0, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 1, 120  ; count, argument
    .DB 31, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 14
    .DB 2  ; command
    .DB 0, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 1, 183  ; count, argument
    .DB 8, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 15
    .DB 2  ; command
    .DB 0, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 1, 207  ; count, argument
    .DB StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 16
    .DB 4  ; command
    .DB 0, 1, 2, 3, 4  ; sources
    .DB 5, 13  ; count, argument
    .DB StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
; Interlude 17
    .DB 5  ; command
    .DB 0, 3, 4, StaffUnusedSlot, StaffUnusedSlot  ; sources
    .DB 3, 3  ; count, argument
    .DB 132, 129, 133, StaffUnusedSlot, StaffUnusedSlot  ; per-source fields
    .DB 0  ; all enemies
StaffActionsEnd:
.ENDS

; Bytes, source offset in 7F, destination word in VRAM.
.ORG $EC7E
.SECTION "EndTransfers" FORCE
EndTransfers:
    .DW 9216, 32768, 0
    .DW 8192, 16384, 16384
    .DW 2048, 8192, 30720
    .DW 2560, 10240, 12288
    .DW 2048, 6144, 9216
EndTransfersEnd:
.ENDS

; OAM low table. X, Y, tile, attributes.
.ORG $EC9C
.SECTION "EndObjects" FORCE
EndObjects:
    .DB 108, 120, 35, 56
    .DB 116, 120, 36, 56
    .DB 108, 128, 39, 56
    .DB 116, 128, 40, 56
    .DB 108, 112, 30, 56
    .DB 116, 112, 31, 56
    .DB 124, 112, 33, 56
    .DB 132, 112, 34, 56
    .DB 124, 120, 37, 56
    .DB 132, 120, 38, 56
    .DB 124, 128, 41, 56
    .DB 132, 128, 42, 56
    .DB 124, 136, 45, 56
    .DB 132, 136, 46, 56
    .DB 140, 128, 43, 56
    .DB 140, 136, 47, 56
    .DB 132, 144, 51, 56
    .DB 140, 144, 52, 56
    .DB 124, 144, 50, 56
    .DB 124, 152, 55, 56
    .DB 132, 152, 56, 56
    .DB 140, 152, 57, 56
    .DB 124, 160, 60, 56
    .DB 132, 160, 61, 56
    .DB 108, 152, 53, 56
    .DB 116, 152, 54, 56
    .DB 108, 160, 58, 56
    .DB 116, 160, 59, 56
    .DB 100, 136, 44, 56
    .DB 100, 144, 48, 56
    .DB 108, 144, 49, 56
EndObjectsEnd:
.ENDS

; Each pointer names one FF-terminated list.
.ORG $ED18
.SECTION "StaffPageIndex" FORCE
StaffPageIndex:
    .DW StaffCard01
    .DW StaffCard02
    .DW StaffCard03
    .DW StaffCard04
    .DW StaffCard05
    .DW StaffCard06
    .DW StaffCard07
    .DW StaffCard08
    .DW StaffCard09
    .DW StaffCard10
    .DW StaffCard11
    .DW StaffCard12
    .DW StaffCard13
    .DW StaffCard14
    .DW StaffCard15
    .DW StaffCard16
    .DW StaffCard17
    .DW StaffCard18
StaffPageIndexEnd:
.ENDS

; String IDs 53..58 decimal are skipped.
.ORG $ED3C
.SECTION "StaffCards" FORCE
StaffCards:
StaffCard01:
    .DB 0, 1, StaffCardEnd
StaffCard02:
    .DB 2, 3, StaffCardEnd
StaffCard03:
    .DB 4, 5, 6, StaffCardEnd
StaffCard04:
    .DB 7, 8, 9, StaffCardEnd
StaffCard05:
    .DB 10, 11, 12, 13, StaffCardEnd
StaffCard06:
    .DB 14, 15, 16, 17, 18, StaffCardEnd
StaffCard07:
    .DB 19, 20, 21, 22, StaffCardEnd
StaffCard08:
    .DB 23, 24, 25, 26, StaffCardEnd
StaffCard09:
    .DB 27, 28, 29, StaffCardEnd
StaffCard10:
    .DB 30, 31, 32, StaffCardEnd
StaffCard11:
    .DB 33, 34, 35, 36, StaffCardEnd
StaffCard12:
    .DB 37, 38, 39, StaffCardEnd
StaffCard13:
    .DB 40, 41, 42, 43, StaffCardEnd
StaffCard14:
    .DB 44, 45, 46, 47, StaffCardEnd
StaffCard15:
    .DB 48, 49, 50, 51, 52, StaffCardEnd
StaffCard16:
    .DB 59, 60, StaffCardEnd
StaffCard17:
    .DB 61, 62, 63, 64, StaffCardEnd
StaffCard18:
    .DB 65, 66, 67, 68, StaffCardEnd
StaffCardsEnd:
.ENDS

; Top then left per displayed string, in tiles. Index continues across pages.
.ORG $ED8D
.SECTION "StaffPositions" FORCE
StaffPositions:
    .DB 10, 6  ; line 0
    .DB 16, 11  ; line 1
    .DB 10, 8  ; line 2
    .DB 16, 11  ; line 3
    .DB 8, 14  ; line 4
    .DB 14, 5  ; line 5
    .DB 17, 5  ; line 6
    .DB 8, 13  ; line 7
    .DB 14, 2  ; line 8
    .DB 17, 2  ; line 9
    .DB 7, 9  ; line 10
    .DB 13, 5  ; line 11
    .DB 16, 5  ; line 12
    .DB 19, 5  ; line 13
    .DB 6, 13  ; line 14
    .DB 10, 3  ; line 15
    .DB 13, 3  ; line 16
    .DB 16, 3  ; line 17
    .DB 19, 3  ; line 18
    .DB 7, 7  ; line 19
    .DB 13, 2  ; line 20
    .DB 16, 2  ; line 21
    .DB 19, 2  ; line 22
    .DB 7, 7  ; line 23
    .DB 13, 4  ; line 24
    .DB 16, 4  ; line 25
    .DB 19, 4  ; line 26
    .DB 8, 4  ; line 27
    .DB 14, 1  ; line 28
    .DB 17, 1  ; line 29
    .DB 8, 4  ; line 30
    .DB 14, 2  ; line 31
    .DB 17, 2  ; line 32
    .DB 7, 4  ; line 33
    .DB 13, 1  ; line 34
    .DB 16, 1  ; line 35
    .DB 19, 1  ; line 36
    .DB 8, 4  ; line 37
    .DB 14, 5  ; line 38
    .DB 17, 5  ; line 39
    .DB 7, 12  ; line 40
    .DB 13, 2  ; line 41
    .DB 16, 2  ; line 42
    .DB 19, 2  ; line 43
    .DB 7, 7  ; line 44
    .DB 13, 4  ; line 45
    .DB 16, 4  ; line 46
    .DB 19, 4  ; line 47
    .DB 7, 12  ; line 48
    .DB 13, 10  ; line 49
    .DB 16, 10  ; line 50
    .DB 19, 10  ; line 51
    .DB 22, 10  ; line 52
    .DB 10, 9  ; line 53
    .DB 16, 11  ; line 54
    .DB 7, 14  ; line 55
    .DB 13, 11  ; line 56
    .DB 16, 11  ; line 57
    .DB 19, 11  ; line 58
    .DB 8, 6  ; line 59
    .DB 10, 6  ; line 60
    .DB 12, 6  ; line 61
    .DB 17, 10  ; line 62
StaffPositionsEnd:
.ENDS
