"""Recheck the merged translation source and all its independent prior reports.

This entry point runs only with the archived translation project on sys.path.
"""
import json
from pathlib import Path
from tools import blackberry as b, translation_audit


def verify():
    if not __debug__:
        raise ValueError("Enable historical build assertions")
    parent=b.base.read()
    image=b.build(parent)
    if image!=b.checkpoint.staged("Blackberry",b.SHA):
        raise ValueError("Blackberry source composition")
    evidence=b.checkpoint.verify(parent,b.base.SHA,b.changes(parent),image,b.SHA)
    report=translation_audit.audit()
    stored=json.loads(Path("work/phase7a/audit.json").read_text())
    if json.loads(json.dumps(report))!=stored or report["release"]["build"]!=evidence:
        raise ValueError("Investigate translation audit change")
    print("Verified release",evidence["sha256"],report["summary"],report["checks"])


if __name__=="__main__":
    verify()
