"""Play Julian's opening with disposable SRAM and inspect the tiles the console uses."""
from tools.cartridge import require, sha
from tools.review import platforms as pp
from .build import OUT
from .exchange import ALT
from .replay import run


def controller(play, rom, erased):
    # Remove the second weapon, inspect, cancel, then move it to storage.
    # Open Ellen's Sword list, cancel, enter and exit Forget, change actors.
    tape = ("select a a down a up a b b down down down a a b a up a b "
            "up up a down a a b up a b r l").split()
    start = ALT[0]+60
    keys = pp.buttons(0,ALT[0],start)
    keys.update(pp.pulse({start+100*i:key for i,key in enumerate(tape)}))
    def frame(i):
        return start+100*i+60
    marks = [frame(i) for i in (0,12,13,14,17,23,24,25,27,28,29,30)]
    result = play(marks[-1],keys,marks,seed=erased)
    require(result["save"]==erased,"Unexpected battery write")
    def ram(i):
        return result["ram"][frame(i)]
    def video(i):
        return result["vram"][frame(i)]
    require(ram(0)[0xf048]==9 and ram(0)[0xf373]==0,"Expected Julian's Broadsword")
    for i in (12,13,14):
        require(ram(i)[0xf048]==255 and ram(i)[0xf32a:0xf32c]==bytes([9,1])
                and ram(i)[0xf373]==0,"Inventory selection changed the stack")
        expected = bytes.fromhex("a427 a827 ac27") if i==13 else bytes.fromhex("0020")*3
        require(video(i)[0xb4e8:0xb4ee]==expected,"Discard row visibility")
    # Independently pinned after reading the actual highlighted row in Mesen.
    require(sha(video(13)[0x3a40:0x3b00:2])==
            "d884d439e6266cda7086df4db0b74493157c021f7d7b23fbabc41062836be57b",
            "Discard lettering")
    require(ram(17)[0xf32a:0xf32c]==bytes([255,0]) and ram(17)[0xf373]==1,
            "Storage transfer")
    atlas = rom[0x17f600:0x17fcc0]
    require(video(24)[0x6800:0x6ec0]!=atlas,"Did not enter technique list")
    for i in (23,25,27,28,29,30):
        require(ram(i)[0x3d7f]==3 and ram(i)[0x6d7]==(2 if i==29 else 1)
                and video(i)[0x6800:0x6ec0]==atlas,f"Lost category names at {frame(i)}")
    print("PASS Broadsword, Discard, cancel, storage, Skills return, Forget and actor swap")


if __name__=="__main__":
    image = (OUT/"english/rs3.sfc").read_bytes()
    controller(lambda end,keys,marks,seed: run(image,end,keys,marks,[],seed=seed),
               image,bytes([255])*8192)
