"""Lossless row packing for the lab's sparse, literal field programs."""
from struct import pack, unpack_from
from research import require


def encode(raw):
    """XY plus one literal, or (X|128) Y count plus consecutive literals."""
    out = bytearray(raw[:5])
    pos = 5
    while pos<len(raw):
        x,y = raw[pos:pos+2]
        require(x<128 and y<128,"Extended strip coordinate")
        group = bytearray()
        while raw[pos:pos+2]==bytes((x+len(group)//2,y)):
            pos += 2
            if raw[pos]&3==3:
                require(raw[pos:pos+2]==b'\x2b\0' and raw[pos+2]&3==3,"Expected unit rectangle")
                pos += 2
            require(raw[pos]&3,"Stamp in literal stream")
            group.extend(raw[pos:pos+2])
            pos += 2
        n = len(group)//2
        out.extend((x,y) if n==1 else (x|128,y,n))
        out.extend(group)
    require(decode(out)==raw,"Row compression mismatch")
    return bytes(out)


def decode(data):
    require(len(data)>=5,"Short strip header")
    w,h = (data[0]>>4)*32,(data[0]&15)*32
    end, = unpack_from('<H',data,3)
    require(0<w<=128 and 0<h<=128 and len(data)<=end,"Invalid strip header")
    out = bytearray(data[:5])
    p = 5
    while p<len(data):
        require(p+2<=len(data),"Truncated pair")
        x,y = data[p:p+2]
        p += 2
        n = 1
        if x&128:
            require(p<len(data) and data[p]>1,"Truncated or short run")
            n = data[p]
            p += 1
            x &= 127
        require(y<h and x+n<=w and p+2*n<=len(data),"Run past plane")
        for k in range(n):
            kind = data[p]&3
            require(kind,"Unsupported stamp")
            out.extend((x+k,y))
            if kind==3:
                out.extend((43,0))
            out.extend(data[p:p+2])
            p += 2
            require(len(out)<=end-len(data)+p,"In-place decode clobbers input")
    require(len(out)==end,"Native size mismatch")
    return bytes(out)


def tail(start,end,decoder):
    """The preceding MVN leaves DB=7F. Tail-call the bank-local expander."""
    require(0<start<end<65536,"Unsafe strip extent")
    return pack("<BHBHBH",0xa2,start,0xa0,end,0x4c,decoder&65535)
