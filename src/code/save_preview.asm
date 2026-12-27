; Read a preview using operation two. Each slot occupies
; six text rows starting at row 10.
.BANK 5 SLOT 0
.ORG $CCF7
.SECTION "DrawSaveSlot" FORCE
DrawSaveSlot:
    php
    sep #$20
    lda.b menuResult
    sta.b menuResult+1
    sta.b $68
    lda.b #$02
    sta.b menuResult
    jsr.w RunSlotService
    sta.b $3A
    lda.b $68
    sta.b menuResult
    lda.b menuResult
    asl a
    sta.b saveScratch
    asl a
    asl a
    clc
    adc.b saveScratch
    adc.b menuResult
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.b $68
    asl a
    sta.b saveScratch
    asl a
    clc
    adc.b saveScratch
    adc.b #$0A
    sta.b $6A
    lda.b $3A
    beq DrawValidSlot
    brl DrawUnavailableSlot
DrawSaveSlotEnd:
.ENDS

; Draw field labels, HP and LP from the preview and set up
; the eight-byte name. The preview has no stored max LP.
.BANK 5 SLOT 0
.ORG $CD35
.SECTION "DrawValidSlot" FORCE
DrawValidSlot:
    lda.b $6A
    inc a
    inc a
    sta.b menuResult+$2
    lda.b #$0E
    sta.b menuResult
    ldy.w #$5C00
    sty.b menuResult+$4
    lda.b #$02
    sta.b menuResult+$6
    ldy.w #$0000
    sty.b menuResult+$8
    ldy.w #$0000
    sty.b menuResult+$A
    jsr.w QueueMenuText
    lda.b $6A
    inc a
    sta.b menuResult+$2
    lda.b #$10
    sta.b menuResult
    lda.b #$05
    sta.b menuResult+$6
    ldy.w #$0380
    sty.b menuResult+$8
    ldy.w #$000B
    sty.b menuResult+$A
    jsr.w QueueMenuText
    lda.b menuResult+$2
    inc a
    inc a
    sta.b menuResult+$2
    lda.b #$10
    sta.b menuResult
    lda.b #$04
    sta.b menuResult+$6
    ldy.w #$007E
    sty.b menuResult+$8
    ldy.w #$0022
    sty.b menuResult+$A
    jsr.w QueueMenuText
    ldy.w #$0031
    lda.b #$2A
    sta.w wMenuTiles,y
    iny
    iny
    lda.b #$2C
    sta.w wMenuTiles,y
    lda.b #$14
    sta.b menuResult
    lda.b #$0A
    sta.b menuResult+$6
    rep #$20
    lda.b $68
    and.w #$00FF
    asl a
    asl a
    asl a
    sta.b saveScratch
    asl a
    asl a
    clc
    adc.b saveScratch
    adc.w #$0308
    sta.b menuResult+$8
    sep #$20
    ldy.w #$0035
    sty.b menuResult+$A
    jsr.w QueueMenuText
    rep #$20
    lda.w wSavePreviewHP
    sta.b menuResult+$8
    lda.w #$0060
    sta.b menuResult+$4
    lda.b $6A
    clc
    adc.w #$0003
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0006
    adc.w #$5C00
    sta.b menuResult
    sep #$20
    lda.w wSavePreviewLP
    sta.b menuResult+$C
    lda.w wSavePreviewMaxLP
    sta.b menuResult+$D
    jsr.w QueueSmallVitals
    lda.b $6A
    inc a
    sta.b menuResult+$2
    lda.b #$06
    sta.b menuResult
    ldy.w #$5C00
    sty.b menuResult+$4
    lda.b #$08
    sta.b menuResult+$6
    lda.b $68
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0280
    sta.b menuResult+$8
    sep #$20
    ldy.w #$0083
    sty.b menuResult+$A
    jsr.w QueueMenuText
    lda.b #$7E
    sta.b menuWorkPtr+$2
DrawValidSlotEnd:
.ENDS

