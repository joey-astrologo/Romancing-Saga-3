; Fixed color bias for the 16-scanline repeat in line mode 6.
; The last two entries are both zero. Phase starts at VBlank mod 16.
.BANK 0 SLOT 0
.ORG $FED0
.SECTION "FixedColorWave" FORCE
FixedColorWave:
    .DB 0,1,2,3,4,5,6,7
    .DB 6,5,4,3,2,1,0,0
FixedColorWaveEnd:
.ENDS
