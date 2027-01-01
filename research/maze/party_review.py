"""Private release controls and repeatable, pixel-level party name checks."""
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from types import SimpleNamespace

from PIL import Image

from english import patch, replay
from english.build import read, shared
from english.interface import compose
from english.lettering import paint
from enhanced import OUT as ENHANCED, ROM
from enhanced.tests import media, probe, retro
from research import OUT, checked, require
from research.c1 import seal
from tools import persistence
from tools.cartridge import sha
from tools.mesen import environment
from tools.review.cores import pixels
from . import aftermath_run, dialogue, party_names, party_page, playtest, quest_checks, trials, visits
from .second_rewards import screen

HOME = OUT/"party-review"
BASE = Path("build/english/english/rs3.sfc")
BATTLE = "1560:2200:90a 2280:7850:140b 2320:7850:140a 2360:7850:140a"
DREAM = "920:1340:40a 1360a 1480down 1530a 1600:1780:40a 2060a 2250down 2310a 2500down 2540down 2610a 2770a 2900:5250:40a"


def candidate(path,tag):
    original = checked(path).read_bytes() if path==BASE else probe.image()
    require(path==BASE or (path==ENHANCED/ROM and sha(original)==aftermath_run.ENHANCED),
            "Unexpected Enhanced control")
    ledger = read(path.with_name("manifest.json"))["ledger"]
    cart = SimpleNamespace(stock=original,image=bytearray(original),writes=[])
    party_names.install(cart,ledger)
    raw = seal(cart.image)
    edits = party_names.audit(original,raw,cart.writes,ledger)
    jp = shared()
    bps = patch.encode(jp,raw)
    require(patch.apply(jp,bps)==raw,"English candidate BPS failed")
    folder = HOME/tag
    folder.mkdir(parents=True,exist_ok=True)
    for ext,data in (("bps",bps),("sfc",raw)):
        (folder/f"rs3-{tag}-names.{ext}").write_bytes(data)
    return raw,dict(original=sha(original),rom=sha(raw),bps=sha(bps),writes=edits)


def battery(seed,body,base):
    # Only generated quest seeds. Build an independent native 8 KiB
    # battery for the English control, never load RS3N as a stock file.
    if base:
        body = persistence.checksum(body,0).to_bytes(2,"little")+body[2:]
        return b"\xff\x00"+body+bytes([255])*5460
    return visits.revise(seed,lambda target:target.__setitem__(slice(None),body))


def run(raw,seed,steps,frames):
    keys = trials.buttons(steps)
    if len(seed)==8192:
        d = replay.run(raw,max(frames),keys,frames,frames,seed=seed)
    else:
        d = retro.play(max(frames),keys,frames,frames,raw=raw,seed=seed)
    require(d["save"]==seed,"Unexpected save write")
    return d


def dream(raw,seed,base,folder,labels):
    b = media.inspect(media.page(seed,0),0)
    d = run(raw,battery(seed,b,base),DREAM,[1980,2220,5300])
    for t,ids in ((1980,[0,1,2,3,4,6]),(2220,[1,2,3,4,6])):
        quest_checks.roster_ink(d,t,[labels[i] for i in ids])
        screen(d,t,folder/f"picker-{t}.png")
    w = d["ram"][5300]
    require(w[0xf319]==5 and list(w[0xf000:0xf280:128])==[0,2,4,1,16] and
            w[0xf4c5]&15==15 and not w[0x76],"Charl did not join")
    # Repack the resulting party for disposable combat and camp fixtures.
    return b"\0\0"+persistence.packed(w[0xf000:0xfe00],bytes(5))


def camp(raw,seed,body,base,folder,labels):
    def check(first):
        b = bytearray(body)
        ids = [0,*range(first,first+4)]
        for row,i in enumerate(ids):
            b[2+41*row] = i
        # An unselected traveler can still be in reserve after the
        # dream choice. Do not create a duplicate in this synthetic save.
        for p in range(0x2e3,0x6d3,48):
            if b[p] in ids:
                b[p] = 255
        d = run(raw,battery(seed,bytes(b),base),"930select",[1100])
        require(list(d["ram"][1100][0xf000:0xf280:128])==ids and
                d["frames"]["1100"][:2]==[512,224],"Camp party")
        rgb = pixels(d,1100)
        for row,i in enumerate(ids):
            seen = {(x,y) for x in range(96) for y in range(16)
                    if rgb[3*((23+32*row+y)*512+111+x)]<5}
            require(seen==compose(dialogue.font(),labels[i])[0],f"Camp name {i} {labels[i]}")
        screen(d,1100,folder/f"camp-{first}.png")
    for first in range(1,41,4):
        check(first)


