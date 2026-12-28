; Six newly widened Thomas commands in the existing battle layout.
.MEMORYMAP
    DEFAULTSLOT 0
    SLOTSIZE $10000
    SLOT 0 $0000
.ENDME
.ROMBANKMAP
    BANKSTOTAL 1
    BANKSIZE $10000
    BANKS 1
.ENDRO
.BANK 0 SLOT 0
.ORG $da80
; Width was already measured at FF:E100, FD row 0 only. The measured
; width is on the stack. Keep it for every unrelated record.
    cmp.b #10
    bne Restore
    rep #$20
    lda.b $aa
    jsr Find
    sep #$20
    bcc Restore
    pla
    jsr Result
    rtl
Restore:
    pla
    rtl
.ORG $daa0
; Speech entry with A = 16-bit FD pointer, old 8-bit A saved.
    jsr Find
    bcc Other
    sep #$20
    pla
    jsl $feb585
    jsr Result
    ; Use 2, 4 or 6 cells in speech instead of the command counts.
    cmp.b #4
    bne Not4
    lda.b #2
    rtl
Not4:
    dec a
    rtl
Other:
    jml $ea0ff9
Find:
    cmp.w #$2ea0
    beq Actor
    cmp.w #$2f2c
    beq Actor
    cmp.w #$2fae
    beq Actor
    cmp.w #$2fb8
    beq Actor
    cmp.w #$2fea
    beq Actor
    cmp.w #$2ff4
    bne No
Actor:
    lda.b $9e
    cmp.w #$1579
    bne No
    lda.w $1672
    cmp.w #$1b15
    bne No
    lda.b $7e
    cmp.w #$0105
    bne No
    sec
    rts
No:
    clc
    rts
Result:
    lda.b $aa
    cmp.b #$a0
    beq Seven
    cmp.b #$b8
    beq Four
    lda.b #5
    rts
Seven:
    lda.b #7
    rts
Four:
    lda.b #4
    rts

.MACRO Panel
    cmp.w #\1
    bne NextPanel\@
    lda.b $80
    cmp.w #\2
    beq DrawPanel\@
    jmp $580f
DrawPanel\@:
    phx
    ldx.w #\2*32-2
CopyPanel\@:
    lda.l \3,x
    sta.l $7e8a30,x
    lda.l \3+\2*32,x
    sta.l $7e8c30,x
    dex
    dex
    bpl CopyPanel\@
    jmp $589b
NextPanel\@:
.ENDM
.ORG $db20
    Panel $2ea0,7,$5be000
    Panel $2f2c,5,$5be360
    Panel $2fae,5,$5be5e0
    Panel $2fb8,4,$5be860
    Panel $2fea,5,$5bea80
    Panel $2ff4,5,$5bed00
    jmp $580f


.MACRO Speak
    cmp.w #\1
    bne NextSpeech\@
    lda.b $80
    cmp.w #\2
    bne WrongSpeech\@
    lda.b $7e
    cmp.w #\3
    beq RightSpeech\@
WrongSpeech\@:
    jmp $50d4
RightSpeech\@:
    jmp \4
NextSpeech\@:
.ENDM
.ORG $dc40
    Speak $2ea0,8,$1313,Quick
    Speak $2f2c,6,$1315,Quick
    Speak $2fae,6,$1315,Quick
    Speak $2fb8,4,$131a,Native
    Speak $2fea,6,$1315,Native
    Speak $2ff4,6,$1315,Quick
    jmp $50d4
; Keep the ordinary draw timing for Lunar Mirror and Parhelion.
Native:
    pla
    plp
    jsl $feaada
    php
    rep #$20
    pha
