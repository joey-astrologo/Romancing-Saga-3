"""Stage only the requested historical controls and input movies. No personal saves."""
from .build import ROOT,read
from .audit.prepare import reference_input
from tools.cartridge import require,sha

DIR=ROOT/"build/phase7/fixtures"


def stage():
    require(DIR.resolve()==DIR,"Unexpected fixture path")
    for name,digest in read(ROOT/"translation/fixtures.json").items():
        path=DIR/name
        require(path.resolve()==path and DIR in path.parents and
                (path.suffix in (".keys",".png",".tsv") or path.name=="sha256.txt" or
                 name=="rosemary/battle/trial/monika/keys.bin"),"Fixture name")
        if not path.exists():
            base=reference_input()/"work"
            source=base/name
            require(source.resolve()==source and base in source.parents,"Fixture location")
            data=source.read_bytes()
            require(sha(data)==digest,"Unexpected private fixture "+name)
            path.parent.mkdir(exist_ok=True,parents=True)
            with path.open("xb")as handle:
                handle.write(data)
        require(sha(path.read_bytes())==digest,"Stale private control "+name)


if __name__=="__main__":
    stage()
