"""Complete direct and indexed populations for C4:0527, FF:5A8A and the army plane readers."""
from base64 import b64decode, b64encode
from functools import partial
from struct import unpack_from

from ..cartridge import require
from .archive import Unit
from .packing import Reader, longest, pack_lane, pack_lz, read_lane, read_lz


# Assembly callsites, file offsets. Validate immediate loads independently.
SCENES = {
    "PrepareAtlasVideo": (0x50385,), "UnpackExtraAtlasLayers": (0x503D1,0x50414),
    "UploadMenuVideo": (0x5324F,), "OpenBattlePrep": (0x5B291,), "LoadTournamentBoard": (0x5C08E,),
    "LoadFirstScene": (0x2A824A,0x2A8262,0x2A827A,0x2A8292,0x2A82BD),
    "LoadSecondScene": (0x2A8FB8,0x2A8FD9,0x2A8FF1,0x2A9009,0x2A9021,0x2A9039,0x2A9057),
    "LoadMovieWipe": (0x2A9D21,),
    "LoadThirdScene": (0x2A9FB0,0x2A9FC8,0x2A9FE0,0x2A9FF8,0x2AA010,0x2AA028,0x2AA040),
}
TRADE = {
    "LoadNegotiationTiles":0x47852, "LoadTradeDashboard":0x47BE9, "LoadTradeTargetList":0x49AAF,
    "ShowAcquisitionTerms":0x49CA4, "CancelAcquisition":0x49DCD, "OpenTradeChallenge":0x4A873,
    "OpenParticipants":0x4AF16, "OpenQualifiedFirms":0x4B3B4,
}
TITLE = (0x3F3F13,0x3F402C,0x3F408B,0x3F40C7,0x3F4103,0x3F4277,0x3F438A,0x3F56D1,0x3F5700,
         0x3F573A,0x3F577E,0x3F58E5,0x3F5975,0x3F5F60,0x3F5FBA,0x3F6067,0x3F60A2,0x3F60CB,
         0x3F60FA,0x3F614F,0x3F6160,0x3F6182,0x3F61A4,0x3F61C6,0x3F61E8,0x3F620A,0x3F657B)
CONDITIONAL = 0x18F400


def lz_sources(image):
    roots = {}

    def add(p, reader):
        roots.setdefault(p, set()).add(reader)

    for reader, calls in SCENES.items():
        for pc in calls:
            ins = image[pc-11:pc+4]
            require(ins[0] == 0xA0 and ins[3] == 0xA2 and ins[6:10] == bytes.fromhex("a97eeba9")
                    and ins[10] in (0xD8,0xD9,0xEA,0xED) and ins[11:] == bytes.fromhex("220800c4"),
                    "Changed long unpack call")
            add(((ins[10]-192)<<16)+int.from_bytes(ins[4:6],"little"), reader)
    for reader, pc in [*TRADE.items(), ("LoadTradeDashboard", 0x47C25)]:
        ins = image[pc-9:pc+3]
        require(ins[:4] == bytes.fromhex("a9ed7ea2") and ins[6] == 0xA0 and ins[9:] == bytes.fromhex("202705"),
                "Changed local unpack call")
        add(0x2D0000+int.from_bytes(ins[4:6],"little"), reader)
    for p in range(0x49932,0x4994A,4):
        address, banks = unpack_from("<HH",image,p)
        require(banks == 0x7EED, "Bad report map bank")
        add(0x2D0000+address,"UnpackTradeReportMap")
    for offset in unpack_from("<5H",image,0x2A0000):
        require(offset < 0x480, "Bad menu graphic offset")
        add(0x2A0080+offset,"LoadMenuGraphic")
    require(len(roots) == 43 and CONDITIONAL in roots, "Unexpected LZ source set")
    return roots


def plane_sources(image):
    title = set()
    for pc in TITLE:
        p = pc-int(image[pc-1] == 0x5A)
        require(image[p-11] == 0xA9 and image[p-8:p] == bytes.fromhex("8596e220a9eb8598") and
                image[pc:pc+3] in (bytes.fromhex("208a5a"),bytes.fromhex("22865a")),
                "Changed FF plane source")
        title.add(0x2B0000+unpack_from("<H",image,p-10)[0])
    require(len(title) == 18, "Title stream population")
    for i, p in enumerate(sorted(title)):
        yield "TitlePlanes", i, p, 4, "UnpackFourPlanes"
    for i, p in enumerate(unpack_from("<19H",image,0x390000)):
        yield "RegionPlanes", i, 0x390000+p, 2, "LoadRegionPage"
    army = unpack_from("<12H",image,0x39B000)
    for i, p in enumerate(army[:-1]):
        yield "ArmyPlanes", i, 0x39B018+p, 2, "LoadArmyMap"
    require(0x39B018+army[-1] == 0x39D69D, "Army final boundary")
    require(unpack_from("<2H",image,0x2FE000) == (0,0x183B), "Ending plane directory")
    for i,(p,n) in enumerate(((0x3AFD80,2),(0x3AFEC0,4),(0x2FF900,4),(0x2FE010,4))):
        yield "CaptionPlanes", i, p, n, "LoadCaptionScene"
    yield "RegionOverlay", 0, 0x196C00, 2, "ResetRegionOverlay"
    yield "RegionOverlay", 1, 0x196D00, 4, "LoadRegionView"


def compressed(data):
    return b64encode(data).decode("ascii")


def expand(text):
    return b64decode(text,validate=True)


def encode_lz(fields, size):
    raw = expand(fields["decoded"])
    require(len(raw) == size, "Changed output length")
    plan = longest(raw)
    # Only an equal-length final match can require a packing hint.
    if fields["last_distance"] is not None:
        require(plan["copies"] and sum(plan["copies"][-1][::2]) == size, "Unexpected final distance")
        plan["copies"][-1][1] = fields["last_distance"]
    return pack_lz(raw, plan)


def encode_planes(fields, sizes):
    planes = [expand(v) for v in fields["planes"]]
    require(list(map(len, planes)) == sizes, "Changed plane geometry")
    return b"".join(pack_lane(v) for v in planes)


def extract(image):
    for p, readers in sorted(lz_sources(image).items()):
        if p == CONDITIONAL:
            continue
        stream = Reader(image,p)
        data, plan = read_lz(stream)
        greedy = longest(data)
        hint = None
        if greedy != plan:
            hint = plan["copies"][-1][1]
            greedy["copies"][-1][1] = hint
            require(greedy == plan, f"Unexpected LZ variant at {p:06X}")
        fields = dict(decoded=compressed(data), last_distance=hint)
        yield Unit("SharedLz", p, p, stream.p, fields, partial(encode_lz, size=len(data)),
                   ("UnpackSharedStream", *sorted(readers)), "5B")
    for family, i, p, n, owner in plane_sources(image):
        stream = Reader(image,p)
        planes = [read_lane(stream)[0] for _ in range(n)]
        sizes = list(map(len, planes))
        require(sizes == ([2050,2048,2048,2048] if p == 0x2FE010 else [sizes[0]]*n)
                and sizes[-1] and not sizes[-1]%8, "Unequal or incomplete planes")
        fields = dict(planes=[compressed(v) for v in planes])
        readers = (owner,) if owner == "UnpackFourPlanes" else (owner,"DecodeArmyTwoPlanes" if n == 2 else "DecodeArmyFourPlanes")
        yield Unit(family, i, p, stream.p, fields, partial(encode_planes, sizes=sizes), readers, "5B")
