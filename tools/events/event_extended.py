"""Japanese Rev 1 extended commands for the byte archive only.

The format covers bytes after the 4F selector. An operand width is not a
window model, a guarantee of linear execution, or permission to relocate.
"""
import struct

from ..cartridge import require as check, sha

TABLE = 0x3B36
GATES = (0x4F42,)
TRANSFERS = (0x4F16,)

# Selector, struct format, C0 entry, exclusive limit and Rev 1 handler digest.
# See the translation project’s docs/event-extended.md for operand fetches and shared exit paths.
HANDLERS = {
    0x4F00: ("B",0x1D05,0x1D4E,"ccad55cd4221cfea2c0dc26e2c8619b68c6d7463082e03a9d4ce9825a3b9418c"),
    0x4F02: ("B",0x1E17,0x1E5D,"5879a784db02305b86365e251ad4bbb645da8a21fa54cb90f11c9ef2e160cc1f"),
    0x4F03: ("BB",0x1C9F,0x1CD1,"a1199b4d2bbe92c04fc7c86f6a658a3a2b00b365de1d82c30e821bbfd8d829fe"),
    0x4F10: ("",0x29A1,0x29B9,"8f75bfdcaba0cd2f714a36052aac8746cbb7f42c410944ed094f5f5a9dfc777b"),
    0x4F11: ("",0x30A3,0x30B4,"832a559639c9548805372f62cdbb701a8d242e72538a7566125d9b6c1da637ae"),
    0x4F12: ("B",0x3149,0x3188,"d13e58f0fbc6aa5fa48a23d0e8bc95a8c7d386a2d9fb7c8568d42a3f3165da99"),
    0x4F16: ("B",0x2EED,0x2F14,"2de0151e1582447948283df9178d2ecd8e7f42c8923499d5d3aca3e5e187025c"),
    0x4F18: ("B",0x1DA0,0x1E17,"f5c62639b95a442d48e49303887ef1b0ca9f090340ce5ad412ab128c4600e99d"),
    0x4F20: ("BB",0x287D,0x289B,"0cf9fb6b68ecc866fe774b727d9c3b5306f27fe43b1fa41ed9ee1a5535d10a37"),
    0x4F41: ("B",0x22C0,0x22D8,"92042f20ba5da511890aab083becefb09f927e6846c94b120a1ca9a88e9c968e"),
    0x4F42: ("",0x2AF3,0x2B27,"ca21755a8ca98b9cde9f909db337ee832fd1da682d66937963e4450c1f440be9"),
    0x4F4A: ("",0x24C7,0x24D6,"804d803630b39d5aafc841fb443a90c59e22d9381b33177dfe7a9c2f96c51c41"),
    0x4F4D: ("<H",0x22D8,0x2302,"bd496e427a6ed61f8c964e1a3a7d6fed403ce6cb61c114df0f40427748e96717"),
    0x4F57: ("B",0x2BEE,0x2C36,"4726fbc69ec884cb64c69552fe17ab3e3cea61be7489e6eb3c50944ed68a4246"),
}

# Pin the indexed dispatch, cursor updates, branch destinations and helpers
# shared by these entries. The branch-only and buffer exits are noncontiguous.
PATHS = (
    # Primary dispatcher, common next byte, extended dispatcher
    (0x1BC6,0x1BDD,"3fdc125ffd71015f1ac706905b6f0913064c3542b49711a9fc7524ee4486b422"),
    (0x1C7A,0x1C8C,"8fc5449ebdd68c775a32639340fcfcd17b501164619763515ebca58875d4feee"),
    (0x1C8F,0x1C9F,"9be021ca913e40942bb64f41e2347679d5fdfcb0261a655d901ac538cb5ab6d7"),
    # 4F16 random range and event transfer
    (0x0733,0x0778,"9907b807dfbdeb1c6d7441d2219bbd072912ab2872c414551c9d3ae9d67576f3"),
    (0x1B4C,0x1B8F,"60ecdc0dbbed45cc8a6ec30c374ae32258039486ac7f954a2fc0ef3d0e42e50f"),
    # 4F42 two entry points and 4F57 inventory or equipment success
    (0x2B66,0x2B85,"7a295d6c0cbb5f45cb9bb4686edd96009e51bbd0ee2385972ca2f2697bcad081"),
    (0x2BD9,0x2BEE,"13007892c613f246cd078a54827be1193dd67ef1eefb85ccc57e2b24a0dee425"),
    (0x2DB3,0x2DD5,"d77446e4c26a0a8cdd24e957dff71e42839d51d683f7d2334f147d13dd1d9c85"),
    # 4F11 name lookup, buffered return and numeric conversions
    (0x30EA,0x30FD,"5dbd058a3e62f2c741301b132652e68b98263cd7310a26dffd4fdb17637e55ab"),
    (0x3126,0x3149,"4b1c6c894cb6d2b5e2b519e61275ac03bdfb25faf4aa100ef73c46bd9cb6be2a"),
    (0x3245,0x327F,"806cac20dae8770100b71f7f55df13a7de39eaf29a4606c38445188d1a96b2f8"),
    (0x3503,0x3562,"e8b9c1c0940f61fbf7575b3443d128e553cdcc7c2129633850e5fcfec4bf8eb2"),
    (0x3A88,0x3AD6,"38958f3f3988c56757718b14c34bd30332b5b9d3c093c8717cba7c3efec6210b"),
    # 4F41, 4F4A and 4F4D display services
    (0x06D6,0x06E7,"6158ecfac9eee3add649e19fe2b40b76178671810e23d23689d08f3509b7fd2b"),
    (0x06F4,0x0714,"79e4b188ddefb6ba5687292b1b77603c47d9c60fb860da100b7a839b69a7d0fa"),
    (0x0999,0x0A1F,"bacc75f1eb0cb0c1830d1dcb0f2398c3abe523c3f9908d0917c5d1ae61c8adb9"),
)


def forms(rom):
    """Return a fresh archive format mapping after checking interpreter evidence."""
    check(rom[TABLE-2:TABLE]==b"\x8f\x1c","Changed 4F dispatch pointer")
    for start,end,expected in PATHS:
        check(sha(rom[start:end])==expected,f"Changed extended path at C0:{start:04X}")
    result = {}
    for code,(fmt,start,end,expected) in HANDLERS.items():
        entry = TABLE+2*(code&255)
        check(rom[entry:entry+2]==struct.pack("<H",start),f"Changed {code:04X} pointer")
        check(sha(rom[start:end])==expected,f"Changed {code:04X} handler")
        result[code] = fmt
    return result
