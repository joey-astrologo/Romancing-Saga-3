"""Minimal isolated software-video worker for the libretro ABI. Run only via cores.run."""
import ctypes as c
import json
import os
from pathlib import Path
import sys

U, I, B, P, Size, Str = c.c_uint, c.c_int, c.c_bool, c.c_void_p, c.c_size_t, c.c_char_p


class Info(c.Structure):
    _fields_ = [("name",Str),("version",Str),("formats",Str),("path",B),("block_extract",B)]


class Game(c.Structure):
    _fields_ = [("path",Str),("data",P),("size",Size),("meta",Str)]


class Timing(c.Structure):
    _fields_ = [("geometry",U*4),("aspect",c.c_float),("fps",c.c_double),("rate",c.c_double)]


class Option(c.Structure):
    _fields_ = [("key",Str),("value",Str)]


def replay(core):
    root = Path.cwd()
    if os.getenv("HOME") != str(root) or not (root/"request.json").is_file():
        raise ValueError("Worker requires a disposable home")
    config = json.loads((root/"request.json").read_text())
    api = c.CDLL(core)
    def function(name, ret, *args):
        fn = getattr(api,"retro_"+name)
        fn.argtypes = args
        fn.restype = ret
        return fn
    if function("api_version",U)() != 1:
        raise ValueError("Incompatible libretro version")
    callbacks = []
    def callback(name, ret, *args):
        def register(fn):
            signature = c.CFUNCTYPE(ret,*args)
            callbacks.append(signature(fn))
            function("set_"+name,None,signature)(callbacks[-1])
        return register

    directory = os.fsencode(root)
    options = {k.encode():v.encode() for k,v in config["options"].items()}
    seen = set()
    fmt, pressed = 0, 0
    samples = set(config["pictures"])
    frames = {}
    errors = []
    @callback("environment",B,U,P)
    def environment(cmd, data):
        nonlocal fmt
        if cmd in (9,30,31):  # system, assets and save directories
            c.cast(data,c.POINTER(Str))[0] = directory
            return True
        if cmd == 10:
            fmt = c.cast(data,c.POINTER(I))[0]
            return fmt in (0,1,2)
        if cmd == 15 and options:
            v = c.cast(data,c.POINTER(Option)).contents
            if v.key in options:
                seen.add(v.key.decode())
                v.value = options[v.key]
                return True
        return False

    @callback("video_refresh",None,P,U,U,Size)
    def frame(ptr,w,h,pitch):
        if t in samples and ptr:
            if not (1 <= w <= 1024 and 1 <= h <= 1024 and w*2 <= pitch <= 8192):
                errors.append("Video bounds")
                return
            try:
                (root/f"frame{t}").write_bytes(c.string_at(ptr,pitch*h))
                frames[t] = [w,h,pitch,fmt]
            except OSError as exc:
                errors.append(str(exc))

    @callback("input_state",c.c_int16,U,U,U,U)
    def button(port,dev,index,key):
        return int(port == index == 0 and dev == 1 and key < 16 and bool(pressed & (1<<key)))

    callback("input_poll",None)(lambda:None)
    callback("audio_sample",None,c.c_int16,c.c_int16)(lambda left,right:None)
    callback("audio_sample_batch",Size,P,Size)(lambda data,count:count)
    info = Info()
    function("get_system_info",None,c.POINTER(Info))(c.byref(info))
    t = 0
    function("init",None)()
    sram = (root/"seed").read_bytes()
    # The 2014 Accuracy core supports an explicit board through game.meta.
    # Opening a .bml directly instead uses file-backed saves and exposes
    # no memory handles. Only that mode is restricted to picture checks.
    board = config.get("board")
    files = board == "files"
    if board not in (None, "metadata", "files"):
        raise ValueError("Unknown cartridge description")
    if files:
        if config["snapshots"]:
            raise ValueError("File-backed mode cannot inspect memory")
        (root/"save.ram").write_bytes(sram)
    path = root/("game.bml" if files else "game.sfc")
    meta = (root/"game.bml").read_bytes() if board == "metadata" else None
    buf = c.create_string_buffer(path.read_bytes())
    game = Game(os.fsencode(path),None if info.path else c.addressof(buf),0 if info.path else len(buf)-1,meta)
    if len(sram)!=8192:
        raise ValueError("Expected 8 KiB SRAM")
    if not function("load_game",B,c.POINTER(Game))(c.byref(game)):
        raise ValueError("Cannot load game")
    timing = Timing()
    function("get_system_av_info",None,c.POINTER(Timing))(c.byref(timing))
    function("set_controller_port_device",None,U,U)(0,1)
    size = function("get_memory_size",Size,U)
    memory = function("get_memory_data",P,U)
    if not files:
        if size(0) != 8192 or not memory(0) or size(2) != 131072 or not memory(2):
            raise ValueError(f"Expected libretro SRAM/WRAM buffers, got {size(0)}/{size(2)}")
        c.memmove(memory(0),sram,len(sram))
        if c.string_at(memory(0),8192) != sram:
            raise ValueError("Initial SRAM mismatch")
    step = function("run",None)
    marks = set(config["snapshots"])
    keys = {int(f):v for f,v in config["buttons"].items()}
    for t in range(1,config["end"]+1):
        pressed = keys.get(t-1,0)
        step()
        if t in marks:
            (root/f"memory{t}").write_bytes(c.string_at(memory(2),131072))
            if size(3)==65536 and memory(3):
                (root/f"vram{t}").write_bytes(c.string_at(memory(3),65536))
    if errors or samples != frames.keys() or set(config["options"]) != seen:
        raise ValueError((errors,samples-frames.keys(),set(config["options"])-seen))
    if not files:
        (root/"result.srm").write_bytes(c.string_at(memory(0),8192))
    result = dict(core=info.name.decode(),version=info.version.decode(),fps=timing.fps,
                  region=function("get_region",U)(),options=sorted(seen),frames=frames)
    function("unload_game",None)()
    function("deinit",None)()
    if files:
        (root/"result.srm").write_bytes((root/"save.ram").read_bytes())
    (root/"response.json").write_text(json.dumps(result))


if __name__ == "__main__":
    replay(sys.argv[1])
