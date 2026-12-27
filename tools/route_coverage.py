"""First native CPU contexts from bounded Mesen bank probes.

Reconcile independent routes, physical aliases and listing ownership. No
fall-through inference, static expansion or automatic source promotion.
"""
import json
from collections import defaultdict
from dataclasses import asdict

from .cartridge import physical, require
from .survey import Sample, decode, reviewed


def samples(rows):
    observed = {}
    for frame, kind, *fields in rows:
        if kind != "cpu":
            continue
        pc, op, ps, db, dp, a, x, y, sp = fields
        require(pc not in observed, "Repeated first observation")
        observed[pc] = [Sample(pc, op, 0, ps, db, dp, a, x, y, sp, frame, 1, frame)]
    require(observed, "Empty native probe")
    return observed


class Coverage:
    def __init__(self, output, spans, image):
        self.image = image
        self.refs, self.names = reviewed(output, spans)
        self.exclusions = [(s.start, s.end) for s in spans if s.kind not in ("opaque", "cpu")]
        self.owners = {p+i: (p, n) for p, n in self.refs.items() for i in range(n)}
        self.seen = defaultdict(dict)
        self.instructions = {}

    def record(self, case, rows):
        obs = samples(rows)
        graph = decode(self.image, obs, [], self.exclusions)
        require(not graph.stops, "Probe includes non-cartridge execution")
        starts = set()
        for pc, ins in graph.instructions.items():
            p = physical(pc)
            starts.add(p)
            for q in range(p, p+ins.size):
                require(self.owners.setdefault(q, (p, ins.size)) == (p, ins.size),
                        f"Conflicting listing or observation at {pc:06X}")
            self.instructions[p] = ins
            self.seen[p].setdefault(case, []).append(obs[pc][0])
        return self.totals(starts)

    def totals(self, starts=None):
        starts = set(self.seen) if starts is None else starts
        known = starts & self.refs.keys()
        return dict(observed=len(starts), observed_bytes=sum(self.instructions[p].size for p in starts),
                    reviewed_observed=len(known), reviewed_bytes=sum(self.refs[p] for p in known),
                    pending=len(starts-known))

    def save(self, folder):
        report = []
        for p, ins in sorted(self.instructions.items()):
            contexts = {k: [asdict(v) for v in rows] for k, rows in self.seen[p].items()}
            report.append(dict(file=f"{p:06X}", symbol=self.names.get(p), size=ins.size,
                               asm=ins.asm(), reviewed=p in self.refs, first_contexts=contexts))
        (folder/"starts.json").write_text(json.dumps(report, sort_keys=True)+"\n")
        return self.totals()
