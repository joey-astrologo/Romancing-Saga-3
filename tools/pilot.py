"""Compare a bounded static traversal, hand-authored WLA listings and cold execution."""
from collections import Counter
from dataclasses import asdict
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import time

from .audit import listing
from .frontier import table
from .cartridge import BASE, physical, require, sha
from .flow import State, traverse
from .route import capture, observe


# Bus windows bound the work. Only reset and the two observed VM entries
# are seeds. No per-instruction hints, observed successors or WLA labels.
WINDOWS = ((0x00FF00, 0x00FF07), (0xC00000, 0xC00025),
           (0xC01B4C, 0xC01B8F), (0xC01BC6, 0xC01BDD))
DATA = ((0x3AD6, 0x3B36), (0xFFB0, 0x10000), (0x3C0000, 0x3C1564))


def static(image):
    reset = int.from_bytes(image[0xFFFC:0xFFFE], "little")
    field = State(0, 1, 0, None, 0x7E, 0)
    seeds = [(reset, State(1, 1, 1, None, 0, 0)), (0xC01B4C, field), (0xC01BC6, field)]
    return traverse(image, seeds, WINDOWS, DATA)


def truth(output):
    # The reviewed listing supplies start and size independently of the traversal.
    reviewed = {}
    for name in ("entry", "startup", "events"):
        source = output / "code" / (name + ".asm")
        rows = listing(source.with_suffix(".lst").read_text(), source.read_text().splitlines())
        for pos, (token, data) in rows.items():
            if any(physical(a) <= pos < physical(a) + b-a for a, b in WINDOWS):
                require(not token.startswith("."), "Raw bytes in reviewed reference")
                reviewed[pos] = len(data)
    return reviewed


def discrepancies(graph, observed, reviewed):
    proposed = {physical(pc): ins.size for pc, ins in graph.instructions.items()}
    live = set()
    wrong = set()
    for pc, sample in observed:
        if not any(a <= pc < b for a, b in WINDOWS):
            continue
        live.add(physical(pc))
        if pc in graph.contexts and not any(
                state.accepts(sample)
                for state in graph.contexts[pc]):
            wrong.add(pc)

    def addresses(seq):
        return [f"{a:06X}" for a in sorted(seq)]

    return dict(proposed=len(proposed), reviewed=len(reviewed), observed=len(live),
                bytes=sum(proposed.values()), false_starts=addresses(proposed.keys()-reviewed.keys()),
                missed_reviewed=addresses(reviewed.keys()-proposed.keys()),
                missed_observed=addresses(live-proposed.keys()),
                unobserved=addresses(proposed.keys()-live), incompatible_states=addresses(wrong),
                wrong_lengths=addresses(p for p in proposed.keys() & reviewed.keys()
                                        if proposed[p] != reviewed[p]))


def candidate(graph, names=None):
    require(not graph.conflicts, "Refusing to emit conflicting interpretations")
    lines = ['.INCLUDE "rominfo.asm"']
    names = names or {}
    # Emit physical bytes once, preserving the bank used by a long call.
    emitted = {}
    targets = {}
    substitutions = {}
    for pc, ins in sorted(graph.instructions.items()):
        p = physical(pc)
        if p in emitted:
            old = emitted[p]
            require((old.op, old.mode, old.size, old.value) ==
                    (ins.op, ins.mode, ins.size, ins.value), "Conflicting mirror")
            continue
        emitted[p] = ins
        if p in names:
            targets[p] = names[p]
        if ins.mode in ("rel", "far") or (ins.op in ("jmp", "jsr", "jml", "jsl")
                                         and ins.mode in ("long", "abs")):
            try:
                t = physical(ins.target)
            except ValueError:
                if ins.mode in ("rel", "far"):
                    raise
                continue
            if ins.mode == "long" and ins.target != BASE+t:
                continue
            label = targets[t] = names.get(t, f"L{ins.target:06X}")
            suffix = {"abs": ".w", "long": ".l"}.get(ins.mode, "")
            substitutions[p] = f"{ins.op}{suffix} {ins.relative_label(label)}"
    end = None
    for pos, ins in sorted(emitted.items()):
        if pos != end or pos % 65536 == 0:
            lines += [f".BANK {pos >> 16} SLOT 0", f".ORG ${pos & 65535:04X}"]
        if pos in targets:
            lines.append(targets[pos]+":")
        lines.append(f"    {substitutions.get(pos, ins.asm())}  ; {ins.pc:06X}")
        end = pos + ins.size
    for pos in sorted(targets.keys()-emitted.keys()):
        lines += [f".BANK {pos >> 16} SLOT 0", f".ORG ${pos & 65535:04X}", targets[pos]+":"]
    return "\n".join(lines)+"\n"


