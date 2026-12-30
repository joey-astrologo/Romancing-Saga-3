"""8G2j. Host packing and an isolated native reader. Never emits a playtest."""
from collections import Counter
from pathlib import Path
from struct import pack,unpack_from
from tempfile import TemporaryDirectory

from english.assembler import assemble
from enhanced.tests import retro
from research import require
from tools.resources import probe as reset
from . import library,walking
from .field import probe


def train(messages):
    # Raw projected speech only. Do not reinterpret event bytecode, addresses
    # or selection tables. Every phrase expands directly, no recursion on SFC.
    alphabet = sorted(set(b"".join(messages)))
    require(alphabet and 0 not in alphabet and all(messages),"Not a speech corpus")
    words = [bytes([v]) for v in alphabet]
    mapping = bytes.maketrans(bytes(alphabet),bytes(range(len(words))))
    encoded = [m.translate(mapping) for m in messages]
    while len(words)<256:
        counts = Counter(pair for row in encoded for pair in zip(row,row[1:]))
        if not counts:
            break
        pair,n = min(counts.items(),key=lambda r:(-r[1],r[0]))
        joined = words[pair[0]]+words[pair[1]]
        if n<=len(joined)+1:
            break
        key,new = bytes(pair),bytes([len(words)])
        encoded = [s.replace(key,new) for s in encoded]
        words.append(joined)
    offsets = bytearray(512)
    text = bytearray()
    for i,s in enumerate(words):
        offsets[2*i:2*i+2] = pack("<H",512+len(text))
        text.extend(s+b"\0")
    return bytes(offsets+text),encoded


def decode(dictionary,stream,size):
    out = bytearray()
    require(512<len(dictionary)<=65535 and stream and 0<size<=65535,"Bad record")
    for token in stream:
        p, = unpack_from("<H",dictionary,2*token)
        require(512<=p<len(dictionary),"Invalid phrase")
        end = dictionary.find(b"\0",p)
        require(p<end and len(out)+end-p<=size,"Bad output bound")
        out.extend(dictionary[p:end])
    require(len(out)==size,"Short record")
    return bytes(out)


def capacity(ext,replace,extra):
    # Hold the actual map, VM, index, uncompressed event code and other
    # owners fixed. Only reclaim the selected bank-local message allocations.
    guard = walking.GUARD
    spans = [tuple(s) for s in ext.free if s[0]<s[1]]
    charged = []
    for a,b,label in ext.writes:
        if label=="dialogue" and ext.raw[a:b] in replace:
            spans.append((a-guard,b+guard))
            charged.append(ext.raw[a:b])
    require(Counter(charged)==Counter(replace.keys()),"Missing or aliased record")
    merged = []
    for a,b in sorted(spans):
        if merged and a==merged[-1][1] and a>>16==merged[-1][0]>>16:
            merged[-1][1] = b
        else:
            require(not merged or a>=merged[-1][1],"Overlap")
            merged.append([a,b])
    sizes = [n for n in replace.values() if n]+extra
    for n in sorted(sizes,reverse=True):
        walking.reserve(merged,n)
    usable = [b-a-2*guard for a,b in merged if b-a>2*guard]
    return dict(available=sum(usable),largest=max(usable),payload=sum(sizes),
                guards=2*guard*len(sizes),allocations=len(sizes))


