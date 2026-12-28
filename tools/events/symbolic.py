"""Lossless script view and cross-reference index over the contextual VM archive."""
from collections import Counter, defaultdict
from copy import deepcopy
import json
from pathlib import Path

from tools.cartridge import bus, ledger, require, sha
from tools.events import windows as w, event_rebuild as events
from tools.resources.text import JP, encode_text
from tools.vm import directory

# In the serialized view action 17 has a named subcommand, never a second script opcode.
FIELDS = {
    0x0F:"argument",0x10:"exit",0x11:"location",0x12:"edge",0x13:"area",0x15:"scenario",
    0x16:"region",0x19:"encounter",0x1A:"sequence",0x1B:"shop",0x1C:"argument",0x1D:"sound",0x1E:"cue",
    0x2B:"frames",0x32:"event",0x33:"flag range",0x34:"flag test",0x35:"flag operation",0x36:"flag value",
    0x37:"flag",0x38:"flag",0x39:"party_slot",0x3A:"scratch_item",0x3B:"place",0x3C:"x y window",
    0x3D:"wram",0x3E:"wram",0x40:"scratch value",0x41:"scratch word",0x42:"scratch_item",
    0x45:"pointer_scratch equals",0x4A:"name",0x4B:"actor",0x4E:"skip",
    0x4F00:"pointer_offset",0x4F02:"pointer_offset",0x4F03:"pointer_offset value",0x4F08:"command",
    0x4F09:"command argument",0x4F0A:"command argument_a argument_b",0x4F0E:"item",0x4F0F:"item",
    0x4F12:"scratch_enemy",0x4F16:"count",0x4F18:"pointer_offset",0x4F1E:"flag_byte amount",
    0x4F1F:"flag_byte value",0x4F20:"flag_byte scratch",0x4F21:"flag_byte below",
    0x4F22:"left right result",0x4F23:"left right result",0x4F28:"left right result",0x4F2A:"wram",
    0x4F2B:"flag scratch",0x4F2C:"scratch flag",0x4F2E:"pointer_scratch amount",
    0x4F2F:"scratch_name",0x4F30:"offset style",0x4F31:"a_low a_high b_low b_high c_low c_high",
    0x4F34:"member",0x4F35:"fixed_color",0x4F3B:"pointer_scratch scratch",0x4F3F:"scratch",
    0x4F41:"layers",0x4F44:"item",0x4F45:"scratch pointer_scratch",0x4F4D:"color",
    0x4F51:"member",0x4F55:"scratch",0x4F56:"left right",0x4F57:"item",
    w.CALL:"event",w.DEST:"event"
}
LINKS = {"name":"Names","item":"ItemNames","member":"MemberTemplates","place":"PlaceNames",
         "shop":"ShopStock","encounter":"Encounters","event":"Events"}
SLOTS = {"flag":("F46A",2),"flag_byte":("F46A",1)}
WRITES = {0x35,0x36,0x37,0x38,0x4F1E,0x4F1F,0x4F2C}
MARKERS = {w.CALL:"Call",w.DEST:"Destination",0x2E2E:"ReturnPair"}
CONTEXT = ("loop","alternate_edges","grant_jumps","row_limits","context")


def symbol(number):
    require(type(number) is int and 0<=number<3072,"Invalid event ID")
    return f"Event_{number:03X}"


def resolve(name):
    require(type(name) is str and name.startswith("Event_") and len(name)==9,"Invalid event label")
    number = int(name[6:],16)
    require(symbol(number)==name,"Noncanonical label")
    return number


def dictionary(image,spans):
    names = {s.start:s.name for s in spans if s.kind=="cpu"}
    def lookup(base,n):
        p = base+2*n
        return names[int.from_bytes(image[p:p+2],"little")]
    commands = dict(MARKERS)
    for code in (*range(15,32),*range(36,79),*range(0x4F00,0x4F5E)):
        if code<32:
            commands[code] = lookup(0xB06B,code)
        elif code<79:
            commands[code] = lookup(0x3AD6,code-32)
        else:
            commands[code] = lookup(0x3B36,code&255)
    return commands,[lookup(0xB0AB,i) for i in range(132)]


