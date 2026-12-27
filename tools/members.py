"""Japanese party and reserve structures. All offsets are relative to the record."""
from dataclasses import dataclass
from struct import unpack_from

from .cartridge import require

TEMPLATES = 0x3E0600
ACTIVE = 128
COMPACT = 48


def template(image, number):
    require(0 <= number < 48, "Template index outside FE:0600..0EFF")
    offset = TEMPLATES + number * 48
    row = image[offset:offset+48]
    require(len(row) == 48 and row[-1] == 255, "Truncated or malformed template")
    return row


def hp(data, offset):
    return unpack_from("<H", data, offset)[0]


def points(levels):
    return min(250, 2*max(levels)+sum(levels))


def initialize(old, number, row, progress):
    """Full FF:6A37 path only. Byte 59 and other gaps retain the previous state."""
    require(len(old) == ACTIVE and len(row) == 48, "Member or template length")
    out = bytearray(old)
    out[0:4] = bytes([number])+row[:3]
    out[4:20] = bytes(16)
    health = hp(row, 3)
    value = (health & 1023) + (15*(progress >> 3) if health & 32768 else 0)
    out[20:24] = value.to_bytes(2, "little")*2
    out[24:26] = row[5:6]*2
    out[30:37] = row[6:13]

    def level(v):
        return (v & 31) + (progress >> 4 if v & 128 else 0)

    out[37:42] = bytes(map(level, row[13:18]))
    out[42:48] = bytes(6)
    out[42+(row[18] >> 5 & 3)] = level(row[18])
    out[46+bool(row[19] & 96)] = level(row[19])
    out[48] = level(row[20])
    out[26:28] = bytes([points(out[37:42])])*2
    out[28:30] = bytes([points(out[42:48])])*2
    out[49:55] = bytes([0, row[21], 0, 0, 0, row[22]])
    for offset, k in ((55, 23), (63, 27)):
        out[offset:offset+8] = row[k:k+4]+bytes([255])*4
    out[71:79] = row[31:39]
    out[79] = 0
    out[80:87] = row[39:46]
    out[87:89] = bytes(2)
    out[91:122] = bytes(31)
    return bytes(out)


def pack(member, old, progress):
    """C5:EF49. Only the leading 42 bytes are written, including saved growth progress."""
    require(len(member) == ACTIVE and len(old) == COMPACT, "Wrong reserve input size")
    data = bytearray(old)
    data[:9] = member[:2]+member[22:25]+member[26:30]
    data[9] = (member[7] & 128) | member[37]
    word = member[38] | (member[39] & 63) << 6 | (member[40] & 63) << 12 | member[41] << 18
    data[10:13] = (word & 0xFFFFFF).to_bytes(3, "little")
    k = next((n for n in range(4) if member[42+n]), 3)
    data[13] = (k << 6) | (member[42+k] & 63)
    data[14] = member[46] & 63 if member[46] else 64 | (member[47] & 63)
    data[15:17] = member[48:50]
    data[17:41] = member[55:79]
    data[41] = progress
    return bytes(data)


def restore(compact, row, progress):
    """C5:F002 followed by the non-leader path at E9FB and EB6B."""
    require(len(compact) == COMPACT and len(row) == 48 and compact[0] != 255, "Bad reserve input")
    out = bytearray(ACTIVE)
    out[:4] = compact[:2]+row[1:3]
    out[7] = compact[9] & 128
    out[20:24] = compact[2:4]*2
    out[24:26] = row[5:6]*2
    out[26:30] = compact[5:9]
    out[37] = compact[9] & 63
    word = int.from_bytes(compact[10:13], "little")
    out[38:42] = bytes(word >> shift & 63 for shift in range(0, 24, 6))
    out[42+(compact[13] >> 6)] = compact[13] & 63
    out[46+(compact[14] >> 6 & 1)] = compact[14] & 63
    out[48:50] = compact[15:17]
    out[50], out[54] = row[21:23]
    out[55:79] = compact[17:41]
    out[80:87] = row[39:46]
    delta = (progress-compact[41]) & 255
    if row[4] & 128:
        new = (hp(out, 22)+15*(delta >> 3)) & 65535
        out[22:24] = new.to_bytes(2, "little")
    for i, v in enumerate(row[13:21]):
        if not v & 128 or i in (5, 6) and not v & 31:
            continue
        offset = (37+i if i < 5 else 48 if i == 7 else (42 if i == 5 else 46)+(v >> 5 & 3))
        out[offset] = (out[offset]+(delta >> 4)) & 255
    return bytes(out)


