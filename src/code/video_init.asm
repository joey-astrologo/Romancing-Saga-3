; C0 native reset and field entry with A8, X16, DBR=7E, D=0.
; Clear pending transfers before the direct PPU writes. Finish with field layout.
.BANK 0 SLOT 0
.ORG $019A
.SECTION "InitializeFieldDisplay" FORCE
InitializeFieldDisplay:
    stz.b dpPendingDma
    stz.b $09
    jsr.w HideAllSprites
    jsr.w ResetVideoRegisters
    jsr.w ClearFieldVram
    lda.l SLHV                  ; Latch the counters before reading the low H byte.
    lda.l OPHCT
    eor.b #$FF
    sta.b dpInvertedHCounter
    jsl.l SetFieldBackgroundLayout
    rts
InitializeFieldDisplayEnd:
.ENDS

; Write F0 into the Y byte of 128 low OAM records, then clear 32 high bytes.
; The NMI transfer reads this shadow at 7E:AD00. Returns A8=0, preserving X/Y.
.BANK 0 SLOT 0
.ORG $01BC
.SECTION "HideAllSprites" FORCE
HideAllSprites:
    phx
    phy
    ldx.w #wOamShadow
    lda.b #$80
    sta.b dpSpriteCount
    lda.b #$F0
HideNextSprite:
    inx                         ; Offset one is Y. Each low record occupies four bytes.
    sta.w $0000,x
    inx
    inx
    inx
    dec.b dpSpriteCount
    bne HideNextSprite
    rep #$20
    lda.w #$0010
ClearOamHighWord:
    stz.w $0000,x
    inx
    inx
    dec a
    bne ClearOamHighWord
    sep #$20
    ply
    plx
    rts
HideAllSpritesEnd:
.ENDS

; A8 long-call entry. Use DBR=00 for PPU writes, finish with DBR=7E.
; Save A and P. Set tilemap addresses, scroll, window masks and layer enables.
.BANK 0 SLOT 0
.ORG $01E4
.SECTION "SetFieldBackgroundLayout" FORCE
SetFieldBackgroundLayout:
    php
    pha
    lda.b #$00
    pha
    plb
    lda.b #$23                  ; Select sprite patterns and Mode 1 with BG3 priority.
    sta.w OBSEL
    lda.b #$09
    sta.w BGMODE
    lda.b #$51                  ; Set BG1, BG2, BG3 and BG4 screen bases.
    sta.w BG1SC
    lda.b #$59
    sta.w BG2SC
    lda.b #$29
    sta.w BG3SC
    lda.b #$30
    sta.w BG4SC
    lda.b #$00
    sta.w BG12NBA
    lda.b #$03
    sta.w BG34NBA
    lda.b #$00                  ; Each scroll latch requires two writes.
    sta.w BG1HOFS
    lda.b #$00
    sta.w BG1HOFS
    lda.b #$00
    sta.w BG1VOFS
    lda.b #$00
    sta.w BG1VOFS
    lda.b #$00
    sta.w BG2HOFS
    lda.b #$00
    sta.w BG2HOFS
    lda.b #$00
    sta.w BG2VOFS
    lda.b #$00
    sta.w BG2VOFS
    lda.b #$00
    sta.w BG3HOFS
    sta.w BG3HOFS
    sta.w BG3VOFS
    sta.w BG3VOFS
    lda.b #$00
    sta.w W12SEL
    lda.b #$00
    sta.w W34SEL
    lda.b #$00
    sta.w WOBJSEL
    lda.b #$01                  ; Set both left edges to 1 and right edges to 0.
    sta.w WH0
    sta.w WH2
    dec a
    sta.w WH1
    sta.w WH3
    sta.w TSW
    lda.b #$FF
    sta.w WOBJLOG
    lda.b #$0F
    sta.w WBGLOG
    lda.b #$00
    sta.w TM
    lda.b #$00
    sta.w TMW
    lda.b #$00
    sta.w TS
    sta.w CGWSEL
    lda.b #$7E
    pha
    plb
    pla
    plp
    rtl
SetFieldBackgroundLayoutEnd:
.ENDS

