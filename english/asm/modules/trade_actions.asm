; Replace the ten display-only sentence patterns in C4. AXY16, DB 7E.
; The game still chooses the action, applies its effects and sets DP 4F.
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
.ORG $4b8e
    .dw Execute
Execute:
    lda.b $4f
    and.w #$ff
    beq Done
    cmp.w #41
    bcs Done
    asl a
    tax
    ; C4:3DCD draws on the left. C4:3E01 measures then draws on
    ; the right. Delayed effect messages use the same two callers.
    lda 1,s
    cmp.w #$3dcf
    beq Rival
    lda.l $6c2700,x
    bra Script
Rival:
    lda.l $6c2752,x
Script:
    beq Done
    tax
Next:
    lda.l $6c0000,x
    beq Done
    inx
    inx
    phx
    tax
    cmp.w #7
    bcs Text
    asl a
    tax
    jsr (Actors,x)
    bra Resume
Text:
    jsr $3be5
Resume:
    plx
    bra Next
Done:
    rts
Actors:
    .dw Done,$4c60,$7b42,$4c78,$4c9b,$4caf,$4c8e

; Leave C4:4C09 intact. It has a real effect on the rival bid.
.ORG $4c3c
    .dw Property
Property:
    lda.l $6c27a4
    jmp Script
.ORG $4c4b
    .dw Owner
Owner:
    lda.l $6c27a6
OwnerJump:
    jmp Script
.ORG $4c54
NoMore:
    lda.l $6c27a8
    bra OwnerJump
.ORG $4c5a
    .dw NoMore
.ORG $4c60
    jml $6c2a00