def operands(code,values):
    if code==48:
        return dict(queue=["UnusedPair" if v==0x2E2E else "NoAction" if v==w.QUEUE_NOP else symbol(v) for v in values])
    if code==72:
        require(1<len(values)<=256 and values[0]+len(values)-1<=256,"Scratch overflow")
        return dict(scratch=values[0],values=list(values[1:]))
    names = FIELDS.get(code,"").split()
    require(len(names)==len(values),f"Operand definition {code:04X}")
    fields = dict(zip(names,values))
    if "event" in fields:
        fields["event"] = symbol(fields["event"])
    if code==51:
        v = fields.pop("range")
        require(v>>4<=v&15,"Empty flag range")
        fields.update(minimum=v>>4,maximum=v&15)
    if code in (52,53):
        v = fields.pop("test" if code==52 else "operation")
        require(v&112==0,"Reserved flag mask bits")
        fields["bits"] = v&15
        fields["condition" if code==52 else "mode"] = (("clear","any")[not bool(v&128)] if code==52 else ("and","or")[v>>7])
    if code==60:
        v = fields["window"]
        fields.update(slot=v>>7,window=v&127)
    return fields


def arguments(code,fields):
    f = fields.copy()
    if code==48:
        values = [0x2E2E if k=="UnusedPair" else w.QUEUE_NOP if k=="NoAction" else resolve(k) for k in f["queue"]]
    elif code==72:
        values = [f["scratch"],*f["values"]]
    else:
        if "event" in f:
            f["event"] = resolve(f["event"])
        if code==51:
            f["range"] = f["minimum"]*16+f["maximum"]
        if code==52:
            f["test"] = 128*(f["condition"]=="clear")+f["bits"]
        if code==53:
            f["operation"] = 128*(f["mode"]=="or")+f["bits"]
        if code==60:
            f["window"] += f["slot"]*128
        values = [f[k] for k in FIELDS.get(code,"").split()]
    require(all(type(x) is int and 0<=x<=65535 for x in values) and operands(code,values)==fields,
            "Invalid symbolic operands")
    return values


def unpack(row,ops,tables):
    commands,actions = tables
    result = []
    for op in ops:
        if op.glyph:
            if not result or "text" not in result[-1]:
                result.append(dict(at=bus(op.pc),text=""))
            result[-1]["text"] += JP[op.code]
        else:
            c = op.code
            node = dict(at=bus(op.pc),op=commands[c])
            if c==23:
                node["action"] = actions[op.args[0]]
            else:
                node.update(operands(c,op.args))
            if op.options:
                node["rows"] = op.options
            if c in (*w.GATES,0x4F42,47,66,78):
                node["slots"] = [bus(p) for p in op.successors()]
            result.append(node)
    return dict(start=bus(row["start"]),length=row["length"],script=result,
                context={k:row[k] for k in CONTEXT if k in row})


def invert(table,used):
    # Only opcodes actually seen, with unambiguous names within their domain.
    keys = {table[i]:i for i in sorted(used)}
    require(len(keys)==len(used),"Ambiguous handler alias")
    return keys


