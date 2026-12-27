"""Independent WLA round trip of the complete instruction matrix."""
import tempfile
from pathlib import Path

from tools.cartridge import BASE, require
from tools.pilot import reassemble
from tools.flow import OPS, Graph, Instruction, State, length


def corpus():
    image = bytearray(65536)
    instructions = {}
    for width in (0, 1):
        for code in range(256):
            pos = 0x1000 + width*0x1000 + code*8
            op, _, mode = OPS[code].partition(" ")
            size = length(mode, State(0, width, width))
            # Small and large operands test forced absolute/long modes.
            value = (0x34 if width else 0x567834) & ((1 << (8*(size-1)))-1)
            if mode in ("rel", "far"):
                value = 1
            image[pos] = code
            image[pos+1:pos+size] = value.to_bytes(size-1, "little")
            instructions[BASE+pos] = Instruction(BASE+pos, op, mode, size, value)
    return Graph(instructions, {}, set(), set(), {}), image


if __name__ == "__main__":
    graph, image = corpus()
    require(len(graph.instructions) == 512, "Incomplete opcode corpus")
    for pos, disp in ((0x0400, 0x8000), (0xF000, 0x7FFF), (0xFFFC, 8), (0x0002, 0xF0)):
        short = disp < 256
        size = 2 if short else 3
        image[pos] = 0x80 if short else 0x82
        image[pos+1:pos+size] = disp.to_bytes(size-1, "little")
        graph.instructions[BASE+pos] = Instruction(BASE+pos, "bra" if short else "brl",
                                                  "rel" if short else "far", size, disp)
    with tempfile.TemporaryDirectory() as tmp:
        reassemble(graph, image, Path(__file__).resolve().parents[1], Path(tmp))
    print("PASS 256 opcodes × 2 widths, four bank wraps, exact WLA listings and bytes")