; Render the name, play time and location. Cache the portrait
; selector from 43DF for this row.
.BANK 5 SLOT 0
.ORG $CE25
.SECTION "DrawSavedName" FORCE
DrawSavedName:
    rep #$20
    lda.w #$43E8
    sta.b menuWorkPtr
    stz.b menuResult+$4
    lda.w #$0008
    sta.b menuResult
    jsr.w RenderMenuField
    lda.b menuResult+$8
    sec
    sbc.w #$0020
    asl a
    asl a
    asl a
    sta.w wMenuTransferB
    lda.w #$0200
    sta.w wMenuTransferB+$2
    sep #$20
    lda.b #$17
    sta.b menuResult
    lda.b $6A
    inc a
    sta.b menuResult+$2
    ldy.w #$5C00
    sty.b menuResult+$4
    lda.b #$02
    sta.b menuResult+$6
    ldy.w #$00B2
    sty.b menuResult+$A
    lda.w wSavePreviewMinutes
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    lda.b #$17
    sta.b menuResult
    lda.b $6A
    inc a
    sta.b menuResult+$2
    lda.b #$02
    sta.b menuResult+$6
    ldy.w #$00A6
    sty.b menuResult+$A
    lda.w wSavePreviewHours
    sta.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueueMenuNumber
    ldx.w #$202A
    stx.w $408F
    ldx.w #$202C
    stx.w $4091
    lda.b #$05
    sta.w $4086
    rep #$20
    lda.b $68
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b saveScratch
    asl a
    asl a
    clc
    adc.b saveScratch
    adc.w #$1840
    sta.w wMenuTransferC
    lda.w #$0280
    sta.w $372A
    lda.w wSavePreviewLocation
    and.w #$00FF
    asl a
    sta.b saveScratch
    asl a
    asl a
    clc
    adc.b saveScratch
    adc.w #$1DC0
    sta.b menuWorkPtr
    lda.w #$0C04
    sta.b menuResult+$4
    lda.w #$000A
    sta.b menuResult
    sep #$20
    lda.b #$FD
    sta.b menuWorkPtr+$2
    jsr.w RenderMenuField
    lda.w wSavePreviewSprite
    sta.b menuResult
    lda.b $68
    clc
    adc.b #$09
    asl a
    asl a
    asl a
    asl a
    sta.b menuResult+$4
    stz.b menuResult+$8
    stz.b menuResult+$9
    jsr.w QueuePortraitPalette
    rep #$20
    lda.b $68
    and.w #$00FF
    inc a
    tax
    sep #$20
    lda.w wSavePreviewSprite
    sta.w wSaveActors,x
    stz.w wSaveAnimation,x
    brl EndSlotDrawing
DrawSavedNameEnd:
.ENDS

; Clear three spans, draw the empty label and hide this sprite.
.BANK 5 SLOT 0
.ORG $CF0C
.SECTION "DrawUnavailableSlot" FORCE
DrawUnavailableSlot:
    lda.b $6A
    sta.b menuResult+$2
    lda.b #$01
    sta.b menuResult
    ldy.w #$5C00
    sty.b menuResult+$4
    lda.b #$1E
    sta.b menuResult+$6
    ldy.w #$0000
    sty.b menuResult+$8
    ldy.w #$0000
    sty.b menuResult+$A
    jsr.w QueueMenuText
    inc.b menuResult+$2
    inc.b menuResult+$2
    lda.b #$1E
    sta.b menuResult+$6
    jsr.w QueueMenuText
    inc.b menuResult+$2
    inc.b menuResult+$2
    lda.b #$1E
    sta.b menuResult+$6
    jsr.w QueueMenuText
    lda.b #$0E
    sta.b menuResult
    lda.b #$03
    sta.b menuResult+$6
    ldy.w #$0394
    sty.b menuResult+$8
    dec.b menuResult+$2
    dec.b menuResult+$2
    jsr.w QueueMenuText
    rep #$20
    lda.b $68
    and.w #$00FF
    inc a
    tax
    sep #$20
    lda.b #$FF
    sta.w wSaveActors,x
    stz.w wSaveAnimation,x
EndSlotDrawing:
    plp
    rts
DrawUnavailableSlotEnd:
.ENDS