def pack(view,start,reverse,formats):
    commands,actions = reverse
    data = bytearray()
    require(view.keys()=={"start","length","context","script"} and view["start"]==bus(start),"Moved script")
    for current in view["script"]:
        p = start+len(data)
        node = current.copy()
        require(node.pop("at")==bus(p),"Displaced VM entry")
        if "text" in node:
            require(len(node)==1 and node["text"],"Unexpected text metadata")
            data.extend(encode_text(node["text"]))
            continue
        name = node.pop("op")
        require(name in commands,"Unknown instruction")
        c = commands[name]
        count = node.pop("rows",0)
        require(type(count) is int and ((1<=count<=255) if c in (47,48) else count==0),"Choice count")
        slots = node.pop("slots",None)
        if c==23:
            require(node.keys()=={"action"} and node["action"] in actions,"Unknown field action")
            args = [actions[node["action"]]]
        else:
            args = arguments(c,node)
        op = w.Op(p,c,tuple(args),count,extra_format=formats.get(c),extra_gate=c==0x4F42)
        require((c!=48 or count==len(args)) and (c!=78 or args[0]>0),"Malformed control flow")
        require(slots==([bus(k) for k in op.successors()] if c in (*w.GATES,0x4F42,47,66,78) else None),
                "Changed VM targets")
        data.extend(op.encode())
    require(len(data)==view["length"],"Resized script")
    return bytes(data)


def map_links(resources):
    """Explicit action words only. An absent actor field inherits the current template."""
    for name,unit in resources.items():
        if name.startswith("ActorTasks/"):
            for command in unit["commands"]:
                for key in ("action","interaction"):
                    if key in command and command[key]&255<12:
                        value = command[key]
                        yield (value&255)*256+(value>>8),f"{name}/{command['offset']}/{key}"
        if not name.startswith("Maps/"):
            continue
        data = unit["map"]
        def visit(obj,path):
            if isinstance(obj,dict):
                if "command" in obj and "argument" in obj and obj["command"]<12:
                    yield obj["command"]*256+obj["argument"],path
                for key,value in obj.items():
                    # These are installed queue words. DispatchQueuedEvent swaps them again.
                    if key in ("interaction","trigger_word") and value&255<12:
                        yield (value&255)*256+(value>>8),path+"/"+key
                    elif isinstance(value,(dict,list)):
                        yield from visit(value,path+"/"+key)
            else:
                for i,value in enumerate(obj):
                    yield from visit(value,path+"/"+str(i))
        yield from visit(data,name)


def graph(scripts,resources):
    links = defaultdict(list)
    flags = defaultdict(list)
    aliases = defaultdict(list)
    counts = Counter()
    for target,path in map_links(resources):
        links[symbol(target)].append([path,"map"])
        counts["map"] += 1
    for name,row in resources.items():
        if name.startswith("JournalRules/"):
            address = 0xF46A+row["flag"]//2
            flags[f"7E:{address:04X}"].append(["low" if row["flag"]&1 else "high",name,None,"GatherJournalEntries"])
    for key,view in scripts.items():
        aliases[view["start"]].append(key)
        def edge(dest,kind,at):
            require(dest in scripts,"Missing event")
            links[dest].append([key,kind,at])
            counts[kind] += 1
        for node in view["script"]:
            pc = node["at"]
            if "text" in node:
                counts["glyphs"] += len(node["text"])
                continue
            op = node["op"]
            for k,kind in LINKS.items():
                if k not in node:
                    continue
                if k=="event":
                    edge(node[k],op,pc)
                else:
                    ref = f"{kind}/{node[k]:04X}"
                    require(kind in ("Names","MemberTemplates","ShopStock") or ref in resources,
                            f"Missing dependency {ref}")
                    require(kind!="MemberTemplates" or node[k]<48,"Member ID")
                    require(kind!="ShopStock" or node[k]<40,"Shop ID")
                    links[ref].append([key,op,pc])
                    counts[kind] += 1
            for selection in node.get("queue",()):
                if selection.startswith("Event_"):
                    edge(selection,"queue",pc)
            if op=="RandomEventTransfer":
                for i in range(1,node["count"]):
                    edge(symbol(resolve(key)+i),"relative",pc)
            for k,(base,stride) in SLOTS.items():
                if k not in node:
                    continue
                index = node[k]
                address = int(base,16)+index//stride
                part = "byte" if stride==1 else ("low" if index&1 else "high")
                flags[f"7E:{address:04X}"].append([part,key,pc,op])
        for source,target,dest in view["context"].get("grant_jumps",()):
            edge(symbol(dest),"grant",bus(source))
        for alt in view["context"].get("alternate_edges",()):
            if alt["kind"]=="destination":
                edge(symbol(alt["event"]),"alternate",bus(alt["source"]))
        if "loop" in view["context"]:
            loop = view["context"]["loop"]
            edge(symbol(loop["alternate"][1][1][0]),"forced_call",bus(loop["pc"]+1))
    return dict(incoming=links,flags=flags,shared_starts={k:v for k,v in aliases.items() if len(v)>1},counts=counts)


