"""Private subroutine comparisons, separate from controller or story observations."""
from collections import Counter
from copy import deepcopy
import json

from ..cartridge import require, sha
from . import streams
from .packing import Reader, read_lz
from .probe import execute


def differences(image, unit, fields, allowed):
    """Encode a fixed-size private experiment. No write access to the matching link."""
    original = unit.pack(unit.fields)
    require(image[unit.start:unit.end] == original, "Wrong original unit")
    edited = unit.pack(fields)
    changes = [(unit.start+i, a,b) for i,(a,b) in enumerate(zip(original,edited)) if a != b]
    require(changes and {p for p, _, _ in changes} == set(allowed), "Unsafe resource edit")
    candidate = bytearray(image)
    for p, _, b in changes:
        candidate[p] = b
    digest = sha(candidate)
    for p, a, _ in changes:
        candidate[p] = a
    require(candidate == image and unit.pack(unit.fields) == original, "Failed resource rollback")
    return changes, digest


def interleave(lanes):
    n = len(lanes)
    require(n in (2,4), "Invalid number of lanes")
    length = len(lanes[-1])*n
    data = bytearray(length)
    for i, lane in enumerate(lanes):
        for k, b in enumerate(lane):
            p = k//8*n*8 + (i//2)*16 + k%8*2 + i%2
            if p < length:
                data[p] = b
    return bytes(data)


def stream_case(p, fields):
    bank = (p>>16)+192
    if "decoded" in fields:
        data = streams.expand(fields["decoded"])
        call = f"lda.w #$7E{bank:02X}\nldx.w #${p & 65535:04X}\nldy.w #$2000\njsl.l $C40008"
        return (call, 0x2000, len(data)), data
    planes = [streams.expand(v) for v in fields["planes"]]
    data = interleave(planes)
    dp = 0x96 if bank == 0xEB else 0x5B
    call = (f"ldx.w #${p & 65535:04X}\nstx.b ${dp:02X}\nsep #$20\n"
            f"lda.b #${bank:02X}\nsta.b ${dp+2:02X}\n")
    if bank == 0xEB:
        call += "jsl.l $FF5A86"
    else:
        call += "lda.b #$7F\npha\nplb\nldx.w #$0000\njsr.w "
        call += "$244A" if len(planes)==2 else "$235F"
    return (call, 65536, len(data)), data


def dependent(image, seed):
    asm = f"""ldx.w #$2FFE
lda.w #${seed*257:04X}
Fill{seed}:
sta.l $7E52B6,x
dex
dex
bpl Fill{seed}
lda.w #$7ED8
ldx.w #$F400
ldy.w #$52B6
jsl.l $C40008"""
    prior = bytes([seed])*0x3000
    stream = Reader(image, streams.CONDITIONAL)
    data, plan = read_lz(stream, len(prior), prior)
    require(stream.p == 0x190074 and len(data) == 0x2D03 and
            sum(not d for _,d,_ in plan["copies"]) == 42, "Unexpected D8 overrun")
    return (asm, 0x52B6, len(prior)), data+prior[len(data):]


def check_streams(image, output, refresh=False):
    folder = output/"resources/codec"
    units = list(streams.extract(image))
    tests = [stream_case(u.start, u.fields) for u in units]
    tests += [dependent(image, seed) for seed in (0x55,0xAA)]
    cases, expected = zip(*tests)
    actual = execute(image, 0xC3, cases, folder/"stock", refresh)
    cursor = 0
    for i, block in enumerate(expected):
        data = actual[cursor:cursor+len(block)]
        require(data == block, f"WRAM unpack mismatch {i} at {cursor:06X}, {sha(data)} vs {sha(block)}")
        cursor += len(block)

    # First run is a repeat. Recolor that plane row group without changing a command or size.
    unit = next(u for u in units if u.start == 0x196C00)
    fields = deepcopy(unit.fields)
    plane = bytearray(streams.expand(fields["planes"][0]))
    n = image[unit.start]+1
    require(2 <= n <= 128 and len(set(plane[:n])) == 1, "Expected a repeat")
    plane[:n] = bytes([plane[0]^1])*n
    fields["planes"][0] = streams.compressed(plane)
    changes, digest = differences(image, unit, fields, [unit.start+1])
    case, altered = stream_case(unit.start, fields)
    before = stream_case(unit.start, unit.fields)[1]
    require([i for i,pair in enumerate(zip(before,altered)) if pair[0]!=pair[1]] == list(range(0,2*n,2)),
            "Unexpected plane edit")
    require(execute(image, 0xC3, [case], folder/"edit", refresh, changes) == altered,
            "Edited repeat disagrees with native decoder")
    report = dict(units=Counter(u.family for u in units), stored=sum(u.end-u.start for u in units),
                  probes=len(tests), wram=len(actual), digest=sha(actual),
                  conditional_difference=sum(x!=y for x,y in zip(*expected[-2:])),
                  edit=dict(key=unit.key, changed=len(changes), wram=n, sha256=digest, rollback=sha(image)))
    (folder/"report.json").write_text(json.dumps(report,sort_keys=True,indent=2)+"\n")
    print(f"PASS {len(units)} streams, D8:F400 twice and {unit.key} reversible edit")


