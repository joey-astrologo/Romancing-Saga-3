; Byte samples widened to HDMA words. Reader C1:0756.
.BANK 1 SLOT 0
.ORG $0818
.SECTION "EnvironmentHorizontal" FORCE
EnvironmentHorizontal:
    .DB $07, $06, $06, $05, $05, $04, $04, $03
    .DB $03, $02, $02, $01, $01, $01, $00, $00
    .DB $00, $00, $01, $01, $01, $02, $02, $03
    .DB $03, $04, $04, $05, $05, $06, $06, $07
EnvironmentHorizontalEnd:
.ENDS

; Byte samples widened to HDMA words. Reader C1:076F.
.BANK 1 SLOT 0
.ORG $0838
.SECTION "EnvironmentPairs" FORCE
EnvironmentPairs:
    .DB $02, $02, $02, $01, $01, $01, $01, $00
    .DB $00, $00, $01, $01, $01, $01, $02, $02
    .DB $02, $02, $02, $01, $01, $01, $01, $00
    .DB $00, $00, $01, $01, $01, $01, $02, $02
EnvironmentPairsEnd:
.ENDS

; Byte samples widened to HDMA words. Reader C1:0788.
.BANK 1 SLOT 0
.ORG $0858
.SECTION "EnvironmentVertical" FORCE
EnvironmentVertical:
    .DB $03, $03, $02, $02, $02, $01, $01, $00
    .DB $00, $01, $01, $02, $02, $02, $03, $03
    .DB $03, $03, $02, $02, $02, $01, $01, $00
    .DB $00, $01, $01, $02, $02, $02, $03, $03
EnvironmentVerticalEnd:
.ENDS

; Byte samples widened to HDMA words. Reader C1:0953.
.BANK 1 SLOT 0
.ORG $0A13
.SECTION "BackdropLargeWave" FORCE
BackdropLargeWave:
    .DB $10, $14, $18, $1B, $1D, $1E, $1F, $1F
    .DB $1F, $1F, $1E, $1D, $1B, $18, $14, $10
    .DB $0C, $08, $05, $03, $02, $01, $00, $00
    .DB $00, $00, $01, $02, $03, $05, $08, $0C
BackdropLargeWaveEnd:
.ENDS

; Byte samples widened to HDMA words. Reader C1:095D.
.BANK 1 SLOT 0
.ORG $0A33
.SECTION "BackdropSmallWave" FORCE
BackdropSmallWave:
    .DB $06, $06, $05, $05, $05, $04, $04, $04
    .DB $03, $03, $03, $02, $02, $01, $01, $00
    .DB $00, $01, $01, $02, $02, $03, $03, $03
    .DB $04, $04, $04, $05, $05, $05, $06, $06
BackdropSmallWaveEnd:
.ENDS

; Byte samples widened to HDMA words. Reader C1:0971.
.BANK 1 SLOT 0
.ORG $0A53
.SECTION "BackdropLevelBands" FORCE
BackdropLevelBands:
    .DB $00, $00, $00, $00, $00, $00, $00, $00
    .DB $00, $00, $00, $00, $00, $00, $00, $00
    .DB $00, $00, $00, $00, $00, $00, $00, $00
    .DB $00, $00, $00, $00, $00, $00, $00, $00
BackdropLevelBandsEnd:
.ENDS

; Byte samples widened to HDMA words. Reader C1:0967.
.BANK 1 SLOT 0
.ORG $0A73
.SECTION "BackdropFineWave" FORCE
BackdropFineWave:
    .DB $04, $04, $04, $03, $03, $03, $02, $02
    .DB $02, $02, $01, $01, $01, $01, $00, $00
    .DB $00, $00, $01, $01, $01, $01, $02, $02
    .DB $02, $02, $03, $03, $03, $04, $04, $04
BackdropFineWaveEnd:
.ENDS

; Signed BG1 X and Y increments for each sixteen-frame interval. Reader C1:CB15.
.BANK 1 SLOT 0
.ORG $CDE0
.SECTION "BackdropDrift" FORCE
BackdropDrift:
    .DB $00, $F8
    .DB $01, $F8
    .DB $01, $F8
    .DB $02, $F7
    .DB $02, $F7
    .DB $03, $F7
    .DB $03, $F7
    .DB $04, $F7
    .DB $04, $F7
    .DB $05, $F7
    .DB $05, $F7
    .DB $06, $F7
    .DB $06, $F7
    .DB $07, $F7
    .DB $08, $F7
    .DB $08, $F7
    .DB $09, $F7
    .DB $09, $F7
    .DB $0A, $F7
    .DB $0A, $F8
    .DB $0B, $F8
    .DB $0B, $F8
    .DB $0C, $F8
    .DB $0C, $F8
    .DB $0D, $F9
    .DB $0D, $F9
    .DB $0E, $F9
    .DB $0E, $F9
    .DB $0E, $FA
    .DB $0F, $FA
    .DB $0F, $FA
    .DB $10, $FB
    .DB $10, $FB
    .DB $10, $FC
    .DB $10, $FC
    .DB $11, $FC
    .DB $11, $FD
    .DB $11, $FD
    .DB $11, $FE
    .DB $11, $FE
    .DB $12, $FF
    .DB $12, $FF
    .DB $12, $FF
    .DB $12, $00
    .DB $11, $00
    .DB $11, $01
    .DB $11, $01
    .DB $11, $02
    .DB $11, $02
    .DB $11, $03
    .DB $10, $03
    .DB $10, $03
    .DB $10, $04
    .DB $10, $04
    .DB $0F, $04
    .DB $0F, $05
    .DB $0E, $05
    .DB $0E, $06
    .DB $0E, $06
    .DB $0D, $06
    .DB $0D, $06
    .DB $0C, $07
    .DB $0C, $07
    .DB $0B, $07
    .DB $0B, $07
    .DB $0A, $07
    .DB $0A, $08
    .DB $09, $08
    .DB $09, $08
    .DB $08, $08
    .DB $08, $08
    .DB $07, $08
    .DB $06, $08
    .DB $06, $08
    .DB $05, $08
    .DB $05, $08
    .DB $04, $08
    .DB $04, $08
    .DB $03, $08
    .DB $03, $08
    .DB $02, $08
    .DB $02, $07
    .DB $01, $07
    .DB $01, $07
    .DB $00, $07
    .DB $00, $07
    .DB $FF, $06
    .DB $FF, $06
    .DB $FE, $06
    .DB $FE, $06
    .DB $FE, $05
    .DB $FD, $05
    .DB $FD, $05
    .DB $FD, $04
    .DB $FC, $04
    .DB $FC, $04
    .DB $FC, $03
    .DB $FB, $03
    .DB $FB, $03
    .DB $FB, $02
    .DB $FB, $02
    .DB $FB, $01
    .DB $FB, $01
    .DB $FB, $01
    .DB $FB, $00
    .DB $FB, $00
    .DB $FB, $00
    .DB $FB, $FF
    .DB $FB, $FF
    .DB $FB, $FE
    .DB $FB, $FE
    .DB $FB, $FE
    .DB $FB, $FD
    .DB $FB, $FD
    .DB $FB, $FC
    .DB $FB, $FC
    .DB $FC, $FC
    .DB $FC, $FB
    .DB $FC, $FB
    .DB $FD, $FB
    .DB $FD, $FA
    .DB $FD, $FA
    .DB $FE, $FA
    .DB $FE, $F9
    .DB $FE, $F9
    .DB $FF, $F9
    .DB $FF, $F9
    .DB $00, $F8
BackdropDriftEnd:
.ENDS
