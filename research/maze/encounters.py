"""Translate pinned managed groups into local SFC parameter and profile rows."""
from struct import pack
from research import managed,require

SCRIPTS = (*range(6545,6563),6576,6577)


SECOND = (*range(6563,6576),6578,*range(6583,6588))


THIRD = (6579,*range(6588,6599),*range(6620,6624),*range(6645,6650))


FOURTH = (*range(6496,6509),6580,*range(6650,6654),6655)


def install(cart,tables=None,placement=None,second=False,third=False,fourth=False,summit=False):
    if tables is None:
        tables = managed.extract()[0]
    # Indexed by eventBattle-1. Fixed 32 byte records in one bank. Never
    # change a normal FE encounter, a global enemy profile or a drop table.
    rows = bytearray((111 if fourth else 105 if third else 43 if second else 33)*32)
    profiles = bytearray()
    cart.encounters = {}
    require(not summit or (second and third and fourth),"Summit needs earlier profiles")
    scripts = (SCRIPTS+(SECOND if second else ())+(THIRD if third else ())+
               (FOURTH if fourth else ())+((6581,) if summit else ()))
    for script in scripts:
        encounter = script-6400
        row = tables['sp_battle_data'][encounter]
        slots = {int(k):v for k,v in tables['orders'][script]['enemies'].items()}
        ids = [v for _,v in sorted(slots.items())]
        require(row[0]==script and len(ids) in (1,2,3,4) and set(slots)<=set(range(5)),
                "Unexpected managed encounter")
        boss = 6576<=script<=6581
        if boss:
            enemy, = ids
            require(enemy==(252,91,43,219,169,12)[script-6576],"Boss index")
            group = bytes((4,255,17,0,0,255))+pack('<H',enemy)
            p = 0x3e3f8b+25*enemy
            data = bytearray(cart.stock[p:p+25])
            ref = tables['monster_base_data'][enemy]
            hp = ref[7]
            if script==6581:
                from .vitality import LIMIT
                require(hp==66666 and ref[20:24]==[160,163,2,5],"Yama profile changed")
                hp = LIMIT
            data[4:17] = pack('<H11B',hp,*ref[8:19])
            if script>=6578:
                data[17:19] = bytes(ref[20:22])
            if script>=6579:
                data[3] = ref[22] | (ref[23]<<5)
            profiles.extend(data)
        elif script==6649:
            require(ids==[28],"Unexpected lone enemy")
            group = bytes((4,255,17,0,0,255,28,0))
        else:
            # SFC roster slots must be contiguous. Preserve source order
            # including followers in sparse slot four. Use native navigation.
            layout = {2:7,3:4,4:2}[len(ids)]
            group = bytes((17,255,17,0,0,255,len(ids)))+pack('<'+'H'*len(ids),*ids)+bytes((layout,255))
        # The fourth set wraps into a previously vacant strip, 199..211.
        i = 32*((encounter+103 if encounter<145 else encounter)-145)
        require(len(group)<=32,"Group record overflow")
        rows[i:i+len(group)] = group
        if placement and not boss and script!=6649:
            coords = placement(cart.stock,encounter,ids)
            # Byte 17 signals a private layout. Bytes 18 onward are the
            # inclusive corners consumed by the stock bounds builder.
            require(len(group)<=17 and len(coords)<=10,"Layout row overflow")
            rows[i+17] = len(coords)
            rows[i+18:i+18+len(coords)] = coords
        cart.encounters[encounter] = dict(script=script,slots=slots,ids=ids)
    groups = cart.put(rows,"episode groups")
    bosses = cart.put(profiles,"episode profiles")
    return dict(Groups=groups&65535,GroupBank=groups>>16,
                Bosses=bosses&65535,BossBank=bosses>>16)
