"""Run from the repository root. Only a complete fresh suite publishes an index."""
from argparse import ArgumentParser
from hashlib import sha256
from pathlib import Path
from tempfile import TemporaryDirectory
import json

from research import PIN
from .audit import audit
from .checks import check
from .native import CASES, ROM, ROOT, SEED, capture


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--case", choices=CASES, action="append", dest="names",
                        help="Rerun an individual check. Repeat for a comparison.")
    args = parser.parse_args()
    reference = audit()
    with TemporaryDirectory() as home:
        stage = Path(home)
        logs = capture(dict.fromkeys(args.names or CASES), stage)
        results = {name: check(name, log) for name, log in logs.items()}
        dest = ROOT/"focus" if args.names else ROOT
        dest.mkdir(exist_ok=True, parents=True)
        for data in stage.iterdir():
            (dest/data.name).write_bytes(data.read_bytes())
    if args.names:
        print(json.dumps(results, indent=2))
        return
    from .page import page
    report = dict(rom=PIN[ROM], seed=SEED, assembly=PIN["private/remaster/Managed/Assembly-CSharp.dll"],
                  comparison=reference, setups=CASES, observed=results,
                  traces={n: sha256((ROOT/f"{n}.txt").read_bytes()).hexdigest() for n in logs})
    (ROOT/"report.json").write_text(json.dumps(report, indent=2) + "\n")
    (ROOT/"index.html").write_text(page(results, reference))
    print(f"Verified {len(results)} Rev 1 cases and {len(reference['methods'])} managed methods")
    print((ROOT/"index.html").resolve())


if __name__ == "__main__":
    main()
