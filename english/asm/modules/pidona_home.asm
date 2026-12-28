; First-depth bank 53 NPC callbacks. All three filters receive D520 in A16.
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
.ORG $0460
    cmp.w #$4340
    beq Who
    cmp.w #$4400
    bne Native
    lda.w $d51b
    cmp.w #$0533
    bne Native
    lda.w $d51d
    cmp.l $6b05d0
    beq Stock
    bra Native
Who:
    lda.w $d51b
    cmp.w #$0532
    bne Native
    lda.w $d51d
    cmp.l $6b05c8
    beq Stock
    cmp.l $6b05c0
    beq Stock
Native:
    jml $5d5400
Stock:
    lda.b $7b
    cmp.w #$d571
    bne Native
    lda.w $d56d
    cmp.w #$e595
    bne Native
    lda.w $d56f
    cmp.w #$8ea0
    bne Native
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #4
    bcs Native
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $96
    lda.w $d51d
    cmp.l $6b05c0
    beq CommaMask
    lda.w #$0600
    clc
    adc.b $96
    tax
    ldy.w #0
Copy:
    lda.l $6b0000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
CommaMask:
    lda.w #$1aa0
    clc
    adc.b $96
    tax
    jml $5d1a07

.ORG $0500
    cmp.w #$4340
    bne Old
    lda.w $d51b
    cmp.w #$0532
    bne Old
    lda.w $d51d
    cmp.l $6b05c2
    beq Comma
    cmp.l $6b05c4
    beq Comma
    cmp.l $6b05c6
    bne Old
Comma:
    lda.w #$001c
    jml $c6a287
Old:
    jml $5d60c0

.ORG $0540
    cmp.w #$4340
    beq First
    cmp.w #$4400
    bne Prior
    lda.w $d51b
    cmp.w #$0533
    bne Prior
    lda.w $d51d
    cmp.l $6b05d2
    beq Start
    cmp.l $6b05d4
    beq Start
    cmp.l $6b05d6
    beq Extra
    bra Prior
First:
    lda.w $d51b
    cmp.w #$0532
    bne Prior
    lda.w $d51d
    cmp.l $6b05c2
    beq Start
    cmp.l $6b05c4
    beq Start
    cmp.l $6b05c6
    beq Extra
    cmp.l $6b05ca
    beq Start
    cmp.l $6b05cc
    beq Start
    cmp.l $6b05ce
    beq Extra
Prior:
    lda.w $d520
    cmp.w #$b8e5
    jml $534740
Start:
    jml $679640
Extra:
    jml $679660

; The native speaker is reached only after the doorman admits the party.
; 4F 5C reaches this fallback in A8/X16, with the cursor on its second byte.
.ORG $0800
    lda.b $7a
    cmp.b #$fb
    bne StockCommand
    lda.b $77
    bne StockCommand
    rep #$20
    lda.b $78
    cmp.w #$68e3
    bne OtherCommand
    lda.b $7b
    cmp.w #$6924
    bne OtherCommand
    lda.w $d51b
    cmp.w #$0532
    bne OtherCommand
    lda.w #$425b
    sta.b $78
    ldx.w #$4340
    stx.b $7b
    ldx.w #$56
    sep #$20
    lda.b #$53
    sta.b $7a
    jml $c02095
OtherCommand:
    sep #$20
StockCommand:
    jml $c01c8c
