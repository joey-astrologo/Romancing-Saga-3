"""Keep prior script views reproducible without counting them as current translations."""
from tools.cartridge import require
from tools.events import symbolic
from english.archives import ORIGINAL
from english.catalog import Catalog
from .scripts import lift
from .history import OUT, read, emit, fixture


def import_rows():
    cat=Catalog(fixture())
    source=read(OUT/"rowan.json")
    entries=[]
    extra={p-1 for p in source["markers"]}
    for event,pc,encoded,marks in source["rows"]:
        raw=bytes.fromhex(encoded)
        body,hits=lift(cat.engine,event,pc,raw,marks,True,{})
        entry=dict(id=symbolic.symbol(event),start=pc,length=len(raw),body=body)
        data,again,_=cat.engine.compile(entry)
        require(data==raw and again==hits==marks,"Old marker drift")
        entries.append(entry)
        for m in hits:
            extra.remove(ORIGINAL[pc>>16]*65536+pc%65536+m)
    require(len(extra)==181,"Unknown overflow")
    emit(OUT/"collected/archives.json",dict(entries=entries,overflow=sorted(extra)))


if __name__=="__main__":
    import_rows()
