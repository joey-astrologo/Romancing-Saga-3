"""Controller-only encounters followed by repeated saves in a single boot."""
from concurrent.futures import ThreadPoolExecutor
from english import journeys
from .boards import save_keys
from .media import ERASED, PLAIN, PLUS, fixture, inspect, only, play, pp, require, route, select, start, word


def trial(plus):
    shift = PLUS if plus else PLAIN
    # This tape meets a roaming enemy during the forest walk. Use its
    # battle commands through the return to field, then use the menu.
    t = 24000+shift
    keys = {f+shift:k for f,k in journeys.keys(0).items() if 290<f<24000}
    entry = route(0,0,1) if plus else route(0)
    keys.update({f:k for f,k in entry[1].items() if f<shift+290})
    before = fixture() if plus else ERASED
    ticks = [t+960*n for n in range(3)]
    for s in ticks:
        keys.update(pp.pulse({s+60:"select",s+190:"up",s+240:"a",s+360:"a",
                              s+465:"a",s+570:"a",s+680:"b",s+770:"b"}))
    marks = [*range(9000,t,200),t,*[s+880 for s in ticks]]
    result = play(t+2890,keys,marks,seed=before)
    ram = result["ram"]
    seen = [int.from_bytes(w[0x1300:0x1303],"little") for w in ram.values()]
    require(0xc1cee0 in seen and seen[-4:]==[0xff00b1]*4 and result["media"][t]==before,
            "Expected battle, field and no autosave")
    w = ram[t]
    require(word(w,0xd0a7)==0x250 and w[0xf319]==6 and not w[0xf000] and not w[0x76],
            "Expected Julian at the controls")
    require(all(r[0x1f9e]==167 and r[0x1f93]==2*plus for r in ram.values()),"Lost session")
    slot = int(plus)
    for n,s in enumerate(ticks):
        updated = result["media"][s+880]
        record = only(before,updated,slot,n%2)
        require(inspect(record,slot,n,plus)[2]==0 and select(updated)[slot]==record,
                "Post-battle save generation")
        before = updated
    require(result["save"]==before,"Late write")
    replay = play(1750,save_keys(slot),[900],seed=before)
    m = replay["ram"][900]
    require(m[0x1f93]==2*plus and m[0xf319]==6 and m[0xf000:0xf300:128]==w[0xf000:0xf300:128]
            and m[0xd0a7:0xd0a9]==w[0xd0a7:0xd0a9] and m[0xd9aa:0xd9ae]==w[0xd9aa:0xd9ae]
            and m[0xf532]==w[0xf532],"Cold resume after combat")
    inspect(only(before,replay["save"],slot,1),slot,3,plus)
    _,next_game = start(7,replay["save"],slot,slot)
    inspect(only(replay["save"],next_game,slot),slot,4,True)
    print("PASS Julian",plus,t+2890,"battle to field, three saves, reload, resave and NG+")


if __name__=="__main__":
    journeys.stage()
    with ThreadPoolExecutor(2) as pool:
        list(pool.map(trial,[False,True]))
