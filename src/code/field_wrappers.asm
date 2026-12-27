; FF:30E6 calls the sprite reset through this long wrapper.
.BANK 0 SLOT 0
.ORG $01B8
.SECTION "HideFieldSpritesLong" FORCE
HideFieldSpritesLong:
    jsr.w HideAllSprites
    rtl
HideFieldSpritesLongEnd:
.ENDS

; Clear BG3 from FF after the transition animation.
.BANK 0 SLOT 0
.ORG $039D
.SECTION "ClearFieldTextLong" FORCE
ClearFieldTextLong:
    jsr.w ClearBg3Vram
    rtl
ClearFieldTextLongEnd:
.ENDS

; Reinstall the text graphics and palette after the clear.
.BANK 0 SLOT 0
.ORG $0C0A
.SECTION "RestoreFieldTextLong" FORCE
RestoreFieldTextLong:
    jsr.w LoadFieldTextTiles
    rtl
RestoreFieldTextLongEnd:
.ENDS

; Long-call entry immediately before the ordinary VM gate.
.BANK 0 SLOT 0
.ORG $1B8F
.SECTION "TickEventLong" FORCE
TickEventLong:
    jsr.w TickEventVm
    rtl
TickEventLongEnd:
.ENDS

; Return to FF after the sorted object draw.
.BANK 0 SLOT 0
.ORG $5180
.SECTION "RefreshSpriteShadowLong" FORCE
RefreshSpriteShadowLong:
    jsr.w BuildSpriteShadow
    rtl
RefreshSpriteShadowLongEnd:
.ENDS

; Cross-bank update paired with the sprite shadow wrapper.
.BANK 0 SLOT 0
.ORG $5184
.SECTION "UpdateFieldObjectsLong" FORCE
UpdateFieldObjectsLong:
    jsr.w UpdateFieldObjects
    rtl
UpdateFieldObjectsLongEnd:
.ENDS
