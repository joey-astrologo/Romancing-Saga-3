"""Shared components of the English image, assembled independently of the importer."""
from tools.cartridge import require
from . import names, pools
from .layout import physical
from .assembler import compile_unit
from .build import ROOT, OUT


def core(catalog,edits,metadata,tools):
    programs,_=catalog.compile(edits)
    for name,pos,data in pools.field(catalog,programs,metadata["panels"]):
        yield name,pos,data,"event" if name.startswith("Event_") else "field","english/pools.py"
    for name,pos,data in (("BoldWidths",0x3a5a80,catalog.font.widths),("BoldMasks",0x2dd000,catalog.font.masks)):
        yield name,pos,data,"font","bold.json"
    def assemble(name,**defines):
        flags=[v for key,value in defines.items() for v in ("-D",f"{key}={value}")]
        return compile_unit(ROOT/"english/asm"/(name+".asm"),flags,tools,OUT/"objects")[0]
    yield "EventSelector",0x3a58e0,assemble("selector",AlignMiss=1),"assembly","english/asm/selector.asm"
    resources=metadata["skills"]
    parts=names.fragments(catalog.font,resources["text"],resources["columns"],names.POOL,assemble)
    for name,pos,data in parts:
        yield name,pos,data,"names","english/names.py"


def labels(catalog,stock,inputs):
    from . import combat, interface, menus
    for kind,parts in (("help",interface.help_pages(catalog.font,stock,inputs["help"])),
                       ("numerals",interface.numbers(stock)),
                       ("battle",combat.compile_labels(catalog.font,stock,inputs))):
        for name,pos,data in parts:
            yield name,pos,data,kind,"english/"+("combat" if kind=="battle" else "interface")+".py"
    for name,pos,data in menus.compile_labels(catalog.font,inputs):
        yield name,pos,data,"menus","english/menus.py"
    from . import presentation, tactics, trade
    for kind,parts in (("presentation",presentation.compile_labels(catalog.font,stock,inputs)),
                       ("trade",trade.compile_labels(catalog.font,inputs)),
                       ("tactics",tactics.compile_labels(catalog.font,inputs))):
        for name,pos,data in parts:
            yield name,pos,data,kind,f"english/{kind}.py"
    from .army import matchup
    for name,pos,data in matchup(catalog.font,stock,inputs):
        yield name,pos,data,"army","english/army.py"