; A8. Program the baseline for a blank display before clearing VRAM.
; Restore DBR to 7E. Returns A=7E after zero writes to arithmetic and IRQ timer registers.
.BANK 0 SLOT 0
.ORG $028C
.SECTION "ResetVideoRegisters" FORCE
ResetVideoRegisters:
    lda.b #$00
    pha
    plb
    lda.b #$63
    sta.w OBSEL
    lda.b #$00
    sta.w OAMADDL
    sta.w OAMADDH
    lda.b #$09
    sta.w BGMODE
    lda.b #$00
    sta.w MOSAIC
    sta.w BG1SC
    sta.w BG2SC
    sta.w BG3SC
    sta.w BG4SC
    sta.w BG12NBA
    sta.w BG34NBA
    lda.b #$00
    sta.w BG1HOFS
    lda.b #$00
    sta.w BG1HOFS
    lda.b #$00
    sta.w BG1VOFS
    lda.b #$00
    sta.w BG1VOFS
    lda.b #$0C                  ; Scroll BG2 by 12 on each axis.
    sta.w BG2HOFS
    lda.b #$00
    sta.w BG2HOFS
    lda.b #$0C
    sta.w BG2VOFS
    lda.b #$00
    sta.w BG2VOFS
    lda.b #$00
    sta.w BG3HOFS
    sta.w BG3HOFS
    sta.w BG3VOFS
    sta.w BG3VOFS
    sta.w BG4HOFS
    sta.w BG4HOFS
    sta.w BG4VOFS
    sta.w BG4VOFS
    sta.w VMAIN
    sta.w VMADDL
    sta.w VMADDH
    sta.w M7SEL
    sta.w M7A                   ; Mode 7 matrix diagonal = 0100, off-diagonal = 0000.
    lda.b #$01
    sta.w M7A
    dec a
    sta.w M7B
    sta.w M7B
    sta.w M7C
    sta.w M7C
    sta.w M7D
    inc a
    sta.w M7D
    dec a
    sta.w M7X
    sta.w M7X
    sta.w M7Y
    sta.w M7Y
    sta.w CGADD
    sta.w W12SEL
    lda.b #$03
    sta.w W34SEL
    lda.b #$00
    sta.w WOBJSEL
    sta.w WH0
    sta.w WH1
    sta.w WH2
    sta.w WH3
    sta.w WBGLOG
    sta.w WOBJLOG
    sta.w TMW
    sta.w TSW
    sta.w CGWSEL
    sta.w CGADSUB
    lda.b #$00
    sta.w TM
    sta.w TS
    lda.b #$E0                  ; Zero all three fixed-color components.
    sta.w COLDATA
    lda.b #$00
    sta.w SETINI
    lda.b #$FF                  ; Reset CPU I/O, multiply, divide, timers and DMA controls.
    sta.w WRIO
    lda.b #$00
    sta.w WRMPYA
    sta.w WRMPYB
    sta.w WRDIVL
    sta.w WRDIVH
    sta.w WRDIVB
    sta.w HTIMEL
    sta.w HTIMEH
    sta.w VTIMEL
    sta.w VTIMEH
    sta.w MDMAEN
    sta.w HDMAEN
    lda.b #$7E
    pha
    plb
    rts
ResetVideoRegistersEnd:
.ENDS

; Clear three groups of VRAM regions. D=0, A8, X16. The direct path
; requires a blanked display and DBR=7E on return.
.BANK 0 SLOT 0
.ORG $03A1
.SECTION "ClearFieldVram" FORCE
ClearFieldVram:
    jsr.w ClearVram6000
    jsr.w ClearVram5800
    jsr.w ClearBg3Vram
    rts
ClearFieldVramEnd:
.ENDS

; When the alternate path is disabled, zero 2000 words starting at 6000.
; An optional 100-word copy overwrites the top of that range.
.BANK 0 SLOT 0
.ORG $03AB
.SECTION "ClearVram6000" FORCE
ClearVram6000:
    lda.b dpAlternateVramClear
    beq ClearVram6000Direct
    jsr.w QueueClearVram6000
    rts