; For wider speech frames the expanded background offsets the skipped
; underlay. The final strip covers the old name and punctuation together.
Quick:
    phx

    ; The nested JSL returns first to D9:E580 (Brook), then to C2:CC1E.
    ; Guard both complete addresses and only redirect the outer return.
    lda $06,s
    cmp.w #$e57f
    bne Keep
    lda $08,s
    cmp.w #$1dd9
    bne Keep
    lda $0a,s
    cmp.w #$c2cc
    bne Keep
    lda.w #$ffd9
    sta $08,s
    lda.w #$5bde
    sta $0a,s
Keep:
    jmp $59c2

.MACRO Print
    cmp.w #\1
    bne NextPrint\@
    ldx.w #\2-2
CopySpeech\@:
    lda.l \3,x
    sta.l \4,x
    lda.l \3+\2,x
    sta.l \4+$200,x
    dex
    dex
    bpl CopySpeech\@
    jmp Done
NextPrint\@:
.ENDM
.ORG $dd20
    Print $2ea0,208,$5be1c0,$7ea900
    Print $2f2c,160,$5be4a0,$7ea910
    Print $2fae,160,$5be720,$7ea910
    Print $2fb8,112,$5be960,$7ea960
    Print $2fea,160,$5bebc0,$7ea910
    Print $2ff4,160,$5bee40,$7ea910
Done:
    ; Discard the two-byte saved FD pointer below X, A and P. Copy
    ; high address first, then restore the caller’s registers and flags.
    lda $04,s
    sta $06,s
    lda $02,s
    sta $04,s
    lda $01,s
    sta $03,s
    pla
    plx
    pla
    plp
    jml $c2cc37
.ORG $de00
    ; Only the expanded Dragon and Parhelion panels need a shorter
    ; Japanese underlay to avoid crossing the next display boundary.
    cmp.w #$2ea0
    beq ActorBefore
    cmp.w #$2fb8
    bne NoSkip
ActorBefore:
    lda.b $7e
    cmp.w #$0404
    bne NoSkip
    lda.b $9e
    cmp.w #$1579
    bne NoSkip
    lda.w $1672
    cmp.w #$1b15
    bne NoSkip
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne NoSkip
    lda.b $4b
    cmp.b #10
    bne NoSkip
    lda.b $aa
    cmp.b #$a0
    bne Mini
    lda.b $80
    cmp.b #7
    beq Long
    bra NoSkip
Mini:
    lda.b $80
    cmp.b #4
    beq Short
NoSkip:
    jml $ea0f55
Short:
    inc.b $aa
    inc.b $aa
    inc.b $7e
    inc.b $7e
    rep #$20
    pla
    plp
    jsl $ffe140
    php
    sep #$20
    dec.b $aa
    dec.b $aa
    dec.b $7e
    dec.b $7e
    inc.b $64
    dex
    dex
    plp
    rtl
Long:
    rep #$20
    lda.b $aa
    clc
    adc.w #6
    sta.b $aa
    lda.b $7e
    clc
    adc.w #6
    sta.b $7e
    pla
    plp
    jsl $ffe140
    php
    rep #$20
    pha
    lda.w #$2ea0
    sta.b $aa
    lda.w #$0404
    sta.b $7e
    ldx.w #$2ea0
    pla
    sep #$20
    inc.b $64
    inc.b $64
    inc.b $64
    plp
    rtl

.ORG $df00

    ; C2:CC1E, then its JSR to C2:0707 inlined.
    pei ($aa)
    lda.b #$28
    sta.b $65
    lda.b $65
    rep #$20
    and.w #$00ff
    asl a
    tax
    lda.l $fd9800,x
    clc
    adc.w #$9a00
    sta.b $aa
    sep #$20
    lda.b #$fd
    sta.b $ac
    lda.b $1e
    ora.b #$10
    sta.b $1e
    ; C2:CC25..CC36 places the original mark.
    lda.b $80
    dec a
    dec a
    asl a
    sta.b $82
    lda.b $7e
    clc
    adc.b $82
    sta.b $7e
    jsl $feaada

    php
    rep #$20
    pha
    phx
    lda $06,s
    jmp $dd20
