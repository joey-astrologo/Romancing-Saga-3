"""Re-run user-provided Mesen playtests from the isolated, pinned archive."""
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import sys

from tools import snowdrop, snowberry, epilogue as ep, staff_roll as staff, sloe, story_images, regression as r
from tools.remaster import check

OUT=Path(sys.argv[1])
PRODUCTION=OUT.parent/"english/english"
NEW=(PRODUCTION/"rs3.sfc").read_bytes()
BB=story_images.BLACKBERRY.read()
JP=r.rom_bytes()


def logo():
    from tools import teak_trade
    body=(r.TEST/"staff_roll.lua").read_text()
    body=body.replace("if n==done then save('end')",
        "if done>0 and math.abs(n-done)<=6 then save('logo'..(n-done)) end\n    if done>0 and n==done+6 then save('end')")
    path=OUT/"logo"/r.sha(body.encode())[:12]
    path.mkdir(exist_ok=True,parents=True)
    script=path/"logo.lua"
    script.write_text(body)
    def capture(image):
        captures=path/r.sha(image)[:8]
        if not (captures/"sha256.txt").exists():
            teak_trade.capture(captures,image,script=str(script.resolve()))
        check((captures/"sha256.txt").read_text()==r.sha(image) and
              len(list(captures.glob("logo*.png")))==13,"Logo controls")
        return captures
    with ThreadPoolExecutor(2)as pool:
        return list(pool.map(capture,(BB,staff.base.read(),snowdrop.read())))



def endings():
    logo()
    def jobs():
        for cart in (NEW,BB,staff.base.read(),snowdrop.read()):
            yield staff,cart,()
        for cart in (NEW,BB,JP):
            yield sloe,cart,()
        yield ep,snowberry.read(),("home",)
        parent=ep.base.read()
        for key in ep.CASES:
            for cart in (NEW,BB,parent):
                yield ep,cart,(key,)

    def record(job):
        mod,image,args=job
        path=mod.folder(image,*args)
        if not (path/"sha256.txt").exists():
            mod.capture(image,*args)
        check((path/"sha256.txt").read_text().strip()==r.sha(image),"Stale capture")
        print(path.relative_to(r.WORK),flush=True)

    sloe.u.first_card(story_images.CITRON.read())
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(record,jobs()))
        os.environ["RS_TOWN_STOCK"]="1"
        try:
            list(pool.map(record,[(ep,JP,(key,)) for key in ep.CASES]))
        finally:
            del os.environ["RS_TOWN_STOCK"]



def trading():
    from tools import trade_results as results,trade_actions as actions,trade_setup as setup,trade_firms as firms,trade_panels as panels
    def jobs():
        for mod,modes in ((setup,setup.ROUTES),(results,("purchase","news","funding","partners")),
                          (actions,actions.ROUTES),(firms,("normal","wide")),(panels,panels.ROUTES)):
            for mode in modes:
                for cart in (NEW,BB,JP):
                    yield mod,mode,cart

    def record(job):
        mod,mode,cart=job
        prefix="test-" if mod is panels else ""
        path=mod.ROOT/r.sha(cart)[:8]/(prefix+mode)
        try:
            if not (path/"sha256.txt").exists():
                mod.capture(cart,mode)
            check((path/"sha256.txt").read_text().strip()==r.sha(cart),"Stale capture")
            print(path.relative_to(r.WORK),flush=True)
        except Exception as exc:
            print("FAILED",mod.__name__,mode,r.sha(cart)[:8],str(exc),flush=True)
            return False
        return True
    with ThreadPoolExecutor(2)as pool:
        check(all(list(pool.map(record,jobs()))),"Trade captures")