ClearVram6000Direct:
    lda.b #$00
    pha
    plb
    lda.b #$80                  ; Increment VRAM word address after each high byte.
    sta.w VMAIN
    rep #$20
    lda.w #$6000
    sta.w VMADDL
    ldx.w #$2000
    lda.w #$0000
WriteZero6000:
    sta.w VMDATAL
    dex
    bne WriteZero6000
    sep #$20
    lda.b #$7E
    pha
    plb
    lda.w wRestoreVramTop
    beq EndVram6000
    lda.b #$80                  ; Static path. Copy 512 bytes into VRAM from FF:C32B.
    sta.l VMAIN
    rep #$20
    lda.w #$7F00
    sta.l VMADDL
    ldx.w #$0000
CopyTopVramWord:
    lda.l $FFC32B,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0200
    bne CopyTopVramWord
    sep #$20
EndVram6000:
    rts
ClearVram6000End:
.ENDS

; Clear BG3 scroll. Zero 1000 words at 2800 and clear 20 more inside that range at 3000.
; QueueClearBg3 implements the alternate path.
.BANK 0 SLOT 0
.ORG $0493
.SECTION "ClearBg3Vram" FORCE
ClearBg3Vram:
    lda.b dpAlternateVramClear
    beq ClearBg3VramDirect
    jsr.w QueueClearBg3
    rts
ClearBg3VramDirect:
    lda.b #$00
    pha
    plb
    lda.b #$00
    sta.w BG3HOFS
    sta.w BG3HOFS
    sta.w BG3VOFS
    sta.w BG3VOFS
    lda.b #$80
    sta.w VMAIN
    rep #$20
    lda.w #$2800
    sta.w VMADDL
    ldx.w #$1000
    lda.w #$0000
WriteZero2800:
    sta.w VMDATAL
    dex
    bne WriteZero2800
    lda.w #$3000                ; The second clear overlaps the first.
    sta.w VMADDL
    ldx.w #$0020
    lda.w #$0000
WriteZero3000:
    sta.w VMDATAL
    dex
    bne WriteZero3000
    sep #$20
    lda.b #$7E
    pha
    plb
    rts
ClearBg3VramEnd:
.ENDS

; Direct path saves X and clears 800 words at 5800 and 20 at 0000.
.BANK 0 SLOT 0
.ORG $058A
.SECTION "ClearVram5800" FORCE
ClearVram5800:
    lda.b dpAlternateVramClear
    beq ClearVram5800Direct
    jsr.w QueueClearVram5800
    rts
ClearVram5800Direct:
    phx
    lda.b #$00
    pha
    plb
    lda.b #$80
    sta.w VMAIN
    rep #$20
    lda.w #$5800
    sta.w VMADDL
    ldx.w #$0800
    lda.w #$0000
WriteZero5800:
    sta.w VMDATAL
    dex
    bne WriteZero5800
    lda.w #$0000
    sta.w VMADDL
    ldx.w #$0020
    lda.w #$0000
WriteZero0000:
    sta.w VMDATAL
    dex
    bne WriteZero0000
    sep #$20
    lda.b #$7E
    pha
    plb
    plx
    rts
ClearVram5800End:
.ENDS

; Disable main and sub layers and set CGRAM color zero to black.
; Release forced blank at brightness one without updating the display shadow.
.BANK 0 SLOT 0
.ORG $0B6A
.SECTION "ShowBlackBackdrop" FORCE
ShowBlackBackdrop:
    lda.b #$00
    sta.l TM
    sta.l TS
    lda.b #$00
    sta.l CGADD
    sta.l CGDATA
    sta.l CGDATA
    lda.b #$01
    sta.l INIDISP
    rts
ShowBlackBackdropEnd:
.ENDS

; Read RDNMI before enabling NMI and automatic controller reads.
; Enter the shared long wait at C0:065E.
.BANK 0 SLOT 0
.ORG $0B89
.SECTION "EnableNmiAndWait" FORCE
EnableNmiAndWait:
    lda.l RDNMI
    lda.b #$81
    sta.l NMITIMEN
    jsl.l WaitForVBlank               ; Wait for the next NMI handshake.
    rts
EnableNmiAndWaitEnd:
.ENDS
