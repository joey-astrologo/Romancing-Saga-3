"""One-time export of the private, fingerprinted English source bundle."""
from pathlib import Path
import tempfile

from english.resources import ART,RESOURCE,inventory
from english.build import encoded
from .history import OUT,read,require


def export(root):
    pending=read(OUT/"after_edges.json")
    require(not pending["other"],"Unported historical modifications")
    records={key:read(OUT/f"collected/{key}.json")for key in ART}
    records.update(metadata=read(OUT/"plan.json")["metadata"],mirrors=pending["replicas"])
    for k,v in records.items():
        (root/f"{k}.json").write_bytes(encoded(v))


def install():
    with tempfile.TemporaryDirectory(dir=RESOURCE.parent)as temp:
        root=Path(temp)/"resources"
        root.mkdir()
        export(root)
        inventory(root)
        if RESOURCE.exists():
            inventory()
        else:
            root.rename(RESOURCE)
    print("Verified",len(inventory()),"private resource sets")


if __name__=="__main__":
    install()
