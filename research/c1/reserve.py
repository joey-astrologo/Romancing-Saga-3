"""Closed research allowlist for a single, pinned source. No linker output."""
from . import HERE, WINDOWS, encoded, inputs, layout, read, require, seal, sha

POLICY = HERE/"allocation.json"
TRIAL = (0x4d1400,0x4d5400)


def rows(data):
    return [(int(x,16),int(y,16),kind) for x,y,kind in data]


def check(policy,requests):
    require(policy["mapper"]=="ExHiROM" and policy["profile"]=="8C1-research","Unknown layout")
    regions = rows(policy["regions"])
    a,b = TRIAL
    require(regions==[(*WINDOWS[0],"hold"),(*WINDOWS[1],"hold"),
                      (WINDOWS[2][0],a,"guard"),(a,b,"trial"),(b,WINDOWS[2][1],"guard")],
            "Approval boundary changed")
    protected = rows(policy["reserved"])
    used = {}
    for r in requests:
        name = r["name"]
        p,size,bank = int(r["at"],16),r["size"],int(r["bank"],16)
        require(name and name not in used and type(size)==int,"Duplicate name or bad size")
        layout.extent(p,size,r["alignment"])
        end = p+size
        require(a<=p<end<=b and bank==p>>16 and layout.physical(p)==p,
                "Outside the approved bank or size")
        require(r["access"] in ("jsl","local16","long24"), "Unsupported consumer")
        require(all(end<=x or p>=y for x,y,k in protected), "Protected or overlapping")
        pointer = layout.pointer(p,local=bank if r["access"]=="local16" else None)
        used[name] = [p,end,pointer.hex()]
        protected.append((p,end,name))
    return used


def plan():
    _,image,ledger = inputs()
    policy = read(POLICY)
    require(sha(image)==policy["source"] and sha(encoded(ledger))==policy["ledger"],"Review ownership")
    return check(policy,policy["demonstration"])


def probe():
    """Change every allowed byte and require an exact reversal including checksums."""
    _,image,_ = inputs()
    clone = bytearray(image)
    used = plan()
    a,b = TRIAL
    for p,q,_ in used.values():
        for x in range(p,q):
            clone[x] ^= 1+(x*91+x//17)%255
    require(all(x!=y for x,y in zip(image[a:b],clone[a:b])),"Incomplete capacity proof")
    result = seal(clone)
    layout.validate(result,inputs()[0])
    clone[a:b] = image[a:b]
    require(seal(clone)==image,"Trial touched a protected byte")
    return result