@dataclass
class Party:
    count: int
    slots: list
    flags: bytearray
    bag: bytes
    reserve_count: int
    reserve: list
    progress: int
    seen: bytearray

    @classmethod
    def sample(cls, fields):
        count, members, flags, bag, reserve, progress, seen = fields
        require(1 <= count <= 6, "Active party size")
        data = members.to_bytes(6*ACTIVE, "big")
        packed = reserve.to_bytes(1+26*COMPACT, "big")
        return cls(count, [data[i:i+ACTIVE] for i in range(0, len(data), ACTIVE)],
                   bytearray(flags.to_bytes(48, "big")), bag.to_bytes(80, "big"), packed[0],
                   [packed[i:i+COMPACT] for i in range(1, len(packed), COMPACT)], progress,
                   bytearray(seen.to_bytes(6, "big")))

    def mark(self, number, value, *, learned=False):
        if number >= 0x29:
            return
        number = 9 if number == 32 else 18 if number >= 33 else number
        if learned:
            self.seen[number >> 3] |= 1 << (number & 7)
        offset = 24+(number >> 1)
        shift = 0 if number & 1 else 4
        self.flags[offset] = self.flags[offset] & ~(15 << shift) | (value << shift)

    def find(self, number):
        return next((i for i, s in enumerate(self.slots[:self.count])
                     if s[0] == number or number == 18 and 33 <= s[0] <= 40), None)

    def apply(self, command, image):
        """Model the observed field actions. Return service IDs in call order."""
        op, number, arg = command
        prefix = self.reserve[:27-self.count]
        ids = [r[0] for r in prefix]
        if op == 0x23:
            slot = min(arg, self.count)
            if slot == 6:
                return []
            self.slots[slot] = initialize(self.slots[slot], number, template(image, number), self.progress)
            self.mark(number, 10)
            self.count = max(self.count, slot+1)
            return []
        if op == 0x26:
            if self.count == 6 or number >= 47:
                return []
            key = 18 if 33 <= number <= 40 else number
            if key in ids:
                index = ids.index(key)
                last = ids.index(255)-1 if 255 in ids else len(ids)-1
                require(index <= last, "Reserve hole before matched ID")
                result = restore(prefix[index], template(image, key), self.progress)
                self.slots[self.count] = bytes([number])+result[1:]
                self.reserve[index] = self.reserve[last]
                self.reserve[last] = b"\xff"+prefix[last][1:]
                self.reserve_count = sum(v != 255 for v in ids)-1
                services = [3, 4]
            else:
                row = template(image, number)
                self.slots[self.count] = initialize(self.slots[self.count], number, row, self.progress)
                services = [3]
            self.mark(number, 10, learned=key not in ids)
            self.count += 1
            return services
        require(op in (0x27, 0x28, 0x29, 0x2A), "Unknown membership command")
        slot = self.find(number) if op in (0x27, 0x29) else number
        if self.count < 2 or slot is None or slot == 0 and op <= 0x28:
            return []
        require(slot < self.count, "Unsafe inactive slot")
        data = self.slots[slot]
        services = []
        if op in (0x27, 0x28):
            if 33 <= data[0] <= 40:
                data = self.slots[slot] = bytes([18])+data[1:]
            if 255 not in ids:
                return [2]
            index = ids.index(255)
            self.reserve[index] = pack(data, prefix[index], self.progress)
            self.reserve_count = sum(v != 255 for v in ids)+1
            services = [2, 4]
        self.slots.pop(slot)
        self.slots.append(bytes(ACTIVE))
        self.count -= 1
        self.mark(data[0], 0)
        return services
