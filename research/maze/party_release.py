"""Reproduce the two reviewed name fixes from the December 29 release images."""
from io import BytesIO
from pathlib import Path
from struct import pack
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from zlib import crc32

from english import layout, patch
from english.build import read
from enhanced import ENGLISH, OUT, ROM
from enhanced.tests.integration import decode
from research.c1 import seal
from tools.cartridge import fixture, require, sha
from . import party_names

DEST = Path("build/party-release")
DATE = "2027-01-01"
# Pin both ends. Even a later, valid development image must not enter these ZIPs.
EDITIONS = (
    ("rs3-en","Standard English","2026-12-29",8,Path("build/english/english/rs3.sfc"),ENGLISH,
     "9fc591d27fec81de9b5396c263851450d2ea65b044f4d4d7a3dcfed4bbbacd69"),
    ("rs3-enhanced","Enhanced 1.0","1.0",32,OUT/ROM,
     "03ef2f885ba67bcf3e11e212bebb53dce9b79492b49296e0eb78719cfd1b4ce8",
     "e82c468f4202eed1e40e4e83165e7157917cb584db8e2a72e29a5925de991f9f"),
)


def update(old,new,spans):
    """Same-size BPS. Copy unchanged ranges and emit only the approved edits."""
    size = patch.number(len(old))
    require(len(old)==len(new),"Update changed cartridge size")
    data = bytearray(b"BPS1"+size+size+patch.number(0))
    pos = 0
    for a,b in sorted(spans)+[(len(old),len(old))]:
        require(pos<=a<=b<=len(old) and old[pos:a]==new[pos:a],"Unexpected release edit")
        if a>pos:
            data += patch.number(4*(a-pos-1))  # SourceRead
        if b>a:
            data += patch.number(4*(b-a-1)+1)+new[a:b]  # TargetRead
        pos = b
    data += pack("<II",crc32(old),crc32(new))
    data += pack("<I",crc32(data))
    return bytes(data)


def package(jp,prefix,edition,version,kib,path,source,target):
    old = path.read_bytes()
    require(sha(old)==source,"Wrong December 29 build for "+edition)
    edits = party_names.edits(old,read(path.with_name("manifest.json"))["ledger"])
    image = bytearray(old)
    spans = [(p+44,p+48) for p in layout.HEADERS]
    for p,code in edits.items():
        image[p:p+len(code)] = code
        spans.append((p,p+len(code)))
    new = seal(image)
    require(sha(new)==target,"Not the reviewed image for "+edition)
    full = f"{prefix}-from-jp-v1.1.bps"
    delta = f"{prefix}-update-from-{version}.bps"
    files = {full:patch.encode(jp,new),delta:update(old,new,spans)}
    files["README.txt"] = f"""Romancing SaGa 3 | {edition} | Party name fix | {DATE}

This fixes Japanese names in the party selection screen in Muse's Dream
and in battle command windows for companions such as Charl.

Choose ONE patch

  {full}
  Use a clean, headerless Japanese v1.1 (Rev 1) ROM.
  4 MiB, CRC32 {crc32(jp):08X}
  SHA-256 {sha(jp)}

  {delta}
  Use the December 29, 2026 {edition} ROM.
  8 MiB, CRC32 {crc32(old):08X}
  SHA-256 {source}

In a BPS patcher, select the matching patch and input ROM. Save the
result as a new .sfc file. Both choices produce the same game. If the
source check fails, verify the input or use the clean Japanese route.
Never force a mismatch or apply both patches.

Keep your progress

Save in the game and close the emulator. Back up your ROM and .srm file.
Keep using your {kib} KiB in-game save from this edition. If your emulator
matches saves by filename, give a copy of the save the same base name as
the new ROM. Start the game and choose Continue. Avoid loading an old
emulator save state. Keep Standard and Enhanced saves separate.

Patched ROM (8 MiB)
CRC32 {crc32(new):08X}
SHA-256 {target}
""".encode()
    buf = BytesIO()
    with ZipFile(buf,"w") as z:
        for name,content in files.items():
            info = ZipInfo(name,(*map(int,DATE.split("-")),0,0,0))
            info.create_system = 3
            info.external_attr = 0o100644 << 16
            z.writestr(info,content,compress_type=ZIP_DEFLATED,compresslevel=9)
    with ZipFile(buf) as z:
        require(z.namelist()==list(files) and z.testzip() is None,"Archive contents")
        require(decode(jp,z.read(full))==new and decode(old,z.read(delta))==new,
                "Patch verification failed for "+edition)
    return f"{prefix}-party-names-{DATE}.zip",buf.getvalue()


def main():
    jp = fixture()
    packages = [package(jp,*row) for row in EDITIONS]
    DEST.mkdir(parents=True,exist_ok=True)
    for name,data in packages:
        path = DEST/name
        path.write_bytes(data)
        require(path.read_bytes()==data,"Archive write failed")
        print(sha(data),path)


if __name__=="__main__":
    main()
