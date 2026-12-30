"""Wrap and measure the locally supplied reference in the existing bold font."""
from contextlib import closing
from functools import lru_cache
import json
import re
import sqlite3

from english.bold import Font
from english.catalog import CATALOG
from research import PRIVATE,checked,require

# Field IDs, in order. Match the source control codes, including spellings.
LEADS = ("julian","ellen","sarah","thomas","khalid","mikhail","monica","catalina")
BRANCH = re.compile(r'\[\*(\w+)\](.*?)\[\*end\1\]',re.S)
DEFAULTS = {"NPCname $04":"Khalid","item $00":"Princess's Necklace"}
# Use example substitutions only for the future-room projection.
EXAMPLES = {**DEFAULTS,"nameTat":"Tatiana","NPCname $00":"Julian","NPCname $01":"Thomas",
            "NPCname $02":"Mikhail","NPCname $03":"Khalid","ART $00":"Art"}


@lru_cache(None)
def catalog():
    path = checked(PRIVATE/"reference/work/rs3.sqlite")
    with closing(sqlite3.connect(path.resolve().as_uri()+"?mode=ro&immutable=1",uri=True)) as db:
        return dict(db.execute("SELECT line,en FROM messages WHERE line BETWEEN 19454 AND 27374 ORDER BY line"))


def variant(n,leader=0,*,projection=False):
    s = catalog()[n]
    def select(m):
        return m[2] if m[1] in (LEADS[leader],"male" if leader in (0,3,4,5) else "female") else ""
    s = BRANCH.sub(select,s)
    for tag,value in (EXAMPLES if projection else DEFAULTS).items():
        s = s.replace("[*"+tag+"]",value)
    require("[" not in s and "]" not in s,f"Unresolved dialogue tag at {n}")
    return s.strip()


@lru_cache(None)
def font():
    return Font(json.loads((CATALOG/'bold.json').read_text()))


def rows(text):
    line = ""
    for word in text.split():
        joined = (line+" "+word).strip()
        if font().size(joined)>208:
            require(line and font().size(word)<=208,"Oversize word")
            yield line
            line = word
        else:
            line = joined
    if line:
        yield line


@lru_cache(None)
def line(s):
    return b"".join(font().cells(s,(font().size(s)+15)//16))


def speech(s):
    pages = []
    for p in s.split("⏸"):
        lines = list(rows(p))
        for i in range(0,len(lines),4):
            pages.append(b"\x24".join(line(k) for k in lines[i:i+4]))
    require(pages,"Empty dialogue")
    return b"\x28"+b"\x2c\x4f\x40".join(pages)+b"\x2c\x2a"


def measure():
    result = {}
    for key,ranges in [("episode",[(19454,20905),(23401,23700)]),("all",[(19454,27374)])]:
        blobs = []
        units = 0
        for n in catalog():
            if any(a<=n<=b for a,b in ranges):
                units += 1
                variants = {variant(n,i,projection=True) for i in range(8)}
                blobs.extend(speech(s) for s in variants if s.replace("⏸","").strip())
        unique = set(blobs)
        result[key] = dict(units=units,readings=len(blobs),unique=len(unique),
                 encoded=sum(map(len,blobs)),shared=sum(map(len,unique)),
                 directory=5*len(unique),longest=max(map(len,unique)))
    return result
