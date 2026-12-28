; English entry points, grouped by original program bank.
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

.ORG $5C3E
Hook_rowan_alder_2D5C3E:
    ldx.w #$5CB7

.ORG $5C46
Hook_rowan_alder_2D5C46:
    ldx.w #$5CF7

.ORG $5C4E
Hook_rowan_alder_2D5C4E:
    ldx.w #$5D37

.ORG $5C54
Hook_rowan_alder_2D5C54:
    lda.l $ED0000,x

.ORG $5F27
Hook_redwood_caldawing_2D5F27:
    ldx.w #$0445

.ORG $5F2F
Hook_rowan_tables_2D5F2F:
    ldx.w #$FCDD

.ORG $5F35
Hook_rowan_tables_2D5F35:
    mvn $E5,$7E

.ORG $94C0
Hook_aspen_expansion_2D94C0:
    cmp.b #$44

.ORG $97C0
Hook_aspen_expansion_2D97C0:
    cmp.b #$44

.ORG $9A00
Hook_aspen_expansion_2D9A00:
    cmp.b #$44

.ORG $9B40
Hook_aspen_expansion_2D9B40:
    cmp.b #$44

.ORG $9B80
Hook_aspen_expansion_2D9B80:
    cmp.b #$44

.ORG $C3C0
Hook_aspen_expansion_2DC3C0:
    cmp.b #$44

.ORG $C580
Hook_aspen_expansion_2DC580:
    cmp.b #$44

.ORG $C700
Hook_aspen_expansion_2DC700:
    cmp.b #$44

.ORG $FE2D
Hook_camp_next_2DFE2D:
    bcc 69 ; to EDFE74

.ORG $FE32
Hook_camp_next_2DFE32:
    bcs 64 ; to EDFE74
