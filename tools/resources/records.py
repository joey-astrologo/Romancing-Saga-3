"""Symmetric named scalar/bitfield records. No fallback to input bytes on write."""
from contextlib import contextmanager
from ..cartridge import require


class Record:
    def __init__(self, stream, fields=None, *, trace=None, prefix=""):
        self.stream = stream
        self.writing = isinstance(stream,bytearray)
        require(not self.writing or type(fields) is dict,"Expected a field object")
        self.fields = {} if fields is None else fields
        self.keys = set()
        self.trace,self.prefix = trace,prefix

    def note(self, name, width, order, shift, bits, minimum, maximum):
        if self.trace is not None:
            self.trace.append((self.prefix+name,len(self.stream),width,order,shift,bits,minimum,maximum))

    def finish(self):
        require(self.keys==self.fields.keys(), f"Unexpected fields {self.fields.keys()-self.keys}")
        return self.fields

    def claim(self, name, default=None):
        require(name not in self.keys and (not self.writing or name in self.fields), f"Bad field {name}")
        self.keys.add(name)
        if not self.writing:
            self.fields[name] = default
        return self.fields[name]

    def value(self, name, width=1, maximum=None, minimum=0):
        order = "little" if width>0 else "big"
        width = abs(width)
        require(width and minimum>=0,"Invalid unsigned width or bound")
        v = self.claim(name,None if self.writing else int.from_bytes(self.stream.take(width),order))
        limit = (1<<(8*width))-1
        require(type(v) is int and minimum<=v<=(limit if maximum is None else min(limit,maximum)),
                f"Invalid {name} value {v}")
        if self.writing:
            self.note(name,width,order,0,width*8,minimum,limit if maximum is None else min(limit,maximum))
            self.stream.extend(v.to_bytes(width,order))
        return v

    def columns(self, names, width=1):
        return [self.value(n,width) for n in names.split()]

    def bits(self, width=1, /, **sizes):
        """Fields in low-to-high order. Negative width for big endian storage."""
        order = "little" if width>0 else "big"
        width = abs(width)
        require(width and all(type(n) is int and n>0 for n in sizes.values()),"Invalid bit width")
        x = 0 if self.writing else int.from_bytes(self.stream.take(width),order)
        shift = 0
        for n,size in sizes.items():
            v = self.claim(n,(x>>shift)&((1<<size)-1))
            require(type(v) is int and 0<=v<1<<size, f"Invalid {n} field")
            if self.writing:
                self.note(n,width,order,shift,size,0,(1<<size)-1)
            x |= v<<shift
            shift += size
        require(shift==8*width, "Bitfield size mismatch")
        if self.writing:
            self.stream.extend(x.to_bytes(width,order))
        return x

    def marker(self, value):
        if self.writing:
            self.note("#marker",1,"little",0,8,value,value)
            self.stream.append(value)
        else:
            require(self.stream.byte()==value, "Wrong terminator")

    @contextmanager
    def child(self, key):
        child = Record(self.stream,self.claim(key,{}),trace=self.trace,prefix=self.prefix+key+".")
        yield child
        child.finish()

    def rows(self, key, count=None, stop=None):
        require((count is None)!=(stop is None), "Missing or ambiguous list bound")
        require(count is None or type(count) is int and count>=0, f"Invalid {key} count")
        rows = self.claim(key,[])
        require(type(rows) is list and (count is None or not self.writing or len(rows)==count), f"Bad {key} count")
        i = 0
        while count is None or i<count:
            if count is None:
                if self.writing:
                    if i==len(rows):
                        break
                else:
                    s = self.stream
                    require(s.p<s.end, f"Unterminated {key}")
                    if s.data[s.p]==stop:
                        break
            if not self.writing:
                rows.append({})
            start = len(self.stream) if self.writing else self.stream.p
            child = Record(self.stream,rows[i],trace=self.trace,prefix=self.prefix+key+"[].")
            yield child
            child.finish()
            if stop is not None:
                if self.writing:
                    require(start<len(self.stream) and self.stream[start]!=stop,
                            f"Empty row or premature terminator in {key}[{i}]")
                else:
                    require(self.stream.p>start,f"Empty decoded row in {key}")
            i += 1
        if stop is not None:
            self.marker(stop)


def decode(schema, stream):
    row = Record(stream)
    schema(row)
    return row.finish()


def encode(schema, fields, *, trace=None):
    block = bytearray()
    row = Record(block,fields,trace=trace)
    schema(row)
    row.finish()
    return bytes(block)
