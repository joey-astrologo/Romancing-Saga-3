; First-depth place or NPC expansion, reached only after the existing
; FC check. The saved bank is in A. The event label can be 85A
; when Mikhail resumes the tail of 858 after his call.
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
.ORG $0200
    cmp.b #$42
    beq Camp
    ; Retain the entire first-depth camp chain for every other bank.
    jml $ed97c0
Camp:
    rep #$20
    lda.w $d520
    cmp.w #Limit
    bne Native1
    lda.w $d51d
    cmp.w #Brother
    bne Place
    lda.b $7b
    cmp.w #$d571
    bne Native1
    lda.w $d56d
    cmp.w #$2155
    bne Native1
    lda.w $d56f
    cmp.w #$ed29
    bne Native1
    lda.b $78
    ldx.w #$0400
    cmp.w #$d56e
    beq Good1
    ldx.w #$0440
    cmp.w #$d570
    beq Good1
    ldx.w #$0480
    cmp.w #$d571
    bne Native1
Good1:
    jmp Copy
Native1:
    sep #$20
    jml $fa5b90
Place:
    cmp.w #Loanne
    bne Conspiracy
    lda.b $7b
    cmp.w #$d571
    bne Native1
    lda.w $d56d
    cmp.w #$82ac
    bne Native1
    lda.w $d56f
    cmp.w #$98e5
    bne Native1
    ldy.w #$04c0
    jmp Linear
Conspiracy:
    cmp.w #Godwin
    bne Title
    ldy.w #$05c0
    bra CheckGodwin
Title:
    cmp.w #GodwinAgain
    bne Thanks
    ldy.w #$0700
CheckGodwin:
    lda.b $7b
    cmp.w #$d572
    bne Native2
    lda.w $d56d
    cmp.w #$d9cf
    bne Native2
    lda.w $d56f
    cmp.w #$b084
    bne Native2
    lda.w $d570
    cmp.w #$aeb0
    beq Linear
Native2:
    sep #$20
    jml $fa5b90
Thanks:
    cmp.w #Khalid
    bne Native2
    lda.b $7b
    cmp.w #$d571
    bne Native2
    lda.w $d56d
    cmp.w #$a99b
    bne Native2
    lda.w $d56f
    cmp.w #$d9e5
    bne Native2
    ldy.w #$0840
Linear:
    lda.b $78
    cmp.b $7b
    beq Position
    bcs Native2
Position:
    sec
    sbc.w #$d56e
    bcc Native2
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    sty.w $d33f
    clc
    adc.w $d33f
    tax
Copy:
    ldy.w #0
Loop:
    lda.l $450000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Loop
    jml $fa5cac
