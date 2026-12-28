"""Reader-bounded stream codecs. Packing plans contain decisions, never source bytes."""
from ..cartridge import require


def word(value):
    require(type(value) is int and 0 <= value <= 65535, "Invalid unsigned word")
    return value.to_bytes(2, "little")


class Reader:
    def __init__(self, data, offset=0, limit=None):
        self.p = offset
        self.data = data
        self.end = len(data) if limit is None else limit
        require(0 <= offset <= self.end <= len(data), "Bad stream bounds")

    def take(self, size):
        require(0 <= size <= self.end-self.p, f"Truncated input at {self.p:06X}")
        self.p += size
        return self.data[self.p-size:self.p]

    def byte(self):
        return self.take(1)[0]

    def number(self, width=2):
        return int.from_bytes(self.take(width), "little")


def read_lz(reader, capacity=65536, prior=None):
    """C4:0527. Length excludes the word. The final group may end early."""
    body = Reader(reader.take(reader.number()))
    output, copies = bytearray(), []
    unused = 0
    while body.p < body.end:
        flags = body.byte()
        for bit in range(8):
            if flags >> bit & 1:
                output.append(body.byte())
            else:
                lo, hi = body.take(2)
                distance = lo | (hi & 240) << 4
                count = (hi & 15)+3
                require(0 < distance <= len(output) or
                        (distance == 0 and prior is not None and len(output)+count <= len(prior)),
                        f"LZ reference outside output at {body.p-2}")
                copies.append([len(output), distance, count])
                for _ in range(count):
                    output.append(output[-distance] if distance else prior[len(output)])
            require(len(output) <= capacity, "LZ destination overflow")
            if body.p == body.end:
                unused = flags >> (bit+1)
                break
    return bytes(output), dict(copies=copies, unused=unused)


def longest(data):
    """Lazy LZ. Defer a match only for a strictly longer one at the next byte."""
    def best(p):
        for size in range(min(18, len(data)-p), 2, -1):
            q = data.rfind(data[p:p+size], max(0, p-4095), p+size-1)
            if q >= 0:
                return p-q, size
        return 0, 0

    p, copies = 0, []
    while p < len(data):
        distance, size = best(p)
        if size and (size == 18 or best(p+1)[1] <= size):
            copies.append([p, distance, size])
            p += size
        else:
            p += 1
    return dict(copies=copies, unused=0)


def pack_lz(data, plan=None):
    if plan is None:
        plan = longest(data)
    require(set(plan) == {"copies", "unused"} and len(data) <= 65536, "Invalid LZ plan")
    copies, unused = plan["copies"], plan["unused"]
    out = bytearray()
    p = i = remaining = 0
    while p < len(data):
        group = len(out)
        out.append(0)
        for bit in range(8):
            if i < len(copies) and copies[i][0] == p:
                start, distance, count = copies[i]
                require(all(type(v) is int for v in copies[i]) and 1 <= distance <= min(4095, start)
                        and 3 <= count <= 18 and p+count <= len(data), "Invalid LZ back reference")
                require(data[p-distance:p-distance+count] == data[p:p+count],
                        f"Edit breaks LZ match at {p}")
                out.extend((distance & 255, (distance >> 8) << 4 | (count-3)))
                i += 1
                p += count
            else:
                out[group] |= 1 << bit
                out.append(data[p])
                p += 1
            if p == len(data):
                remaining = 7-bit
                break
    require(i == len(copies) and type(unused) is int and 0 <= unused < 1 << remaining,
            "Unused LZ reference or flag overflow")
    if unused:
        out[group] |= unused << (8-remaining)
    return word(len(out))+out


def read_lane(reader, capacity=65536):
    """FF:5A8A and C3:235F. Signed run counts distinguish literal (+) and repeat (-)."""
    data, runs = bytearray(), []
    while True:
        command = reader.byte()
        if not command:
            return bytes(data), runs
        n = 1+(command & 127)
        require(len(data)+n <= capacity, "Lane overflow")
        if command & 128:
            data.extend(reader.take(n))
            runs.append(n)
        else:
            data.extend(reader.take(1)*n)
            runs.append(-n)


def lane_plan(data):
    """Switch to repeats on the second equal byte. Split at 128."""
    p, runs = 0, []
    while p < len(data):
        n = 1
        while n < 128 and p+n < len(data) and data[p+n] == data[p]:
            n += 1
        if n >= 2:
            runs.append(-n)
            p += n
        else:
            if runs and 0 < runs[-1] < 128:
                runs[-1] += 1
            else:
                runs.append(1)
            p += 1
    return runs


def pack_lane(data, runs=None):
    out = bytearray()
    p = 0
    for n in (lane_plan(data) if runs is None else runs):
        require(type(n) is int and (-128 <= n <= -2 or 1 <= n <= 128)
                and p+abs(n) <= len(data), "Invalid plane run")
        if n > 0:
            out.append(128+n-1)
            out.extend(data[p:p+n])
        else:
            require(data[p:p-n] == data[p:p+1]*-n, "Edit breaks plane repeat")
            out.extend((-n-1, data[p]))
        p += abs(n)
    require(p == len(data), "Incomplete plane plan")
    out.append(0)
    return bytes(out)
