"""Check both directions with independent processes. All SRAM lives in memory or private caches."""
import json
from struct import unpack_from

from .. import persistence as saves, routes
from ..cartridge import fixture, require, sha
from ..special import events, one
from . import census

# slot -> map, x, y, party order, ordinary flag bytes F485/F4AA
PLACES = {
    "room":(607,296,112,[7],(252,2)),
    "court":(610,128,128,[5,4],(0,64)),
    "forest":(592,96,464,[0,1,2,3,4,6],(160,16)),
}
TIMES = {"room":7800,"court":17600,"forest":9500,"residue":7800}
MOMENTS = (720,810,1260)
RESIDUE = bytes(range(52,57))


def layout(image):
    """Independent offsets, lengths and data domains. Tuples are WRAM, stored count, unpacked stride."""
    require(unpack_from("<HHH",image,0x5F321)==(0,2730,5460),"SRAM slot table")
    rows = [(0xF300,13,1),(0xF30E,100,1),(0xF372,108,2),(0xF44A,16,1),
            (0xF45A,8,2),(0xF46A,246,1),(0xF561,21*48,1),(0xFA41,27,1),
            (0xFA49,183,1),(0xFB00,32*24,1)]
    mapping = {}
    p = 2+6*41
    for addr,n,stride in rows:
        for i in range(n):
            mapping[p] = (addr+stride*i,stride)
            p += 1
    require(p+5==2730 and mapping[0x7A5]==(0xFB00,1),"Slot cursor")
    return mapping


def independent(slot,index):
    """Use group carry from each preceding addition. The last carry in each group is dropped."""
    require(len(slot)==2730 and type(index) is int and 0<=index<3,"Bad save extent")
    total = index+1
    for p in range(2,2730,8):
        carry = 0
        for value in unpack_from("<4H",slot,p):
            carry,total = divmod(total+value+carry,65536)
    return total


def stored(raw,index):
    slot = saves.get_slot(raw,index)
    require(int.from_bytes(slot[:2],"little")==independent(slot,index) and
            saves.valid(slot,index),"Invalid media checksum")
    return slot


def delta(first,second):
    """Report cold actor differences by index/field, tolerating no other changes."""
    require(len(first)==len(second)==2730,"Slot lengths")
    changes = []
    for i,(a,b) in enumerate(zip(first[2:],second[2:]),2):
        if a!=b:
            require(0x7A5<=i<0xAA5,f"Persistent change outside snapshot at +{i:X}")
            row,field = divmod(i-0x7A5,24)
            require(row and field not in (0,19),f"Changed actor identity {row}:{field}")
            changes.append([row,field,a,b])
    return changes


def sample(work,place):
    area,x,y,ids,flags = PLACES[place]
    require(len(work)==3584 and work[0x319]==len(ids) and list(work[:128*len(ids):128])==ids
            and (work[0x485],work[0x4AA])==flags,"Party or event state")
    return dict(party=ids,flags=flags,formation=work[0x322],progress=work[0x532],
                holdings=sha(work[0xA49:0xA69]),money=int.from_bytes(work[0x31A:0x31C],"little"),
                bag=sha(work[0x32A:0x36A]),equipment=[sha(work[i+71:i+79]) for i in range(0,len(ids)*128,128)])


def check_work(mapping,work,slot,place):
    # Repeated FA49..5B destinations take their values from the last store.
    expanded = {}
    canonical = bytearray(slot)
    canonical[0x6DB:0x6EE] = slot[0x6EE:0x701]
    for p,(address,stride) in mapping.items():
        value = slot[p]
        expanded[address]=value if stride==1 else value&15
        if stride==2:
            expanded[address+1]=value>>4
    for addr,value in expanded.items():
        require(work[addr-0xF000]==value,f"Restored {addr:04X}")
    require(saves.packed(work,slot[-5:])==canonical[2:],"Member, reserve or shared field restore")
    return sample(work,place)


def write(root,out,cart,side,case):
    if case=="room":
        seed = routes.room_state(root,out,cart,side)
        trace = routes.replay(root,out,cart,side,"persistence","write",seed=seed)
        rows,_ = routes.read(trace,"write",9880)
        raw,_ = saves.inspect(cart,"write",rows,saves.BLANK)
        for i in range(3):
            stored(raw,i)
        return raw
    marker = case=="residue"
    trace = routes.replay(root,out/"phase6",cart,side,"family_save",case,fixture=marker,timeout=240)
    rows,_ = routes.read(trace,case,TIMES[case]+790)
    place = "room" if marker else case
    area,x,y,ids,_ = PLACES[place]
    require(rows[0][1:]==("area",area,x,y,ids[0],len(ids),0),"Save location")
    _,_,_,state,tail,index = one(rows,"work",0xC5ECF6)
    work = state.to_bytes(3584,"big")
    packed = one(rows,"packed",0xC5EE57)
    raw = one(rows,"sram",1)[3].to_bytes(8192,"big")
    slot = stored(raw,index)
    require(index==0 and raw[:2]==b"\xff\x00" and raw[2732:]==saves.BLANK[2732:]
            and tail==0xFFFFFFFFFF and packed[4]==0xAA5 and
            packed[3].to_bytes(2730,"big")[2:]==slot[2:]==saves.packed(work,RESIDUE if marker else b"\xff"*5),
            "Slot, cursor, tail source or unexpected write")
    sample(work,place)
    return raw


