"""Independent compiled-cartridge readers from the isolated reference archive."""
import json
from pathlib import Path
import sys
from tools import (battle_inventory,field_lettering,menu_inventory,menu_formation_help,
                   menu_objectives,translation_sources,phase4,japanese_discovery as discovery,
                   discovery_art,regression as r)
from tools.remaster import check

out=Path(sys.argv[1])
image=(out.parent/"english/english/rs3.sfc").read_bytes()
stock=r.rom_bytes()
folder=out/"systems"/r.sha(image)
folder.mkdir(exist_ok=True,parents=True)


def field():
    references={}
    texts,lettering=field_lettering.read(image,references=references)
    rows=translation_sources.compare(image,texts,references)
    check(rows==json.loads((r.WORK/"phase7a/rows.json").read_text()),"Field readings")
    return dict(rows=rows,texts=texts,lettering=lettering)


def menus():
    from tools import item_stats, shop_prompts, tomahawk
    # The reference predates the Discard label. Reconstruct its three
    # cells with the independent font and verify both full dictionaries
    # against the installed image, including the shared Tomahawk blanks.
    old_stats,old_axe = item_stats.pack(),tomahawk.cells()
    stats,axe = bytearray(old_stats),bytearray(old_axe)
    check(stats[4:10]==bytes(6) and axe[50:56]==bytes.fromhex("58b178b198b1")
          and not any(axe[-96:]) and not any(axe[0x2f8:0x318]),"Discard layout")
    stats[4:10] = axe[50:56]
    axe[50:56] = bytes.fromhex("f8b0")*3
    axe[-96:] = shop_prompts.cell_data("Discard",3,4)
    # The archive checks the same tables against both its original Rowan
    # and the supplied cart. Project just the two verified tables back for
    # that comparison. Preserve the hash of the archived reader's input.
    legacy = bytearray(image)
    for p,installed,original in ((item_stats.TABLE,stats,old_stats),(tomahawk.CELLS,axe,old_axe)):
        check(image[p:p+len(installed)]==installed,f"English dictionary at {p:06X}")
        legacy[p:p+len(installed)] = original
    labels=[]
    overview=menu_inventory.inventory(bytes(legacy),source_rows=labels)
    for module in (menu_formation_help,menu_objectives):
        for pc,_,data in module.changes(module.base.read()):
            check(image[pc:pc+len(data)]==data,f"Changed {module.__name__} at {pc:06X}")
    return dict(overview=overview,labels=labels,installed_sha256=r.sha(image),
                discard_cells=stats[4:10].hex())


def graphics():
    glyphs,texts=discovery.source()
    # The legacy checker asserts unchanged *Japanese* rank art. Verify
    # the original explicitly against Blackberry, then the reviewed system
    # 905..909 replacement against the complete new tile sheet. No other
    # change to its comparison population. See english.positions for live use.
    a,z=0x3efa00,0x3efc00
    from tools.story_images import BLACKBERRY
    check(stock[a:z]==BLACKBERRY.read()[a:z],"Original tournament positions")
    digest=r.sha(image[a:z])
    check(digest=="6ce897e53e17bbc13f1cac5cf35644b7c8ff38c44c2d0cbfdcc09189a9d70ed6","Position art")
    from tools import sprite_streams
    result=discovery_art.audit(stock,image[:a]+stock[a:z]+image[z:],glyphs,folder)
    stats=sprite_streams.audit(stock,image[:len(stock)])
    check(all(result["battle"][k]==v for k,v in stats.items()),"Changed sprite streams")
    discovery_art.sheet(discovery_art.raster(image[a:z],2),folder/"english-ranks.png",16)
    return dict(result,positions=digest)


def scan():
    glyphs,texts=discovery.source()
    forms=discovery.vocabulary(glyphs,texts)
    candidates=dict(discovery.tables(stock))
    dirs=list(discovery.directories(stock,candidates))
    zones=discovery.areas(stock,dirs)
    rows=discovery.locate(stock,image,glyphs,forms,zones)
    arrays,refs=discovery.crossrefs(stock,image,candidates,rows,dirs)
    return dict(rows=rows,arrays=arrays,refs=refs,directories=discovery.menus(stock,image,dirs,glyphs),
                layouts=discovery.layout_scan(stock,forms,glyphs))


def check_all():
    import traceback
    failed=[]
    jobs=dict(field=field,menus=menus,combat=lambda:battle_inventory.audit(image),
              assets=lambda:phase4.rebuild(phase4.starflower.read(),installed=image),
              graphics=graphics,scan=scan,diagnostic=lambda:discovery.proof(folder,stock,image))
    for name in sys.argv[2:]or jobs:
        try:
            result=jobs[name]()
            (folder/(name+".json")).write_text(json.dumps(result,ensure_ascii=False)+"\n")
            print("PASS",name,flush=True)
        except Exception:
            traceback.print_exc()
            failed.append(name)
    check(not failed,"Failed independent reads "+str(failed))


if __name__=="__main__":
    check_all()
