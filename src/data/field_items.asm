; FE:9738. One word for each item ID E0..FF. Low byte is the
; effect mask. The high byte is an amount or the full recovery bit.
; Field numbers are offsets in the $80-byte party member record.
.DEFINE ItemOne $C1        ; enabled, consume a copy, choose a member
.DEFINE ItemAll $C2        ; enabled, consume a copy, cycle the party
.DEFINE ItemField1A $08
.DEFINE ItemField1C $10
.DEFINE ItemField18 $20
.DEFINE ItemAllFields $38
.DEFINE ItemFull $8000
.DEFINE ItemDisabled $0000
.BANK 62 SLOT 0
.ORG $9738
.SECTION "FieldItemEffects" FORCE
FieldItemEffects:
    .DW ItemOne + ItemField1A + 30 * 256
    .DW ItemOne + ItemField1A + 100 * 256
    .DW ItemOne + ItemField1A + ItemFull
    .DW ItemAll + ItemField1A + 20 * 256
    .DW ItemAll + ItemField1A + 50 * 256
    .DW ItemOne + ItemField1C + 20 * 256
    .DW ItemOne + ItemField1C + 50 * 256
    .DW ItemOne + ItemField1C + ItemFull
    .DW ItemOne + ItemAllFields + ItemFull
    .DW ItemAll + ItemAllFields + ItemFull
    .DW ItemOne + ItemField18 + 3 * 256
    .DW ItemOne + ItemField1A + ItemField1C + 10 * 256
    .DW ItemOne + ItemField1A + ItemField1C + 50 * 256
    .DW ItemAll + ItemField1A + ItemField1C + 30 * 256
    .DW ItemDisabled
    .DW ItemAll + ItemAllFields + ItemFull
    ; F0..FF
    .DW ItemDisabled, ItemDisabled, ItemDisabled, ItemDisabled
    .DW ItemDisabled, ItemDisabled, ItemDisabled, ItemDisabled
    .DW ItemDisabled, ItemDisabled, ItemDisabled, ItemDisabled
    .DW ItemDisabled, ItemDisabled, ItemDisabled, ItemDisabled
FieldItemEffectsEnd:
.ENDS