def reassemble(graph, image, root, folder, names=None):
    source = candidate(graph, names)
    with tempfile.TemporaryDirectory() as tmp:
        stage = Path(tmp)
        shutil.copyfile(root / "src/rominfo.asm", stage / "rominfo.asm")
        (stage / "candidate.asm").write_text(source)
        (stage / "linkfile").write_text("[objects]\ncandidate.o\n")
        subprocess.run(["wla-65816", "-i", "-o", "candidate.o", "candidate.asm"],
                       cwd=stage, check=True)
        subprocess.run(["wlalink", "-i", "linkfile", "candidate.sfc"], cwd=stage, check=True)
        result = (stage / "candidate.sfc").read_bytes()
        rows = listing((stage / "candidate.lst").read_text(), source.splitlines())
        for pc, ins in graph.instructions.items():
            p = physical(pc)
            require(p in rows and len(rows[p][1]) == ins.size and
                    result[p:p+ins.size] == image[p:p+ins.size],
                    f"Candidate failed at {pc:06X}")
    (folder / "candidate.asm").write_text(source)


def analyze(root, output, original, refresh=False):
    folder = output / "analysis"
    folder.mkdir(exist_ok=True)
    report = folder / "report.json"
    report.unlink(missing_ok=True)
    (folder / "candidate.asm").unlink(missing_ok=True)
    script = root / "tests/mesen/pilot.lua"
    graph = static(original)
    reviewed = truth(output)
    runs = {}
    captures = {}
    for label, image in (("original", original), ("rebuilt", (output / "rs3.sfc").read_bytes())):
        trace = capture(image, script, folder / label, refresh)
        captures[label] = dict(bytes=len(trace.encode()), sha256=sha(trace.encode()),
                               end_frame=int(trace.splitlines()[-1].split()[1]))
        observed, evidence = observe(trace, image)
        metrics = discrepancies(graph, observed, reviewed)
        runs[label] = dict(metrics=metrics, evidence=evidence)
    start = time.perf_counter()
    samples = Counter(pc for pc, _ in observed)
    rows = [dict(pc=f"{pc:06X}", offset=f"{physical(pc):06X}", size=ins.size,
                 asm=ins.asm(), samples=samples[pc],
                 contexts=[asdict(s) for s in sorted(graph.contexts[pc], key=repr)])
            for pc, ins in sorted(graph.instructions.items())]
    words = table(original, 0xC03AD6, 48)
    slots = [dict(code=f"{i+32:02X}", target=f"{target:06X}",
                  observed=evidence["targets"].get(f"{i+32:02X}") == f"{target:06X}")
             for i, target in enumerate(words)]
    require(sum(slot["observed"] for slot in slots) == len(evidence["targets"]),
            "Dispatcher table disagrees with the observed indexed jumps")
    result = dict(rom=sha(original), runs=runs, captures=captures, instructions=rows, slots=slots,
                  edges=[[f"{a:06X}", kind, f"{b:06X}"] for a, kind, b in sorted(graph.edges)],
                  stops=[[f"{a:06X}", reason] for a, reason in sorted(graph.stops)],
                  conflicts={f"{a:06X}": sorted(v) for a, v in graph.conflicts.items()})
    report.write_text(json.dumps(result, sort_keys=True, indent=2)+"\n")
    require(runs["original"] == runs["rebuilt"], "Pilot evidence differs between cold boots")
    require(not graph.conflicts and not any(v for v in metrics.values() if isinstance(v, list)),
            f"Pilot disagreements. Inspect {report}")
    reassemble(graph, original, root, folder)
    print(f"PASS {metrics['reviewed']} reviewed and observed starts, {metrics['bytes']} bytes, "
          f"no false starts, misses or width conflicts. Candidate check {time.perf_counter()-start:.3f}s")
    print(f"  {evidence['dispatches']} dispatches, {evidence['indexed_jumps']} indexed jumps, "
          f"{len(evidence['targets'])}/48 slots observed. See build/analysis/report.json")
