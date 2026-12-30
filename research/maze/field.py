"""Mesen-only 8G1c. Never open player media or save the modified cartridge."""
import os
from pathlib import Path

from english import journeys
from tools import survey
from research import OUT, require
from . import board

probe, media = board.probe, board.media
DEST = OUT/"maze-field"
COLD = os.getenv("MAZE_COLD") == "1"


def battle(raw, name, *, detail=False):
    """Replay the archived approach, then keep choosing basic attacks."""
    journeys.stage()
    shift = media.PLAIN
    keys = {f+shift: k for f, k in journeys.keys(0).items() if 290 < f < 9600-shift}
    keys.update({f:k for f,k in media.route(0)[1].items() if f < shift+290})
    keys.update({i: "a" for i in range(9600, 20700) if i % 12 < 3})
    folder = probe.TEST/name
    folder.mkdir(exist_ok=True, parents=True)
    script = folder/"probe.lua"
    extra = """
hook(0xc29a53,function()
    local d=emu.getState()["cpu.d"]
    local target=w(d+0xb6)
    record("hit",target,w(target+0x14),w(d+0xe9))
end)
local function observeBattle(n)
    if n>=9100 and n%100==0 then
        record("party",hex(0xf000,256),hex(0xf300,0x300))
    end
    if n>=13590 and n<=13614 and n~=13600 then screen("phase") end
end
""" if detail else ""
    script.write_text((probe.ROOT/'tests/mesen/routes.lua').read_text()+extra+"""
local keys="""+probe.lua(keys)+"""
local sram=emu.memType.snesSaveRam
assert(emu.getMemorySize(sram)==32768)
for i=0,32767 do emu.write(i,255,sram) end
run(20900,function(n) return keys[n] end,function(n)
"""+("    observeBattle(n)\n" if detail else "")+"""    if n>=8300 and n%100==0 then record("state",ptr(0x1300),w(0xd0a7),w(0xd9aa),w(0xd9ac)) end
    if n==9440 or n==13600 or n==18500 or n==20900 then screen("field") end
end,function()
    for i=0,32767 do assert(emu.read(i,sram)==255) end
end)
""")
    trace = survey._capture(raw, script, folder, fixture=True, power="AllOnes", scenario=name,
                            timeout=210, refresh=COLD)
    snapshots, states, hits, party = {}, [], [], []
    for line in trace.splitlines():
        if line.startswith("screen "):
            _, n, _, pixels = line.split()
            png = probe.png(bytes.fromhex(pixels))
            (folder/f"{n}.png").write_bytes(png)
            snapshots[int(n)] = probe.sha(png)
        if line.startswith("hit "):
            hits.append(line.split()[1:])
        if line.startswith("party "):
            party.append(probe.sha(line.encode()))
        if line.startswith("state "):
            states.append(line.split()[1:])
    expected = {9440,13600,18500,20900}
    if detail:
        expected.update(range(13590,13615))
    require(set(snapshots) == expected and len(states) == 127 and
            any(r[1] == "C1CEE0" for r in states) and states[-1][1:3] == ["FF00B1", "250"],
            "Battle did not return to field 592")
    if detail:
        require(hits and len(party)==119, "Missing damage or party evidence")
        return states, snapshots, hits, party
    return states, snapshots


def julian():
    t, keys = media.route(0)
    rows, seed = probe.run("g1c-seed", t+600, keys, refresh=COLD, observe=
        'if n%100==0 and n>8400 then record("spot",ptr(0x1300),w(0xd0a7),w(0xd9aa),w(0xd9ac)) end')
    require(set(media.select(seed)) == {0} and any(r[2:] == ["FF00B1","250","60","1D0"] for r in rows),
            "Julian controller fixture")
    # Stop the unmodified image before the map loader for a warning baseline.
    _, after = probe.run("g1c-boot", 440, media.load_keys(0), seed=seed, refresh=COLD)
    require(after == seed, "Boot changed the seed")
    return seed


def run(name, game, seed, moves, frames, full):
    raw, writes = game
    windows = [f"{{{a},{b},{label.split()[0]}}}" for a,b,label in writes if a >= 0x400000]
    config = ("local windows={"+",".join(windows)+"}\nlocal full="+
              probe.lua(dict.fromkeys(full, "full"))+"\n")
    keys = media.load_keys(0)
    for n, count, button in moves:
        keys.update(dict.fromkeys(range(n, n+count), button))
    body = config+Path(__file__).with_suffix(".lua").read_text()
    rows, save = probe.run("g1c-"+name, max(frames)+5, keys, seed=seed, raw=raw,
                           body=body, refresh=COLD, frames=frames, observe="observeField(n)", finish="finishField()")
    require(seed == save, "Unexpected save change")
    return rows


# Each row gives the field and cell, controller intervals, photos and full memory checks.
ROUTES = {
    "fixed": ((552,22,41), [(910,4,"select"), (1120,4,"b"), (1350,132,"left"), (1500,192,"right")],
              [900,1070,1320,1385,1443,1496,1566,1650,1720], [900,1320,1720]),
    "seam": ((552,78,13), [(903,386,"right"), (1330,386,"left")],
             [900,939,1001,1066,1081,1095,1161,1208,1271,1320,1380,1493,1566,1677,1750],
             [900,1320,1750]),
    "south": ((552,104,4), [(903,736,"down"), (1660,180,"up")],
              [900,950,1019,1092,1134,1239,1355,1441,1478,1551,1629,1697,1808,1860],
              [900,1629,1860]),
    "round": ((885,32,26), [(903,27,"up"), (1320,31,"up"), (1750,31,"down")],
              [900,918,1240,1331,1337,1342,1690,1768,2150], [900,1240,1690]),
    "door": ((530,8,44), [(903,112,"up"), (1040,112,"down")],
             [900,932,941,953,965,977,1001,1030,1051,1081,1093,1105,1117,1141,1170], [900,1170]),
    "arch": ((530,7,74), [(903,108,"down"), (1030,108,"up")],
             [900,923,944,958,972,986,1008,1035,1056,1070,1084,1102,1120,1150], [900,1150]),
    "meal": ((341,12,25), [(903,92,"up"), (1022,92,"down")],
             [900,923,944,952,960,968,976,984,1000,1032,1040,1048,1056,1064,1072,1080,1106,1140],
             [900,1140]),
    "normal": ((592,12,58), [(910,4,"select"), (1120,4,"b")], [900,1070,1320], []),
}


def experiment(overlay):
    floor = board.floor(overlay)
    rooms = [floor, board.hub(floor.number), board.chair()]
    return {r.number:r for r in rooms}, board.build(rooms)


def replay(case, game, seed):
    loc, moves, shots, full = ROUTES[case.removesuffix("0")]
    if case == "normal0":
        game = None, game[1]
    return run(case, game, board.donor(seed, *loc), moves, shots, full)
