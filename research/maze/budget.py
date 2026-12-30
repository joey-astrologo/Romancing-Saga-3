"""Cold-boot every compact map and compare decoded state and rendered views."""
import os

from research import write,require
from . import allrooms,field,footprint,route_test


def main():
    os.umask(0o077)
    g,r,_,ext = allrooms.build(compact=True)
    donor = field.julian()
    runs = {}
    tasks = [(key,route_test.start,(key,g,r,ext,donor,"strips-")) for key in allrooms.START]
    route_test.batch(tasks,runs)
    measurements = footprint.describe(ext)
    require(len(runs)==27 and measurements['available']>110000,"Compact image regression")
    write("maze-compact",dict(rom=field.probe.sha(ext.raw),tests=runs,
          measurements=measurements,aliases=footprint.references(ext,donor)))
    print("Compact map suite passed",measurements['available'],"usable bytes")


if __name__=="__main__":
    main()
