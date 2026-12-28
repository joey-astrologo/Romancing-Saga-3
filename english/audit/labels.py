"""Export approved wording and allocation windows, without historical ROM bytes."""
import json
from pathlib import Path
import sys

from tools import (battle_calls, battle_moves, battle_targets, battle_loot,
                   checkpoint, help_atlas, regression)
from tools.remaster import check


def export():
    stock=regression.rom_bytes()
    rowan=Path('build/latest-build/RS3-English-Rowan.sfc').read_bytes()
    check(regression.sha(rowan)==help_atlas.rx.PARENT,"Expected Rowan")
    pages=[row for row,_ in help_atlas.entries(rowan).values()]
    plans={}
    banks={}
    for key,module,zones in [
            ("moves",battle_moves,[(0x4e,0x8100,0x8f00),(0x77,0xcfd0,0xcfe0),(0x78,0x8f10,0x8f20)]),
            ("calls",battle_calls,[(0x52,0x4600,0x5000),(0x50,0x9650,0x9660)]),
            ("targets",battle_targets,[(0x7b,0x6099,0x60a0)]),
            ("loot",battle_loot,[(0x63,0x8200,0x8b01)])]:
        cart=module.base.read()
        banks[key]={bank:checkpoint.mirror_gaps(stock,cart,bank,a,b) for bank,a,b in zones}
        if key=="moves":
            plans[key]=list(battle_moves.records(cart).items())
        elif key=="calls":
            check(list(module.labels(cart).items())==[(i,m[1]) for i,m in plans["moves"]
                  if 0x2842<=i<0x31c0 and i!=0x2d6a or 0x3bc0<=i<0x3e40],"Changed action")
        else:
            plans[key]=list(module.names(cart).items())
    plans.update(prior=sorted(battle_targets.PRIOR),pad=battle_calls.PAD,
                 receipt='You receive',broken='was broken to pieces!')
    from tools import (battle_lists, battle_mastery, battle_lines, battle_growth,
                       places, inventory_english, menu_formation_help as forms, menu_objectives as journal)
    for name,module,bank,a,b in (("lists",battle_lists,0x64,0x2500,0x2d00),
                                 ("mastery",battle_mastery,0x57,0x2400,0x2902),
                                 ("growth",battle_growth,0x60,0x6800,0x6b00),
                                 ("forms",forms,0x70,0x4200,0x4500),("journal",journal,0x76,0x800,0xfb0)):
        banks[name]={bank:checkpoint.mirror_gaps(stock,module.base.read(),bank,a,b)}
    old=battle_growth.layout(battle_growth.base.read())
    spans=[(pc&65535,(pc&65535)+len(raw))for pc,raw in old.items()]
    spans.extend([(0x6800,0x6b00),(0x6200,0x65a0),(0x7300,0x7640),(0x9480,0x9840),
                  (0xa600,0xa820),(0xb0c0,0xb500)])
    cart=battle_lines.base.read()
    banks["lines"]={0x60:checkpoint.mirror_gaps(stock,cart,0x60,0xb960,0xbf00,reserved=spans)}
    plans.update(lines=list(battle_lines.sources(cart).items()),
                 growth=list(zip(battle_growth.labels(),[8,9,9,*battle_growth.gain_linden.CELLS],battle_growth.WAITS)),
                 basic=[(p,r) for p,r in battle_lists.entries(cart).items() if p>=0x9a00],
                 acquire="You acquire",ward=" Ward!")
    slots=journal.source.audit(journal.source.PARENT.read_bytes())['records']
    menu=dict(places=places.names(stock),items=list(inventory_english.reviewed_names(stock).items()),
              forms=[[i,*v,forms.DELAYS[i]] for i,v in forms.rows(forms.base.read()).items()],
              journal=[[r['jp'],s]for r,s in zip(slots,journal.LABELS)],
              title=journal.TITLE,more=journal.MORE)
    from tools import world_map as world, staff_roll, tactics
    menu.update(staff=list(staff_roll.rows(stock)),routes=list(world.routes(stock)),
                stars=list(zip(world.grove.SIGNS,world.grove.ROLES)))
    banks["map"]=checkpoint.mirror_gaps(stock,world.base.read(),0x79,0x300,0x780)
    used=[(0x300,0x780)]+[(p-0x790000,p+len(v)-0x790000)
                         for p,v in world.layout(world.base.read()).items() if p>=0x790780]
    banks["staff"]=checkpoint.mirror_gaps(stock,staff_roll.base.read(),0x79,0x780,0x880,reserved=used)
    parent=tactics.base.read()
    banks["tactics"]=[]
    for a,z in [(0x1000,0x8100),(0x9000,0xc800),(0xd480,0xff00)]:
        banks["tactics"]+=checkpoint.mirror_gaps(stock,parent,0x4e,a,a+1,span=(a,z))
    text,names,labels,ranks,suffix=tactics.source(parent)
    lists=tactics.calls.names(parent)
    army=dict(text=list(text.items()),names=list(names.items()),labels=labels,ranks=ranks,suffix=suffix,
              orders=list(lists[67].items()),forms=list(lists[6].items()),codes=list(tactics.CODES.items()),
              page='Page',placeholder='Test',size=len(tactics.name_entry.assemble('tactics')))
    from tools import system_fidelity as terms, hemlock_aliases
    skill_rows={}
    for m in (terms.spell_list,terms.tech_list,terms.tech_more,terms.tech_next,terms.tech_final):
        for i,fields in m.fields(rowan).items():
            check(skill_rows.setdefault(i,list(fields))==list(fields),"Conflicting skill labels")
    menu.update(techniques=skill_rows,aliases=hemlock_aliases.NAMES[:8])
    from tools import army_text, army_match
    match=army_match.base.read()
    banks["match"]=checkpoint.mirror_gaps(stock,match,0x66,0x400,0x780)
    lookup,blend=army_match.custom()
    army.update(reserved={0x1820:len(lookup),0x2300:len(blend),0x2960:len(army_match.router())},
                captains=list(army_match.names(match).items()),soldiers="Soldiers:",
                roster=army_text.roster(stock),opponents=army_match.opponents(match))
    from tools import army_unit, rosemary_orders, oregano_menu_edited
    army.update(suffixes=['',army_unit.UNIT,army_unit.SHORT,'...'],
                letters=list(oregano_menu_edited.CODES.items()),
                initial=[v[0] for v in rosemary_orders.m.LABELS],
                labelsBySlot=[[i,v[3]] for i,v in rosemary_orders.labels(stock).items()])
    from tools import trade_firms as firms, trade_actions as actions, trade_panels as panels, trade_results, trade_setup, trade_money
    first=firms.base.read()
    second=actions.base.read()
    trade=dict(prefix=trade_setup.PREFIX,setup=list(trade_setup.labels().items()),
               amounts=list(trade_money.LABELS.items()),companies=list(firms.source(first).items()),messages=list(firms.messages(first).items()),
               towns=list(firms.towns(first).items()),panels=list(panels.messages(panels.base.read()).items()),
               actions=list(actions.sentences(second).items()),extra=list(actions.trade_owners.extra(second).items()),
               special=list(actions.SPECIAL.items()),results=sorted(trade_results.messages().items()),
               sale=trade_results.SALE,after=panels.AFTER,chars=panels.teak_president.CHARS,
               town=panels.TOWN,call=panels.CALL,suffix=' town.',money=['You received ','You put in ','Bid '])
    from tools import (camp_spaces, anise_menu, redwood_formations, item_help_trial as trial,
                       item_help_rows, weapon_skill_audit)
    from tools import bracket, redwood_formation
    owned=bracket.prologue.layout(bracket.prologue.base.read())
    reserved=[(pc&65535,(pc&65535)+len(data))for pc,data in owned.items()if pc>>16==0x59]
    reserved.extend([(0x6c00,0x6e00),(0x7588,0x7988)])
    banks["bracket"]=checkpoint.mirror_gaps(stock,bracket.base.read(),0x59,0x9880,0x98e0,reserved=reserved)
    menu.update(bracket=list(bracket.labels(bracket.base.read())),tournament=redwood_formation.menu.formations(stock)[15])
    source=weapon_skill_audit.CART.read_bytes()
    check(regression.sha(source)==weapon_skill_audit.PARENT,"Weapon skill parent")
    menu.update(cast=list(anise_menu.sources(stock).items()),formation=list(redwood_formations.reference(stock).items()),
                camp=dict(marks=camp_spaces.MARKS,lines=["further north to","I do not wish"]),
                help=list(trial.records(stock).items()),weapons=list(trial.sources(stock)[0].items()),
                skills=list(weapon_skill_audit.records(source).items()),
                panels=[[i,p,a,item_help_rows.LINES[i]]for i,(p,a) in item_help_rows.INDEX.items()])
    return dict(help=pages,battle=plans,menu=menu,windows=banks,army=army,trade=trade)


if __name__=="__main__":
    result=export()
    (Path(sys.argv[1])/"collected/labels.json").write_text(
        json.dumps(result,sort_keys=True,ensure_ascii=False,indent=1)+"\n")
    print(len(result['help']),{k:len(v) for k,v in result["battle"].items()})
