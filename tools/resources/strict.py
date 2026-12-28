"""JSON parsing for private resources. Preserve exact scalar types."""
import json
from ..cartridge import require


def unique(pairs):
    obj = {}
    for k,v in pairs:
        require(k not in obj, f"Duplicate field {k!r}")
        obj[k]=v
    return obj


def reject(number):
    raise ValueError(f"Expected an integer, got {number!r}")


def parse(raw):
    return json.loads(raw,object_pairs_hook=unique,parse_constant=reject,parse_float=reject)


def read(path):
    try:
        return parse(path.read_text(encoding="utf-8"))
    except ValueError as error:
        raise ValueError(f"Check {path}: {error}") from error


def same(a,b):
    """Unlike ordinary equality, distinguish booleans from integer fields."""
    if type(a) is not type(b):
        return False
    if type(a) is dict:
        return a.keys()==b.keys() and all(same(v,b[k]) for k,v in a.items())
    if type(a) is list:
        return len(a)==len(b) and all(same(x,y) for x,y in zip(a,b))
    return a==b
