"""Opt-in English Enhanced composition. All outputs are private."""
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
OUT = ROOT/"build/enhanced"
NAME = "rs3-enhanced"
ROM = NAME+".sfc"
PATCH = NAME+".bps"
MEDIA = 32768
ENGLISH = "11c9050306e47da1ecaae01da2ef6250f3a7f4a986344b81db8b36e13af174e0"
LEDGER = "81d43e1d8e62101461fb4f88d76109f9fc086eff5d02efbc7910ba8b1bd1c5a7"
ITEM_START, ITEM_STOP = 0x441000,0x444000
START, STOP = 0x4d1400,0x4d5400
