"""Offline navigation and command audit. Checked-in text only."""
import re
import doctest
from urllib.parse import unquote

from ..cartridge import require
from . import census


def prose(path):
    fence = None
    for n,line in enumerate(path.read_text().splitlines(),1):
        if fence:
            if line.startswith(fence):
                fence = None
            continue
        if line.startswith(("```","~~~")):
            fence = line[:3]
        else:
            yield n,line
    require(not fence,f"Unclosed fence in {path}")


def anchors(rows):
    names = set()
    for n,line in rows:
        heading = re.fullmatch(r"#{1,6} +(.+)",line)
        if heading:
            title = re.sub(r"\[([^\]]+)\]\([^)]+\)",r"\1",heading[1])
            slug = re.sub(r"[^\w -]","",title.lower()).replace(" ","-")
            new,i = slug,0
            while new in names:
                i+=1
                new = f"{slug}-{i}"
            names.add(new)
    return names


def check(root):
    files = sorted(root.glob("*.md"))+sorted((root/"docs").rglob("*.md"))
    pages = {p:list(prose(p)) for p in files}
    headings = {p:anchors(lines) for p,lines in pages.items()}
    targets = set()
    for line in (root/"Makefile").read_text().splitlines():
        if re.match(r"^[a-z][-a-z0-9 ]*:",line):
            targets.update(line.split(":")[0].split())
    links,goals,bad = 0,set(),[]
    for path,lines in pages.items():
        for n,line in lines:
            at = f"{path.relative_to(root)}:{n}"
            if r"|\n|" in line or r"\n\n" in line:
                bad.append(at+" escaped newline")
            refs = re.findall(r"\]\(([^) ]+)\)",line)
            refs.extend(re.findall(r'<(?:img|a)\s+[^>]*?(?:src|href)="([^"]+)"',line))
            for ref in refs:
                if ref.startswith(("https://","http://","mailto:")):
                    continue
                filename,_,anchor = unquote(ref).partition("#")
                target = (path.parent/filename).resolve() if filename else path
                if not (root in target.parents and target.exists() and
                        (not anchor or anchor in headings.get(target,set()))):
                    bad.append(at+" "+ref)
                links+=1
        if path.name in ("README.md","DEVELOPMENT.md","phase6.md","editing.md","walkthrough.md"):
            for key in re.findall(r"(?:^`?|`)make +([a-z][-a-z0-9]*)",path.read_text(),re.M):
                goals.add(key)
    bad.extend("make "+k for k in sorted(goals-targets))
    require(not bad,"Invalid documentation\n"+"\n".join(bad))
    require(files and links and goals,"Empty navigation")
    result = doctest.testfile(str(root/"docs/walkthrough.md"),module_relative=False,
                              encoding="utf-8",report=False)
    require(result.attempted>=8 and not result.failed,"Developer example failed")
    print(f"PASS {len(files)} guides, {links} local links, {len(goals)} documented Make targets")
    return links


if __name__=="__main__":
    check(census.ROOT)
