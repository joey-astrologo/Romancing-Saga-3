"""Validate paired, unassisted Mesen cold boots without sharing emulator data."""
import json
import os
from pathlib import Path
import subprocess
import tempfile

from tools.mesen import environment
import time

from .cartridge import SHA256, require, sha, verify


def validate(trace):
    lines = trace.splitlines()
    require(lines and lines[-1] == "done\t180", "Incomplete Mesen run")
    # Execute callbacks fire before the instruction, writes during the store.
    events = [row.split("\t") for row in lines[:-1]]
    startup = [("00FF00", "78", "34", "1"), ("00FF01", "18", "34", "1"),
               ("00FF02", "FB", "34", "1"), ("00FF03", "5C", "35", "0"),
               ("C00000", "78", "35", "0")]
    for i, (pc, op, ps, mode) in enumerate(startup):
        require(i < len(events) and events[i] ==
                ["exec", "0", pc, op, pc, ps, mode, "00", "0000"],
                f"Unexpected reset state at {pc}")

    # Byte addresses and values for the clear and both installations.
    clear = [(f"7E{a:04X}", "00") for a in range(0x1300, 0x1306)]
    install = [("001300", "B1"), ("001301", "00"), ("001303", "B1"),
               ("001304", "00"), ("001302", "FF"), ("001305", "FF")]
    tail = events[len(startup):]
    require(len(tail) >= 18 and all(len(row) == 9 and row[0] == "write" for row in tail[:18]),
            "Incomplete pointer writes")
    require([(row[2], row[3]) for row in tail[:18]] == clear + install * 2,
            "Unexpected interrupt pointer writes")
    require([row[4] for row in tail[:18]] == ["C0001C"] * 6 +
            "C00BF9 C00BF9 C00BFD C00BFD C00C05 C00C09 C00055 C00055 C00059 C00059 C00061 C00065".split(),
            "Unexpected CPU locations at pointer writes")

    hits = tail[18:]
    require(len(hits) >= 3 and len(hits) % 3 == 0, "Incomplete interrupt trace")
    frames = []
    for i in range(0, len(hits), 3):
        entry, slots, handler = hits[i:i+3]
        require(len(entry) == 9 and entry[0] == "exec" and
                entry[2:5] == ["00FF07", "DC", "00FF07"] and entry[6] == "0",
                f"Unexpected interrupt or execution {entry}")
        require(int(entry[5], 16) & 0x3C == 0x24, "Unexpected NMI mode or interrupt flags")
        require(slots == ["slots", "FF00B1", "FF00B1"], "Unexpected live vectors")
        require(handler == ["exec", entry[1], slots[1], "08", slots[1], *entry[5:]],
                "NMI transfer or CPU state mismatch")
        frames.append(int(entry[1]))
    require(frames == list(range(59, 180)), "Unexpected NMI cadence")
    return dict(frames=180, writes=18, first_nmi=frames[0], nmi_count=len(frames),
                nmi_target="FF:00B1", irq_count=0)


def comparable(trace):
    # The interrupted foreground code varies even on repeated stock boots.
    # Only compare after validate() checks the full P at both ends of each JML.
    for line in trace.splitlines():
        row = line.split("\t")
        if row[0] == "exec" and int(row[1]) >= 149 and row[2] in ("00FF07", "FF00B1"):
            row[5] = f"{int(row[5], 16) & ~0x83:02X}"  # N, Z, C
        yield row


def boot(original, output, script):
    (output / "smoke.json").unlink(missing_ok=True)
    executable = Path(os.environ.get("MESEN_BIN") or
                      "/Applications/Mesen.app/Contents/MacOS/Mesen").expanduser().resolve()
    require(executable.is_file(), "Missing Mesen. Set MESEN_BIN to the emulator executable")
    rebuilt = (output / "rs3.sfc").read_bytes()
    verify(rebuilt)
    report = dict(rom=SHA256, mesen=sha(executable.read_bytes()), script=sha(script.read_bytes()))
    traces = []
    for label, image in (("original", original), ("rebuilt", rebuilt)):
        start = time.perf_counter()
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp).resolve()
            cart = home / "cart.sfc"
            cart.write_bytes(image)
            run = subprocess.run([executable, "--testrunner", "--timeout=20", cart, script],
                                 cwd=home, env=environment(home),
                                 stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=45)
            (output / (label + ".log")).write_bytes(run.stdout)
            require(run.returncode == 0, f"Mesen failed, see build/{label}.log")
            require(cart.read_bytes() == original, f"Mesen changed {label}")
            trace = (home / "boot.tsv").read_text()
            (output / (label + ".tsv")).write_text(trace)
            traces.append(trace)
            report[label] = validate(trace)
            print(f"  {label} boot {time.perf_counter()-start:.3f}s")
    require(list(comparable(traces[0])) == list(comparable(traces[1])),
            "Cold boot traces differ. Compare build/*.tsv")
    report["raw_trace_hashes"] = [sha(trace.encode()) for trace in traces]
    report["nmi_status_variations"] = sum(a != b for a, b in
        zip(traces[0].splitlines(), traces[1].splitlines()) if a.startswith("exec")) // 2
    (output / "smoke.json").write_text(json.dumps(report, indent=2, sort_keys=True) + "\n")
    print("PASS both cold boots: 18 pointer writes, 121 NMI transfers to FF:00B1, IRQ unobserved")
