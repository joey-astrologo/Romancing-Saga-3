"""The same cart basename must never bind two Mesen runs together."""
import json
import os
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import TestCase
from unittest.mock import patch

from tools.mesen import environment


class Profiles(TestCase):
    def test_profiles(self):
        with TemporaryDirectory() as tmp:
            root = Path(tmp).resolve()
            names = ("HOME","CFFIXED_USER_HOME","XDG_CONFIG_HOME","XDG_CACHE_HOME","XDG_DATA_HOME")
            with patch.dict(os.environ,dict.fromkeys(names,str(root))):
                for name in ("a","b"):
                    home = root/name
                    env = environment(home,RS3_SURVEY_ROUTE="trial")
                    for k in names:
                        self.assertTrue(Path(env[k]).is_relative_to(home))
                        self.assertEqual(os.environ[k],str(root))
                    self.assertEqual(env["RS3_SURVEY_ROUTE"],"trial")
                    for config in (home/"Library/Application Support",Path(env["XDG_CONFIG_HOME"])):
                        folder = config/"MesenCE"
                        settings = json.loads((folder/"settings.json").read_text())
                        self.assertEqual(settings["Snes"]["RamPowerOnState"],"Random")
                        (folder/"Saves").mkdir()
                        (folder/"Saves/cart.srm").write_text(name)
                self.assertEqual(sorted(f.read_text() for f in root.rglob("*.srm")),["a","a","b","b"])

    def test_fixed_fixture_does_not_change_default(self):
        with TemporaryDirectory() as tmp:
            for i,options in enumerate((dict(power="AllOnes"),{})):
                home = Path(tmp)/str(i)
                environment(home,**options)
                files = list(home.rglob("settings.json"))
                self.assertEqual(len(files),2)
                for f in files:
                    self.assertEqual(json.loads(f.read_text())["Snes"]["RamPowerOnState"],
                                     "AllOnes" if i==0 else "Random")
            with self.assertRaises(ValueError):
                environment(Path(tmp)/"invalid",power="invalid")

    def test_archived_jobs(self):
        import subprocess
        from english.audit.prepare import isolated_runner
        with TemporaryDirectory(prefix="old tests ") as tmp:
            root = Path(tmp).resolve()
            fake = root/"test runner"
            fake.write_text('#!/bin/sh\nprintf "%s\\n" "$HOME" "$CFFIXED_USER_HOME" "$XDG_CONFIG_HOME" "$@"\n')
            fake.chmod(0o700)
            with patch.dict(os.environ,MESEN_BIN=str(fake)):
                cmd = isolated_runner(root)
            for n in range(2):
                args = ["--testrunner","cart with spaces.sfc","observer.lua"]
                output = subprocess.check_output([cmd,*args],text=True,env={"HOME":str(root/"lua inputs")})
                lua,mac,xdg,*forwarded = output.splitlines()
                self.assertEqual(lua,str(root/"lua inputs"))
                self.assertEqual(forwarded,args)
                self.assertEqual(Path(mac).parent,root)
                self.assertEqual(Path(xdg).parent,Path(mac))
                self.assertTrue((Path(xdg)/"MesenCE/settings.json").is_file())
            self.assertEqual(len(list(root.glob("*/.config/MesenCE/settings.json"))),2)
