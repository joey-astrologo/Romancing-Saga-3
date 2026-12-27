; 17/00. Increment saved Y and force facing one.
.BANK 0 SLOT 0
.ORG $B6C1
.SECTION "ReturnOneRowDown" FORCE
ReturnOneRowDown:
    ply
    rep #$20
    lda.w #$FE00
    sta.b dpMapDescriptor
    sep #$20
    lda.b #$7E
    sta.b dpMapDescriptorBank
    inc.w wPreviousTileY
    lda [dpMapDescriptor]
    and.b #$FC
    eor.b #$01
    sta [dpMapDescriptor]
    sta.w wNextMapByte
    jsr.w RemoveActionAtY
    stz.w wSkipFadeOut
    jmp.w BeginMapTransfer
ReturnOneRowDownEnd:
.ENDS

; 17/05. Replace FE00..FE04 with current facing, map and
; lead tile coordinates. Keep the overlapping X and Y stores.
.BANK 0 SLOT 0
.ORG $B6E6
.SECTION "ReturnAtLead" FORCE
ReturnAtLead:
    ply
    lda.w wObjectFacing
    and.b #$03
    sta.w wPreviousLocation
    sta.w wNextMapByte
    rep #$20
    lda.w wFieldMap
    sta.w wPreviousMap
    lda.w wObjectX
    lsr a
    lsr a
    lsr a
    sta.w wPreviousTileX
    lda.w wObjectY
    lsr a
    lsr a
    lsr a
    sep #$20
    sta.w wPreviousTileY
    rep #$20
    lda.w #$FE00
    sta.b dpMapDescriptor
    sep #$20
    lda.b #$7E
    sta.b dpMapDescriptorBank
    jsr.w RemoveActionAtY
    stz.w wSkipFadeOut
    jmp.w BeginMapTransfer
ReturnAtLeadEnd:
.ENDS

; 17/01. Decrement X and force facing two.
.BANK 0 SLOT 0
.ORG $B724
.SECTION "ReturnOneColumnLeft" FORCE
ReturnOneColumnLeft:
    ply
    rep #$20
    lda.w #$FE00
    sta.b dpMapDescriptor
    sep #$20
    lda.b #$7E
    sta.b dpMapDescriptorBank
    dec.w wPreviousTileX
    lda [dpMapDescriptor]
    and.b #$FC
    eor.b #$02
    sta [dpMapDescriptor]
    sta.w wNextMapByte
    jsr.w RemoveActionAtY
    stz.w wSkipFadeOut
    jmp.w BeginMapTransfer
ReturnOneColumnLeftEnd:
.ENDS

; 17/02. Increment X and force facing three.
.BANK 0 SLOT 0
.ORG $B749
.SECTION "ReturnOneColumnRight" FORCE
ReturnOneColumnRight:
    ply
    rep #$20
    lda.w #$FE00
    sta.b dpMapDescriptor
    sep #$20
    lda.b #$7E
    sta.b dpMapDescriptorBank
    inc.w wPreviousTileX
    lda [dpMapDescriptor]
    and.b #$FC
    eor.b #$03
    sta [dpMapDescriptor]
    sta.w wNextMapByte
    jsr.w RemoveActionAtY
    stz.w wSkipFadeOut
    jmp.w BeginMapTransfer
ReturnOneColumnRightEnd:
.ENDS

; 17/04. Toggle the low facing bit in the next map byte
; only. Leave the saved descriptor unchanged.
.BANK 0 SLOT 0
.ORG $B76E
.SECTION "ReturnWithFacingToggle" FORCE
ReturnWithFacingToggle:
    ply
    rep #$20
    lda.w #$FE00
    sta.b dpMapDescriptor
    sep #$20
    lda.b #$7E
    sta.b dpMapDescriptorBank
    lda [dpMapDescriptor]
    eor.b #$01
    sta.w wNextMapByte
    jsr.w RemoveActionAtY
    stz.w wSkipFadeOut
    jmp.w BeginMapTransfer
ReturnWithFacingToggleEnd:
.ENDS

; 17/03. Decrement Y and clear both facing bits.
.BANK 0 SLOT 0
.ORG $B78C
.SECTION "ReturnOneRowUp" FORCE
ReturnOneRowUp:
    ply
    rep #$20
    lda.w #$FE00
    sta.b dpMapDescriptor
    sep #$20
    lda.b #$7E
    sta.b dpMapDescriptorBank
    dec.w wPreviousTileY
    lda [dpMapDescriptor]
    and.b #$FC
    eor.b #$00
    sta [dpMapDescriptor]
    sta.w wNextMapByte
    jsr.w RemoveActionAtY
    stz.w wSkipFadeOut
    jmp.w BeginMapTransfer
ReturnOneRowUpEnd:
.ENDS
