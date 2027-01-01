"""Build the party name and optional title demo fixes for both December 29 editions."""
from argparse import ArgumentParser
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
from . import intro_fix, party_names

DEST = Path("build/party-release")
INTRO_DEST = Path("build/intro-release")
DATE = "2027-01-01"
INTRO = {
    "rs3-en":"7caecef143239a22cc239b1329a672e0b95ba62b850f8e6dd57dc217c60b37d9",
    "rs3-enhanced":"2d0592fc24be849ca749bbcf5bf743508436873ae81705b32d6fe8ca64c90349",
}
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


def package(jp,prefix,edition,version,kib,path,source,target,*,intro=False):
    old = path.read_bytes()
    require(sha(old)==source,"Wrong December 29 build for "+edition)
    ledger = read(path.with_name("manifest.json"))["ledger"]
    edits = party_names.edits(old,ledger)
    image = bytearray(old)
    headers = [(p+44,p+48) for p in layout.HEADERS]
    spans = headers.copy()
    for p,code in edits.items():
        image[p:p+len(code)] = code
        spans.append((p,p+len(code)))
    new = seal(image)
    require(sha(new)==target,"Not the reviewed image for "+edition)
    edition_id = prefix
    title,slug = "Party name fix","party-names"
    extra = ""
    if intro:
        prior = new
        more = intro_fix.edits(old,ledger)
        for p,code in more.items():
            image[p:p+len(code)] = code
        changed = [(p,p+len(code)) for p,code in more.items()]
        spans.extend(changed)
        new = seal(image)
        target = INTRO[prefix]
        require(sha(new)==target,"Unreviewed intro fix for "+edition)
        title,slug = "Party names and Twin Spike","names-and-intro"
        prefix += "-intro"
        extra = "\nJulian now calls out Twin Spike! in English in the title screen demo.\n"
    full = f"{prefix}-from-jp-v1.1.bps"
    delta = f"{prefix}-update-from-{version}.bps"
    files = {full:patch.encode(jp,new),delta:update(old,new,spans)}
    inputs = {full:jp,delta:old}
    upgrade = ""
    if intro:
        last = f"{prefix}-update-from-party-names.bps"
        files[last] = update(prior,new,headers+changed)
        inputs[last] = prior
        upgrade = f"""
  {last}
  Use the {edition} ROM with the January 1 party name fix already applied.
  8 MiB, CRC32 {crc32(prior):08X}
  SHA-256 {sha(prior)}
"""
    files["README.txt"] = f"""Romancing SaGa 3 | {edition} | {title} | {DATE}

This fixes Japanese names in the party selection screen in Muse's Dream
and in battle command windows for companions such as Charl.
{extra}
Choose ONE patch

  {full}
  Use a clean, headerless Japanese v1.1 (Rev 1) ROM.
  4 MiB, CRC32 {crc32(jp):08X}
  SHA-256 {sha(jp)}

  {delta}
  Use the December 29, 2026 {edition} ROM.
  8 MiB, CRC32 {crc32(old):08X}
  SHA-256 {source}
{upgrade}
In a BPS patcher, select the matching patch and input ROM. Save the
result as a new .sfc file. {"All" if intro else "Both"} choices produce the same game. If the
source check fails, verify the input or use the clean Japanese route.
Never force a mismatch or apply {"multiple" if intro else "both"} patches.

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
        require(all(decode(src,z.read(name))==new for name,src in inputs.items()),
                "Patch verification failed for "+edition)
    return f"{edition_id}-{slug}-{DATE}.zip",buf.getvalue()


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--intro",action="store_true",help="Also fix Julian's title demo")
    intro = parser.parse_args().intro
    jp = fixture()
    packages = [package(jp,*row,intro=intro) for row in EDITIONS]
    dest = INTRO_DEST if intro else DEST
    dest.mkdir(parents=True,exist_ok=True)
    for name,data in packages:
        path = dest/name
        path.write_bytes(data)
        require(path.read_bytes()==data,"Archive write failed")
        print(sha(data),path)


if __name__=="__main__":
    main()
