"""Prove the CD graphic readers against the 4D substitutions, including page tails."""
from tools.resources import background, colors
from tools.resources.graphics_checks import BLANK
from . import OUT, inputs, require, save, sha
from .native import START, STOP, cart, code
from .timing import capture


def main():
    stock,image,_ = inputs()
    require(stock[0x39a800:0x39afb8]==image[0x39a800:0x39afb8] and
            stock[0xd0000:0xe0000]==image[0xd0000:0xe0000],"Changed primary graphics")
    pages = {u.slot:u for u in background.graphics(stock) if u.family=="FieldPages"}
    native = {i:colors.pack_tiles(dict(tiles=u.fields["tiles"]),128,4) for i,u in pages.items()}
    ids = [i for i,u in pages.items() if u.start<0xd5800 and u.end>0xd0000]
    body = START
    cases = []
    for i in ids:
        u = pages[i]
        require(int.from_bytes(image[0x39ad00+i*3:0x39ad03+i*3],"little")==0xc00000+u.start and
                u.pack(u.fields)==image[u.start:u.end],"Stale CD page pointer or bytes")
        # Use the original three-byte directory and C1 decode routine.
        body += "rep #$30\nlda.w #0\ntcd\n"+BLANK+f"""
ldx.w #${3*i:04x}
rep #$20
lda.l $f9ad00,x
sta.w $1047
sep #$20
lda.l $f9ad02,x
sta.w $1049
jsr.w $0b1d
jsr.w $7f00
"""
        cases.append(native[i])
    groups = []
    for i in range(256):
        group = image[0x39a800+5*i:0x39a805+5*i]
        if set(group).intersection(ids):
            groups.append(i)
            body += "rep #$30\nlda.w #0\ntcd\n"+BLANK+f"lda.b #${i:02x}\njsl.l $ff0660\njsr.w $7f01\n"
            cases.append(b"".join(native[k] for k in group))
    parts = {0x14000:code(0x4000,body+STOP),0x17f00:b"\x60\x60"}
    probe = """
local hits={}
hook(0xcd0000,function(a) hits[a]=true end,0xcd5a98,emu.callbackType.read)
hook(0xc17f00,function() record("tiles",hex(0x8200,4096)) end)
hook(0xc17f01,function()
    local t={}
    for i=0,20479 do t[i+1]=string.format("%02x",emu.read(i,emu.memType.snesVideoRam)) end
    record("tiles",table.concat(t))
end)
run(650,function() end,nil,function()
    local n=0
    for _ in pairs(hits) do n=n+1 end
    record("finish",w(0x1ff0),n)
end)
"""
    results = {}
    for index in (-1,2,3):
        trace = capture("planes"+str(index),cart(parts,entry=0xc14000,index=index),probe)
        outputs = [bytes.fromhex(r.split()[2]) for r in trace.splitlines() if r.startswith("tiles ")]
        finish, = [r.split()[2:] for r in trace.splitlines() if r.startswith("finish ")]
        require(not ("auditHit" in trace or "auditChannel" in trace), "Active candidate")
        require(outputs==cases and finish[0]=="5AC1",f"Plane mismatch {len(outputs)}/{len(cases)}")
        require(int(finish[1],16)==sum(pages[i].end-pages[i].start for i in ids),"Missed CD source")
        results[index] = [sha(b"".join(outputs)),int(finish[1],16)]
    save(OUT/"planes.json",dict(results=results,ids=ids,groups=groups))
    print("PASS",len(ids),"pages,",len(groups),"field sets",results[-1])


if __name__=="__main__":
    main()
