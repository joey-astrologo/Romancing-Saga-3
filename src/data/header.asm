; Keep the extended header, title padding and checksum pair literal.
.BANK 0 SLOT 0
.ORG $FFB0
.SECTION "CartridgeHeader" FORCE
CartridgeHeader:
    .DB "C3"                   ; maker
    .DB "AL3J"                 ; game code
    .DB $00,$00,$00,$00,$00,$00,$00 ; reserved
    .DB $00,$00,$00            ; expansion RAM, special version, subtype
    .DB "ROMANCING SAGA3      " ; 21-byte title
    .DB $31                    ; FastROM HiROM
    .DB $02                    ; ROM + RAM + battery
    .DB $0C                    ; 4096 KiB ROM
    .DB $03                    ; 8 KiB SRAM
    .DB $00                    ; Japan
    .DB $33                    ; use extended maker code
    .DB $01                    ; revision
    .DW $79F4,$860B            ; complement, checksum
CartridgeHeaderEnd:
.ENDS
