"""Controller-only proof of the one allowed opening punctuation change."""
import json
from . import route
from .cartridge import require, sha, verify
from .edit import PUNCTUATION, reversible

# Reviewed first-line masks at the first pause. The second line may be in flight.
LINE = ("2c7cf97ad86199bdaac898db524fa65c740f0da2fdf3399798481aa8377f38a0",
        "c93ed9cdaaa2c2b77077c9d92fce36040f487f5f789e2aba71400012d94037db")


def compare_ink(before, after):
    require(len(before) == len(after) == 144*16, "Unexpected text geometry")
    changed = [(i%144+96, i//144+144) for i, (a, b) in enumerate(zip(before, after)) if a != b]
    require(len(changed) == 12 and all(157 <= x <= 161 and 146 <= y <= 150 for x, y in changed),
            "Expected a change confined to the punctuation")
    hashes = (sha(before), sha(after))
    require(hashes == LINE, "Unexpected rendered first line")
    return dict(mask_sha256=hashes, changed_pixels=len(changed))


def compare_traces(before, after):
    # Ignore frame timestamps only. The fetch and five low accumulator bytes
    # carrying it through the outer dispatch are the entire allowed difference.
    def normalized(trace):
        return [r if r[0] == "RANGE" else (r[0], *r[2:]) for r in route.decode(trace)]
    a, b = normalized(before), normalized(after)
    require(len(a) == len(b), "Changed route length")
    delta = [(x, y) for x, y in zip(a, b) if x != y]
    require(len(delta) == 6 and delta[0] == (("R", 0xFC1436, 0xEA), ("R", 0xFC1436, 0xEB)),
            "Missing or unexpected script read")
    for (x, y), pc in zip(delta[1:], (0xC01BC8, 0xC01BCA, 0xC01BCC, 0xC01BCE, 0xC01C29)):
        require(x[:2] == ("X", pc) and x[7] & 255 == 0xEA and
                y == (*x[:7], x[7]+1, *x[8:]), "Unexpected CPU change")


def prove(root, output, original, refresh):
    script = root / "tests/mesen/pilot.lua"
    stock = output / "analysis/original"
    folder = output / "variant"
    report = folder / "report.json"
    report.unlink(missing_ok=True)
    rebuilt = (output / "rs3.sfc").read_bytes()
    variant, result = reversible(rebuilt, PUNCTUATION)
    require(result["variant"] == "ad93fb89f11f6be48e3999de2911236ce17a0df25b1b3841bfa6b7fd6b291979",
            "Unexpected test variant")
    before = route.capture(original, script, stock, False)
    after = route._capture(variant, script, folder, refresh)
    for trace, image in ((before, original), (after, variant)):
        route.observe(trace, image)
    compare_traces(before, after)
    result.update(compare_ink(*((d / "dialogue.mask").read_bytes() for d in (stock, folder))))
    result["runs"] = [json.loads((d / "run.json").read_text()) for d in (stock, folder)]
    verify((output / "rs3.sfc").read_bytes())
    (folder / "opening.sfc").write_bytes(variant)
    report.write_text(json.dumps(result, indent=2, sort_keys=True)+"\n")
    print("PASS event 846, FC:1436 EA → EB, two checksum bytes, 12 changed first-line pixels, "
          "exact reverse edit. See build/variant/report.json")
