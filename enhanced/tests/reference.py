"""Optional comparison against the private, pinned 8.1 study. No build dependency."""
from tools.cartridge import require
from tools.members import template
from english.build import read
from enhanced import ROOT, rules
from .probe import image


def main():
    base = ROOT/"build/phase8"
    report = read(base/"inheritance.json")
    raw = read(base/"scratch.json")
    goods = read(base/"gear.json")
    s = image()
    require(set(report["items"])==rules.EXCLUDED and len(report["items"])==23,"Item exclusions")
    require({i+170 for i,v in enumerate(rules.magic(s)) if not v}==set(report["spells"]),
            "Spell exclusions")
    require({i for i in range(255) if not goods[str(i)]["name"]["aligned"]}==
            (rules.UNASSIGNED-{255})|set(rules.ACCESSORIES),"Unmatched items")
    locked = {r[0] for family in ("weapon","armor","shield")
              for r in raw[f"item_{family}_data"] if r[2]}
    require(locked=={13,40,112,113,114,134,135,159},"Fixed equipment differences")
    for k,column in zip(rules.ACCESSORIES,(38,37,33,34)):
        row, = [r for r in raw["item_armor_data"] if r[0]==k]
        require(row==[k,8,0]+[3]*10+[5 if j==column else 0 for j in range(13,44)] and
                raw["item_basic_data"][k]==[-1,10] and rules.equipment(k)==k+1 and
                rules.cap(k)==9,"Accessory reference drift")
    print("PASS 4 accessory rows, ten defenses, base stat columns and prices")
    heroes = rules.heroes(s)
    initial = rules.defaults(s)
    growth = rules.growth(s)
    loadouts = rules.loadouts(s)
    for i,r in enumerate(raw["PlayerWorkDefault"][:32]):
        t = template(s,i)
        p = initial[i*24:i*24+24]
        require(list(p[2:13])==r[24:35] and list(growth[16*i:16*i+11])==r[44:55],
                f"Proficiency or outside growth {i}")
        if i==27:
            continue
        require((int.from_bytes(t[3:5],"little")&1023,t[5]&127,t[4]>>7)==(r[15],r[16],r[35]),
                f"Health {i}")
        if i<8:
            require(heroes[8*i+5]==r[10]-1,"Guardian")
        require(t[39]==max(r[55],0),"Formation")
        expected = sorted(rules.equipment(k) for k in r[57:73:2]
                          if k>=0 and k not in locked and rules.equipment(k))
        actual = sorted(k for k in loadouts[8*i:8*i+8] if k)
        require(actual==expected,f"Loadout {i}")
        if i!=8:
            require(p[16:].rstrip(b"\xff")==bytes(n for n in r[81:89:2]
                    if n>=0 and n not in report["spells"]),f"School template {i}")
    print("PASS reference filters, slot locks, 32 proficiency rows, 31 supported templates, 8 guardians")


if __name__=="__main__":
    main()
