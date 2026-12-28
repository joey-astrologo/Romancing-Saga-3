"""EA:9FF8's stateful compressed stream. Preserve inheritance, even through copies."""
from functools import partial

from ..cartridge import require, sha
from .archive import Unit
from .packing import Reader, read_lz, word
from .streams import CONDITIONAL, compressed, expand


def describe(data,plan):
    ops = []
    cursor = 0
    for p,d,n in plan["copies"]:
        if cursor<p:
            ops.append({"literal":compressed(data[cursor:p])})
        ops.append({"copy":d,"length":n} if d else {"inherit":n})
        cursor = p+n
    if cursor<len(data):
        ops.append({"literal":compressed(data[cursor:])})
    return dict(operations=ops,unused=plan["unused"])


def compile_stream(fields,capacity):
    """Resolve every output byte to a literal or to an input WRAM address."""
    tokens,values = [],[]
    for op in fields["operations"]:
        if set(op)=={"literal"}:
            data = expand(op["literal"])
            require(data and len(values)+len(data)<=capacity,"Invalid conditional literal")
            values.extend(data)
            tokens.extend(bytes([v]) for v in data)
            continue
        if set(op)=={"inherit"}:
            d,n = 0,op["inherit"]
        else:
            require(set(op)=={"copy","length"},"Unknown conditional operation")
            d,n = op["copy"],op["length"]
            require(type(d) is int and 1<=d<=min(4095,len(values)),"Bad conditional distance")
        require(type(n) is int and 3<=n<=18 and len(values)+n<=capacity,"Invalid conditional extent")
        tokens.append(bytes([d&255,(d>>8)*16+n-3]))
        for _ in range(n):
            values.append(values[-d] if d else -1-len(values))
    result = bytearray()
    unused = fields["unused"]
    require(tokens and type(unused) is int and 0<=unused<1<<(-len(tokens)%8),"Invalid conditional flags")
    for p in range(0,len(tokens),8):
        group = tokens[p:p+8]
        flags = sum(1<<i for i,t in enumerate(group) if len(t)==1)
        if len(group)<8:
            flags |= unused<<len(group)
        result.append(flags)
        result.extend(b"".join(group))
    return word(len(result))+result,values


def encode(fields,tail):
    stream,values = compile_stream(fields,0x3000)
    require(len(values)==0x2D03 and len(stream)==0xC74 and sha(stream[0xC00:])==tail,
            "Changed conditional extent or shared D9 tiles")
    return stream[:0xC00]


def extract(image):
    reader = Reader(image,CONDITIONAL,0x190074)
    data,plan = read_lz(reader,0x3000,bytes(0x3000))
    fields = describe(data,plan)
    stream,values = compile_stream(fields,0x3000)
    require(reader.p==reader.end and stream==image[CONDITIONAL:reader.end],"Conditional reassembly")
    for seed in (bytes([0x55])*0x3000,bytes([0xAA])*0x3000,bytes(range(256))*48):
        actual,_ = read_lz(Reader(stream),0x3000,seed)
        require(bytes(v if v>=0 else seed[-1-v] for v in values)==actual,"Inherited byte disagreement")
    yield Unit("ConditionalLz",0,CONDITIONAL,0x190000,fields,partial(encode,tail=sha(stream[0xC00:])),
               ("LoadThirdScene","UnpackSharedStream"),"5N")
