"""Private third relay candidate. Keep the comparison images reproducible."""
from research import require
from . import childhood, compact_enemies, encounters, interlude, revision, second
from .atlas import pointer
from .ground import ROOMS

QUAD = revision.QUARTET
POSITIONS = {
    **second.POSITIONS,
    **dict.fromkeys((188,193,194,195,196,245),QUAD),
    189: ((4,5),(0,1),(0,9)), 190: ((6,8),(6,2),(0,5)),
    191: ((4,9),(1,2)),192: ((2,9),(1,1),(5,1)),
    197: ((6,4),(1,1),(1,7)),198: ((6,8),(6,2),(1,4)),
    220: ((5,3),(0,2),(0,8)),221: ((4,5),(0,4)),222: ((4,5),(0,4)),
    223: ((5,3),(0,3)),246: second.TRIO,247: ((6,8),(0,1),(0,8)),
    248: ((5,5),(0,1),(0,9)),
}


class Script(second.Script):
    third = True


class Chapter(second.Chapter):
    script = Script

    @staticmethod
    def placement(stock,n,ids):
        return revision.bounds(stock,n,ids,POSITIONS)

    def memory(self):
        super().memory()
        for key in ROOMS[11:16]:
            for a in self.g[key].nav["actors"]:
                if a["event"] in encounters.THIRD:
                    self.actor(key,a["xy"],a["picture"],a["event"],a["facing"]|4,
                               86+a["picture"],64|(16 if a["speed"] else 0))

        childhood.script(self)

    compact_ids = (27,25,20)

    def options(self,cart):
        return dict(**super().options(cart),ChapterThree=1,ChildCode=3328+self.vm.ref('child'),
                    Trio=cart.put(compact_enemies.trio(self.compact_ids),"compact trio"),**{k+"Code":3328+self.vm.ref(k) for k in interlude.OWNERS})

    def link(self,cart):
        super().link(cart)
        cart.small = self.symbols["Dimensions248"]
        for site in (0x1104d,0x3ed114,0x3ed124,0x3ed20d):
            cart.hook(site,bytes.fromhex('bf00e4e6'),b'\x22'+pointer(self.symbols['Dimensions248']),'local dimensions')
        cart.hook(0x7511,bytes.fromhex('a9e18595'),b'\x22'+pointer(self.symbols['Rail']),'near rail')

    def install(self,cart):
        base = super().install(cart)
        base.update(ChapterThree=1,**interlude.records(cart,self.vm))
        return base

    def relays(self):
        super().relays()
        interlude.script(self.vm)

    def prepare(self,cart,rooms):
        super().prepare(cart,rooms)
        cart.records[906] += interlude.jump(594,16,22)+interlude.jump(907,11,87)
        cart.records[896] += interlude.jump(907,11,87)+interlude.jump(911,62,21)
        rec = cart.records[911]
        require(rec[-15:-12]==bytes((1,144,3)),"Point 3 return link")
        cart.records[911] = rec[:-15]+interlude.jump(896,32,26)+interlude.jump(920,21,16)+rec[-5:]+interlude.jump(911,62,21)
        cart.records[920] = cart.records[920][:-5]+interlude.jump(921,32,59)
