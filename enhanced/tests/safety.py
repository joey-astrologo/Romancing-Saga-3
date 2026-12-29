"""Selectable, rejected, rollback and interruption cases on generated media."""
from concurrent.futures import ThreadPoolExecutor
from tools import field_maps
from .probe import image, run
from .media import (ERASED, cold, fixture, inspect, load_keys, only,
                    packet, page, play, pp, replace, require, seal, start, word)
from .boards import save_keys


def panel(seed,actions,box,notice=None,readonly=None):
    keys = pp.pulse({120:"start",260:"x",**actions})
    data = play(970,keys,[970],seed=seed)
    w = data["ram"][970]
    require(data["save"]==seed and w[0x1fa4]==box and w[0x1f93]==0,"Unexpected selection")
    if notice is not None:
        require(w[0x1fab]==notice,f"Notice {w[0x1fab]} vs {notice}")
    if readonly is not None:
        require(bool(w[0x1e1a])==readonly,"Media permission")
    return w


def bad_cases():
    seed = fixture()
    raw = page(seed,0)
    def edit(k,x):
        b = bytearray(raw)
        b[k] = x
        return seal(b)
    for p,v in ((0,0),(4,255),(5,2),(6,1),(7,4),(10,0),(12,59),(14,99),(16,1),
                (18,0),(21,32),(25,4),(0xae4,2),(0xae6,64),(4089,1)):
        yield f"malformed {p}",replace(seed,0,edit(p,v))
    for p,v in ((2,47),(43,7),(0x110,0),(0x110,7),(0x112,255),(0x122,101),(0x161,100)):
        base = bytearray(inspect(raw,0))
        base[p] = v
        yield f"unsafe {p}",replace(seed,0,packet(raw,body=base))
    yield "padded",b"\x00"+seed[1:]
    yield "nonuniform",replace(seed,0,bytes(4096),1)
    yield "torn",replace(seed,0,raw[:-1]+b"\0")
    yield "bad crc",replace(seed,0,raw[:4090]+bytes(4)+raw[-2:])
    yield "tie",replace(seed,0,raw,1)
    yield "gap",replace(seed,0,packet(raw,g=2),1)
    yield "ambiguous",replace(seed,0,packet(raw,g=32768),1)
    yield "old format",replace(seed,0,edit(4,3))
    yield "prototype format",replace(seed,0,edit(4,4))
    yield "former donor",replace(seed,0,edit(7,2))
    yield "parent dependency",replace(seed,0,edit(20,1))
    yield "unknown backup",replace(seed,0,edit(4,255),1)
    # Recompute the outer CRC so the actual schema and profile checks run.
    for name,offset,bad in (("excluded",24,b"\x14"),("slot class",28,b"\x42"),
                            ("conflicting schools",7,b"\x02\x01"),("maxima",15,b"\xfb"),
                            ("unlearned school",16,b"\xaa"),("unnamed mode",1,b"\x02"),
                            ("unavailable profile",27*32+1,b"\x01"),
                            ("impossible history",1,b"\x05"),("dormant gear",8*32+24,b"\x01"),
                            ("bad upper bits",1089,b"\x61"),("overflow count",1102,b"\x70"),
                            ("growth steps",1103,b"\x10"),("merged flag",1056,b"\x02")):
        b = bytearray(raw)
        pos = 0xae4+offset
        b[pos:pos+len(bad)] = bad
        yield name,replace(seed,0,seal(b))


def refuse(case):
    label,seed = case
    try:
        panel(seed,{410:"a",480:"a",550:"a"},0,1)
    except ValueError as exc:
        raise ValueError(label) from exc


def refused_write(seed,i,target):
    result = play(1650,save_keys(i,target),[1640],seed=seed)
    require(result["save"]==seed and result["ram"][1640][0x1f9f]==1,"Missing write rejection")


def policy():
    seed = fixture()
    raw = page(seed,0)
    panel(ERASED,{410:"a"},0,1,False)
    panel(seed,{400:"a",520:"b",620:"b"},0)
    panel(seed,{400:"a",550:"a",700:"b"},0)
    panel(seed,{400:"y"},0,3)
    degraded = replace(seed,0,b"!"*4096,1)
    cold(degraded,7)
    refused_write(degraded,0,0)
    rescued = play(1650,save_keys(0,2),seed=degraded)["save"]
    inspect(only(degraded,rescued,2),2)
    cold(rescued,7,2)
    wrapped = replace(seed,0,packet(raw,g=65535))
    out = play(1650,save_keys(),seed=wrapped)["save"]
    inspect(only(wrapped,out,0,1),0)
    require(cold(out,7)[0x1f84]==0x70,"Generation wrap")
    backup = page(out,0,1)
    panel(out,{400:"y",510:"b"},0)
    restored = play(780,pp.pulse({120:"start",260:"x",410:"y",510:"a"}),seed=out)["save"]
    undo = only(out,restored,0)
    inspect(undo,0,1)
    require(undo[58:4090]==raw[58:4090] and cold(restored,7)[0x1f84]==0x60,"Rollback")
    for fill in (0,0x60):
        media = bytes([fill])*32768
        w,started = start(7,media)
        cold(started,7)
    print("PASS virgin boards, cancellation, degraded isolation, wrap, undo")


def late():
    # Controlled late location and poor condition before the real game packs
    # the save. Cold-boot the modified game state, then rescue via the pad.
    words,records,_ = field_maps.scan(image())
    require(records[words[0x1e9]]["place"]==50,"Abyss location")
    edits = [[0xf30e,"32e901"],[0xf532,"bf"],[0xf018,"01"],[0xf31a,"3905"]]
    seed = play(1650,save_keys(),seed=fixture(),edits={1170:edits})["save"]
    body = inspect(page(seed,0,1),0,1)
    state = play(960,load_keys(0),[950],seed=seed)["ram"][950]
    require((word(state,0xd0a7),state[0xd2f2],state[0xf018],state[0xf532],state[0x76])==
            (0x1e9,50,1,191,0),"Late field")
    # Reuse the ordinary opening route. This donor's B page is the newer one.
    w,child = start(7,seed,0,1)
    for mem in (w,cold(child,7,1)):
        require(mem[0xf018]>1 and mem[0xf532]==0 and word(mem,0xf31a)==1337,"Failed late rescue")
    print("PASS Abyss rescue after an actual save and cold reload")


def stale():
    seed = fixture()
    for name,keys,n in (("staleTitle",pp.pulse({120:"start",260:"x",400:"a",550:"a"}),520),
                        ("staleSave",save_keys(),1280)):
        changed = packet(page(seed,0),g=7)
        code = """
if n==%d then
    local change="%s"
    for i=0,4095 do emu.write(8192+i,tonumber(change:sub(2*i+1,2*i+2),16),sram) end
end""" % (n,changed.hex())
        rows,out = run(name,n+360,keys,finish='record("state",b(0x1f93),b(0x1fab),b(0x1f9f))',
                       seed=seed,observe=code)
        require(out==replace(seed,0,changed) and rows[-1][2]=="0" and
                rows[-1][3 if name=="staleTitle" else 4]=="1",f"Stale request {name} {rows[-1]}")
    print("PASS stale confirmation and stale overwrite")


def main():
    cases = list(bad_cases())
    with ThreadPoolExecutor(4) as pool:
        checks = [pool.submit(f) for f in (policy,late,stale)]
        list(pool.map(refuse,cases))
        print("PASS",len(cases),"invalid and unsupported cases")
        for j in checks:
            j.result()


if __name__=="__main__":
    main()
