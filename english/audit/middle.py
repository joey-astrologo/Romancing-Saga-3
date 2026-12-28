"""Recover intermediate integrations and their dependency hashes in isolation."""
import hashlib
import importlib
import json
from pathlib import Path
import sys
import traceback


def digest(image):
    return hashlib.sha256(image).hexdigest()


def module(name):
    return importlib.import_module("tools."+name)


def generate(name):
    m=module(name)
    if name=="hemlock":
        return m.build(module("dogwood_preview").build(),early=True)
    if name=="sycamore":
        return m.guarded()
    if name=="redwood":
        return m.images((m.h.FINAL/"test.sfc").read_bytes())["test"]
    if name=="sequoia":
        return m.combine()
    if name=="saffron":
        return m.build("A")
    if name=="thyme":
        return m.images(aligned=True)["test"]
    if name=="oregano":
        return m.palace.overlay()[1]
    if name in ("sycamore","magnolia","catalpa","beech","chestnut_preview","dogwood_preview"):
        return m.build()
    return m.images()["test"]


NAMES="""sycamore magnolia catalpa beech chestnut_preview dogwood_preview hemlock redwood
sequoia cinnamon nutmeg clove anise saffron basil thyme sage dill fennel marjoram
oregano parsley rosemary chervil sorrel cumin""".split()


def run(out, names):
    paths=set()
    root=Path.cwd()
    def record(event,args):
        if event=="open" and isinstance(args[0],str) and args[1]=="r" and args[0].endswith(".sfc"):
            paths.add(args[0])
    sys.addaudithook(record)
    dest=out/"middle"
    dest.mkdir(exist_ok=True)
    failures=[]
    for name in names:
        paths.clear()
        try:
            b=generate(name)
            sources={str(Path(f).relative_to(root)):digest(Path(f).read_bytes())
                     for f in sorted(paths) if Path(f).is_relative_to(root)}
            m=module(name)
            expected=getattr(m,"SHA",None)
            if name=="sycamore":
                expected=m.PUNCT
            if name=="sequoia":
                expected=m.COMBINED
            if name=="beech":
                expected=m.FINAL
            if name=="hemlock":
                expected=m.BALANCED
            if name=="thyme":
                expected=m.TUNED
            if name=="saffron":
                expected=m.JOINED["A"]
            print(name,digest(b),str(expected)[:10],len(sources))
            if digest(b)!=expected:
                raise ValueError("Version mismatch")
            (dest/(name+".json")).write_text(json.dumps(dict(name=name,sha256=digest(b),
                                                              inputs=sources),indent=2)+"\n")
        except Exception:
            print("FAIL",name)
            failures.append(name)
            traceback.print_exc()
    if failures:
        raise ValueError("Producer mismatches "+str(failures))


if __name__=="__main__":
    run(Path(sys.argv[1]),sys.argv[2:] or NAMES)
