"""Reader-bounded fixed record populations and address directories."""
from functools import partial

from ..cartridge import require
from .archive import Unit
from .packing import Reader
from .records import decode,encode


def table(image, step, family, start, count, stride, schema, *readers, first=0):
    end = start+count*stride
    stream = Reader(image,start,end)
    for index in range(first,first+count):
        p = stream.p
        data = decode(schema,stream)
        require(stream.p==p+stride,f"Wrong stride at {family}/{index}")
        yield Unit(family,index,p,stream.p,data,partial(encode,schema),readers,step)


def columns(names,width=1):
    def read(row):
        row.columns(names,width)
    return read