def variant(raw):
    # Preserve a contradictory first copy, modify the effective second one.
    # Exercise high cursor bits, ignored header and the first bag quantity.
    slot = bytearray(stored(raw,2))
    slot[0x6EE] ^= 4
    slot[0x122] += 1
    slot[:2] = independent(slot,2).to_bytes(2,"little")
    return bytes([81,254])+raw[2:-2730]+slot


def restore(root,out,cart,side,case,raw,place):
    late = case=="late"
    trace = routes.replay(root,out/"phase6",cart,side,"exchange",case,sram=raw,fixture=late)
    rows,pics = routes.read(trace,case,1320,hires=True)
    index = max(1,(raw[1]+1)&3)-1
    slot = stored(raw,index)
    expected = bytearray(raw)
    expected[1]=index
    if late:
        require(index==2,"Fault target")
        expected[-1] ^= 1
        slot = bytes(expected[-2730:])
        require(not saves.valid(slot,index),"Ineffective late fault")
    require(one(rows,"sram",1)[3].to_bytes(8192,"big")==expected,"Unexpected SRAM write on load")
    entry,branch,after,gear = [one(rows,"status",pc) for pc in (0xC5EE1A,0xC5EE1D,0xC5EE1F,0xC5579F)]
    require(entry[5:7]==(index,index+1) and branch[3]&255==int(late) and
            entry[4]==branch[4]==after[4] and branch[4]&2 and branch[-1]==independent(slot,index)
            and gear[0]==(961 if case=="fromforest" else 1141),"Load status, cursor, sum, returned P or equipment timing")
    work,buffer = one(rows,"unpack",0xC5EE50)[3:]
    require(buffer.to_bytes(2730,"big")[2:]==slot[2:],"Load buffer")
    summary = check_work(layout(cart),work.to_bytes(3584,"big"),slot,place)
    area,x,y,ids,_ = PLACES[place]
    require(set(pics)=={f"at{f}" for f in MOMENTS},"Missing resumed display")
    states = {}
    for f in MOMENTS:
        r = one(rows,"field",f)
        menu = f==1260
        require(r[3:9]==(area,x+8*int(f>720),y,0xC5F3C5 if menu else 0xFF00B1,0,
                         int(menu and len(ids)>1)),"Field position, party or NMI after restore")
        states[f] = r[9].to_bytes(3584,"big")
        require(sample(states[f],place)==summary and len(pics[f"at{f}"])==(4 if menu else 1)*256*239*3,
                "Changed persistent attributes on return")
    return dict(input=sha(raw),summary=summary,trace=sha(trace.encode()),
                screens={k:sha(v) for k,v in pics.items()}),pics,states


def check(root,out,image):
    report = out/"phase6/exchange.json"
    report.unlink(missing_ok=True)
    carts = dict(original=image,rebuilt=(out/"rs3.sfc").read_bytes())
    require(carts["rebuilt"]==image,"Stale rebuild")
    data,changes = {},{}
    for case in TIMES:
        raws = {}
        results = data[case] = {}
        for side,other in (("original","rebuilt"),("rebuilt","original")):
            raw = raws[side] = write(root,out,carts[side],side,case)
            place = "room" if case=="residue" else case
            results[side] = restore(root,out,carts[other],other,"from"+case,raw,place)[0]
        require(results["original"]["summary"]==results["rebuilt"]["summary"],"Unexpected play changes")
        changes[case]=[delta(stored(raws["original"],i),stored(raws["rebuilt"],i))
                       for i in (range(3) if case=="room" else [0])]
        if case=="room":
            for probe in ("late","variants"):
                data[probe]={}
                for side,cart in carts.items():
                    seed = raws["original"]
                    seed = variant(seed) if probe=="variants" else seed
                    v = restore(root,out,cart,side,probe,seed,"room")[0]
                    changed = {k for k,val in v["summary"].items() if val!=results["original"]["summary"][k]}
                    require(changed==({"bag","holdings"} if probe=="variants" else set()),"Slot fixture effect")
                    data[probe][side] = v
    report.write_text(json.dumps(dict(routes=data,actors=changes),indent=2,sort_keys=True)+"\n")
    print("PASS bidirectional save exchange, 1/2/6 members, late checksum fault and competing copies")


if __name__=="__main__":
    check(census.ROOT,census.ROOT/"build",fixture())