def instrument(topic):
    from tools import teak_trade
    from unittest.mock import patch
    observer=Path(__file__).with_name("observe.lua").resolve()
    original=teak_trade.capture
    root=OUT/"observed"/r.sha(observer.read_bytes())[:8]
    def capture(folder,image,*,script="business.lua",extra=None):
        return original(folder,image,script=str(observer),
                        extra=dict(extra or {},RS_OBSERVE=str(r.TEST/script)))

    def record(job):
        mod,name=job
        for cart in (BB,NEW):
            path=root/mod.__name__/r.sha(cart)[:8]/name
            if not (path/"sha256.txt").exists():
                if hasattr(mod,"folder"):
                    with patch.object(mod,"folder",return_value=path):
                        mod.capture(cart,*([name] if name!="full" else []))
                else:
                    with patch.object(mod,"ROOT",root/mod.__name__):
                        mod.capture(cart,name.removeprefix("test-"))
            check((path/"sha256.txt").read_text()==r.sha(cart) and (path/"ppu1.bin").is_file(),"PPU trace")
        print(mod.__name__,name,flush=True)

    with patch.object(teak_trade,"capture",capture):
        if topic=="panels":
            from tools import trade_panels,trade_firms
            for key in trade_panels.ROUTES:
                record((trade_panels,"test-"+key))
            for key in ("normal","wide"):
                record((trade_firms,key))
        if topic=="ending":
            record((staff,"full"))
            record((sloe,"full"))
            for key in ep.CASES:
                record((ep,key))
        if topic=="trade":
            from tools import trade_results as results,trade_setup as setup,trade_actions as actions
            for mod,modes in [(setup,setup.ROUTES),(results,("purchase","news","funding","partners")),
                              (actions,actions.ROUTES)]:
                for key in modes:
                    record((mod,key))



def market():
    from tools import teak_trade,trade_results as results,trade_setup as setup,trade_actions as actions
    from unittest.mock import patch
    original=teak_trade.capture
    driver=Path(__file__).with_name("market.lua").resolve()
    root=OUT/"market"/r.sha(driver.read_bytes())[:8]
    def capture(folder,image,*,script,extra):
        fields=dict(extra,RS_OBSERVE=str(r.TEST/script))
        if seed:
            fields.update(RS_SUPPLY=seed)
        original(folder,image,script=str(driver),extra=fields)
    for mod,modes in [(setup,("raid",)),(results,("purchase","news","funding","partners")),
                      (actions,actions.ROUTES)]:
        for mode in modes:
            seed=None
            for cart in (JP,NEW,JP,NEW):
                path=root/mod.__name__/mode/(seed or "natural")/r.sha(cart)[:8]
                if not (path/"sha256.txt").exists():
                    with patch.object(teak_trade,"capture",capture),patch.object(mod,"folder",return_value=path):
                        mod.capture(cart,mode)
                check((path/"sha256.txt").read_text()==r.sha(cart),"Stale market capture")
                data=r.read_trace(path)
                init=[s for _,k,s in data if k=="initialseed"]
                check(bool(init),"Market initialization")
                print(mod.__name__,mode,cart is JP,seed,init,flush=True)
                if cart is NEW:
                    seed="-".join(init)


def coins():
    from tools import trade_panels as panels,teak_trade
    for key in ("group","capital"):
        for cart in (JP,BB,NEW):
            path=OUT/"coins"/key/r.sha(cart)[:8]
            if not (path/"sha256.txt").exists():
                teak_trade.capture(path,cart,script="trade_panels.lua",
                    extra=dict(RS_PANEL=key,RS_PANEL_KEYS=panels.ROUTES[key]+"....",
                               RS_TRADE_SCRIPT=str(r.TEST/"business.lua")))
            check((path/"sha256.txt").read_text()==r.sha(cart),"Trade timing")


def grid():
    from tools import trade_firms as firms,trade_setup as setup,trade_actions as actions
    jobs=[(setup.audit,mode,setup.folder(NEW,"audit-"+mode)) for mode in setup.AUDIT]
    jobs.extend([(firms.capture,"grid",firms.ROOT/r.sha(NEW)[:8]/"grid"),
                 (actions.capture,"owners",actions.folder(NEW,"owners")),
                 (actions.capture,"matrix",actions.folder(NEW,"matrix"))])
    for func,mode,path in jobs:
        if not (path/"sha256.txt").exists():
            func(NEW,mode)
        check((path/"sha256.txt").read_text()==r.sha(NEW),"Stale trade cases")
        print(path,flush=True)


if __name__=="__main__":
    {"logo":logo,"coins":coins,"grid":grid,"market":market,"endings":endings,"trading":trading,"instrument":instrument}[sys.argv[2]](*sys.argv[3:])
