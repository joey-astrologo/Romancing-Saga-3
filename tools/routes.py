"""Content-keyed cold Mesen probes with reusable controls, observation and RGB output."""
from .cartridge import require
from .survey import capture


def replay(root, output, rom, image, probe, case, *, fixture=False, refresh=False, timeout=180,
           seed=None, save=False, sram=None):
    src = root/"tests/mesen"
    folder = output/probe
    folder.mkdir(parents=True, exist_ok=True)
    path = (folder/"probe.lua").resolve()
    script = (src/"routes.lua").read_bytes()+b"\n"
    if probe in ("field", "collision", "maps", "motion", "map_patch"):
        script += (src/"field_control.lua").read_bytes()
    script += (src/(probe+".lua")).read_bytes()
    if not path.exists() or path.read_bytes() != script:
        path.write_bytes(script)
    return capture(rom, path, folder/case/image, refresh, scenario=case,
                   fixture=fixture, timeout=timeout, seed=seed, save=save, sram=sram)


def read(trace, case, frames, *, hires=False):
    lines = trace.splitlines()
    require(lines and lines[-1] == f"DONE {frames} {case}", "Incomplete route")
    events, pictures = [], {}
    prev = 0
    for line in lines[:-1]:
        key, frame, *args = line.split()
        frame = int(frame)
        require(prev <= frame <= frames, "Route clock moved backwards")
        prev = frame
        if key == "screen":
            label, raw = args
            require(label not in pictures and (len(raw) == 256*239*6 or
                    hires and len(raw) == 512*478*6), "Bad capture")
            pictures[label] = bytes.fromhex(raw)
            events.append((frame, key, label))
        else:
            events.append((frame, key, *(int(v, 16) for v in args)))
    return events, pictures


def crop(rgb, x, y, width, height):
    require(len(rgb) == 256*239*3 and 0 <= x < x+width <= 256 and 0 <= y < y+height <= 239,
            "Capture bounds")
    return b"".join(rgb[3*(row*256+x):3*(row*256+x+width)] for row in range(y, y+height))

def room_state(root, output, rom, image):
    """Each image gets its own verified controller-only cold checkpoint."""
    trace = replay(root, output, rom, image, "room", "katarina", save=True)
    rows, _ = read(trace, "katarina", 7801)
    require(len(rows) == 1 and rows[0][:4] == (7800, "room", 7, 0), "Missing Katarina field state")
    return (output/"room/katarina"/image/"state.mss").read_bytes()


def forest_phase(trace):
    line, end = trace.splitlines()
    phase = tuple(map(int,line.split()))
    require(end=="DONE phase" and len(phase)==5, "Incomplete forest clock sample")
    return phase


def forest_state(root, output, rom, image):
    # The battle RNG index is seeded from play time. Identify the original
    # controller fixture before starting a battle. Never reroll a result.
    script = (root/"tests/mesen/forest_phase.lua").resolve()
    phases = []
    for i in range(24):
        folder = output if not i else output/"forest/clocks"/str(i)
        trace = replay(root, folder, rom, image, "forest", "julian", save=True)
        rows, _ = read(trace, "julian", 9801)
        require(rows == [(9800, "forest", 0, 0, 0x250, 96, 464, 6, 75)], "Julian forest state")
        path = folder/"forest/julian"/image
        seed = (path/"state.mss").read_bytes()
        phase = forest_phase(capture(rom,script,path/"phase",False,scenario="phase",seed=seed))
        if phase == (40,53,1189,161,464):
            return seed
        phases.append(phase)
        print(f"  retained alternate forest checkpoint {i} for {image} at {phase}")
    raise ValueError(f"Missing forest clock fixture for {image}, saw {phases}")