def native(raw,dictionary,encoded,plain):
    # Single reset test, one invocation per entry. Run out of C3 with all data
    # in temporary banks and output in unused test WRAM. Check every record
    # length before advancing and both output canaries at the host boundary.
    code = assemble(Path(__file__).with_name("expand.asm"),["-D",f"Phrases={0xc31000}"])[0]
    source = b"".join(encoded)
    expected = b"".join(plain)
    require(len(source)<65536 and len(expected)<65534 and len(code)<1024 and
            len(dictionary)<=0x1000 and len(encoded)==len(plain)<1024,"Test bank limit")
    rows = b"".join(pack("<HH",len(a),len(b)) for a,b in zip(encoded,plain))
    main = f"""lda.w #$0600
tcd
stz.b $00
lda.w #1
sta.b $07
sep #$20
lda.b #$c4
sta.b $02
lda.b #$7f
sta.b $09
lda.b #$a7
sta.l $7f0000
sta.l {0x7f0001+len(expected)}
ldx.w #0
Loop:
    rep #$20
    lda.l $c32000,x
    sta.b $03
    lda.l $c32002,x
    sta.b $05
    phx
    jsl.l $c30000
    plx
    bcs Stop
    rep #$20
    lda.b $00
    clc
    adc.b $03
    sta.b $00
    lda.b $07
    clc
    adc.b $05
    sta.b $07
    inx
    inx
    inx
    inx
    cpx.w #{len(rows)}
    bne Loop
    sep #$20
    lda.b #$73
    sta.l $7e3100
    ; Refuse a short destination without overwriting a canary.
    rep #$20
    stz.b $00
    stz.b $05
    lda.w #1
    sta.b $03
    jsl.l $c30000
    bcc Stop
    lda.b #$05
    sta.l $7e3101
Stop:
    bra Stop"""
    with TemporaryDirectory() as tmp:
        image = bytearray(raw)
        script = reset.harness(0xc0,[(main,0x3100,2)],0x8000)
        image[:0x400000] = reset.test_image(Path(tmp),raw[:0x400000],0xc0,script,0x8000)
        image[0x40ff00:0x40ff04] = image[0xff00:0xff04]
        for p,data in [(0x30000,code),(0x31000,dictionary),(0x32000,rows),(0x40000,source)]:
            image[p:p+len(data)] = data
        result = retro.play(480,{},[480],raw=bytes(image))
    ram = result["ram"][480]
    require(ram[0x3100:0x3102]==bytes.fromhex("7305") and
            ram[65536:65538+len(expected)]==b"\xa7"+expected+b"\xa7",
            f"Native expansion mismatch {ram[0x3100:0x3102].hex()} {ram[0x600:0x60e].hex()}")
    return dict(reader=len(code),sha=probe.sha(expected),core=result["binary"])


def check(ext,vm):
    lib = vm.library
    lib.audit(ext.raw)
    projected = list(library.projected())
    plain = sorted(set(projected))
    require(len(plain)==515 and set(plain)<=set(lib.entries),"Projection drift")
    dictionary,encoded = train(plain)
    for msg,stream in zip(plain,encoded):
        require(decode(dictionary,stream,len(msg))==msg,"Phrase round trip")
    native_stats = native(ext.stock,dictionary,encoded,plain)
    # Substring aliases need both the start and exclusive end of each body.
    # Retain every original index entry and require exact byte matches.
    aliases = {}
    for v in sorted(set(lib.entries),key=lambda v:(-len(v),v)):
        full = next((u for u in aliases if aliases[u] and v in u),None)
        aliases[v] = 0 if full else len(v)
    costs = dict(unchanged=capacity(ext,{},[]),substring=capacity(ext,aliases,[]))
    # An upper bound on opportunity, keeping the 5-byte index. Include a
    # separate size word per compressed body and reserve 256 for integration.
    sizes = {v:len(s) for v,s in zip(plain,encoded)}
    costs["phrases"] = capacity(ext,sizes,[len(dictionary),native_stats["reader"],2*len(plain),256])
    shared = sum(map(len,plain))
    return dict(records=len(plain),readings=len(projected),before=sum(map(len,projected)),
                shared=shared,encoded=sum(map(len,encoded)),table=len(dictionary),
                longest=max(map(len,plain)),aliases=sum(n==0 for n in aliases.values()),
                alias_bytes=sum(len(v) for v,n in aliases.items() if not n),placement=costs,
                native=native_stats)