def integrated(stock,metadata,sources,edits,tools):
    from . import army, native
    from .catalog import Catalog
    from .build import read
    catalog=Catalog(stock)
    inputs=sources["labels"]
    transfers=sources["army"]
    technique_rows=sources["techniques"]
    yield from core(catalog,edits,metadata,tools)
    for row in labels(catalog,stock,inputs):
        if row[0]=="ItemGlyphs":
            item_bank=0xc4 if row[1]<0x400000 else row[1]>>16
        yield row
    yield from army.render(transfers)
    for group in (army.captains(catalog.font,inputs["army"]),army.orders(catalog.font,stock,inputs["army"])):
        for name,pos,data in group:
            yield name,pos,data,"army","english/army.py"
    from .interface import profiles
    for name,pos,data in profiles(stock):
        yield name,pos,data,"numerals","english/interface.py"
    from .techniques import compile_labels
    for name,pos,data in compile_labels(catalog.font,inputs["menu"],technique_rows):
        yield name,pos,data,"techniques","english/techniques.py"
    units=[unit for file in ("modules","hooks") for unit in read(ROOT/f"translation/{file}.json")]
    units+=sources.get("legacy",[])+sources.get("inline",[])+sources.get("operand",[])
    if item_bank!=0xc4:
        reader,=[unit for unit in units if unit["file"]=="inventory.asm"]
        reader["define"].append(f"ItemBank={item_bank}")
    revised=sources.get("render",[])+sources.get("dispatch",[])
    if "wallet" in sources:
        from .combat import tournament_positions
        yield "TournamentPositions",0x3efa00,tournament_positions(catalog.font),"battle-strip","english/combat.py"
        from .relocations import assembly
        assembly(units+revised)
    consolidated=list(native.original(revised,tools))
    if "render" in sources:
        from . import direct
        consolidated.extend(direct.render(stock,tools))
    yield from native.coalesce(native.original(units,tools),consolidated)
    for name,pos,data in pools.treasure(catalog):
        yield name,pos,data,"field","english/pools.py"


    from .archives import compile_views
    for name,pos,data in compile_views(catalog,sources["archives"]):
        yield name,pos,data,"archive","english/archives.py"


    from . import lettering
    if "lettering_art" in sources:
        yield from lettering.render(catalog.font,sources["lettering_art"])
    if "partials" in sources:
        yield from lettering.fragments(catalog.font,sources["partials"]["fragments"])
        ends={"Event_"+key:physical(item["start"])+item["length"] for key,item in catalog.index.items()}
        yield from lettering.boundaries(sources["partials"]["guards"],ends)
    if "banners" in sources:
        from . import banners
        yield from banners.render(sources["banners"],transfers)
    if "windows" in sources:
        from . import windows
        for name,pos,data in windows.render(catalog.font,stock,sources["windows"]):
            yield name,pos,data,"windows","english/windows.py"
    if "preview" in sources:
        from .archives import preview
        for name,pos,data in preview(catalog,sources["archives"],sources["preview"]):
            yield name,pos,data,"archive","english/archives.py"
    if "panels" in sources:
        from . import panels
        for group in (panels.figures(stock,sources["panels"]["rows"]),panels.titles(catalog.font,stock,sources["panels"])):
            for name,pos,data in group:
                yield name,pos,data,"panels","english/panels.py"
    if "art" in sources:
        from . import art
        yield from art.render(catalog,inputs["menu"]["places"],sources["art"])
    if "bindings" in sources:
        from . import bindings
        for name,pos,data in bindings.render(catalog,sources["bindings"],inputs["help"]):
            yield name,pos,data,"bindings","english/bindings.py"
    if "commands" in sources:
        from . import commands
        for group in (commands.render(sources["commands"]),commands.old_skills(catalog.font,inputs["menu"],technique_rows)):
            for name,pos,data in group:
                yield name,pos,data,"commands","english/commands.py"
    if "controls" in sources:
        from . import controls
        for name,pos,data in controls.render(stock,catalog.font,sources["controls"],inputs):
            yield name,pos,data,"interface","english/controls.py"
    if "detail" in sources:
        from . import detail
        for name,pos,data in detail.render(stock,catalog.font,metadata["skills"]["text"],sources["controls"]["names"],sources["detail"],sources.get("wallet")):
            yield name,pos,data,"detail","english/detail.py"
        yield from detail.padding(sources["detail"])
    if "routes" in sources:
        from . import routes
        for group in (routes.redirects(catalog,sources["preview"],sources["routes"]),routes.bindings(stock,catalog,sources["routes"])):
            for name,pos,data in group:
                yield name,pos,data,"routes","english/routes.py"
    if "directories" in sources:
        from . import directories
        for name,pos,data in directories.render(stock,catalog,sources["controls"],sources["directories"]):
            yield name,pos,data,"directories","english/directories.py"
    if "edges" in sources:
        from . import edges
        for kind,group in (("tables",edges.tables(catalog,stock)),("residue",edges.previous()),("padding",edges.spacing())):
            for name,pos,data in group:
                yield name,pos,data,kind,"english/edges.py"

def compose(layout,rows,mirrors):
    from tools.cartridge import SIZE
    for args in sorted(rows,key=lambda item:item[1]):
        layout.place(*args)
    primary=bytearray(layout.stock)
    for pos in layout.starts:
        if pos>=SIZE:
            break
        data=layout.sites[pos][1]
        primary[pos:pos+len(data)]=data
    for start,end,source in mirrors:
        require(start==source+SIZE and 0<=source<end-SIZE<=SIZE,"Bad alias")
        layout.place(f"Shadow_{start:06X}",start,primary[source:end-SIZE],"replica",source)
    return layout.link()
