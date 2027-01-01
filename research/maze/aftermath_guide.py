"""Private review bundle. Verify the exported batteries on copies, never in place."""
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory, mkdtemp

from research import require
from tools.mesen import environment
from . import aftermath_checks as tests, playtest, trials
from .field import probe

HELP = (
    "Press A. Watch the group gather at the inn, the desert warning and the return to Lance. Does the clue point you east?",
    "Press A. Ellen has already been east. Listen for recognition of the route.",
    "Press A. Sarah should be worried about the Boy. Check her name and who she wants to rescue.",
    "Press A. Thomas is alone and knows the east. Check that the inn narration fits one traveler.",
    "Press A. Khalid should recognize the Naj Desert even without prior eastern progress.",
    "Press A. Check Mikhail’s reaction with the eastern route known.",
    "Press A. Monika still needs a way east. Check the clue after waking.",
    "Press A. Listen for Katarina’s response with the route known.",
    "Press A twice. Demand 10,000 aurum. Talk to him again, then save to slot 2 and reload. He should grumble and never pay twice. Retry from slot 1 for Punch or Walk away.",
    "Press A twice. You escaped the trap with the rats still alive. Only Punch and Walk away should appear.",
    "Press A. The rats are gone, but the mayor never trapped you. Expect the ordinary greeting.",
    "Press A. The payment has already happened. Check the curt reply and absence of another offer.",
    "Press A at the test marker. Win the last Gate fight and follow the original conversation into the new dream. This is the long route.",
    "Step north at Floor 10. Keep going should start the interlude. Return to entrance should defer it.",
)


def cold(item):
    key,start,data,cart,leader,expected = item
    keys = trials.buttons("920:940:1up" if key=="maze-checkpoint" else "920a")
    script = (probe.ROOT/"tests/mesen/routes.lua").read_text()+"\nlocal keys="+probe.lua(keys)+"""
run(1020,function(n) return keys[n] end,function(n)
    if n==900 or n==990 then
        record("field",w(0xd0a7),w(0xd9aa),w(0xd9ac),b(0xf000),b(0x76),w(0xd51b))
    end
end,function() end)
"""
    with TemporaryDirectory() as tmp:
        home = Path(tmp).resolve()
        env = environment(home,RS3_SURVEY_ROUTE="story")
        rom = home/"review.sfc"
        rom.write_bytes(cart.read_bytes())
        battery = home/playtest.PROFILE/"Saves/review.srm"
        battery.parent.mkdir()
        battery.write_bytes(data)
        lua = home/"start.lua"
        lua.write_text(script)
        subprocess.run([playtest.mesen(),"--testrunner","--timeout=120",rom,lua],cwd=home,env=env,
                       capture_output=True,check=True,timeout=135)
        log = (home/"survey.tsv").read_text().splitlines()
        require(len(log)==3 and log[-1]=="DONE 1020 story" and battery.read_bytes()==data,
                "Disk boot "+key)
        first,last = [[int(v,16) for v in s.split()[2:]] for s in log[:2]]
        busy,event = expected if isinstance(expected,tuple) else (1,expected)
        require(first==[start.number,start.x*8,start.y*8,leader,0,0] and
                bool(last[4])==bool(busy) and last[5]==event,
                f"Bad Continue or trigger {key} {first} {last}")
        return dict(start=first,trigger=last,seed=probe.sha(data))


def bundle(v,extra=()):
    root = playtest.ROOT
    require(root.resolve()==Path.cwd()/root,"Unexpected session root")
    root.mkdir(parents=True,exist_ok=True)
    folder = Path(mkdtemp(prefix="episode-",dir=root)).resolve()
    raw = v.ext.raw
    with (folder/"shared.sfc").open("xb") as cart:
        cart.write(raw)
    (folder/"shared.sfc").chmod(0o400)
    ports = playtest.controllers()
    tasks,names = [],[]
    def event(label):
        return 0xd00+v.vm.labels[label]
    targets = [event("eastPlans" if i%2 else "plans") for i in range(8)]
    targets.extend([event("mayor")]*3+[event("hmph"),0x740,event("cleared")])
    cases = tests.cases(v.vm,v.julian)
    require(len(cases)==len(HELP),"Launcher list changed")
    for key,start,data,expected in extra:
        require(key not in cases,"Duplicate private start")
        cases[key] = start,data
        targets.append(expected)
    for i,(key,(start,data)) in enumerate(cases.items()):
        path = playtest.export(key,raw,data,(start.x,start.y),bundle=folder,episode=start,ports=ports)
        launcher = folder/f"{i:02}-{key}.command"
        launcher.symlink_to(path.relative_to(folder))
        names.append(launcher.name)
        cfg = json.loads((path.parent/"profile"/playtest.PROFILE/"settings.json").read_text())
        require(launcher.resolve()==path and "Debug" not in cfg and
                all(cfg["Snes"][p]==x for p,x in ports.items()),"Wrong controller profile")
        meta = json.loads((path.parent/"session.json").read_text())
        live = path.parent/meta["live"]
        require(live.read_bytes()==data and not live.samefile(path.parent/"seed.srm"),"Unprotected seed")
        tasks.append((key,start,live.read_bytes(),path.parent/meta["cartridge"],i if i<8 else 0,targets[i]))
    with ThreadPoolExecutor(max_workers=3) as workers:
        boots = dict(zip(names,workers.map(cold,tasks)))
    return folder,boots,sorted(ports)


def deliver(home,report,result,v):
    require(not result["errors"] and len(result["results"]["orders"])==192,"Incomplete review")
    folder,boots,ports = bundle(v)
    report.update(folder=str(folder),boots=boots,ports=ports)
    (home/"report.json").write_text(json.dumps(report,indent=2,default=int)+"\n")
    from .aftermath_page import write
    write(home,report)
    print("Private review",home/"index.html",flush=True)
    print("Choose Continue and slot 1 in",folder,flush=True)
