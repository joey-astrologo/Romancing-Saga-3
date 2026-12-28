"""Proven duplicate runs without independent loader credit."""
from ..cartridge import require,sha

# Destination, source, length. The second E1 range omits actor ID 152's 22 tiles.
# Each isolated tile below also appears in a selected pose in the same bank.
# No reader is asserted at its redundant physical position.
TILES = (
    (0x1A3640,0x1A3700),
    (0x1A52A0,0x1A4840),
    (0x1A6F00,0x1A64A0),
    (0x1A8B60,0x1A8100),
    (0x1AA7C0,0x1A9D60),
    (0x1AC420,0x1AB9C0),
    (0x1AE080,0x1AD620),
    (0x1AFCE0,0x1AF280),
    (0x1B19E0,0x1B0F80),
    (0x1B3640,0x1B2720),
    (0x1B7120,0x1B66C0),
    (0x1B8FA0,0x1B8540),
    (0x1BAC00,0x1BA1A0),
    (0x1BC860,0x1BBE00),
    (0x1BE4C0,0x1BDA60),
    (0x1C3640,0x1C2BE0),
    (0x1C52A0,0x1C4840),
    (0x1C6F00,0x1C64A0),
    (0x1C8B60,0x1C8100),
    (0x1CA7C0,0x1C9D60),
    (0x1CC420,0x1CB9C0),
    (0x1CE080,0x1CD620),
    (0x1D3640,0x1D2720),
    (0x1D52A0,0x1D5360),
    (0x1D6F00,0x1D70A0),
    (0x1F6B40,0x1F6BC0),
    (0x1FCB80,0x1FC120),
    (0x21F200,0x21E7A0),
)
# E1:F200 itself is a duplicate, so D6:FF40 uses its encoded counterpart directly.
# Sixteen unindexed empty pages match sixteen consecutive encoded FieldPages.
COPIES = ((0x0D0C21,0x0D1061,16*68),(0x16C000,0x21B000,0x2360),(0x16E360,0x21D620,0x1BE0),
          (0x16FF40,0x21E7A0,32),(0x16FF60,0x21F220,160),
          *((p,q,32) for p,q in TILES),(0x2A5A75,0x2A5875,395))


def copy_products(image,spans,encoded=None,folder=None):
    owners = [s for s in spans if s.kind=="replica"]
    require([(s.start,s.size) for s in owners]==[(p,n) for p,_,n in COPIES],"Wrong replica coverage")
    report = {}
    for s,(p,q,n) in zip(owners,COPIES):
        source, = [r for r in spans if r.kind=="resource" and r.start<=q<q+n<=r.end]
        data = (image if encoded is None else encoded)[q:q+n]
        require(data==image[p:p+n] and len(data)==n,"Replica disagrees with encoded source")
        if folder is not None:
            require(encoded is not None,"Cannot emit unverified original slices")
            (folder/(s.name+".bin")).write_bytes(data)
        report[s.name] = dict(start=p,size=n,source=source.name,offset=q-source.start,sha256=sha(data))
    return report