def render_menu(address, glyphs):
    """Call RenderMenuString in native mode with blank high plane."""
    n = len(glyphs)
    require(1 <= n <= 255 and 0 <= address < 0x10000, "Bad menu fixture")
    start = f"""sep #$20
lda.b #$7E
pha
plb
lda.b #$FD
sta.b $77
rep #$20
lda.w #${address:04X}
sta.b $75
stz.b $0A
lda.w #${n:04X}
sta.b $06
ldx.w #${64*n-2:04X}
Clear{address}:
stz.w $2B28,x
dex
dex
bpl Clear{address}
jsr.w $DE03"""
    expected = bytearray(n*64)
    for i, block in enumerate(glyphs):
        require(len(block)==32, "Bad glyph")
        expected[64*i:64*i+64:2] = block
    return (start,0x2B28,len(expected)), bytes(expected)


def check_fonts(image, output, refresh=False):
    from . import font, text
    folder = output/"resources/fonts"
    units = list(font.extract(image))
    def characters(edited=None):
        result = {}
        for u in units:
            if u.family == "JapaneseFont":
                fields = edited[1] if edited and edited[0]==u.key else u.fields
                for g in fields["glyphs"]:
                    result[g["letter"]] = font.bitmap(g["rows"][:8])+font.bitmap(g["rows"][8:])
        return result

    glyphs = characters()
    records = list(text.extract(image))
    cases, expected = [], []
    for u in records:
        if u.family == "MenuAlphabet" or u.family == "MenuStrings" and u.slot in range(31,37):
            cells = []
            for token in u.fields["tokens"]:
                if isinstance(token,str):
                    cells.extend(glyphs[c] for c in token)
                else:
                    p = 0x2DC240+int(token["op"].split("_")[1])*64
                    # RenderMenuGlyph's loop writes 64 alternate bytes, overlapping the next cell.
                    cells.append(image[p:p+64:2])
            case, data = render_menu(u.start & 65535,cells)
            cases.append(case)
            expected.append(data)
    require(len(cases)==8 and sum(len(v) for v in expected)==257*64, "Keyboard pages or label counts")
    require(execute(image,0xC5,cases,folder/"stock",refresh)==b"".join(expected), "Menu glyph staging mismatch")

    # A bounded rename and a one-pixel change exercise separate inputs of the same reader.
    label = next(u for u in records if u.family=="MenuStrings" and u.slot==31)
    run = label.fields["tokens"][0]
    stock, original = render_menu(label.start & 65535, [glyphs[c] for c in run])
    replacement = run[1]+run[1:]
    edits, _ = differences(image,label,dict(tokens=[replacement]),[label.start])
    _, changed = render_menu(label.start & 65535, [glyphs[c] for c in replacement])
    require(changed != original and changed[64:] == original[64:] and
            execute(image,0xC5,[stock],folder/"slot",refresh,edits)==changed, "Menu text edit mismatch")
    strip = units[0]
    fields = deepcopy(strip.fields)
    require(fields["glyphs"][1]["letter"] == run[0], "Unexpected first keyboard cell")
    rows = fields["glyphs"][1]["rows"]
    rows[0] = ("." if rows[0][0]=="#" else "#")+rows[0][1:]
    edits, _ = differences(image,strip,fields,[strip.start+16])
    other = characters((strip.key,fields))
    _, changed = render_menu(label.start & 65535, [other[c] for c in run])
    require(sum(a!=b for a,b in zip(original,changed))==1 and
            execute(image,0xC5,[stock],folder/"pixel",refresh,edits)==changed, "Menu font edit mismatch")
    report = dict(tested_cells=257, staging=sha(b"".join(expected)), edits=[label.key,strip.key], rollback=sha(image))
    (folder/"report.json").write_text(json.dumps(report,sort_keys=True,indent=2)+"\n")
    print("PASS menu alphabets, both keyboards, one private label and one font pixel")


def check_all(image, output, refresh=False):
    from ..events import selection, symbolic
    symbolic.check(image,output)
    from . import army_checks, audio_checks, film_checks, market_checks, residual_checks
    from . import combat_checks, gear_checks, graphics_checks, map_checks, party_checks, picture_checks
    for check in (check_streams,check_fonts,picture_checks.check,picture_checks.check_actors,
                  graphics_checks.check,map_checks.check,combat_checks.check,gear_checks.check,party_checks.check,
                  selection.check,market_checks.check,army_checks.check,film_checks.check,audio_checks.check,residual_checks.check):
        check(image,output,refresh)
