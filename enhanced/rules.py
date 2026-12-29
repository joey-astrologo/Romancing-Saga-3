"""English-independent allowlists. Numbers are zero-based cartridge IDs."""
from tools.cartridge import require

# Each group includes its category tag and count in FE:37FF onward. These are
# the first eight categories consumed by C5:448E. Spells use distinct policy.
ARTS = ((0x96,0xa5),(0x0f,0x1d),(0x28,0x33),(0x38,0x43),
        (0x49,0x53),(0x5d,0x67),(0x6e,0x7b),(0x82,0x8e))
EVASIONS = (0xd8,0xfd)
# PartyWork.Inheritance (9471), second initialized array. Zero based.
EXCLUDED = frozenset(bytes.fromhex(
    "13 16 1b 25 2c 34 41 48 4c 4f 57 66 71 94 b2 b7 bf c7 d7 d8 df ef f0"))
ACCESSORIES = range(0xf6,0xfa)
UNASSIGNED = {0xee,*range(0xfa,0xfe),0xff}


def cap(i):
    if i in EXCLUDED or i in UNASSIGNED:
        return 0
    return 9 if 8<=i<=0xdf or i in ACCESSORIES else 99


def mastery():
    bits = bytearray(32)
    for first,last in (*ARTS,EVASIONS):
        for i in range(first,last+1):
            bits[i//8] |= 128>>(i%8)
    return bytes(bits)


def verify(stock):
    p = 0x3e37ff
    for k,(a,b) in enumerate(ARTS):
        values = bytes([k,b+1-a])+bytes(range(a,b+1))
        require(stock[p:p+len(values)]==values,"Changed art list")
        p += len(values)
    a,b = EVASIONS
    require(stock[0x3e38a7:0x3e38cf]==bytes([a,b-a+1,*range(a,b+1)]),"Evasion list")
    require(set(stock[0x3e3f4b:0x3e3f8b])=={*range(40),255},"Combination flags")
    require(set(stock[0x2fd7c9:0x2fd7f9])==set(range(48)),"Army orders")
    require(not any(stock[0x3dee5c:0x3def5c]),"Review opening storage defaults")
    require(stock[0x545f7:0x545ff]==bytes([1,2,3,4,5,6,7,0]),"Art category order")


def canonical(i):
    if i==32:
        return 9
    if 33<=i<=40:
        return 18
    if i==27:
        return 255
    return i if 0<=i<32 else 255


def equipment(i):
    # Encode item zero (Balm) separately from a vacant equipment slot.
    return i+1 if (i<224 or i in ACCESSORIES) and cap(i) else 0


def fixed(stock):
    from tools.members import template
    locked = {i for i in range(8,224) if stock[
        0x3e0001+4*i if i<96 else 0x3e0185+9*(i-96)]&128}
    require(locked=={0x0d,0x28,0x70,0x71,0x72,0x86,0x87,0x9f},"Gear lock policy")
    return bytes(equipment(v) if v in locked else 0 for i in range(32)
                 for v in template(stock,i)[31:39])


def formations(stock):
    from tools.members import template
    ids = [template(stock,i)[39] for i in range(32)]
    require(max(ids)<11,"Formation outside the five-member set")
    return b"".join((0x8000>>v).to_bytes(2,"big") for v in ids)


def loadouts(stock):
    from tools.members import template
    locks = fixed(stock)
    # PlayerWorkDefault 26 has an empty loadout once its old gear has
    # been banked. The SFC transformation supplies gear in place.
    return bytes(0 if i==26 or locks[i*8+j] else equipment(v)
                 for i in range(32) for j,v in enumerate(template(stock,i)[31:39]))


def defaults(stock):
    # Indexed by canonical ID. This is development only, never a new recruit.
    from tools.members import template, initialize
    rows = bytearray()
    for i in range(32):
        r = initialize(bytes(128),i,template(stock,i),0)
        book = bytes(v for v in r[63:71] if i!=26 and 170<=v<212 and magic(stock)[v-170])
        rows += bytes([i,4])+r[37:49]+r[27:30:2]+book.ljust(8,b"\xff")
    return bytes(rows)


def growth(stock):
    """Twelve level flags, growth flag and starting HP, spare byte."""
    from tools.members import template
    rows = bytearray(512)
    for i in range(32):
        r = template(stock,i)
        rows[16*i+12] = r[4]>>7
        rows[16*i+13:16*i+15] = (int.from_bytes(r[3:5],"little")&1023).to_bytes(2,"little")
        for j,v in enumerate(r[13:21]):
            if j==7:
                rows[16*i+11] = int(i in (3,5))
                continue
            if not v&128 or j in (5,6) and not v&31:
                continue
            index = j if j<5 else (5 if j==5 else 9)+((v>>5)&3)
            require(index<12,"Growth row")
            rows[16*i+index] = 1
    return bytes(rows)


def heroes(stock):
    from tools.members import template
    # Guardian schools from the inheritance path, indexed by character,
    # independent of the star selected on the new game's creation screen.
    guardian = (4,2,2,3,0,4,1,0)
    return b"".join(bytes(k&31 for k in template(stock,i)[13:18])+
                    bytes([guardian[i],template(stock,i)[39],0]) for i in range(8))


def magic(stock):
    # Six lists: starter ID, six spells. The four final elemental spells
    # need a story unlock. Vampire skills belong to Leonid's own template.
    start = 0x3e3877
    out = bytearray(42)
    for school in range(6):
        first = 170+7*school
        p = start+8*school
        require(stock[p:p+8]==bytes([first,6,*range(first+1,first+7)]),"Spell list")
        for spell in range(first,first+7):
            if spell not in (176,183,190,197):
                out[spell-170] = school+1
    return bytes(out)
