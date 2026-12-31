"""Follow the native Pattern unlock from a real victory through delivery and sale."""
from functools import partial
from unittest.mock import patch

from PIL import Image

from enhanced.tests import accessories,availability as av,retro
from enhanced.tests.boards import save_keys
from research import require
from tools.review.cores import pixels
from . import trials
from .field import media,probe


def screen(data,t,path):
    image = Image.frombytes("RGB",data["frames"][str(t)][:2],pixels(data,t))
    image.point(lambda v:min(255,v*8)).save(path)


def workshop(raw,saves,home):
    event = av.command(10,141)
    # Stage one smith, all other projects finished. Do not supply the
    # eligibility bit, a Pattern, or an item to trade for one.
    initial = [[0xf4cd,"ff00"],[0xf4cb,"10"],[0xf4bf,"10"],[0xf4dd,"fffffffeff"]]
    keys = trials.buttons("1080:3010:65a",slot=1)
    locked = retro.play(1690,keys,[900,1050,1690],seed=saves["family-decline"],
                        raw=raw,edits={920:event+initial})["ram"]
    require(not locked[900][0xf4da]&32 and locked[1050][0xeff3]==255 and
            locked[1690][0xf4cd]==255,"Offered without victory")
    keys.update({t-890+3260:k for t,k in save_keys(1,2).items() if t>=890})
    seed = saves["tatyana-away"]
    marks = [900,1050,1690,2090,2900,4100]
    data = retro.play(4100,keys,marks,[1050,2090],seed=seed,raw=raw,
                      edits={920:event+initial,1850:event,2270:event+[[0xf4ce,"00"]]})
    r = data["ram"]
    require(r[900][0xf4da]&32 and r[1050][0xeff3]==204,"Missing Pattern recipe")
    for t in (1690,2090):
        w = r[t]
        require(w[0xf4cd:0xf4cf]==bytes([204,15]) and not av.count(w,204)
                and not w[0xf4e0]&1,"Premature Pattern delivery")
    for t in (2900,4100):
        w = r[t]
        require(w[0xf4cd]==255 and w[0xf4e0]&1 and av.count(w,204)==1 and av.count(w,247)==1,
                "Delivery failed")
    delivered = data["save"]
    media.inspect(media.only(seed,delivered,2),2)
    screen(data,1050,home/"offer.png")
    screen(data,2090,home/"pending.png")
    replay = retro.play(1710,trials.buttons("1080:1700:65a",slot=2),[900,1710],
                        seed=delivered,raw=raw,edits={920:event})
    for w in replay["ram"].values():
        require(w[0xf4e0]&1 and av.count(w,204)==1 and w[0xf4cd]==255,"Duplicate delivery")
    for money,button in ((8000,"a"),(7999,"a"),(8000,"b")):
        keys = trials.buttons("1190a 1270down 1300down 1330down 1410a 1560"+button,slot=2)
        pay = int(money==8000 and button=="a")
        result = retro.play(1790,keys,[1170,1490,1790],[1490] if pay else [],
                            seed=delivered,raw=raw,edits={
                                920:av.command(27,36)+[[0xf31a,money.to_bytes(2,"little").hex()]]})
        w = result["ram"]
        require(w[1170][0x4f78]==204 and av.word(w[1790],0xf31a)==money-pay*8000
                and av.count(w[1790],204)==1+pay and result["save"]==delivered,"Shop purchase")
        if pay:
            require(w[1490][0x626]==204 and av.word(w[1490],0x624)==8000,"Wrong price")
            screen(result,1490,home/"shop.png")
    return dict(seed=probe.sha(seed),delivery=probe.sha(delivered),turns=15,price=8000)


def rare(raw):
    # The native fourth column can indirectly name a carried weapon.
    for enemy,item in [(70,45),(74,164),(181,208),(185,206)]:
        for n in (75,126):
            w = av.battle(enemy,av.drop(n),base=raw)
            require(av.count(w,item)==int(n==75),f"Fourth selector {enemy}/{item} at {n}")
    def read(*args,**kw):
        if kw.get("raw_base") is None:
            kw["raw_base"] = raw
        return native(*args,**kw)
    native = av.readers
    with patch.object(av,"readers",read),patch.object(av,"image",return_value=raw):
        av.combat()


def verify(ext,v,home):
    revisit(v)
    result = workshop(ext.raw,v.saves,home)
    rare(ext.raw)
    with patch.object(accessories,"readers",partial(accessories.readers,raw_base=ext.raw)), \
            patch.object(accessories,"image",return_value=ext.raw):
        accessories.pool()
    _,katarina = media.start(7,raw=ext.raw)
    with patch.object(av,"fixture",return_value=katarina), \
            patch.object(av,"run",partial(probe.run,raw=ext.raw)):
        av.quest(False)
        av.quest(True)
    return result


def revisit(v):
    """Let the six patrols run on both landings with the controller released."""
    from dataclasses import replace
    from .second_checks import REFUSE
    refused = v.play("decline-wait","tatyana-away",REFUSE,range(3540,6541,60))
    for w in refused.values():
        trials.expect(w,906,63,46,54)
        require(w[0xf506]==32 and w[0xdb5a] and not w[0xf4da]&32,"Changed refusal")
    for gate in (4,5):
        start = replace(v.starts["point2"],x=32,y=60,gate=gate)
        keys = trials.TRAVEL+" 1840:2200:1up 2350:2700:60a"
        r = v.play(f"point2-world-{gate}",start,keys,[1300,1760,*range(2680,5681,60)])
        trials.expect(r[1760],896,191,32,60)
        for t,w in r.items():
            if t<2680:
                continue
            trials.expect(w,906,191,46,21)
            require(not w[0xdb5a] and all(w[0xd9da:0xdb5a:64]) and w[0xf506]==160
                    and w[0xf4b0]>>4==gate and av.count(w,247)==1,"Point 2 state lost")
