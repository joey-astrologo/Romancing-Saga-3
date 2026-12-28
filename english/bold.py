"""Compile the translation project's 16-pixel proportional dialogue cells."""
from struct import pack

from tools.cartridge import require

THIN = "\u2009"  # 977's two-pixel advance
SPECIAL = {"name":255,"alternate":254,"member":253,"quantity":253}
ITEMS = {"item":128,"item_lower":129,"item_capitalized":130}


class Font:
    def __init__(self, rows):
        self.alphabet = "".join(c for c,_,_ in rows)
        require(len(set(self.alphabet))==len(rows)==len(self.alphabet)<=86 and
                self.alphabet.startswith(" ") and THIN not in self.alphabet, "Bold alphabet")
        self.width = {THIN:2}
        self.ink = {}
        masks = bytearray()
        for c,top,grid in rows:
            require(grid and 0<=top and top+len(grid)<=16 and 0<len(grid[0])<=14 and
                    all(len(row)==len(grid[0]) and set(row)<={".","#"} for row in grid),
                    f"Bad glyph {c!r}")
            ink = {(x+1,y) for y,row in enumerate(grid,top) for x,bit in enumerate(row) if bit=="#"}
            require(bool(ink)==(c!=" "), "Unexpected blank")
            self.ink[c]=ink
            self.width[c]=max((x for x,y in ink),default=3)+1
            outline = ink | {(x+dx,y+dy) for x,y in ink for dx,dy in ((0,1),(0,-1),(1,0),(-1,0))}
            for line in range(16):
                for layer in (outline,ink):
                    masks.extend(pack("<H",sum(0x8000>>x for x,y in layer if y==line)))
        self.masks = bytes(masks)
        self.widths = bytes(self.width[c] for c in self.alphabet)
        self.code = {c:128+i for i,c in enumerate(self.alphabet)}
        self.code[THIN] = 214
        self.letter = {v:k for k,v in self.code.items()}

    def encode(self, text):
        require(all(c in self.code for c in text),"Unsupported Bold character")
        return bytes(self.code[c] for c in text)

    def read(self, codes):
        require(all(c in self.letter for c in codes),"Unknown Bold code")
        return "".join(self.letter[c] for c in codes)

    def size(self,text):
        self.encode(text)
        return 1+sum(self.width[c] for c in text)

    def cells(self,text,n):
        require(1<=n<=14 and (n-1)*16 < self.size(text) <= 16*n and text, "Line does not fit")
        positions=[]
        x=0
        for c in text:
            stop=x+self.width[c]
            positions.append((x,stop,self.code[c]))
            x=stop
        result=[]
        for start in range(0,16*n,16):
            visible=[(x,k) for x,end,k in positions if x<start+16 and end>=start]
            require(visible and 0<=start-visible[0][0]<16,"Invalid seam")
            result.append(bytes([80+start-visible[0][0],*(c for _,c in visible)]))
        return result

    def live(self,text,binding,n):
        token="{"+binding+"}"
        require(1<=n<=16 and text.count(token)==1,"Missing or duplicate substitution")
        before,after=text.split(token)
        if binding in ITEMS:
            slot=bytes((253,ITEMS[binding]))
        else:
            require(binding in SPECIAL,"Unknown substitution")
            slot=bytes([SPECIAL[binding]])
        row=b"\xff"+self.encode(before)+slot+self.encode(after)
        return [bytes([80+i])+row for i in range(n)]


def collapse(font,cells):
    """Recover continuous editable lines only where forward encoding is exact."""
    pos=0
    while pos<len(cells):
        first=cells[pos]
        if first[0]==80 and len(first)>1:
            text=font.read(first[1:])
            end=pos+1
            while end<len(cells) and end-pos<14:
                nxt=cells[end]
                if len(nxt)<2 or nxt[1]!=font.code[text[-1]]:
                    break
                seam=(end-pos)*16-(font.size(text)-1-font.width[text[-1]])
                if nxt[0]!=80+seam:
                    break
                text+=font.read(nxt[2:])
                end+=1
            if (end-pos-1)*16 < font.size(text) <= (end-pos)*16 and font.cells(text,end-pos)==cells[pos:end]:
                yield pos,["line",end-pos,text]
                pos=end
                continue
        yield pos,["cell",first[0]-80,font.read(first[1:])]
        pos+=1
