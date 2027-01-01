"""Only fresh disposable media and a fresh Mesen profile for each launch."""
import json
import os
from pathlib import Path
import shlex
import subprocess
import sys
from tempfile import TemporaryDirectory, mkdtemp

from research import OUT, require
from research.c1.native import mesen
from tools.mesen import environment
from . import allrooms, field, ground, traverse, walking
from .field import probe
from .allrooms import START as SCENARIOS

ROOT = OUT/"playtest"
PROFILE = Path("Library/Application Support" if sys.platform=="darwin" else ".config")/"MesenCE"


def confirm_disk(raw, data, name, xy):
    """Cold boot the actual .srm, then take a step, open and close the menu."""
    keys = field.media.load_keys(0)
    for t,key in ((900,"up"),(955,"select"),(1160,"b")):
        keys.update(dict.fromkeys(range(t,t+3),key))
    script = (probe.ROOT/"tests/mesen/routes.lua").read_text()+"""
local keys="""+probe.lua(keys)+"""
local mem=emu.memType.snesSaveRam
assert(emu.getMemorySize(mem)==32768)
local function battery()
    local a={}
    for i=0,32767 do a[i+1]=string.format("%02X",emu.read(i,mem)) end
    record("disk",table.concat(a))
end
run(1420,function(n) return keys[n] end,function(n)
    if n==10 then battery() end
    if n==880 or n==940 or n==1110 or n==1410 then
        record("field",ptr(0x1300),w(0xd0a7),w(0xd9aa),w(0xd9ac),b(0x1f80))
    end
end,battery)
"""
    with TemporaryDirectory() as tmp:
        home = Path(tmp).resolve()
        env = environment(home,RS3_SURVEY_ROUTE="maze")
        cart = home/"case.sfc"
        cart.write_bytes(raw)
        path = home/PROFILE/"Saves/case.srm"
        path.parent.mkdir()
        path.write_bytes(data)
        lua = home/"check.lua"
        lua.write_text(script)
        subprocess.run([mesen(),"--testrunner","--timeout=120",cart,lua],
                       cwd=home,env=env,capture_output=True,check=True,timeout=135)
        log = (home/"survey.tsv").read_text().splitlines()
        require(log[-1]=="DONE 1420 maze" and len(log)==7 and
                list(home.rglob("*.srm"))==[path] and path.read_bytes()==data and
                all(bytes.fromhex(log[i].split()[2])==data for i in (0,5)),
                "Unexpected Mesen save folder or save change")
        for line,t,vector,step in zip(log[1:5],(880,940,1110,1410),
                                     (0xff00b1,0xff00b1,0xc5f3c5,0xff00b1),(0,1,1,1)):
            kind,n,*values = line.split()
            require(kind=="field" and int(n)==t and int(values[0],16)==vector,"Menu transition")
            if vector==0xff00b1:
                actual = tuple(int(v,16) for v in values[1:])
                require(actual==(ground.IDS[name],xy[0]*8,(xy[1]-step)*8,0),
                        f"Continue or movement failed at {t} for {name}: {actual}")


def controllers():
    """Read just the two SNES ports. Never copy other profile settings or paths."""
    profile = Path.home()/PROFILE/"settings.json"
    if not profile.is_file():
        return {}
    snes = json.loads(profile.read_text(encoding="utf-8-sig"))["Snes"]
    keys = {"Mapping1","Mapping2","Mapping3","Mapping4","TurboSpeed","Type"}
    return {port:{k:v for k,v in snes[port].items() if k in keys}
            for port in ("Port1","Port2") if port in snes}


