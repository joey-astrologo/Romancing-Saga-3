"""Two executed interpretations of the same six bytes in the JP bid window."""
from dataclasses import asdict

from .cartridge import physical, require
from .flow import length, traverse
from .pilot import reassemble
from .route_coverage import samples

START = 0xC467BB
JOIN = 0xC467C1
ENTRY = 0xC4659B


def verify(rows, rom, back):
    contexts = samples(rows)
    uses = [row[2] for row in rows if row[1] == "cpu" and START <= row[2] < JOIN]
    expected = ([START, START+2, START+4] if back else [START, START+3])
    require(uses == expected, "Unexpected bid exit instruction boundaries")
    sequence = [ENTRY] + ([] if back else [0xC46740, 0xC467AA]) + uses + [JOIN, JOIN+1, 0xC467E7]
    require([r[2] for r in rows if r[1] == "cpu" and r[2] in sequence] == sequence,
            "Bid return path")
    ctx = [contexts[pc][0] for pc in sequence]
    require(ctx[0].x == (32 if back else 16) and ctx[-3].sp+2 == ctx[-2].sp == ctx[-1].sp == ctx[0].sp
            and ctx[-2].a == 0x659D and ctx[-3].ps & 48 == 0, "Bid return stack or mode")
    start = contexts[START][0]
    require(start.ps & 48 == (48 if back else 0), "Bid exit entry mode")
    graph = traverse(rom, [(START, start.state)], [(START, JOIN)])
    code = [graph.instructions[p] for p in sorted(graph.instructions)]
    require([i.pc for i in code] == uses and not graph.conflicts and
            [i.asm() for i in code] == (["lda.b #$04", "trb.b $BD", "rep #$30"] if back else
                                        ["lda.w #$1404", "lda.w $30C2,x"]), "Bid exit decode")
    for sample in ctx:
        require(rom[physical(sample.pc)] == sample.opcode, "Bid exit opcode mismatch")
    for ins in code:
        require(length(ins.mode, contexts[ins.pc][0].state) == ins.size,
                "Bid exit observed width mismatch")
    return dict(path=[asdict(s) for s in ctx], assembly=[i.asm() for i in code]), graph


def check(rows, rom, back, root, folder):
    report, graph = verify(rows, rom, back)
    if back:
        # Isolate the second WLA listing. Never reserve its bytes a second time.
        reassemble(graph, rom, root, folder)
    return report
