"""No-input Snes9x replays of Julian's title demo on the actual BPS outputs."""
from concurrent.futures import ThreadPoolExecutor
from zipfile import ZipFile

from english import patch, replay
from english.interface import compose
from enhanced.tests import retro
from tools.cartridge import fixture, require, sha
from tools.review.cores import pixels
from . import dialogue, party_release
from .second_rewards import screen

HOME = party_release.INTRO_DEST/"review"
SHOTS = [9740,*range(10510,10631),11320,11940,12780]


def run(item):
    name,enhanced,raw = item
    if enhanced:
        data = retro.play(SHOTS[-1],{},[],SHOTS,raw=raw)
    else:
        data = replay.run(raw,SHOTS[-1],{},[],SHOTS)
    screen(data,10580,HOME/f"{name}.png")
    return data


def compare(before,after):
    changed = [f for f in SHOTS if before["video"][f]!=after["video"][f]]
    require(10580 in changed and all(10510<f<10630 for f in changed),
            "Unexpected title battle changes")
    points,_ = compose(dialogue.font(),"Twin Spike")
    left = min(x for x,y in points)
    ink = {(x-left,y) for x,y in points}
    ink.update((59,y) for y in range(3,13) if y!=10)
    # Compare the entire frame except for the paper inside Julian's
    # balloon. The old Japanese text is wider than the replacement.
    start,end = 96*3,216*3
    for f in changed:
        a,b = pixels(before,f),pixels(after,f)
        require(len(a)==len(b)==256*224*3,"Unexpected title resolution")
        for y in range(224):
            p = y*256*3
            if 47<=y<63:
                require(a[p:p+start]==b[p:p+start] and a[p+end:p+768]==b[p+end:p+768],
                        "Changed outside speech")
            else:
                require(a[p:p+768]==b[p:p+768],"Changed outside speech row")
    rgb = pixels(after,10580)
    for y in range(16):
        for x in range(96,216):
            p = ((47+y)*256+x)*3
            color = (3,3,3) if (x-128,y) in ink else (15,13,11)
            require(tuple(rgb[p:p+3])==color,"Twin Spike! text or background mismatch")
    return changed[0],changed[-1]


def main():
    HOME.mkdir(parents=True,exist_ok=True)
    jobs = []
    for key,_,_,kib,path,source,_ in party_release.EDITIONS:
        old = path.read_bytes()
        with ZipFile(party_release.INTRO_DEST/f"{key}-names-and-intro-{party_release.DATE}.zip") as z:
            new = patch.apply(fixture(),z.read(f"{key}-intro-from-jp-v1.1.bps"))
        require(sha(old)==source and sha(new)==party_release.INTRO[key],"Wrong build")
        jobs.extend([(key+"-before",kib==32,old),(key+"-after",kib==32,new)])
    with ThreadPoolExecutor(2) as workers:
        results = workers.map(run,jobs)
        for key,*_ in party_release.EDITIONS:
            print(key,"Twin Spike! verified, changed frames",compare(next(results),next(results)))


if __name__=="__main__":
    main()
