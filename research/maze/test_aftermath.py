"""Offline guards for the story link and its private starts."""
from types import SimpleNamespace
import unittest
from unittest.mock import patch

from . import aftermath as story, aftermath_checks as tests, aftermath_guide, aftermath_run
from .episode import END, assign


class StoryTests(unittest.TestCase):
    def test_parts(self):
        self.assertEqual(len(set(story.KEYS)),19)
        self.assertEqual(len(set(story.CLUES)),8)
        self.assertIn("Naj",story.CLUES[4])
        self.assertEqual(len(aftermath_guide.HELP),14)
        self.assertEqual(len(tests.GATES),4)
        self.assertTrue(all(len(story.dialogue.line(s)) for s in ("Punch him.","Walk away.")))

    def test_speaker(self):
        sample = {1:"[*sarah]Boy[*endsarah][*julian]Sarah[*endjulian]",
                  2:"[*female]she[*endfemale][*male]he[*endmale]",
                  3:"[*member $00] and party",4:"[*member $00]",5:"[*missing]"}
        with patch.object(story,"source",return_value=sample):
            self.assertEqual(story.text(1,2),"Boy")
            self.assertEqual(story.text(1,0),"Sarah")
            self.assertEqual([story.text(2,i) for i in range(8)],
                             ["he","she","she","he","he","he","she","she"])
            self.assertEqual(story.text(3),"The party")
            self.assertEqual(story.text(4),"The lone traveler")
            with self.assertRaises(ValueError):
                story.text(5)

    def test_mayor(self):
        v = story.Script()
        for key in story.KEYS:
            v.add(key,END)
        lib = SimpleNamespace(entries=[END]*len(v.labels))
        with patch.object(story,"source",return_value={44063:"A!",44073:"B!",44087:"C!"}):
            story.mayor(v,lib)
        def body(k):
            return lib.entries[v.labels[k]]
        self.assertTrue(body("mayor").startswith(v.test(64,"hmph",address=0xf4fa)))
        self.assertTrue(body("mayor").endswith(v.test(16,"demand",address=0xf4fa)+END))
        self.assertTrue(body("demand").startswith(v.test(32,"compensate",address=0xf4fa)))
        self.assertTrue(body("demand").endswith(v.jump("punch")+v.jump("leave")))
        self.assertTrue(body("compensate").endswith(v.jump("pay")+v.jump("punch")+v.jump("leave")))
        self.assertEqual(body("leave"),assign(0,0xf4fa,16)+END)
        self.assertTrue(body("punch").endswith(v.jump("leave")))
        self.assertTrue(body("pay").endswith(bytes.fromhex("4ef408")+END))

    def test_redirect(self):
        v = SimpleNamespace(labels={"plans":2})
        def edit(data,writes):
            cart = SimpleNamespace(stock=None,image=bytearray(data),writes=writes)
            with patch.object(story,"SOURCE",{5:(0,4)}),patch.object(story,"event",return_value=data):
                story.patch(cart,5,0,b"ABCD","plans",v)
            return bytes(cart.image)
        self.assertEqual(edit(b"ABCD",[]),bytes.fromhex("320d022e"))
        with self.assertRaises(ValueError):
            edit(b"CDEF",[])
        with self.assertRaises(ValueError):
            edit(b"ABCD",[(5,8,"adjacent")])

    def test_old_bodies(self):
        shift = len(story.KEYS)
        old = SimpleNamespace(local=1,entries=[bytes.fromhex("4efb0100"),END])
        new = SimpleNamespace(local=1+shift,entries=[bytes((78,251,1+shift,0))]+[END]*(shift+1))
        self.assertEqual(aftermath_run.old_library(old,new),2)
        new.entries[-1] = b"X"
        with self.assertRaises(ValueError):
            aftermath_run.old_library(old,new)
