; BG2 horizontal offsets at C5:0DA8.
.BANK 5 SLOT 0
.ORG $0D41
.SECTION "AtlasWaveX" FORCE
AtlasWaveX:
    .DB $00, $00, $00, $00, $00, $00, $01, $01, $01, $01, $01, $01, $01, $01, $00, $00
AtlasWaveXEnd:
.ENDS

; BG2 vertical magnitudes at C5:0DE9.
.BANK 5 SLOT 0
.ORG $0D51
.SECTION "AtlasWaveY" FORCE
AtlasWaveY:
    .DB $02, $03, $03, $02, $02, $02, $01, $01, $01, $00, $00, $01, $01, $01, $02, $02
AtlasWaveYEnd:
.ENDS

; Star triples at C5:181C.
.BANK 5 SLOT 0
.ORG $1F16
.SECTION "AtlasStars" FORCE
AtlasStars:
; X, Y, tile selector.
    .DB $88, $08, $00
    .DB $20, $18, $00
    .DB $D0, $10, $01
    .DB $E0, $58, $00
    .DB $10, $70, $01
    .DB $B8, $30, $00
    .DB $A0, $98, $01
    .DB $A0, $C0, $01
    .DB $18, $B8, $01
    .DB $58, $38, $01
    .DB $78, $88, $01
    .DB $78, $18, $01
AtlasStarsEnd:
.ENDS

; Packed sky rows at C5:18D4.
.BANK 5 SLOT 0
.ORG $1F3A
.SECTION "AtlasSky" FORCE
AtlasSky:
; Sixteen cells per row, high nibble first.
    .DB $00, $20, $00, $00, $00, $30, $00, $00
    .DB $00, $01, $23, $03, $00, $04, $00, $20
    .DB $00, $00, $30, $00, $00, $00, $30, $00
    .DB $02, $00, $00, $10, $00, $00, $00, $40
    .DB $00, $02, $00, $00, $00, $00, $02, $00
    .DB $30, $00, $00, $00, $00, $40, $00, $00
    .DB $04, $00, $00, $00, $00, $00, $00, $00
    .DB $00, $00, $00, $00, $00, $00, $00, $02
    .DB $00, $00, $00, $00, $00, $00, $00, $04
    .DB $03, $00, $00, $00, $00, $00, $02, $00
    .DB $00, $40, $00, $00, $00, $00, $00, $00
    .DB $00, $00, $03, $00, $00, $00, $30, $40
    .DB $00, $04, $10, $00, $20, $30, $00, $20
    .DB $00, $00, $20, $00, $00, $00, $01, $00
AtlasSkyEnd:
.ENDS

; Short atlas list at C5:0665.
.BANK 57 SLOT 0
.ORG $0180
.SECTION "AtlasShort" FORCE
AtlasShort:
; Center X,Y, inclusive left,top,right,bottom then event word.
; FE placeholders retain an index. FF stops the hit test.
    .DB $38, $18, $26, $0C, $3E, $21
    .DW $0016
    .DB $35, $2D, $23, $22, $3B, $37
    .DW $0516
    .DB $32, $41, $20, $38, $38, $4D
    .DW $0B16
    .DB $2F, $58, $1D, $4E, $35, $63
    .DW $1116
    .DB $4B, $18, $3F, $04, $57, $19
    .DW $1716
    .DB $4B, $2D, $3D, $1A, $55, $2F
    .DW $1F16
    .DB $4B, $41, $3B, $30, $53, $47
    .DW $2716
    .DB $4B, $58, $39, $48, $51, $63
    .DW $2F16
    .DB $64, $18, $58, $0C, $70, $1F
    .DW $3516
    .DB $64, $2D, $58, $20, $70, $35
    .DW $3C16
    .DB $64, $41, $58, $36, $70, $4D
    .DW $4416
    .DB $64, $58, $58, $4E, $70, $63
    .DW $5116
    .DB $FE, $FE, $FE, $FE, $FE, $FE
    .DW $5516
    .DB $7D, $34, $71, $2A, $89, $3F
    .DW $5916
    .DB $7D, $51, $71, $48, $89, $5D
    .DW $5F16
    .DB $FF
AtlasShortEnd:
.ENDS

; Extended atlas list at C5:066D.
.BANK 57 SLOT 0
.ORG $0201
.SECTION "AtlasExtended" FORCE
AtlasExtended:
; Center X,Y, inclusive left,top,right,bottom then event word.
; FE placeholders retain an index. FF stops the hit test.
    .DB $38, $18, $26, $0C, $3E, $21
    .DW $0016
    .DB $35, $2D, $23, $22, $3B, $37
    .DW $0516
    .DB $32, $41, $20, $38, $38, $4D
    .DW $0B16
    .DB $2F, $58, $1D, $4E, $35, $63
    .DW $1116
    .DB $4B, $18, $3F, $04, $57, $19
    .DW $1716
    .DB $4B, $2D, $3D, $1A, $55, $2F
    .DW $1F16
    .DB $4B, $41, $3B, $30, $53, $47
    .DW $2716
    .DB $4B, $58, $39, $48, $51, $63
    .DW $2F16
    .DB $64, $18, $58, $0C, $70, $1F
    .DW $3516
    .DB $64, $2D, $58, $20, $70, $35
    .DW $3C16
    .DB $64, $41, $58, $36, $70, $4D
    .DW $4416
    .DB $64, $58, $58, $4E, $70, $63
    .DW $5116
    .DB $FE, $FE, $FE, $FE, $FE, $FE
    .DW $5516
    .DB $7D, $34, $71, $2A, $89, $3F
    .DW $5916
    .DB $7D, $51, $71, $48, $89, $5D
    .DW $5F16
    .DB $FE, $FE, $FE, $FE, $FE, $FE
    .DW $6416
    .DB $98, $44, $8A, $34, $AF, $51
    .DW $6816
    .DB $FE, $FE, $FE, $FE, $FE, $FE
    .DW $6F16
    .DB $C0, $44, $B0, $34, $CF, $51
    .DW $7216
    .DB $FF
AtlasExtendedEnd:
.ENDS
