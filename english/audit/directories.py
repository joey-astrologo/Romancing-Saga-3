from struct import unpack_from
from english.directories import render
from english.catalog import Catalog
from .history import OUT,read,emit,fixture,require


def collect():
    data=(OUT/"observed.bin").read_bytes()
    def words(p,n):
        return unpack_from(f"<{n}H",data,p)
    grid=["".join(str(((data[p]>>x)&1)+2*((data[p+1]>>x)&1))for x in reversed(range(8)))
          for p in range(0x3ef9c0,0x3ef9d0,2)]
    source=dict(mp=grid,castle=words(0x580f4c,40),totalRows=words(0x58244d,6),captains=words(0x587576,38),
                units=words(0x58340d,64),unitTotals=words(0x5834fc,6),awards=words(0x6bc402,8))
    folder=OUT/"collected"
    stock=fixture()
    for name,p,buf in render(stock,Catalog(stock),read(folder/"controls.json"),source):
        require(data[p:p+len(buf)]==buf,f"{name} at {p:x} {len(buf)}")
    emit(folder/"directories.json",source)


if __name__=="__main__":
    collect()
