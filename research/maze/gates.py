"""Room-local choices through the existing field VM, independent of story flags."""
from dataclasses import dataclass
import json
from struct import pack

from english.bold import Font
from english.catalog import CATALOG
from research import require
from .ground import IDS, HUB

FIRST_EVENT = 0xc00


@dataclass(frozen=True)
class Gate:
    room: str
    cell: tuple
    text: str


START = Gate(HUB,(32,23),"Enter Floor 1")


def choice(font,text,slot):
    """27 maps B to the final reply. 2F selects a local transfer or 2E return."""
    def line(s):
        return font.cells(s,(font.size(s)+15)//16)
    require(0<=slot<32,"Unsupported exit")
    data = bytearray([0x28,0x25])
    marks = []
    for i,value in enumerate((text,"Cancel")):
        if i:
            data.append(0x24)
        data.append(0x26)
        for cell in line(value):
            marks.append(len(data))
            data.extend(cell)
    data.extend([0x27,0x2a,0x2f,0x10,slot,0x2e,0x2e])
    return bytes(data),marks


def scripts(rooms,records,gates):
    """Keep selector, descriptor offset and expected destination together."""
    font = Font(json.loads((CATALOG/'bold.json').read_text()))
    require(0<len(gates)<=256 and len({(g.room,g.cell) for g in gates})==len(gates),
            "Duplicate or excess events")
    entries = []
    for i,g in enumerate(gates):
        room = rooms[g.room]
        n = room.number
        slot, = (j for j,row in enumerate(room.exits) if g.cell==row[:2])
        record = bytearray(records[n])
        tail = len(record)-5*len(room.exits)
        action = tail-1-2*(len(room.exits)-slot)
        require(record[action:action+2]==bytes([16,slot]) and record[tail-1]==255,"Moved field action")
        record[action:action+2] = (FIRST_EVENT+i).to_bytes(2,'big')
        records[n] = bytes(record)
        offset = tail+5*slot
        entries.append((n,offset,record[offset:offset+5],choice(font,g.text,slot)))
    return entries


def table(entries,index,records,origin):
    """16 bytes per row. Bound map, record address, flags/map/XY and script."""
    rows = bytearray()
    text = bytearray(b'\x2e')
    marks = []
    for number,offset,target,(code,positions) in entries:
        start = origin+16*len(entries)+len(text)
        pointer = index+2*(len(IDS)+1)+sum(len(v) for k,v in records.items() if k<number)+offset
        rows.extend(pack('<HH',number,pointer&65535)+target+b'\0'+pack('<HHH',start&65535,
                     (start&65535)+len(code),0))
        marks.extend(start+i for i in positions)
        text.extend(code)
    return bytes(rows+text),marks
