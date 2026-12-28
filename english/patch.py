"""Private BPS export. Reuse Japanese source ranges in both halves of the image."""
from struct import pack,unpack_from
from pathlib import Path
from tempfile import TemporaryDirectory
from zlib import crc32
import re
from tools.cartridge import require,sha,fixture
from .build import OUT,encoded,read,shared


def number(n):
    require(type(n)is int and 0<=n<1<<32,"BPS integer")
    out=bytearray()
    while n>=128:
        out.append(n&127)
        n=(n>>7)-1
    out.append(n|128)
    return bytes(out)


def encode(source,target):
    require(source and len(target)==2*len(source),"Expected a doubled image")
    out=bytearray(b"BPS1"+number(len(source))+number(len(target))+number(0))
    cursor=0
    for bank in range(2):
        data=target[bank*len(source):(bank+1)*len(source)]
        diff=bytes(x^y for x,y in zip(source,data))
        p=0
        for match in re.finditer(b"\0{6,}",diff):
            a,b=match.span()
            if a>p:
                out+=number((a-p-1)*4+1)+data[p:a]
            out+=number((b-a-1)*4+2*bank)
            if bank:
                out+=number(2*abs(a-cursor)+int(a<cursor))
                cursor=b
            p=b
        if p<len(data):
            out+=number((len(data)-p-1)*4+1)+data[p:]
    out+=pack("<II",crc32(source),crc32(target))
    out+=pack("<I",crc32(out))
    return bytes(out)


def apply(source,patch):
    """Strict reader for our three-action profile. No unbounded output size."""
    require(patch[:4]==b"BPS1"and len(patch)>=19,"Patch header")
    stop=len(patch)-12
    base,expected,digest=unpack_from("<III",patch,stop)
    require(crc32(patch[:-4])==digest and crc32(source)==base,"Patch or source checksum")
    pos=4
    def integer():
        nonlocal pos
        value=0
        for shift in range(0,35,7):
            require(pos<stop,"Missing patch operand")
            x=patch[pos]
            pos+=1
            value+=(x&127)<<shift
            if x&128:
                require(value<1<<32,"Overlong patch operand")
                return value
            value+=128<<shift
        raise ValueError("Unterminated patch operand")
    size=2*len(source)
    require(integer()==len(source) and integer()==size and integer()==0,"Patch input or metadata")
    out=bytearray()
    cursor=0
    while pos<stop:
        op=integer()
        n=1+(op>>2)
        kind=op&3
        require(len(out)+n<=size,"BPS overflow")
        if kind==1:
            require(pos+n<=stop,"Short literal")
            out.extend(patch[pos:pos+n])
            pos+=n
        else:
            require(kind in (0,2),"Unsupported action")
            start=len(out)
            if kind==2:
                offset=integer()
                start=cursor+(offset>>1)*(-1 if offset&1 else 1)
                cursor=start+n
            require(0<=start<=len(source)-n,"Source range")
            out.extend(source[start:start+n])
    require(len(out)==size and crc32(out)==expected,"Target length or checksum")
    return bytes(out)


def release():
    source=fixture()
    target=(OUT/"english/rs3.sfc").read_bytes()
    require(source==shared()and sha(target)==read(OUT/"english/manifest.json")["sha256"],"Stale input")
    patch=encode(source,target)
    require(patch==encode(source,target),"Unstable encoding")
    info=dict(japanese=sha(source),english=sha(target),bps=sha(patch),size=len(patch))
    # Keep the original private export for existing scripts. Verify even
    # on warm builds, and replace only missing or stale outputs.
    require(apply(source,patch)==target,"Patch round trip")
    private=OUT/"private"
    private.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=OUT) as tmp:
        for path,data in ((OUT/"english/rs3-en.bps",patch),
                          (private/"rs3-en.bps",patch),
                          (private/"checks.json",encoded(info))):
            if path.is_file() and path.read_bytes()==data:
                continue
            staged=Path(tmp)/path.name
            staged.write_bytes(data)
            require(staged.read_bytes()==data,"Patch export failed")
            staged.replace(path)
    print("Verified private patch",info)


if __name__=="__main__":
    release()
