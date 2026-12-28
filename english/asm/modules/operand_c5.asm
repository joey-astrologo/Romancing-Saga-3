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

.ORG $440B
Hook_field_build_05440B:
    ldy.w #$FE00

.ORG $4410
Hook_field_build_054410:
    lda.b #$D7

.ORG $441C
Hook_field_build_05441C:
    ldy.w #$FE4C

.ORG $4421
Hook_field_build_054421:
    lda.b #$D7

.ORG $4B01
Hook_dill_menu_054B01:
    lda.w #$0480

.ORG $4E1C
Hook_dill_menu_054E1C:
    lda.b #$03

.ORG $50B8
Hook_dill_menu_0550B8:
    lda.b #$03

.ORG $526A
Hook_dill_menu_05526A:
    lda.b #$03

.ORG $52F5
Hook_dill_menu_0552F5:
    lda.b #$14

.ORG $52FD
Hook_dill_menu_0552FD:
    lda.b #$08

.ORG $7D94
Hook_cinnamon_menus_057D94:
    ldy.w #$00F2

.ORG $7DF0
Hook_cinnamon_menus_057DF0:
    lda.b #$48

.ORG $7DFA
Hook_cinnamon_menus_057DFA:
    lda.b #$78

.ORG $7E8F
Hook_cinnamon_menus_057E8F:
    lda.b #$12

.ORG $7E93
Hook_cinnamon_menus_057E93:
    lda.b #$02

.ORG $7EA4
Hook_cinnamon_menus_057EA4:
    lda.b #$0B

.ORG $7EAC
Hook_cinnamon_menus_057EAC:
    lda.b #$04

.ORG $7EB0
Hook_cinnamon_menus_057EB0:
    ldy.w #$0122

.ORG $8836
Hook_creation_brook_058836:
    lda.b #$07

.ORG $8843
Hook_creation_brook_058843:
    lda.b #$03

.ORG $885C
Hook_creation_brook_05885C:
    lda.b #$03

.ORG $8860
Hook_creation_brook_058860:
    ldy.w #$01BE

.ORG $8884
Hook_creation_brook_058884:
    lda.b #$03

.ORG $8888
Hook_creation_brook_058888:
    ldy.w #$01A6

.ORG $8898
Hook_creation_brook_058898:
    lda.b #$03

.ORG $889C
Hook_creation_brook_05889C:
    ldy.w #$01B2

.ORG $88C0
Hook_creation_brook_0588C0:
    lda.b #$13

.ORG $88CD
Hook_creation_brook_0588CD:
    lda.b #$07

.ORG $88D1
Hook_creation_brook_0588D1:
    ldy.w #$01CE

.ORG $89B5
Hook_creation_brook_0589B5:
    lda.b #$03

.ORG $89D3
Hook_creation_brook_0589D3:
    lda.b #$03

.ORG $89D7
Hook_creation_brook_0589D7:
    ldy.w #$01B2

.ORG $8B86
Hook_creation_cedar_058B86:
    ldy.w #$03CE

.ORG $8B8B
Hook_creation_maple_058B8B:
    ldy.w #$03FA

.ORG $8EEE
Hook_creation_maple_058EEE:
    ldy.w #$03FA

.ORG $90A4
Hook_creation_grove_0590A4:
    ldy.w #$024C

.ORG $90E4
Hook_creation_grove_0590E4:
    lda.b #$03

.ORG $90E8
Hook_creation_grove_0590E8:
    ldy.w #$0238

.ORG $910D
Hook_creation_grove_05910D:
    ldy.w #$0244

.ORG $9117
Hook_creation_grove_059117:
    ldy.w #$0248

.ORG $912B
Hook_creation_grove_05912B:
    ldy.w #$0230

.ORG $9170
Hook_creation_grove_059170:
    ldy.w #$0250

.ORG $91A0
Hook_creation_grove_0591A0:
    lda.b #$0A

.ORG $91D0
Hook_creation_grove_0591D0:
    lda.w #$0580

.ORG $939B
Hook_creation_grove_05939B:
    lda.w #$0280

.ORG $93F2
Hook_creation_grove_0593F2:
    ldy.w #$0258

.ORG $9413
Hook_creation_grove_059413:
    lda.b #$03

.ORG $9427
Hook_creation_grove_059427:
    lda.w #$00C0

.ORG $9758
Hook_sycamore_portrait_059758:
    bra 6 ; to C59760

.ORG $98BB
Hook_creation_grove_0598BB:
    lda.b #$03

.ORG $9C01
Hook_creation_brook_059C01:
    lda.b #$07

.ORG $9C0E
Hook_creation_brook_059C0E:
    lda.b #$03

.ORG $9C17
Hook_creation_brook_059C17:
    ldy.w #$01A6

.ORG $9C21
Hook_creation_brook_059C21:
    ldy.w #$01B2

.ORG $9C86
Hook_creation_brook_059C86:
    ldy.w #$01CA

.ORG $9E60
Hook_sage_menu_059E60:
    lda.w #$2190

.ORG $9E66
Hook_sage_menu_059E66:
    lda.w #$0400

.ORG $9E85
Hook_sage_menu_059E85:
    lda.b #$04

.ORG $9E89
Hook_sage_menu_059E89:
    ldy.w #$004E

.ORG $9E96
Hook_sage_menu_059E96:
    lda.b #$0B

.ORG $9E9A
Hook_sage_menu_059E9A:
    lda.b #$04

.ORG $9EA9
Hook_sage_menu_059EA9:
    lda.b #$04

.ORG $9EAF
Hook_sage_menu_059EAF:
    lda.b #$0B

.ORG $9EBA
Hook_sage_menu_059EBA:
    lda.b #$04

.ORG $9EEC
Hook_sage_menu_059EEC:
    lda.b #$02

.ORG $9EF0
Hook_sage_menu_059EF0:
    ldy.w #$006A

.ORG $9F0B
Hook_sage_menu_059F0B:
    lda.b #$03

.ORG $9F0F
Hook_sage_menu_059F0F:
    ldy.w #$005E

.ORG $BDD9
Hook_tactics_05BDD9:
    sbc.b #$08

.ORG $BDE9
Hook_tactics_05BDE9:
    ldx.w #$03A4

.ORG $F9F9
Hook_field_build_05F9F9:
    rts

.ORG $FFD8
Hook_field_build_05FFD8:
    lda.b #$D7
