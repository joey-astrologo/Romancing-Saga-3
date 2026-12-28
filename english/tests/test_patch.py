import unittest
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
from struct import pack
from tempfile import TemporaryDirectory
from unittest.mock import patch
from zlib import crc32
from english.build import encoded,read,sha
from english.patch import number,encode,apply,release


class Patch(unittest.TestCase):
    def test_release_beside_rom(self):
        source=bytes(range(32))
        with TemporaryDirectory() as tmp, redirect_stdout(StringIO()):
            root=Path(tmp)
            folder=root/"english"
            folder.mkdir()
            adjacent=folder/"rs3-en.bps"
            legacy=root/"private/rs3-en.bps"
            with patch.multiple("english.patch",OUT=root,fixture=lambda:source,shared=lambda:source):
                for target in (source*2,b"!"*64):
                    (folder/"rs3.sfc").write_bytes(target)
                    (folder/"manifest.json").write_bytes(encoded(dict(sha256=sha(target))))
                    release()
                    self.assertEqual(apply(source,adjacent.read_bytes()),target)
                    self.assertEqual(adjacent.read_bytes(),legacy.read_bytes())
                    self.assertEqual(read(legacy.with_name("checks.json"))["bps"],sha(adjacent.read_bytes()))
                adjacent.unlink()
                release()
                self.assertEqual(adjacent.read_bytes(),legacy.read_bytes())

    def test_lengths(self):
        for n,raw in ((0,"80"),(127,"ff"),(128,"0080"),(255,"7f80"),(256,"0081"),
                      (16511,"7fff"),(16512,"000080")):
            self.assertEqual(number(n),bytes.fromhex(raw))
        for n in (-1,1<<32,True):
            with self.assertRaises(ValueError):
                number(n)

    def test_roundtrip(self):
        for src in (b'a',b'X'*127,bytes(range(256))*160):
            for out in (src*2,b'y'*len(src)*2,b'z'+(src*2)[1:-1]+b'z'):
                b=encode(src,out)
                self.assertEqual(apply(src,b),out)
                self.assertEqual(encode(src,out),b)
                with self.assertRaises(ValueError):
                    apply(bytes(len(src)),b)
                for i in (0,5,-8,-4):
                    trial=bytearray(b)
                    trial[i]^=32
                    with self.assertRaises(ValueError):
                        apply(src,trial)

    def test_bad_actions(self):
        src=b"Z"
        for command in ("8480","8283","87","85","81","0000000000","815a815a"):
            body=b"BPS1"+bytes.fromhex("818280"+command)+pack("<II",crc32(src),0)
            with self.assertRaises(ValueError):
                apply(src,body+pack("<I",crc32(body)))
