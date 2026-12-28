; Third four-byte vector. Static. Transfer directly into the cache worker.
; No saving prologue here. Do not assume an independent long-call interface.
.BANK 6 SLOT 0
.ORG $0008
.SECTION "JumpToApuFill" FORCE
JumpToApuFill:
    jmp.w FillApuSlots
JumpToApuFillEnd:
.ENDS

; Fourth four-byte vector with the same caller-frame caveat.
.BANK 6 SLOT 0
.ORG $000C
.SECTION "JumpToApuDirectory" FORCE
JumpToApuDirectory:
    jmp.w BuildApuDirectory
JumpToApuDirectoryEnd:
.ENDS
