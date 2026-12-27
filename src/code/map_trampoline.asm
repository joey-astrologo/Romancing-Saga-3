; C0 and C3 use this entry. Branch over the menu
; trampoline to the distinct map display handler.
.BANK 5 SLOT 0
.ORG $0000
.SECTION "CallMapService" FORCE
CallMapService:
    brl InstallC5PacketHandler
CallMapServiceEnd:
.ENDS
