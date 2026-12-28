"""Paired Snes9x checks for outcomes that require a separately configured SNES."""
import json
from pathlib import Path

from ..cartridge import fixture, require, sha
from .cores import pixels, run

ROOT = Path(__file__).resolve().parents[2]


def pal_video(tiles, palette):
    """Model C0:0A83's two-plane BG3 notice at scanlines 1..224."""
    require(len(tiles)==1536 and len(palette)==8, "Region display data size")
    colors = [bytes((int.from_bytes(palette[i:i+2],"little")>>s)&31 for s in (0,5,10))
              for i in (0,2,4,6)]
    cells = [48]*1024
    for row in range(6):
        p = 0x129+row*32
        cells[p:p+16] = range(row*16,row*16+16)
    screen = bytearray()
    for y in range(1,225):
        for x in range(256):
            t = cells[y//8*32+x//8]
            a = t*16+y%8*2
            bit = 7-x%8
            screen.extend(colors[(tiles[a]>>bit&1)+2*(tiles[a+1]>>bit&1)])
    return b"".join(i.to_bytes(2,"little") for i in cells), bytes(screen)


def region(image, mode):
    pal = mode == "pal"
    require(mode in ("ntsc","pal"),"Region option")
    times = (60,180)
    run_data = run(image,180,snapshots=times,pictures=times,options={"snes9x_region":mode})
    require(run_data["region"] == int(pal) and abs(run_data["fps"]-(50 if pal else 60)) < 0.2,
            "Core did not select requested region")
    video = [pixels(run_data,t) for t in times]
    if pal:
        tiles = image[0x3FD90B:0x3FDF0B]
        cells, expected = pal_video(tiles,image[0x3FE00B:0x3FE013])
        for t in times:
            w, v = run_data["ram"][t], run_data["vram"][t]
            require(w[0x84]==15 and w[0x8D:0x8F]==bytes([0xE9,0x29]), "PAL row cursor")
            require(v[0x5000:0x5800]==cells and v[0x6000:0x6600]==tiles, "PAL BG3 contents")
        require(video == [expected,expected], "PAL screen discrepancy")
    else:
        require(video[0] != video[1] and run_data["ram"][180][0x8D:0x8F] != bytes([0xE9,0x29]),
                "Expected NTSC animation")
    return dict(core=run_data["core"],version=run_data["version"],binary=run_data["binary"],
                region=mode,fps=run_data["fps"],frames=list(map(sha,video)))


def check(root, output, image):
    linked = (output/"rs3.sfc").read_bytes()
    results = {}
    for mode in ("pal","ntsc"):
        first,second = (region(cart,mode) for cart in (image,linked))
        require(first == second, f"Paired {mode} replay differs")
        results[mode] = first
    folder = output/"phase6"
    folder.mkdir(exist_ok=True)
    (folder/"region.json").write_text(json.dumps(results,indent=2,sort_keys=True)+"\n")
    print(f"PASS {first['core']} {first['version']} PAL tilemap, tiles and complete frame. Paired NTSC startup")


if __name__=="__main__":
    check(ROOT,ROOT/"build",fixture())
