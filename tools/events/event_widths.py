"""Additional Rev 1 operations for unedited archives only."""
from ..cartridge import require as check, sha


def forms(rom):
    # Below $10, including $0F, the dispatcher loads a full pair.
    # It calls AF91, increments the script cursor twice, then calls B013.
    check(sha(rom[0x1bc6:0x1c18])=="efb1444c0f30d36f2739bdaa85107207f0dbb18a54350c61c779db10862797d3",
        "Changed low-pair dispatcher")
    # $3D reads an address, swaps bytes, loads bank $7E and masks to eight bits.
    check(rom[0x3b10:0x3b12]==b"\x7b\x33" and
          sha(rom[0x337b:0x33ac])=="5f33a67b1674d8c00205861f8607555cecd6d39ed44ac30ce3d57f3ef0332629",
          "Changed byte substitution")
    # $47 reads an existing value and jumps to the single-byte advance.
    check(rom[0x3b24:0x3b26]==b"\x47\x30" and
          sha(rom[0x3047:0x3051])=="4bee9d3208f1a4db296d5a52e5586dba52062e0dc81e641747ad26b9ab155428" and
          sha(rom[0x1c7a:0x1c7e])=="d697e4d0095d23713ecf6a2021381aa1b48017ec1c22ca91dbdd67c0c5728027","Changed single-byte operation")
    return {0x0f:"B",0x3d:">H",0x47:""}
