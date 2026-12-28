"""Content-keyed private Snes9x and Accuracy replay cache."""
from pathlib import Path
from functools import lru_cache
from concurrent.futures import ThreadPoolExecutor
import os
import tempfile
import threading
import zlib

from tools.cartridge import require,sha
from tools.review import cores,platforms
from .build import OUT,shared,encoded,read
from .pilot import reference
from .replay import run


@lru_cache(None)
def carts():
    return dict(japanese=shared(),blackberry=reference(),english=(OUT/"english/rs3.sfc").read_bytes())


@lru_cache(None)
def library(path):
    return sha(Path(path).read_bytes())


_locks={}


def play(image,end,buttons,marks,photos=(),seed=None,core="SFC_CORE",board=None,cohort=None):
    path=os.environ[core]
    if seed is None:
        seed=bytes([255])*8192
    key=sha(encoded([sha(image),end,buttons,sorted(marks),sorted(photos),sha(seed),board,
                     library(path),sha(cores.WORKER.read_bytes()),sha(Path(__file__).with_name("replay.py").read_bytes())]))
    if cohort is not None:
        key=sha(encoded([key,cohort]))
    folder=OUT/"replays"/key
    with _locks.setdefault(key,threading.Lock()):
        return _capture(image,end,buttons,marks,photos,seed,path,key,folder,board)


def _capture(image,end,buttons,marks,photos,seed,path,key,folder,board):
    if not folder.exists():
        result=run(image,end,buttons,marks,photos,seed=seed,library=path,board=board)
        folder.parent.mkdir(exist_ok=True,parents=True)
        with tempfile.TemporaryDirectory(dir=folder.parent)as tmp:
            target=Path(tmp)/"capture"
            target.mkdir()
            data={"save":result.pop("save")}
            for field in ("ram","vram","video"):
                for f,blob in result.pop(field).items():
                    data[field+str(f)]=blob
            result.update(cache=key,blobs={name:sha(blob)for name,blob in data.items()})
            for name,blob in data.items():
                (target/name).write_bytes(zlib.compress(blob,1))
            (target/"meta.json").write_bytes(encoded(result))
            try:
                target.rename(folder)
            except OSError:
                # Identical seed saves can schedule identical replays concurrently.
                # Accept a concurrent install only after comparing every digest.
                if not folder.is_dir() or (folder/"meta.json").read_bytes()!=encoded(result):
                    raise
    result=read(folder/"meta.json")
    require(result["cache"]==key and result["rom"]==sha(image) and result["binary"]==library(path),"Stale core cache")
    for name in ("ram","vram","video"):
        result[name]={}
    for name,digest in result.pop("blobs").items():
        blob=zlib.decompress((folder/name).read_bytes())
        require(sha(blob)==digest,"Damaged core capture")
        if name=="save":
            result[name]=blob
        else:
            key=name.rstrip("0123456789")
            result[key][int(name[len(key):])]=blob
    require(set(result["ram"])==set(marks)and set(result["video"])==set(photos),"Missing requested frames")
    return result


def opening(pair):
    slot,side=pair
    end=(11400,9600,19800,11400,10800,10800,10800,9300)[slot]
    marks=list(range(300,end+1,150))
    photos=[720,1500,2400,3300,4500,6600,7800,end]
    data=play(carts()[side],end,platforms.buttons(slot,end,end),marks,photos)
    states={}
    for f,ram in data["ram"].items():
        def word(p,n=2):
            return int.from_bytes(ram[p:p+n],"little")
        states[f]=[word(0xf000,1),word(0xd51b),word(0xd0a7),word(0xd9aa),word(0xd9ac),word(0x1300,3),
            word(0x76,1),word(0x78,3),word(0x7b),ram[0xf300:0xf308].hex(),sha(ram[0xf400:0xf500])]
    result=dict(states=states,cache=data["cache"],screens={f:sha(blob)for f,blob in data["video"].items()})
    dest=OUT/"openings"
    dest.mkdir(exist_ok=True)
    (dest/f"{slot}-{side}.json").write_bytes(encoded(result))
    return result


def check_openings():
    games=carts()
    jobs=[(i,name)for i in (7,0,2,1,3,4,5,6)for name in games]
    with ThreadPoolExecutor(3)as pool:
        captures=dict(zip(jobs,pool.map(opening,jobs)))
    for i in range(8):
        first,second=[captures[i,k]for k in ("blackberry","english")]
        for key in ("screens","states"):
            require(first[key]==second[key],f"Opening {i} {key}")
    print("PASS 24 cold starts and eight English comparisons")


if __name__=="__main__":
    check_openings()
