; Legend object layouts. Reader at FF:3647.
.BANK 63 SLOT 0
.ORG $36F9
.SECTION "LegendObjectLayouts" FORCE
LegendObjectLayouts:
    .DW $3715
    .DW $374B
    .DW $3765
    .DW $378F
    .DW $37B1
    .DW $37BD
    .DW $37C7
    .DW $37E9
    .DW $381F
    .DW $3831
    .DW $3845
    .DW $3867
    .DW $387B
    .DW $388F
LegendObjectLayoutsEnd:
.ENDS

; Five centered objects. Reader at FF:4490.
.BANK 63 SLOT 0
.ORG $4463
.SECTION "LegendBurst" FORCE
LegendBurst:
    .DW $0080, $0080, $3000, $0003
    .DW $0080, $0080, $3000, $0004
    .DW $0080, $0080, $3000, $0005
    .DW $0080, $0080, $3000, $0006
    .DW $0080, $0080, $3000, $0007
LegendBurstEnd:
.ENDS

; Rotated scroll wave. Reader at FF:47EF.
.BANK 63 SLOT 0
.ORG $482B
.SECTION "LegendWaveY" FORCE
LegendWaveY:
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0000
    .DW $0000
    .DW $0000
    .DW $0000
    .DW $0000
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0001
    .DW $0000
    .DW $0000
    .DW $0000
    .DW $0000
    .DW $0000
LegendWaveYEnd:
.ENDS

; Five moving objects. Reader at FF:50B7.
.BANK 63 SLOT 0
.ORG $50E1
.SECTION "LegendSpread" FORCE
LegendSpread:
    .DW $0000, $0000, $3000, $0003
    .DW $FFF8, $FFF8, $3000, $0004
    .DW $FFF8, $FFF8, $3000, $0005
    .DW $FFF0, $FFF0, $3000, $0006
    .DW $FFE0, $FFE0, $3000, $0007
LegendSpreadEnd:
.ENDS

; Elliptical motion. Reader at FF:5575.
.BANK 63 SLOT 0
.ORG $5393
.SECTION "LegendOrbit" FORCE
LegendOrbit:
    .DW $0020, $0050, $0800, $0000, $FFF8, $FFD0, $001C
    .DW $0040, $0040, $0000, $0001, $FFF0, $FFF0, $0037
    .DW $0080, $0040, $0600, $0002, $FFEC, $FFF0, $0053
    .DW $00C0, $0040, $0600, $0003, $FFF0, $FFF0, $006E
    .DW $0020, $0040, $0600, $0004, $FFE8, $FFF8, $008A
    .DW $0060, $0040, $0E00, $0005, $FFF8, $FFF4, $00A5
    .DW $00A0, $0040, $0C00, $0006, $FFF8, $FFE0, $00C1
    .DW $00E0, $0040, $0000, $0007, $FFF8, $FFD0, $00DC
    .DW $0020, $00C0, $0000, $0008, $FFF8, $FFEC, $00F8
    .DW $0040, $0080, $0600, $0009, $FFF0, $FFF0, $0113
    .DW $0080, $0080, $0400, $000A, $FFF0, $FFF0, $012E
    .DW $00C0, $0080, $0E00, $000B, $FFF0, $FFF0, $0149
    .DW $00E0, $0080, $0A00, $000C, $FFF0, $FFF0, $0000
LegendOrbitEnd:
.ENDS

; Two title rows. Reader at FF:6553.
.BANK 63 SLOT 0
.ORG $650B
.SECTION "TitleExtraRows" FORCE
TitleExtraRows:
    .DW $0960, $0961, $0962, $0963, $0964, $0965, $0966, $0967, $0968, $0969, $096A
    .DW $096B, $096C, $096D, $096E, $096F, $0970, $0971, $0972, $0973, $0974, $0975
TitleExtraRowsEnd:
.ENDS

; Legend overlay layouts. Reader at FF:8564.
.BANK 63 SLOT 0
.ORG $8609
.SECTION "LegendOverlayLayouts" FORCE
LegendOverlayLayouts:
    .DW $8619
    .DW $869B
    .DW $86CF
    .DW $8701
    .DW $870B
    .DW $872D
    .DW $874F
    .DW $8799
LegendOverlayLayoutsEnd:
.ENDS
