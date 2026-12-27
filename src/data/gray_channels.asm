; Sixteen channel records. Red is a byte and green and blue are
; scaled words. The packed copy follows but has no confirmed reader.
.BANK 63 SLOT 0
.ORG $BAF2
.SECTION "GrayActorChannels" FORCE
GrayActorChannels:
    .DB $00
    .DW $0000, $0000
    .DB $08
    .DW $0100, $0020
    .DB $08
    .DW $0100, $0020
    .DB $08
    .DW $0100, $0020
    .DB $1D
    .DW $03A0, $0074
    .DB $10
    .DW $0200, $0040
    .DB $10
    .DW $0200, $0040
    .DB $10
    .DW $0200, $0040
    .DB $1D
    .DW $03A0, $0074
    .DB $10
    .DW $0200, $0040
    .DB $10
    .DW $0200, $0040
    .DB $10
    .DW $0200, $0040
    .DB $1D
    .DW $03A0, $0074
    .DB $10
    .DW $0200, $0040
    .DB $10
    .DW $0200, $0040
    .DB $10
    .DW $0200, $0040
GrayActorChannelsEnd:
.ENDS
