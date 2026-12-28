"""Inspect and verify private serialized resources independently of WLA object caching."""
from argparse import ArgumentParser
from collections import defaultdict
import json
from pathlib import Path

from ..cartridge import fixture, ledger, require, sha
from . import archive


def split(data):
    result = defaultdict(dict)
    for k,row in sorted(data.items()):
        name, slot = k.split("/")
        require(name.isidentifier() and slot and int(slot,16) >= 0, "Unsafe archive key")
        result[name][slot] = row
    return result


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("extract","inspect","repack","resource-proof"))
    parser.add_argument("--family")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[2]
    output = root/"build"
    image = fixture()
    spans = ledger(root/"analysis/ownership.json")
    archive.audit(output, spans, image)
    report = json.loads((output/"resource-report.json").read_text())
    data = split(json.loads((output/"resources.json").read_text()))
    views = archive.views(image,spans)
    extra = split(json.loads(archive.serialize(views)))
    require(not data.keys() & extra.keys(),"Duplicate table view")
    data.update(extra)
    # Include the archive digest so a later schema never overwrites a previous export.
    folder = output/"resources"/"extract"/(report["archive"]+"-"+sha(archive.serialize(views).encode())[:12])
    if args.action == "resource-proof":
        from .runtime import check_all
        check_all(image, output)
    elif args.action == "inspect":
        if args.family:
            require(args.family in data, "Unknown family")
            print(json.dumps(data[args.family], indent=2, ensure_ascii=False))
        else:
            for name, stats in sorted(report["families"].items()):
                print(f"{name:28} {stats['step']:3} {stats['records']:6,} records {stats['stored']:9,} bytes")
            for name, rows in sorted(extra.items()):
                print(f"{name:28} asm {len(rows):6,} records (secondary view)")
    else:
        folder.mkdir(exist_ok=True, parents=True)
        for name, rows in data.items():
            path = folder/f"{name}.json"
            if not path.exists():
                path.write_text(json.dumps(rows,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
            require(json.loads(path.read_text(encoding="utf-8")) == rows, f"Changed export {path}")
        print(f"Verified {len(data)} families in {folder.relative_to(root)}")
        if args.action == "repack":
            records = list(archive.units(image))
            require(archive.layout(records) == archive.owners(spans), "Stale resource layout")
            rows = {name+"/"+slot: fields for name in data
                    for slot,fields in json.loads((folder/f"{name}.json").read_text()).items()}
            rebuilt = archive.produce(image, records+views, rows)
            require(sha(archive.serialize(records).encode()) == report["archive"], "Unstable extraction")
            print(f"PASS independent reconstruction of {len(rebuilt)} units")


if __name__ == "__main__":
    main()
