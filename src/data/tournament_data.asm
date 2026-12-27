; The open and seeded pools fill disjoint positions in the same roster.
.BANK 5 SLOT 0
.ORG $C256
.SECTION "TournamentOpenSlots" FORCE
TournamentOpenSlots:
    .DB 1,2,3,4,7,8,9,10
TournamentOpenSlotsEnd:
.ENDS

.ORG $C25E
.SECTION "TournamentSeedSlots" FORCE
TournamentSeedSlots:
    .DB 0,5,6,11
TournamentSeedSlotsEnd:
.ENDS

; Each pair of adjacent groups is a match. A group contributes the
; team whose history bit remains set. FF separates groups within
; a round and F4 terminates the last match.
.ORG $C51B
.SECTION "TournamentPairs" FORCE
TournamentPairs:
    .DB $F0,1,$FF,2,$FF,3,$FF,4,$FF,7,$FF,8,$FF,9,$FF,10
    .DB $F1,0,$FF,1,2,$FF,5,$FF,3,4,$FF,6,$FF,7,8,$FF,11,$FF,9,10
    .DB $F2,0,1,2,$FF,3,4,5,$FF,6,7,8,$FF,9,10,11
    .DB $F3,0,1,2,3,4,5,$FF,6,7,8,9,10,11
    .DB $F4
TournamentPairsEnd:
.ENDS
