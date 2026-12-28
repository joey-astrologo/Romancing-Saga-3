from copy import deepcopy
import unittest

from tools.resources import blocks, layouts, maps, records, tasks, world
from tools.resources.map_checks import grids
from tools.resources.packing import Reader


class FieldResources(unittest.TestCase):
    def test_named_fields(self):
        data = bytes.fromhex("1f0b240501a2fb0001020304ff")
        fields = records.decode(maps.actor,Reader(data))
        self.assertEqual((fields["pace"],fields["facing"],fields["interaction"]),(0,0,0xa2fb))
        self.assertEqual(records.encode(maps.actor,fields),data[:9])
        for k,v in [("pace",4),("interaction",65536),("facing",-1),("extra",0)]:
            with self.assertRaises(ValueError):
                records.encode(maps.actor,dict(fields,**{k:v}))

    def test_map(self):
        data = bytes.fromhex("80 1000f0 2000d7 010203 00001f1f 01000000 1000 ff")
        fields = records.decode(maps.descriptor,Reader(data))
        self.assertEqual(fields["actions"],[dict(command=16,argument=0)])
        self.assertEqual(records.encode(maps.descriptor,fields),data)
        unit = dict(ids=[0,1],map=fields,prefix_bytes=len(data),exits=[])
        for key,v in [("primary",0xF00100),("sections",1),("actions",[dict(command=16,argument=1)])]:
            changed = dict(unit,map=dict(fields,**{key:v}))
            with self.assertRaises(ValueError):
                maps.pack(changed,unit)
        for bad in (data[:-1],data[:3]+b"\xc0"+data[4:]):
            with self.assertRaises(ValueError):
                records.decode(maps.descriptor,Reader(bad))

    def test_map_exit(self):
        data = bytes.fromhex("65 00a0 1207")
        row = records.decode(maps.exit_record,Reader(data))
        self.assertEqual((row["selector"],row["facing"],row["arrival"]),(40,1,2))
        self.assertEqual(records.encode(maps.exit_record,row),data)
        with self.assertRaises(ValueError):
            records.encode(maps.exit_record,dict(row,destination=896))

    def test_program(self):
        data = bytes.fromhex("1200011000 0405202353 01022f140405")
        row = layouts.layout(Reader(data))
        self.assertEqual(row["commands"][0]["graphic"]["stamp"],35)
        self.assertEqual(row["commands"][1]["size"],[2,5])
        self.assertEqual(layouts.pack_layout(row),data)
        for bad in (data[:-1],data[:7]+b"\xff"+data[8:],data[:3]+b"\x04"+data[4:]):
            with self.assertRaises(ValueError):
                layouts.layout(Reader(bad))
        with self.assertRaises(ValueError):
            layouts.pair([0,1],True)

    def test_flag_terrain(self):
        data = bytes.fromhex("0400 09010010 010102 01 02 0003 ff0100")
        row = layouts.read_cells(Reader(data),4)
        self.assertEqual(grids(row,4,1),bytes([0,8,8,0,1,2,2,3]))
        self.assertEqual(layouts.pack_cells(row,4),data)
        for bad in (data[:-1],b"\x03"+data[1:],bytes.fromhex("00000102ff0000")):
            with self.assertRaises(ValueError):
                layouts.read_cells(Reader(bad),4)

    def test_stamps(self):
        data = bytes.fromhex("0000 02 ff02 0b00 01 ff03 ff1702 ff02 00ffff")
        fields = blocks.read(Reader(data))
        self.assertEqual(blocks.encode(fields),data)
        self.assertEqual(blocks.pool(fields),bytes.fromhex("02 010000 020001 020011 ffffff"))
        changed = deepcopy(fields)
        changed["stamps"][0]["tokens"][1]["literal"]["palette"] = 5
        with self.assertRaises(ValueError):
            blocks.encode(changed)
        with self.assertRaises(ValueError):
            blocks.read(Reader(data[:-1]))

    def test_actor_task(self):
        data = bytes.fromhex("1500 0500 160100 ff")
        commands = tasks.read(Reader(data))
        self.assertEqual(tasks.pack(commands),data)
        commands["commands"][1]["branch"] = 1
        with self.assertRaises(ValueError):
            tasks.pack(commands)
        for data in (b"\x16",b"\x70"):
            with self.assertRaises(ValueError):
                tasks.read(Reader(data))

    def test_region(self):
        raw = bytes([3])+bytes(range(12))+b"\xff"
        fields = records.decode(world.region,Reader(raw))
        self.assertEqual(records.encode(world.region,fields),raw)
        self.assertEqual(world.split_atlas(bytes([128])+bytes(62)+bytes([1]))[-1][-1],128)
        with self.assertRaises(ValueError):
            world.pack_request(dict(page=0,point=1),[1])
        with self.assertRaises(ValueError):
            world.join_atlas(dict(tiles=[]))