def trace(raw,seed):
    script = (Path("tests/mesen/routes.lua").read_text()+"\nlocal keys="+probe.lua(trials.buttons(BATTLE))+
              "\n"+Path(__file__).with_suffix(".lua").read_text())
    with TemporaryDirectory() as tmp:
        home = Path(tmp).resolve()
        env = environment(home,RS3_SURVEY_ROUTE="names")
        cart = home/"review.sfc"
        cart.write_bytes(raw)
        battery = home/playtest.PROFILE/"Saves/review.srm"
        battery.parent.mkdir()
        battery.write_bytes(seed)
        lua = home/"review.lua"
        lua.write_text(script)
        subprocess.run([playtest.mesen(),"--testrunner","--timeout=180",cart,lua],
                       cwd=home,env=env,capture_output=True,check=True,timeout=195)
        lines = (home/"survey.tsv").read_text().splitlines()
        require(lines[-1]=="DONE 7900 names" and battery.read_bytes()==seed,"Incomplete Mesen replay")
        return lines[:-1]


def battle(raw,seed,folder,labels,control=False):
    lines = trace(raw,seed)
    order = [0,2,4,1,16,*range(1,41)]
    require(len(lines)==2*len(order),"Unexpected number of turns")
    passed = set()
    for turn,(i,header,photo) in enumerate(zip(order,lines[::2],lines[1::2])):
        tag,t,k,ptr,upper,lower = header.split()
        kind,f,actor,frame = photo.split()
        require(tag=="header" and kind=="screen" and int(f)==int(t)+22 and
                int(k,16)==int(actor)==i and int(ptr,16)==(0xfd1480+i*8 if i else 0x7ef300),
                f"Wrong name source {header[:36]}")
        width = len(upper)//4
        im = Image.frombytes("RGB",(256,239),bytes.fromhex(frame))
        if turn<5 or i not in order[:5]:
            im.save(folder/f"battle-{i}.png")
        ink = compose(dialogue.font(),labels[i])[0]
        visible = {(x,y) for x in range(width) for y in range(16)
                   if im.getpixel((32+x,14+y))==(222,222,222)}
        if control and i>=8:
            require(visible!=ink,f"Expected original fallback for {i}")
        else:
            require(visible==ink and bytes.fromhex(upper+lower)==paint(
                dialogue.font(),"action",width,0,labels[i]),f"Battle header {i} {labels[i]}")
            passed.add(i)
    return sorted(passed)


def main():
    os.umask(0o077)
    report = read(OUT/"quest-review/report.json")
    bundle = Path(report["folder"]).resolve()
    require(bundle.parent==playtest.ROOT.resolve(),"Expected a private quest bundle")
    start = (bundle/"15-charl.command").resolve().parent
    require(start.parent==bundle,"Unexpected playtest path")
    seed = (start/"seed.srm").read_bytes()
    quest = (bundle/"shared.sfc").read_bytes()
    labels = party_names.names(quest)
    require(sha(quest)==report["rom"] and all(quest[p:p+len(d)]==d for p,d in
            party_names.edits(probe.image(),read(ENHANCED/"manifest.json")["ledger"]).items()),
            "Rebuild the current quest candidate first")
    jobs = {"english":candidate(BASE,"english"),"enhanced":candidate(ENHANCED/ROM,"enhanced"),
            "quest":(quest,dict(rom=sha(quest))),"control":(checked(BASE).read_bytes(),dict())}
    body = dream(jobs["english"][0],seed,True,HOME/"english",labels)
    def test(tag):
        raw,info = jobs[tag]
        folder = HOME/tag
        folder.mkdir(exist_ok=True)
        base = tag in ("english","control")
        if not base:
            dream(raw,seed,False,folder,labels)
        data = battery(seed,body,base)
        info["battle"] = battle(raw,data,folder,labels,tag=="control")
        camp(raw,seed,body,base,folder,labels)
        info.update(camp=list(range(41)),rom=sha(raw))
        print(tag,"battle",len(info["battle"]),"camp",len(info["camp"]),flush=True)
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(test,jobs))
    result = dict(names=labels,builds={tag:d for tag,(_,d) in jobs.items()})
    (HOME/"report.json").write_text(json.dumps(result,indent=2)+"\n")
    party_page.write(HOME,result)
    print("Private name review",HOME/"index.html")


if __name__=="__main__":
    main()
