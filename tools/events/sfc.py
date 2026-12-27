"""Rev 1 cumulative event ends. Bank tails have separate owners."""
from functools import lru_cache
import struct
from ..cartridge import BANK, SHA256, require, sha

BANKS = (0x3A0000, 0x3B0000, 0x3C0000)
SLOTS = 1024
TABLE = 2 * SLOTS


@lru_cache(maxsize=1)
def _verified_bytes(rom):
    return sha(rom) == SHA256


def rev1(rom):
    # Menu fragments share a single image. Mutable test inputs must always
    # be fingerprinted again, even if they passed on an earlier call.
    return _verified_bytes(rom) if type(rom) is bytes else sha(rom) == SHA256


def event_ranges(rom):
    for i, bank in enumerate(BANKS):
        base = start = bank + TABLE
        for slot, word in enumerate(struct.unpack_from("<1024H", rom, bank)):
            end = base + word
            require(start <= end <= bank + BANK, f"Invalid end at {bank+2*slot:06X}")
            yield i*SLOTS + slot, bank + 2*slot, start, end
            start = end
