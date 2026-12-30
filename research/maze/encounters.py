"""Translate pinned managed groups into local SFC parameter and profile rows."""
from struct import pack
from research import managed,require

SCRIPTS = (*range(6545,6563),6576,6577)


def install(cart,tables=None):
    if tables is None:
        tables = managed.extract()[0]
    # Indexed by eventBattle-1. Fixed 32 byte records in one bank. Never
    # change a normal FE encounter, a global enemy profile or a drop table.
    rows = bytearray(33*32)
    profiles = bytearray()
    cart.encounters = {}
    for script in SCRIPTS:
        encounter = script-6400
        row = tables['sp_battle_data'][encounter]
        slots = {int(k):v for k,v in tables['orders'][script]['enemies'].items()}
        ids = [v for _,v in sorted(slots.items())]
        require(row[0]==script and len(ids) in (1,3,4) and set(slots)<=set(range(5)),
                "Unexpected managed encounter")
        if script>=6576:
            enemy, = ids
            require(enemy==(252,91)[script-6576],"Boss index")
            group = bytes((4,255,17,0,0,255))+pack('<H',enemy)
            p = 0x3e3f8b+25*enemy
            data = bytearray(cart.stock[p:p+25])
            ref = tables['monster_base_data'][enemy]
            data[4:17] = pack('<H11B',*ref[7:19])
            profiles.extend(data)
        else:
            # SFC roster slots must be contiguous. Preserve source order
            # including followers in sparse slot four. Use native navigation.
            layout = 2 if len(ids)==4 else 4
            group = bytes((17,255,17,0,0,255,len(ids)))+pack('<'+'H'*len(ids),*ids)+bytes((layout,255))
        i = 32*(encounter-145)
        require(len(group)<=32,"Group record overflow")
        rows[i:i+len(group)] = group
        cart.encounters[encounter] = dict(script=script,slots=slots,ids=ids)
    groups = cart.put(rows,"episode groups")
    bosses = cart.put(profiles,"episode profiles")
    return dict(Groups=groups&65535,GroupBank=groups>>16,
                Bosses=bosses&65535,BossBank=bosses>>16)
