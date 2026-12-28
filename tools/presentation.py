"""C1 combat presentation dispatch. Script, descriptor and indexed effects are distinct."""
from struct import unpack_from

from .cartridge import require
from .effect_tables import method_slot


def check_jump(rom, pc, x, y, handler, descriptor, param, start, control, actor):
    require(0 <= y < 31*60 and y % 31 == 0 and control & 128, "Inactive presentation track")
    offset = (0x2A0000 if control & 16 else 0x290000)+start
    opcode = rom[offset]
    require(unpack_from("<H", rom, offset+1)[0] == param, "Presentation parameter mismatch")
    if pc == 0xC13ADE:
        require(x == opcode*4 and unpack_from("<HH", rom, 0x1B2CB+x) == (handler, descriptor),
                "Presentation script or descriptor mismatch")
        flags = descriptor & 255
        require(not ((flags & 1 and actor & 128) or (flags & 2 and not actor & 128)),
                "Presentation command bypassed its side test")
        return opcode
    require(pc == 0xC165AC, "Unknown effect dispatch")
    require(opcode in (170, 171), "Missing parent presentation opcode")
    p = (0x165AF if opcode == 170 else 0x1662B)+((param & 252) >> 1)
    base = unpack_from("<H", rom, p)[0]
    require(x == method_slot(opcode, param, base) and unpack_from("<H", rom, 65536+x)[0] == handler,
            "Effect subcommand mismatch")
    return x


def check(rows, rom, starts):
    observations = {}
    pending = None
    for _, key, *args in rows:
        if key == "arrived":
            require(args == [pending, pending], "Unexpected next handler")
            pending = None
        if key != "presentation":
            continue
        require(pending is None, "Unconfirmed jump")
        pc, _, _, handler = args[:4]
        selector = check_jump(rom, *args)
        target = 0xC10000+handler
        require(target in starts and (pc, selector) not in observations, "Unconfirmed presentation target")
        observations[pc, selector] = target
        pending = target
    require(pending is None, "Last jump has no observed destination")
    require({p for p, _ in observations} == {0xC13ADE, 0xC165AC}, "Incomplete presentation dispatch")
    return sorted((p, i, t) for (p, i), t in observations.items())
