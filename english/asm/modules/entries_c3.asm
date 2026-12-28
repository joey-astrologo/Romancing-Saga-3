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
.DEFINE army_calls_Entry_562562 $562562
.DEFINE army_match_Entry_662960 $662960
.DEFINE oregano_menu_Entry_68B600 $68B600

.ORG $0811
Hook_army_calls_030811:
    lda.b #$7F
    sta.w $0510,y
    sta.w $0519,y
    sta.w $0522,y
    sta.w $052B,y
    sta.w $0534,y
    sta.w $053D,y
    rep #$20
    lda.w #$1801
    sta.w $050C,y
    sta.w $0515,y
    sta.w $051E,y
    sta.w $0527,y
    sta.w $0530,y
    sta.w $0539,y
    sep #$20
    lda.l $000409
    cmp.b #$7C
    bne 4 ; to C3084A
    jml.l army_calls_Entry_562562
    pha
    pla
    bra 1 ; to C3084F
    nop

.ORG $0F71
Hook_oregano_menu_030F71:
    rep #$20

.ORG $0F73
Hook_army_match_030F73:
    jml.l army_match_Entry_662960

.ORG $0F77
Hook_oregano_menu_030F77:
    stz.b $3E,x
    stz.b $4E,x
    inx
    inx
    cpx.w #$0010
    bcc -15 ; to C30F73
    jml.l oregano_menu_Entry_68B600
