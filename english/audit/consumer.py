"""Run the isolated historical readers on the newly linked image."""
import json
from pathlib import Path
import sys
from tools import (blackberry,field_branches,field_inventory,field_lettering,field_matches,
                   field_progress,field_speakers,field_triggers,sloe,regression as r)
from tools.remaster import check

out=Path(sys.argv[1])
game=(out.parent/"english/english/rs3.sfc").read_bytes()
stock=r.rom_bytes()
ledger=json.loads((field_matches.ROOT/"damson.json").read_text())
scripts=set(ledger["scripts"])|blackberry.LINES.keys()
groups=field_progress.original_inventory(scripts)
commands={}
residual,stats=field_inventory.scan(game,commands=commands)
matches=field_matches.verify(game,commands)
texts,layout=field_lettering.read(game)
# Adapt the historical expected instruction to the relocated player routine.
# Keep all other bytes, fallbacks, marker callbacks and guards under test.
historical=field_speakers.sources
def relocated():
    for group,edits,marks in historical():
        base=0x6b0460
        if base in edits:
            pos=0x6b0525-base
            data=edits[base]
            check(data[pos:pos+4]==bytes.fromhex("5c87a2c6"),"Unexpected player jump")
            edits[base]=data[:pos]+bytes.fromhex("5c8772ef")+data[pos+4:]
        yield group,edits,marks
field_speakers.sources=relocated
data=dict(rom=r.sha(game),stock=r.sha(stock),residual=residual,stats=stats,
          categories={k:sorted(v) for k,v in groups.items()},choices=field_matches.choices(game,commands),
          native=blackberry.native_ranges(game,scripts),matches=matches,letters=layout,
          readings=texts,branches=field_branches.verify(game),actors=field_inventory.actor_audit(game,groups),
          triggers=field_triggers.verify(game),indirect=field_triggers.indirect(game,commands),
          scope=field_speakers.coverage(game),ending=sloe.ending(game))
check(data["choices"]["trial"]==0 and data["actors"]["actors"]==2699 and data["actors"]["events"]==910,"Consumer checks")
(out/"consumers.json").write_text(json.dumps(data,sort_keys=True,ensure_ascii=False)+"\n")
print("PASS original consumer tests",data["choices"],data["actors"])
