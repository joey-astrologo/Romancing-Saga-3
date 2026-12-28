"""Minimal variable-size cartridge probe. Run only inside a disposable home."""
import ctypes as c
import json
import os
from pathlib import Path
import sys

sys.path.insert(0,str(Path(__file__).resolve().parents[2]))
from tools.review.retro_worker import B, Game, I, Info, P, Size, Str, U


def worker(core,mode):
    root = Path.cwd()
    if os.getenv("HOME") != str(root) or not (root/"seed").is_file():
        raise ValueError("Requires a disposable home")
    api = c.CDLL(core)
    def fn(name,t,*args):
        f = getattr(api,"retro_"+name)
        f.argtypes,f.restype = args,t
        return f
    callbacks = []
    def register(name,f,t,*args):
        sig = c.CFUNCTYPE(t,*args)
        callbacks.append(sig(f))
        fn("set_"+name,None,sig)(callbacks[-1])

    directory = os.fsencode(root)
    def env(cmd,data):
        if cmd in (9,30,31):
            c.cast(data,c.POINTER(Str))[0] = directory
            return True
        return cmd==10 and c.cast(data,c.POINTER(I))[0] in (0,1,2)

    register("environment",env,B,U,P)
    register("video_refresh",lambda *_:None,None,P,U,U,Size)
    register("audio_sample",lambda *_:None,None,c.c_int16,c.c_int16)
    register("audio_sample_batch",lambda p,n:n,Size,P,Size)
    register("input_poll",lambda:None,None)
    pressed = 0
    def button(port,dev,index,key):
        return int(port==index==0 and dev==1 and key<16 and bool(pressed & (1<<key)))
    register("input_state",button,c.c_int16,U,U,U,U)
    info = Info()
    fn("get_system_info",None,c.POINTER(Info))(c.byref(info))
    fn("init",None)()
    seed = (root/"seed").read_bytes()
    files = mode in ("files","native")
    if mode=="files":
        (root/"save.ram").write_bytes(seed)
    elif mode=="native":
        (root/"game.srm").write_bytes(seed)
    path = root/("game.bml" if mode=="files" else "game.sfc")
    meta = (root/"game.bml").read_bytes() if mode=="metadata" else None
    buf = c.create_string_buffer(path.read_bytes())
    game = Game(os.fsencode(path), None if info.path else c.addressof(buf), 0 if info.path else len(buf)-1,meta)
    if not fn("load_game",B,c.POINTER(Game))(c.byref(game)):
        raise ValueError("Cannot load board")
    size,mem = fn("get_memory_size",Size,U),fn("get_memory_data",P,U)
    def read(index,n):
        if n!=size(index) or not mem(index):
            raise ValueError("Unexpected memory handle")
        return c.string_at(mem(index),n)
    result = dict(core=info.name.decode(),version=info.version.decode(),ram=size(0),wram=size(2))
    (root/"result.json").write_text(json.dumps(result))
    if not files:
        if len(seed) not in (8192,16384,32768) or len(seed)!=size(0) or not mem(0):
            raise ValueError("Wrong SRAM declaration")
        c.memmove(mem(0),seed,len(seed))
        if read(0,len(seed))!=seed:
            raise ValueError("Seed mismatch")
    step = fn("run",None)
    controller = root/"buttons.json"
    keys = json.loads(controller.read_text()) if controller.exists() else {}
    for boot in (("boot",) if keys else ("boot","reset")):
        if boot=="reset":
            fn("reset",None)()
        for t in range(10180 if keys else 60):
            pressed = keys.get(str(t),0)
            step()
        if not files:
            (root/boot).write_bytes(read(2,131072))
            (root/(boot+".srm")).write_bytes(read(0,len(seed)))
    fn("unload_game",None)()
    fn("deinit",None)()


if __name__=="__main__":
    worker(*sys.argv[1:])
