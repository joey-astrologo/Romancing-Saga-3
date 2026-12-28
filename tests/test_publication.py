"""ROM-free failure injection for the last verified build and the source guard."""
import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

from tools import build, check_files


class Publication(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.out = Path(tmp.name).resolve()
        dest = patch.object(build,"OUTPUT",self.out)
        dest.start()
        self.addCleanup(dest.stop)

    def test_publisher_lock(self):
        with build.exclusive():
            with self.assertRaisesRegex(ValueError,"lock build"):
                with build.exclusive():
                    self.fail("Concurrent matching writer")
        with build.exclusive():
            self.assertTrue(self.out.is_dir())

    def test_mid_write_error_and_interrupt(self):
        replace = os.replace
        files = ["first","second","sub/third"]
        for error in (OSError,KeyboardInterrupt):
            with tempfile.TemporaryDirectory(dir=self.out) as tmp:
                src = Path(tmp)
                (src/"sub").mkdir()
                for name in [*files,"manifest.json"]:
                    if name in ("first","manifest.json"):
                        (self.out/name).write_text("verified")
                    (src/name).write_text("candidate")

                def interrupt(a,b):
                    if b==self.out/"sub/third":
                        self.assertFalse((self.out/"manifest.json").exists())
                        raise error("interruption")
                    replace(a,b)
                with patch.object(build.os,"replace",interrupt),self.assertRaises(error):
                    build.publish(src,files)
                for name in ("first","manifest.json"):
                    self.assertEqual((self.out/name).read_text(),"verified")
                self.assertFalse((self.out/"second").exists())

    def test_bad_or_truncated_receipt(self):
        path = self.out/"manifest.json"
        products = dict.fromkeys(build.products([]),"a"*64)
        row = dict(keys=dict.fromkeys(["main.o","opaque.o","data.o"],"c"*64),
                   artifacts=products,inputs={},tools={},rom="")
        path.write_text(json.dumps(row))
        self.assertTrue(build.read_manifest([]))
        for bad in (b"{",b"[]",b"null",b"\x80",b"{}"):
            path.write_bytes(bad)
            self.assertFalse(build.read_manifest([]))
        for bad in ({},[],dict(products,extra="b"*64),dict(products,**{"main.o":None})):
            path.write_text(json.dumps(dict(row,artifacts=bad)))
            self.assertFalse(build.read_manifest([]))

    def test_reuse_scope(self):
        def changed(name,key):
            def digest(value):
                return build.object_key({"tools":{},"inputs":{key:value}},name,b"source")
            return digest("a")!=digest("b")
        for path,mask in (("src/rominfo.asm","mod"),("src/wram.asm","m"),
                          ("analysis/ownership.json","od"),("tools/data.py","d"),
                          ("src/spc/start.asm","md"),("linkfile","")):
            for name in ("main","opaque","data"):
                self.assertEqual(changed(name,path),name[0] in mask)

    def test_index_framing(self):
        rows = b"100644 ab 0\tstaged file.md\x00"
        with patch.object(check_files.subprocess,"check_output") as output:
            output.return_value=b"ab blob 3\nabc\n"
            self.assertEqual(list(check_files.staged(rows)),[(Path("staged file.md"),b"abc")])
            for bad in (b"ab blob 4\nabc\n",b"ab tree 3\nabc\n",b"cd blob 3\nabc\n",b"ab blob 0\n\nextra"):
                output.return_value=bad
                with self.assertRaises(ValueError):
                    list(check_files.staged(rows))
