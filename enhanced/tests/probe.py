"""Cold controller tests on a disposable board. No player save paths."""
import re
from struct import pack
import zlib

from tools import survey
from tools.cartridge import require, sha
from english.build import read
from enhanced import OUT, ROM, ROOT, MEDIA

TEST = OUT/"tests"
ERASED = bytes([255])*MEDIA


def image():
    raw = (OUT/ROM).read_bytes()
    require(sha(raw)==read(OUT/"manifest.json")["sha256"],"Stale test image")
    return raw


def lua(keys):
    return "{"+",".join(f'[{k}]="{v}"' for k,v in keys.items())+"}"


def run(name,end,keys,body="",frames=(),finish="",seed=ERASED,raw=None,refresh=False,observe=""):
    require(len(seed)==MEDIA and re.fullmatch("[a-zA-Z0-9_-]+",name),"Invalid test")
    folder = TEST/name
    folder.mkdir(parents=True,exist_ok=True)
    script = folder/"probe.lua"
    script.write_text((ROOT/"tests/mesen/routes.lua").read_text()+"""
local keys="""+lua(keys)+"""
local screens="""+lua(dict.fromkeys(frames,"png"))+"""
local function captureView()
    local raw=emu.getScreenBuffer()
    assert(#raw==256*239 or #raw==512*478)
    local rgb={}
    for i=1,#raw do rgb[i]=string.format("%06X",raw[i]&0xffffff) end
    record("screen","view",table.concat(rgb))
end
local sram=emu.memType.snesSaveRam
assert(emu.getMemorySize(sram)==32768)
local f=assert(io.open(os.getenv("HOME").."/seed.mss","rb"))
local data=f:read("*a")
f:close()
assert(#data==32768)
for i=1,#data do emu.write(i-1,data:byte(i),sram) end
local function dump()
    local a={}
    for i=0,32767 do a[i+1]=string.format("%02X",emu.read(i,sram)) end
    record("save",table.concat(a))
end
local function cpu(pc)
    local s=emu.getState()
    record("cpu",pc,s["cpu.a"],s["cpu.x"],s["cpu.y"],s["cpu.ps"],s["cpu.dbr"],s["cpu.d"],s["cpu.sp"])
end
"""+body+f"""
run({end},function(n) return keys[n] end,function(n)
    if screens[n] then captureView() end
    {observe}
end,function()
    {finish}
    dump()
end)
""")
    trace = survey._capture(image() if raw is None else raw,script,folder,fixture=True,scenario=name,
                            timeout=max(120,end//25),seed=seed,refresh=refresh)
    lines = trace.splitlines()
    require(lines[-1]==f"DONE {end} {name}","Failed timing")
    screens = set()
    records = []
    for line in lines[:-2]:
        fields = line.split()
        if fields[0]=="screen":
            n = int(fields[1])
            screens.add(n)
            pixels = bytes.fromhex(fields[3])
            (folder/f"{n}.png").write_bytes(png(pixels))
        else:
            records.append(fields)
    require(screens==set(frames) and lines[-2].startswith("save "),"Incomplete probe")
    data = bytes.fromhex(lines[-2].split()[2])
    require(len(data)==MEDIA,"Save extent")
    return records,data


def png(pixels):
    def chunk(name,data):
        return pack(">I",len(data))+name+data+pack(">I",zlib.crc32(name+data))
    require(len(pixels) in (256*239*3,512*478*3),"Unexpected screen")
    width,height = (256,239) if len(pixels)==256*239*3 else (512,478)
    stride = width*3
    rows = b"".join(b"\0"+pixels[i:i+stride] for i in range(0,len(pixels),stride))
    return (b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",pack(">IIBBBBB",width,height,8,2,0,0,0))+
            chunk(b"IDAT",zlib.compress(rows))+chunk(b"IEND",b""))
