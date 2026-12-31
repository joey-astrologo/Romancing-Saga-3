"""Point 4 staging checks using only synthetic data and the movement scripts."""
import unittest
from struct import unpack_from
import numpy as np

from . import fourth, fourth_guide, scene_checks
from .episode import face, wait


class Staging(unittest.TestCase):
    def test_stairs(self):
        def trace(program):
            point = [280,72]
            steps = []
            while program:
                if program.startswith(b"\x4e\xfe"):
                    _,_,slot,d,goal = unpack_from("<BBHBH",program)
                    self.assertEqual(slot,64)
                    axis = int(d<2)
                    sign = 1 if d&1 else -1
                    self.assertGreater((goal-point[axis])*sign,0)
                    for value in range(point[axis]+sign,goal+sign,sign):
                        point[axis] = value
                        steps.append(tuple(point))
                    program = program[7:]
                else:
                    self.assertEqual(program[:8],bytes((78,244,4,24,1,1,1,2)))
                    for i in range(24):
                        point[0] -= 1
                        point[1] += 1
                        steps.append(tuple(point))
                    program = program[8:]
            return steps
        current = fourth.Polished.temple_stairs
        lead = face(1,2)+wait(21)
        self.assertTrue(current.startswith(lead))
        path = trace(current[len(lead):])
        scene_checks.check_stairs(path)
        self.assertEqual(path[-1],(128,160))
        with self.assertRaises(ValueError):
            scene_checks.check_stairs(trace(fourth.Bells.temple_stairs))

    def test_caps_and_rims(self):
        focus = fourth.Polished.temple_tiles()
        for cx,top in [(64,48),(152,48),(240,40),(64,144),(152,144)]:
            for y in range(top,top+48):
                for x in (cx-9,cx-1,cx,cx+8):
                    self.assertIn((x//8,y//8),focus)
        self.assertTrue({(11,21),(11,22),(29,16)}<=focus)

    def test_lower_bell_colors(self):
        grass, gold = (13,14,5), (26,24,10)
        rgb = np.full((192,160,3),grass,dtype="u1")
        mask = np.zeros(rgb.shape[:2],bool)
        for x,y in ((152,48),(64,144),(152,144)):
            mask[y+2:y+5,x-1:x+1] = True
            mask[y+5:y+8,x-2:x+2] = True
        # A matching silhouette alone must not pass with grass on the tip.
        with self.assertRaisesRegex(ValueError,"grass colors"):
            scene_checks.temple_reference(rgb,mask)
        rgb[48:56,56:72] = gold
        before = rgb.copy()
        scene_checks.temple_reference(rgb,mask)
        changed = np.any(rgb!=before,axis=2)
        self.assertEqual(changed.sum(),36)
        np.testing.assert_array_equal(changed[144:],mask[144:])
        self.assertTrue((rgb[changed]==gold).all())

    def test_diagnostic_is_disposable(self):
        template = bytes.fromhex("c99a03d019e08000c99803d024e00001")
        symbols = dict(CheckTemple=0,TempleRoom=8,InFront=27)
        flat = scene_checks.foreground_copy(template,symbols)
        for offset in (5,13):
            self.assertEqual(flat[offset],0x82)
            self.assertEqual(offset+3+unpack_from("<h",flat,offset+1)[0],27)
            self.assertEqual(template[offset],0xe0)
        with self.assertRaises(ValueError):
            scene_checks.foreground_copy(bytes(16),symbols)

    def test_capture_steps(self):
        for _,key,frames,opening,_ in fourth_guide.TRACKS:
            self.assertIn(key,("boy-away","woods-away"))
            self.assertIn(opening,frames)
            self.assertGreater(len(frames),1)