def export(scenario,raw,data,xy,*,bundle=None,episode=None,ports=None):
    """Create only below an ignored root. This takes no source or destination paths."""
    if episode is None:
        name = SCENARIOS[scenario]
        number,logical = ground.IDS[name],ground.STARTS[name]
        flags = "ordinary Julian opening, no dungeon state"
        body = traverse.snapshot(data,0,number,xy)
    else:
        number = episode.number
        name = next((k for k,n in ground.IDS.items() if n==number),"Anna")
        if number<896:
            name = {144:"Anna",522:"Kyrdlund mayor"}.get(number,"Field "+str(number))
            logical = xy
        else:
            logical = ground.point(name,xy,back=True)
        flags = vars(episode)
        body = field.media.inspect(field.media.select(data)[0],0)
        require(int.from_bytes(body[262:264],"little")==number and
                tuple(body[-768:-766])==xy,"Wrong episode seed")
    require(ROOT.resolve()==Path.cwd()/ROOT,"Unexpected playtest directory")
    ROOT.mkdir(parents=True,exist_ok=True)
    require(bundle is None or (bundle.parent==ROOT.resolve() and bundle==bundle.resolve()
            and bundle.name.startswith("episode-" if episode else "atlas-")),"Unsafe playtest root")
    folder = Path(mkdtemp(prefix="maze-"+scenario+"-",dir=bundle or ROOT)).resolve()
    stem = folder.name
    cart = folder/(stem+".sfc")
    home = folder/"profile"
    env = environment(home)
    # Only the separate disposable automated check above needs Lua I/O.
    for config in home.rglob("settings.json"):
        settings = json.loads(config.read_text())
        settings.pop("Debug")
        if ports:
            settings.setdefault("Snes",{}).update(ports)
        config.write_text(json.dumps(settings))
    battery = home/PROFILE/"Saves"/(stem+".srm")
    battery.parent.mkdir()
    frozen = folder/"seed.srm"
    if bundle is not None:
        os.link(bundle/"shared.sfc",cart)
    else:
        with cart.open("xb") as out:
            out.write(raw)
    for f,payload in ((frozen,data),(battery,data)):
        with f.open("xb") as out:
            out.write(payload)
    frozen.chmod(0o400)
    cart.chmod(0o400)
    meta = dict(scenario=scenario, room=name, number=number, logical=logical,
                native=xy, facing=body[-769]&7, slot=0, generation=0, place=body[261],
                party=list(body[2:2+41*body[0x110]:41]), inventory=body[0x121:0x161].hex(),
                flags=flags,
                f46a_f55f_sha256=probe.sha(body[0x1ed:0x2e3]),
                rom=probe.sha(raw), seed=probe.sha(data), emulator=probe.sha(mesen().read_bytes()),
                cartridge=cart.name, live=str(battery.relative_to(folder)))
    (folder/"session.json").write_text(json.dumps(meta,indent=2)+"\n")
    require(probe.sha(cart.read_bytes())==meta["rom"] and frozen.read_bytes()==data==battery.read_bytes(),
            "Incomplete session")
    launcher = folder/"Play.command"
    exports = ["export "+k+"="+shlex.quote(env[k]) for k in (
        "HOME","CFFIXED_USER_HOME","XDG_CONFIG_HOME","XDG_CACHE_HOME","XDG_DATA_HOME")]
    launcher.write_text("\n".join(["#!/bin/sh","set -eu","umask 077",*exports,'cd "$HOME"',
                                  "exec "+shlex.join([str(mesen()),str(cart)]),""]))
    launcher.chmod(0o700)
    subprocess.run(["/bin/sh","-n",launcher],check=True)
    if bundle is None:
        print("Private playtest. Use Continue and slot 1. Keep the save with its own test cartridge.")
        print(launcher,flush=True)
    return launcher


def bundle(grounds,raw,donor):
    """One physical cartridge. Unique basenames, profiles and saves."""
    require(ROOT.resolve()==Path.cwd()/ROOT,"Unexpected session root")
    ROOT.mkdir(parents=True,exist_ok=True)
    root = Path(mkdtemp(prefix="atlas-",dir=ROOT)).resolve()
    with (root/"shared.sfc").open("xb") as output:
        output.write(raw)
    (root/"shared.sfc").chmod(0o400)
    for i,(key,n) in enumerate(SCENARIOS.items()):
        g = grounds[n]
        path = export(key,raw,traverse.seed(g,donor),g.check(ground.STARTS[n]),bundle=root)
        (root/f"{i:02}-{key}.command").symlink_to(path.relative_to(root))
    print(f"Use Continue and slot 1. Private launchers in {root}")
    return root


def main():
    os.umask(0o077)
    key = os.getenv("SCENARIO") or "hub"
    require(key in SCENARIOS and sys.argv[1:] in ([],["--launch"]),
            "Choose a scenario from "+", ".join(SCENARIOS))
    name = SCENARIOS[key]
    if os.getenv("MAZE_LEGACY")=="1":
        require(name in ground.TRIAL,"Not an 8G1d scenario")
        grounds,_,_,_,raw,_ = walking.build()
    else:
        grounds,_,_,ext = allrooms.build()
        raw = ext.raw
    g = grounds[name]
    xy = g.check(ground.STARTS[name])
    data = traverse.seed(g,field.julian())
    traverse.save_reload(name,raw,data,ground.IDS[name],xy,"atlas-")
    confirm_disk(raw,data,name,xy)
    launcher = export(key,raw,data,xy)
    if sys.argv[1:]:
        subprocess.run([launcher],check=True)


if __name__=="__main__":
    main()
