"""Small invented files only. Exercise backup publication, recovery and cleanup guards."""
from contextlib import redirect_stdout
import io
import json
import os
from pathlib import Path
import shutil
import tempfile
import unittest
from unittest.mock import patch
import zipfile

from english.audit import prepare
from tools.review import cleanup, storage


class Storage(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name).resolve()
        self.private = self.root / "private"
        self.archive = self.root / "backups" / "sources.zip"
        self.private.mkdir()
        (self.private / "one").write_bytes(b"persist")
        (self.private / "english").mkdir()
        (self.private / "english/edits.json").write_text("[]")
        self.hashes = storage.inventory(self.private)
        silence = redirect_stdout(io.StringIO())
        silence.__enter__()
        self.addCleanup(silence.__exit__, None, None, None)

    def backup(self):
        storage.write_backup(self.private, self.archive, self.hashes)

    def test_portable_round_trip_and_no_overwrite(self):
        self.backup()
        with self.assertRaises(ValueError):
            self.backup()
        with self.assertRaises(ValueError):
            storage.restore(self.private, self.archive)
        dest = self.root / "restored"
        with patch.object(storage, "check", storage.inventory):
            storage.restore(dest, self.archive)
        self.assertEqual(storage.inventory(dest), self.hashes)

    def test_corruption_rejected_before_publish(self):
        self.backup()
        dest = self.root / "restored"
        with patch.object(storage, "check", return_value={}):
            with self.assertRaisesRegex(ValueError, "differ"):
                storage.restore(dest, self.archive)
        self.assertFalse(dest.exists())
        with self.archive.open("ab") as stream:
            stream.write(b"unexpected")
        with self.assertRaisesRegex(ValueError, "checksum"):
            storage.restore(dest, self.archive)
        self.assertFalse(dest.exists())

    def test_links_and_bad_paths(self):
        (self.private / "link").symlink_to(self.private / "one")
        with self.assertRaises(ValueError):
            storage.inventory(self.private)
        for name in ("../outside", "/absolute", "folder/../file", "a\\b", "a//b"):
            with zipfile.ZipFile(self.root / "bad.zip", "w") as z:
                z.writestr("private/" + name, b"persist")
                z.writestr("SHA256.json", json.dumps({name: self.hashes["one"]}))
            with self.assertRaisesRegex(ValueError, "Unsafe"):
                storage.read_archive(self.root / "bad.zip", self.private)
        self.assertFalse((self.root / "outside").exists())

    def test_mutation_during_backup(self):
        (self.private / "one").write_bytes(b"changed")
        with self.assertRaisesRegex(ValueError, "Changed member"):
            self.backup()
        self.assertFalse(self.archive.exists())

    def test_reference_selection(self):
        with patch.dict(os.environ, TRANSLATION_REFERENCE=""):
            self.assertEqual(prepare.reference_input(), prepare.ROOT / "private/reference")
            os.environ["TRANSLATION_REFERENCE"] = str(self.root)
            self.assertEqual(prepare.reference_input(), self.root)

    def test_cleanup_scope_and_preview(self):
        (self.root / "analysis").mkdir()
        shutil.copyfile(storage.ROOT / "analysis/ownership.json", self.root / "analysis/ownership.json")
        build = self.root / "build"
        cache = build / "english/replays" / ("f" * 64)
        cache.mkdir(parents=True)
        (cache / "save").write_bytes(b"seed")
        (cache / "meta.json").write_text(json.dumps({"cache": cache.name, "blobs": {"save": ""}}))
        (build / "rs3.sfc").write_bytes(b"rebuilt")
        (build / "rs3.srm").write_bytes(b"keep")
        cleanup.run(self.root, "clean-all", False)
        self.assertTrue((build / "rs3.sfc").exists())
        self.assertTrue(cache.exists())
        (cache / "custom.srm").touch()
        with self.assertRaisesRegex(ValueError, "Unexpected cache contents"):
            cleanup.run(self.root, "clean-all", True)
        self.assertTrue((build / "rs3.sfc").exists())
        (cache / "custom.srm").unlink()
        cleanup.run(self.root, "clean-tests", True)
        self.assertFalse(cache.exists())
        self.assertTrue((build / "rs3.sfc").exists())
        cleanup.run(self.root, "clean", True)
        self.assertFalse((build / "rs3.sfc").exists())
        self.assertEqual((build / "rs3.srm").read_bytes(), b"keep")
        (build / "rs3.sfc").symlink_to(self.private / "one")
        with self.assertRaisesRegex(ValueError, "Unsafe cleanup path"):
            cleanup.run(self.root, "clean-all", True)
        self.assertEqual(storage.inventory(self.private), self.hashes)
