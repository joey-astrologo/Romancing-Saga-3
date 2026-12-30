"""Private map analysis and disposable Mesen experiments, outside release builds."""
from research import OUT, PRIVATE

ROOMS = tuple(f"d40in{i}" for i in range(1, 23)) + tuple(f"d40ev{i}" for i in range(1, 6))
OUTPUT = OUT / "maze-preview"
EDITS = PRIVATE / "maze/edits.json"
