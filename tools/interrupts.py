"""Reconcile interrupt frames, WRAM vectors and DMA descriptors on Julian's route."""
from collections import Counter
import json
from .cartridge import require
from .survey import capture
from .slots import inventory

NMI, MENU = 0xFF00B1, 0xC5F3C5
RETURN = {NMI: 0xFF030C, MENU: 0xC5F50F}
LANES = {4: ("OAM", 0x2102), 0x18: ("VRAM", 0x2116), 0x22: ("CGRAM", 0x2121)}


def transfer(mask, raw, regs):
    """Snapshot at MDMAEN, including zero-length wrap and fixed sources."""
    require(mask in (1, 4, 64) and len(raw) == 8, "Unexpected DMA mask or descriptor")
    mode, port = raw[:2]
    require((mode, port) in ((0, 4), (1, 0x18), (9, 0x18), (0, 0x22), (2, 0x22)),
            "Unexpected DMA mode or B bus")
    target, selector = LANES[port]
    require(selector in regs and (port == 0x22 or selector+1 in regs), "Missing target address")
    address = regs[selector] | (regs[selector+1] << 8 if port != 0x22 else 0)
    return dict(channel=mask.bit_length()-1, fixed=bool(mode & 8), mode=mode & 7,
                source=f"{int.from_bytes(raw[2:5], 'little'):06X}", port=f"21{port:02X}",
                target=target, address=address, size=int.from_bytes(raw[5:7], "little") or 65536)


def hdma(values):
    """Mode 1 direct HDMA. A clear high bit writes once per run."""
    require(values and values[-1] == 0 and 0 not in values[:-1] and
            all(0 < n < 256 for n in values[:-1]), "Invalid HDMA terminator")
    runs = [((n & 127) or 128, (n & 127) if n > 128 else 1) for n in values[:-1]]
    return dict(lines=sum(n for n, _ in runs), data_bytes=2*sum(n for _, n in runs),
                table_bytes=len(values)+2*sum(n for _, n in runs))


def parse(trace):
    lines = trace.splitlines()
    require(lines and lines[-1].startswith("DONE "), "Incomplete transfer capture")
    frames = int(lines[-1].split()[1])
    require(1200 <= frames < 1600, "Missing opening endpoint")
    writes, events, transfers, enables, slots = [], [], [], [], []
    counts, sizes, reads = Counter(), Counter(), Counter()
    regs, pointers = {}, bytearray(6)
    enabled = 0
    active = None
    previous = -1
    table = None
    for line in lines[:-1]:
        kind, f, l, h, tick, a, p, *data = line.split()
        frame, scan, clock, now = map(int, (f, l, h, tick))
        addr, pc = int(a, 16), int(p, 16)
        require(0 <= frame < frames and 0 <= scan < 262 and 0 <= clock < 1365
                and now >= previous, "Invalid bus timing")
        previous = now
        if kind == "X":
            require(pc == addr and len(data) == 11, "Invalid register frame")
            if addr == 0xFF07:
                target = int.from_bytes(pointers[:3], "little")
                require(active is None and enabled == 0x81 and scan == 225 and target in RETURN
                        and int(data[-2], 16) == target and int(data[-1], 16) == NMI and
                        int.from_bytes(pointers[3:], "little") == NMI, "Invalid NMI vector")
                active = dict(frame=frame, line=scan, clock=clock, target=f"{target:06X}",
                              resume=data[8], stack=data[4], direct=data[6], bank=data[5])
                state, entered, start = data, False, now
                continue
            require(active and frame == active["frame"] and state == data,
                    "Interrupt stack or register mismatch")
            if not entered:
                require(addr == target, "Unexpected handler")
                entered = True
            else:
                require(addr == RETURN[target], "Unexpected interrupt exit")
                active.update(exit_line=scan, exit_clock=clock, elapsed=now-start)
                events.append(active)
                active = None
            continue
        if kind == "R":
            require(active and data == ["-"] and (addr, pc) ==
                    ((0x7E4210, 0xFF00C9) if target == NMI else (0x4210, 0xC5F3DD)),
                    "Unexpected status bank")
            reads[a] += 1
            continue
        require(kind == "W" and data, "Bad bus event")
        value = int(data[0], 16)
        require(0 <= value <= 255, "Bad bus byte")
        writes.append((addr, pc, tuple(data)))
        regs[addr] = value
        if 0x1300 <= (addr & 65535) <= 0x1305:
            require(addr >> 16 in (0, 0x7E) and not enabled and not active,
                    "Live vector replacement")
            pointers[addr-0x1300 & 65535] = value
            slots.append([frame, p, a, value])
        elif addr == 0x4200:
            require(value in (0, 0x81), "Unexpected timer or IRQ enable")
            enabled = value
            enables.append([frame, p, value])
        elif addr == 0x420C and value:
            require(active and target == MENU and value == 4 and pc == 0xC5F4F1
                    and data[1:] == ["0128A8577E00007E", "43", "64", "84", "28", "85", "00"],
                    "Unexpected HDMA configuration")
            table = hdma([int(v, 16) for v in data[2:]])
            counts[p] += 1
        elif addr == 0x420B and value:
            require(len(data) == 2, "Missing DMA channel")
            t = transfer(value, bytes.fromhex(data[1]), regs)
            if t["target"] == "OAM":
                require(active and t["size"] == 544 and t["address"] == 0 and
                        (t["channel"], t["source"], p) ==
                        ((6, "7EAD00", "FF032D") if target == NMI else (0, "7E2000", "C5F428")),
                        "Unexpected sprite DMA")
            if p == "FF01CE":
                require(t["channel"] == 2 and t["target"] == "VRAM" and t["size"] == 32,
                        "Unexpected short VRAM queue")
            t.update(frame=frame, line=scan, clock=clock, pc_after=p,
                     handler=active["target"] if active else None)
            transfers.append(t)
            counts[p] += 1
            sizes[p] += t["size"]
    require(not active and len(slots) == 42 and len(enables) == 17 and
            reads == {"7E4210": 432, "004210": 522} and
            Counter(e["target"] for e in events) == {"C5F3C5": 522, "FF00B1": 432},
            "Unexpected NMI workload")
    require(len(transfers) == 2815 and sum(sizes.values()) == 757800 and
            all((counts[p], sizes[p]) == pair for p, pair in {
                "FF032D": (432, 235008), "FF0198": (94, 4264), "FF01CE": (1387, 44384),
                "C5F428": (495, 269280), "C5F466": (365, 140160), "C5F4A3": (27, 25664),
                "C5F4F1": (522, 0)}.items()), "Unexpected DMA workload")
    return writes, dict(frames=frames, reads=reads, vector_writes=slots, enables=enables,
                        nmi=events, dma=transfers, counts=counts, sizes=sizes, hdma=table)


def check(root, output, image, spans, refresh=False):
    folder = output / "interrupts"
    result = folder / "report.json"
    result.unlink(missing_ok=True)
    reports = {}
    for label, rom in (("original", image), ("rebuilt", (output / "rs3.sfc").read_bytes())):
        trace = capture(rom, root/"tests/mesen/interrupts.lua", folder/label, refresh, True)
        writes, reports[label] = parse(trace)
        if label == "original":
            first = writes
        else:
            require(first == writes, "Register write sequence differs")
    reports["vectors"] = inventory(output, spans, image, reports["original"])
    result.write_text(json.dumps(reports, sort_keys=True, separators=(",", ":"))+"\n")
    print(f"PASS 954 NMIs, 2815 DMA transfers, 522 HDMA enables, {len(first)} matched writes")
