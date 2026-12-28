"""A second, controller-driven proof from the event reader through the compositor."""
from dataclasses import replace
import json

from .. import dialogue, edit, routes, survey
from ..cartridge import require

CHANGE = edit.Edit("event",0x401,0x3B08DB,"？","！")
BOX = {"prompt":"4be793aeaf04334a1f949ef35a3abe392ff3ce86c842ff5d29048d35773d5069",
       "options":"6d8335ab8abc5c1f20cf3788c380285527a32b3db35baaa8000eefd6ae537d71"}


def check(root,out,folder,image):
    cart,receipt = edit.reversible(image,CHANGE)
    src = root/"tests/mesen"
    script = folder/"event.lua"
    script.write_bytes((src/"routes.lua").read_bytes()+b"\n"+(src/"dialogue.lua").read_bytes())
    case = "prepare"
    stock = routes.replay(root,out,image,"original","dialogue",case)
    variant = survey._capture(cart,script,folder/"event401",scenario=case,timeout=180)
    record = json.loads((out/"archive.json").read_text())["events"][0x401]
    ops = dialogue.script(record,image)
    refs = json.loads((root/"analysis/dialogue.json").read_text())[case]
    dialogue.validate(case,stock,image,{0x401:ops},refs)
    rows,pics = routes.read(stock,case,dialogue.CASES[case])
    altered,shots = routes.read(variant,case,dialogue.CASES[case])
    pc = 0xFB08DB
    require(ops[pc].code==0xEB and cart[CHANGE.offset]==0xEA,"Unexpected event code")
    ops[pc]=replace(ops[pc],code=0xEA)
    dialogue.room_path(case,altered)
    dialogue.render(altered,ops,b"")
    require(len(rows)==len(altered) and shots.keys()==pics.keys(),"Changed room route")
    delta = [(a[1:],b[1:]) for a,b in zip(rows,altered) if a[1:]!=b[1:]]
    require(len(delta)==2 and delta[0][0][:3]==("draw",pc+1,235) and
            delta[0][1]==("draw",pc+1,234,*delta[0][0][3:]) and
            delta[1]==(("font",155,4912),("font",154,4896)),"Unexpected dialogue changes")
    counts = {}
    for key,y in (("prompt",105),("options",89)):
        require(dialogue.fingerprint(shots[key],key)[0]==BOX[key],"Edited text box")
        x0 = 132
        a,b = [routes.crop(v[key],x0,y,7,6) for v in (pics,shots)]
        counts[key]=sum(a[i:i+3]!=b[i:i+3] for i in range(0,len(a),3))
    require(counts==dict(prompt=25,options=25) and shots["outcome"]==pics["outcome"],
            "Punctuation or result mismatch")
    return dict(**receipt,events=len(rows),pixels=counts)