def checked_script(view,expected,start,reverse,formats):
    require(view==expected,"Unexpected script or context change")
    return pack(view,start,reverse,formats)


def verify_edit(image,view,row,reverse,formats):
    """Independently derive the Phase 3 punctuation variant from a text run."""
    from tools.edit import PUNCTUATION, event_block
    changed = deepcopy(view)
    p = PUNCTUATION.offset
    for node in changed["script"]:
        if "text" not in node:
            continue
        address = int(node["at"].replace(":",""),16)-0xC00000
        for i,c in enumerate(node["text"]):
            if address==p:
                require(c==PUNCTUATION.before,"Punctuation origin")
                node["text"] = node["text"][:i]+PUNCTUATION.after+node["text"][i+1:]
            address += len(encode_text(c))
    data = pack(changed,row["start"],reverse,formats)
    require(data==event_block(image,PUNCTUATION)[1],"Independent script edit differs")
    require(pack(view,row["start"],reverse,formats)==image[row["start"]:row["start"]+len(data)],"Rollback")


def check(image,output):
    rows = json.loads((output/"archive.json").read_text())["events"]
    ops,_,_ = directory(rows,image)
    spans = ledger(Path(__file__).resolve().parents[2]/"analysis/ownership.json")
    tables = dictionary(image,spans)
    commands = invert(tables[0],{op.code for _,op in ops.values() if not op.glyph})
    actions = invert(tables[1],{op.args[0] for _,op in ops.values() if op.code==23})
    reverse = commands,actions
    formats = events.supplemental(image)
    groups = defaultdict(list)
    for i,op in ops.values():
        groups[i].append(op)
    scripts = {symbol(i):unpack(row,groups[i],tables) for i,row in enumerate(rows)}
    index = graph(scripts,json.loads((output/"resources.json").read_text()))
    from tools.resources.bracket import treasury
    index.update(opcodes=commands,actions=actions,court=treasury(scripts))
    for entries in index["flags"].values():
        for item in entries:
            item.append("write" if commands.get(item[3]) in WRITES else "read")
    folder = output/"scripts"/sha(json.dumps([scripts,index],sort_keys=True).encode())
    folder.mkdir(parents=True,exist_ok=True)
    def store(name,records):
        p = folder/(name+".json")
        if not p.exists():
            p.write_text(json.dumps(records,indent=2,ensure_ascii=False,sort_keys=True)+"\n")
        loaded = json.loads(p.read_text())
        require(loaded==records,f"Changed script export {p}")
        return loaded
    store("references",index)
    for first in range(0,3072,1024):
        keys = [symbol(i) for i in range(first,first+1024)]
        data = store(f"{250+first//1024:02X}",{k:scripts[k] for k in keys})
        for key in keys:
            row = rows[resolve(key)]
            start = row["start"]
            result = checked_script(data[key],scripts[key],start,reverse,formats)
            require(result==image[start:start+row["length"]],f"Script mismatch {key}")
    verify_edit(image,scripts["Event_846"],rows[0x846],reverse,formats)
    print(f"PASS {len(scripts)} event scripts, {len(commands)} operations, {len(actions)} field subcommands in {folder}")
    print(f"{len(index['flags'])} flag bytes, {len(index['shared_starts'])} shared starts",dict(index["counts"]))
    return index


if __name__=="__main__":
    from tools.cartridge import fixture
    check(fixture(),Path("build"))
