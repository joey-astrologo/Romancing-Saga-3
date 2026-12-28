"""EC dialogue and FA staff bitmap strips. MSB at left, eight columns per strip."""
from functools import partial

from ..cartridge import require
from .archive import Unit
from .text import JP, STAFF


def character(i, staff=False):
    return STAFF[80+i] if staff else JP[i+80 if i < 176 else i+8192]


def pixels(block):
    require(len(block) == 16, "Expected one 16-by-8 glyph half")
    return [format((block[i]<<8)+block[i+8],"016b").translate(str.maketrans("01",".#")) for i in range(8)]


def bitmap(rows):
    require(len(rows) == 8 and all(isinstance(s,str) and len(s)==16 and not set(s)-{".","#"} for s in rows),
            "Invalid monochrome glyph")
    values = [int(s.replace(".","0").replace("#","1"),2) for s in rows]
    return bytes(v>>8 for v in values)+bytes(v&255 for v in values)


def pack_strip(fields, letters, height):
    glyphs = fields["glyphs"]
    require([g["letter"] for g in glyphs] == letters and all(
        set(g)=={"letter","rows"} and len(g["rows"])==height for g in glyphs), "Invalid font order or geometry")
    return b"".join(bitmap(g["rows"][y:y+8]) for y in range(0,height,8) for g in glyphs)


def extract(image):
    for name, base, count, readers in (
        ("JapaneseFont",0x2C0000,1024,("BuildGlyphPlanes","ExpandMenuGlyph","DrawBattleGlyph")),
        ("StaffFont",0x3A6000,163,("LocateStaffGlyph","UploadStaffQuadrant")),
    ):
        for first in range(0,count,8):
            p = base+first*32
            n = min(8,count-first)
            letters = [character(first+k,name=="StaffFont") for k in range(n)]
            # Last FA strip has five vacant columns. Do not absorb unrelated zeros.
            for half in range(1 if n==8 else 2):
                start, height = p+128*half, 16 if n==8 else 8
                glyphs = []
                for i,c in enumerate(letters):
                    rows = []
                    for y in range(0,height,8):
                        q = start+i*16+y*16
                        rows.extend(pixels(image[q:q+16]))
                    glyphs.append(dict(letter=c,rows=rows))
                yield Unit(name,first*2+half,start,start+2*n*height,dict(glyphs=glyphs),
                           partial(pack_strip,letters=letters,height=height),readers,"5C")
