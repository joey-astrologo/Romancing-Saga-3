"""Opt-in Point 4 to summit chapter. No changes to the earlier links."""
from . import allrooms, dialogue, eclipse, fourth, interlude, second, vitality
from .atlas import pointer
from .episode import END, FLAGS, VICTORY, assign, say, show, talk, wait
from .staging import cue, flash
from research import require

ROOM = allrooms.SUMMIT
STATE, PENDING, DONE = 0xf4f3,16,32
MEMORIES = ((FLAGS,VICTORY),(second.FAMILY,second.DONE),(interlude.RECORD,interlude.CLEARED),
            (fourth.STATE,fourth.DONE))


class Script(fourth.Script):
    summit = True

    def link_variants(self,lib):
        super().link_variants(lib)
        with dialogue.measured(self.windows):
            eclipse.compile_reactions(self,lib)


def script(story):
    v = story.vm
    v.blocks["endTrial"] = v.menu(("Keep going","ascend"),("Return to entrance","lobby"))
    v.blocks["resume4"] = b"\x10\x09"
    v.add("ascend",b"\x10\x04")
    # On return from the scene only the prize is live. A full bag and
    # vault keep the claim on the boss's cell without a second battle.
    checks = b"".join(v.test(bit,"clouded",0,addr) for addr,bit in MEMORIES)
    v.add("summit",v.test(DONE,"end",address=STATE)+v.test(PENDING,"master",address=STATE)+
          checks+v.jump("challenge"))
    v.add("clouded",say(23254)+b"\x10\x00")
    v.versions("challenge",lambda lead:talk(0,23266,lead=lead)+wait(30)+talk(1,23322)+v.jump("yama"))
    v.add("yama",story.boss(181,"wishes"))
    v.add("wishes",wait(30)+talk(1,25291)+talk(1,25297,25300,25308)+cue(169)+
          flash(2)+wait(30)+talk(0,25318)+wait(30)+cue(169)+wait(15)+talk(0,25329)+
          assign(PENDING,STATE)+v.jump("eclipse"))
    eclipse.memory(v)
    v.add("master",v.test(DONE,"end",address=STATE)+b"\x40\x00\xf9\x42\x00"+
          v.jump("gotMaster")+v.jump("storeMaster")+v.jump("storeMaster"))
    end = assign(DONE,STATE,PENDING)+show(1,False)+END
    v.add("gotMaster",dialogue.speech("You got the Master Ring!",(23385,))+end)
    v.add("storeMaster",b"\x4e\xf1"+v.jump("holdMaster")+
          dialogue.speech("Master Ring sent to storage.")+end)
    v.add("holdMaster",dialogue.speech("Bag and storage full. Make room and step onto Yama's spot to claim the Master Ring.")+END)


class Chapter(fourth.Polished):
    script = Script
    # More room payloads span multiple free regions after the finale text.
    extra_copy_bytes = 1536
    reserve = 0

    def memory(self):
        super().memory()
        script(self)
        v = self.vm
        self.actor(ROOM,(32,33),74,3328+v.ref("summit"),65)
        for _,_,pic in eclipse.CAST.values():
            self.actors[ROOM].extend(bytes((30,1,1,64,pic,0,0,0,2)))
        room = self.rooms[ROOM]
        require([item[:2] for item in room.exits]==[(32,27),(32,61)],"Summit exits")
        room.exits = (room.exits[0],(32,33,917,32,35),room.exits[1])
        self.actions[ROOM,(32,33)] = bytes((13,v.ref("summit")))

    def prepare(self,cart,rooms):
        super().prepare(cart,rooms)
        jump = interlude.jump
        cart.records[916] += jump(917,32,60)
        cart.records[896] += jump(917,32,60)
        rec = cart.records[917]
        require(rec[-15:-10]==jump(896,32,26) and rec[-5:]==jump(916,62,17),"Summit transfers")
        cart.records[917] = rec[:-10]+jump(41,44,39)+rec[-5:]

    def options(self,cart):
        pages = [row[1:] for row in self.tables["monster_act_ai_data"] if row[0]==163]
        require(len(pages)==1 and len(pages[0])==8,"Missing Yama actions")
        return dict(**super().options(cart),Summit=1,MasterCode=3328+self.vm.ref("storeMaster"),
                    HomeCode=3328+self.vm.ref("homecoming"),
                    EclipseCode=3328+self.vm.ref("eclipse"),YamaActions=cart.put(bytes(pages[0]),"summit AI"))

    def install(self,cart):
        return dict(**super().install(cart),Summit=1,EclipseCode=3328+self.vm.ref("eclipse"),
                    **eclipse.records(cart))

    def link(self,cart):
        super().link(cart)
        cart.summit_actions = self.symbols['SummitActions']
        addr,old,new = vitality.GUARD
        cart.hook(addr-0xc00000,old,new,"HP carry guard")
        cart.hook(0x3ed1ae,bytes.fromhex("bfcb5efe"),b"\x22"+pointer(self.symbols["SummitActions"]),
                  "local Yama actions")
