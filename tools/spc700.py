"""SPC700 decoder with WLA-DX operand order and explicit direct/absolute forms."""
from dataclasses import dataclass
import re

from .cartridge import require


def matrix():
    # r = relative, d = direct, i = immediate, w = little-endian absolute,
    # m = 13-bit memory bit, s = second direct-page operand (encoded first).
    ops = {}
    for i,name in enumerate(("or","and","eor","cmp","adc","sbc")):
        p = i*32
        for j,mode in enumerate(("a,d","a,!w","a,(x)","a,[d+x]","a,#i","d,s")):
            ops[p+4+j] = f"{name} {mode}"
        for j,mode in enumerate(("a,d+x","a,!w+x","a,!w+y","a,[d]+y","d,#i","(x),(y)")):
            ops[p+20+j] = f"{name} {mode}"
    for bit,branch in enumerate("bpl bmi bvc bvs bcc bcs bne beq".split()):
        p = bit*32
        ops[p+16] = branch+" r"
        for j in (0,1):
            q = p+16*j
            ops[q+1] = f"tcall {bit*2+j}"
            ops[q+2] = ("clr1" if j else "set1")+f" d.{bit}"
            ops[q+3] = ("bbc" if j else "bbs")+f" d.{bit},r"
    for i,name in enumerate(("asl","rol","lsr","ror","dec","inc")):
        for pos,mode in ((11,"d"),(12,"!w"),(27,"d+x"),(28,"a")):
            ops[i*32+pos] = f"{name} {mode}"
    for i,name in enumerate(("or1 c,m","or1 c,/m","and1 c,m","and1 c,/m","eor1 c,m",
                             "mov1 c,m","mov1 m,c","not1 m")):
        ops[i*32+10] = name
    for i,name in enumerate(("nop","clrp","setp","clrc","setc","ei","di","clrv")):
        ops[i*32] = name
    for i,trio in enumerate((
        ("push psw","tset1 !w","brk"),("dec x","cmp x,!w","jmp [!w+x]"),
        ("push a","cbne d,r","bra r"),("inc x","cmp x,d","call !w"),
        ("push x","tclr1 !w","pcall i"),("mov x,a","cmp y,!w","jmp !w"),
        ("push y","dbnz d,r","ret"),("mov a,x","cmp y,d","reti"),
        ("mov y,#i","pop psw","mov d,#i"),("mov x,sp","div ya,x","xcn a"),
        ("cmp y,#i","pop a","mov (x)+,a"),("mov sp,x","das a","mov a,(x)+"),
        ("mov x,#i","pop x","mul ya"),("mov a,y","cbne d+x,r","daa a"),
        ("notc","pop y","sleep"),("mov y,a","dbnz y,r","stop"))):
        for j,name in enumerate(trio):
            ops[i*16+13+j] = name
    for i,name in enumerate(("decw d","incw d","cmpw ya,d","addw ya,d","subw ya,d","movw ya,d",
                             "movw d,ya","mov d,s")):
        ops[i*32+26] = name
    for p,row in (
        (0xC4,("mov d,a","mov !w,a","mov (x),a","mov [d+x],a","cmp x,#i","mov !w,x")),
        (0xCB,("mov d,y","mov !w,y")),
        (0xD4,("mov d+x,a","mov !w+x,a","mov !w+y,a","mov [d]+y,a","mov d,x","mov d+y,x")),
        (0xDB,("mov d+x,y","dec y")),
        (0xE4,("mov a,d","mov a,!w","mov a,(x)","mov a,[d+x]","mov a,#i","mov x,!w")),
        (0xEB,("mov y,d","mov y,!w")),
        (0xF4,("mov a,d+x","mov a,!w+x","mov a,!w+y","mov a,[d]+y","mov x,d","mov x,d+y")),
        (0xFB,("mov y,d+x","inc y"))):
        for j,name in enumerate(row):
            ops[p+j] = name
    require(len(ops)==256,"Incomplete SPC table")
    return tuple(ops[i] for i in range(256))


OPS = matrix()
PARAM = re.compile(r"(?<![a-z])[dimrsw](?![a-z])")
TERMINAL = (0x0F,0x1F,0x2F,0x5F,0x6F,0x7F,0xFF)


@dataclass(frozen=True)
class Command:
    pc: int
    op: int
    end: int
    template: str
    values: dict

    def target(self):
        if self.op in (0x3F,0x5F):
            return self.values["w"]
        if self.op==0x4F:
            return 0xFF00+self.values["i"]
        return self.values.get("r")

    def render(self,labels,variables=None):
        variables = variables or {}
        def arg(match):
            key = match[0]
            v = self.values[key]
            if key=="r" or key=="w" and self.op in (0x3F,0x5F):
                return labels[v]
            if key=="m":
                return f"${v&8191:04X}.{v>>13}"
            if key in "dsw" and v in variables:
                return variables[v]
            return f"${v:04X}" if key=="w" else f"${v:02X}"
        return PARAM.sub(arg,self.template)


def decode(data,pc):
    require(0<=pc<len(data),"SPC address outside program")
    op = data[pc]
    template = OPS[op]
    keys = PARAM.findall(template)
    if keys in (["d","i"],["d","s"]):
        keys.reverse()
    p,values = pc+1,{}
    for key in keys:
        n = 2 if key in "wm" else 1
        require(p+n<=len(data),"Truncated SPC operand")
        v = int.from_bytes(data[p:p+n],"little")
        p += n
        if key=="r":
            v = (p+((v+128)%256)-128)&65535
        values[key] = v
    return Command(pc,op,p,template,values)
