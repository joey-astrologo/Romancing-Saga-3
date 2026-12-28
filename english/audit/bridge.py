"""Verify unpublished producer states between the two ROM sizes."""
import hashlib
import importlib
import json
from pathlib import Path
import sys

LATE = """cumin_thomas cumin_sisters cumin_travel caraway_commands caper_commands caper_fifth
chive_commands mint_commands carob pepper sumac lovage savory chicory borage cress
salsify mallow clover poppy iris lilac lotus peony orchid azalea""".split()


def module(name):
    return importlib.import_module('tools.'+name)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def late(out):
    b=module("cumin").images()["test"]
    assert digest(b)==module("cumin").SHA
    steps=[]
    for name in LATE:
        m=module(name)
        new=m.build(b)
        key=digest(new)
        print(name,key[:12])
        if hasattr(m,'SHA'):
            assert key==m.SHA,name
        steps.append(dict(name=name,parent=digest(b),sha256=key))
        if name!="caper_commands":  # Standalone experiment beside caper_fifth.
            b=new
    assert digest(b)==json.loads((out/"history.json").read_text())["releases"][25]["sha256"]
    (out/"bridge-late.json").write_text(json.dumps(steps,indent=2)+"\n")


def opening(out):
    e=module("elm_preview")
    parts=e.builds()
    data={}
    def verify(name, image, expected=None):
        data[name]=digest(image)
        print(name,data[name])
        assert data[name]==(expected or module(name).SHA)
        return image
    elm=verify("elm_preview",parts[-1])
    c=module("cypress")
    verify("cypress",c.build(elm))
    p=module("pine")
    start=verify("pine",p.build(p.base(elm)))
    party=module("pine_party")
    radom=verify("pine_radom",party.speech.build(start))
    verify("pine_party",party.build(radom))
    verify("ash",module("ash").rebuild(parts)[0])
    yew=verify("yew",module("yew").images()[1])
    larch=module("larch")
    full=verify("larch",larch.combined(yew),larch.FULL)
    verify("holly",module("holly").build(full))
    verify("laurel",module("laurel").build())
    verify("hawthorn",module("hawthorn").build()[1])
    (out/"bridge-opening.json").write_text(json.dumps(data,indent=2)+"\n")


if __name__=="__main__":
    out=Path(sys.argv[1])
    if "opening" in sys.argv:
        opening(out)
    else:
        late(out)
