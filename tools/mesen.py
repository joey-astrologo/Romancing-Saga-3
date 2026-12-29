"""Per-process Mesen CE profiles, including macOS Foundation's home lookup."""
import json
import os


def environment(home, *, power="Random", **extra):
    if power not in ("Random", "AllOnes"):
        raise ValueError("Unknown Mesen power-on pattern")
    home = home.resolve()
    # No collisions with real battery files or other tests using cart.sfc.
    # Only our test scripts in this temporary profile need local I/O.
    settings = {"Debug":{"ScriptWindow":{"AllowIoOsAccess":True}},
                "Snes":{"Port1":{"Type":"SnesController"},"RamPowerOnState":power}}
    for config in (home/"Library/Application Support/MesenCE",home/".config/MesenCE"):
        config.mkdir(parents=True,exist_ok=True)
        (config/"settings.json").write_text(json.dumps(settings))
    return dict(os.environ,HOME=str(home),CFFIXED_USER_HOME=str(home),
                XDG_CONFIG_HOME=str(home/".config"),XDG_DATA_HOME=str(home/".local/share"),
                XDG_CACHE_HOME=str(home/".cache"),**extra)
