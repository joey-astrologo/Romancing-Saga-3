"""Opt-in English Enhanced composition. All outputs are private."""
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
OUT = ROOT/"build/enhanced"
NAME = "rs3-enhanced"
ROM = NAME+".sfc"
PATCH = NAME+".bps"
MEDIA = 32768
ENGLISH = "44b222d1e104e456519f14ead5803641cd0efb63c402b5ea513f420b4704fedd"
LEDGER = "c28faf91716606b2a5da572b17c28633e1bbff0026e1363964706b36c47073c2"
ITEM_START, ITEM_STOP = 0x441000,0x444000
START, STOP = 0x4d1400,0x4d5400
