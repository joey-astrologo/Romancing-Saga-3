"""32 KiB test worker derived from tools.review.retro_worker. Disposable homes only."""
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


def replay(core,controller=None):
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
    audio = {}
    def mix(frames,active):
        if config.get("audio"):
            bucket = audio.setdefault(t//30,[0,0])
            bucket[0] += frames
            bucket[1] += int(active)

    def batch(ptr,count):
        if config.get("audio") and ptr and 0<count<=4096:
            mix(count,bool(c.string_at(ptr,count*4).strip(b"\0")))
        return count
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
    callback("audio_sample",None,c.c_int16,c.c_int16)(lambda left,right:mix(1,left or right))
    callback("audio_sample_batch",Size,P,Size)(batch)
    info = Info()
    function("get_system_info",None,c.POINTER(Info))(c.byref(info))
    t = 0
    function("init",None)()
    sram = (root/"seed").read_bytes()
    # The 2014 Accuracy core supports an explicit board through game.meta.
    # Opening a .bml directly instead uses file-backed saves and exposes
    # no memory handles. Only that mode is restricted to picture checks.
    board = config.get("board")
    files = board in ("files","native")
    resident = root/("game.srm" if board=="native" else "save.ram")
    if board not in (None, "metadata", "files", "native"):
        raise ValueError("Unknown cartridge description")
    if files:
        if config["snapshots"]:
            raise ValueError("File-backed mode cannot inspect memory")
        resident.write_bytes(sram)
    path = root/("game.bml" if board=="files" else "game.sfc")
    meta = (root/"game.bml").read_bytes() if board == "metadata" else None
    buf = c.create_string_buffer(path.read_bytes())
    game = Game(os.fsencode(path),None if info.path else c.addressof(buf),0 if info.path else len(buf)-1,meta)
    if len(sram)!=32768:
        raise ValueError("Expected 32 KiB SRAM")
    if not function("load_game",B,c.POINTER(Game))(c.byref(game)):
        raise ValueError("Cannot load game")
    timing = Timing()
    function("get_system_av_info",None,c.POINTER(Timing))(c.byref(timing))
    function("set_controller_port_device",None,U,U)(0,1)
    size = function("get_memory_size",Size,U)
    memory = function("get_memory_data",P,U)
    if not files:
        if size(0) != 32768 or not memory(0) or size(2) != 131072 or not memory(2):
            raise ValueError(f"Expected libretro SRAM/WRAM buffers, got {size(0)}/{size(2)}")
        c.memmove(memory(0),sram,len(sram))
        if c.string_at(memory(0),32768) != sram:
            raise ValueError("Initial SRAM mismatch")
    step = function("run",None)
    marks = set(config["snapshots"])
    keys = {int(f):v for f,v in config["buttons"].items()}
    edits = config.get("fixtures",{})
    if edits and files:
        raise ValueError("Fixture needs WRAM access")
    # A roaming enemy can reach the party if a tape idles after the opening.
    # Synchronize the next real pad sequence on field arrival. Offsets in
    # the menu portion (including optional fixture edits) are field-relative.
    field = config.get("field")
    arrived = None
    if field:
        anchor,hero,area,x,y = field
        if files or samples or any(anchor-810<=n<anchor for n in marks):
            raise ValueError("Field sync requires in-memory state probes only")
        ram = memory(2)
    if controller:
        if files or edits or field:
            raise ValueError("Interactive pad requires an unmodified memory-backed replay")
        pad = controller(config["controller"])
        ram = memory(2)
    t = elapsed = 0
    while t<config["end"]:
        t += 1
        elapsed += 1
        for pos,hexdata in edits.get(str(t),[]):
            raw = bytes.fromhex(hexdata)
            if not 0<=pos<pos+len(raw)<=131072:
                raise ValueError("Invalid fixture")
            c.memmove(memory(2)+pos,raw,len(raw))
        pressed = keys.get(t-1,0)
        if controller:
            # Expose an immutable snapshot, never a writable pointer.
            pressed = pad.buttons(t-1,c.string_at(ram,65536),pressed)
        step()
        if field and arrived is None and t>=anchor-810:
            state = c.string_at(ram,131072)
            def word(a):
                return state[a]+256*state[a+1]
            if (state[0x76]==0 and state[0xf000]==hero and word(0xd0a7)==area and
                (word(0xd9aa),word(0xd9ac))==(x,y) and state[0x1300:0x1303]==bytes.fromhex("b100ff")):
                arrived = elapsed
                t = anchor
            elif t==anchor:
                raise ValueError("Field did not unlock before the end of the opening tape")
        if t in marks:
            (root/f"save{t}").write_bytes(c.string_at(memory(0),32768))
            (root/f"memory{t}").write_bytes(c.string_at(memory(2),131072))
            if size(3)==65536 and memory(3):
                (root/f"vram{t}").write_bytes(c.string_at(memory(3),65536))
    if errors or samples != frames.keys() or set(config["options"]) != seen:
        raise ValueError((errors,samples-frames.keys(),set(config["options"])-seen))
    if not files:
        (root/"result.srm").write_bytes(c.string_at(memory(0),32768))
    result = dict(core=info.name.decode(),version=info.version.decode(),fps=timing.fps,
                  region=function("get_region",U)(),options=sorted(seen),frames=frames,
                  arrived=arrived,elapsed=elapsed,audio=audio)
    if controller:
        result["pad"] = pad.trace
    function("unload_game",None)()
    function("deinit",None)()
    if files:
        (root/"result.srm").write_bytes(resident.read_bytes())
    (root/"response.json").write_text(json.dumps(result))


if __name__ == "__main__":
    replay(sys.argv[1])
