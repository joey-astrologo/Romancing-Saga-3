"""Export source associations and command boundaries in the isolated archive."""
from contextlib import closing
import json
from pathlib import Path
import sqlite3
import sys

from tools import (batch, blackberry, cartridge, cartridge_audit, field_inventory as field,
                   field_speakers, field_lettering, translation_sources, town_choices, windows)
from tools.remaster import check


def emit(name, obj):
    (DEST/(name+".json")).write_text(json.dumps(obj,sort_keys=True,ensure_ascii=False)+"\n")


def export():
    cart=blackberry.build(blackberry.base.read())
    commands={}
    residual,stats=field.scan(cart,commands=commands)
    spans=field.spans(cart)
    speakers={}
    for group,_,marks in field_speakers.sources():
        for i,(a,b) in group.items():
            check(i not in commands,"Duplicated speaker")
            speakers[i]=(a,b)
            commands[i]={p-a:True for p in sorted(marks) if a<=p<b}
    spans.update(speakers)
    forms={**windows.FORMS,**town_choices.archive()[1]}
    print(stats,len(spans),len(commands))
    emit("field",dict(spans=spans,speakers=speakers,redirected=cartridge_audit.REDIRECTED,
                      commands={i:[p if hit else -p-1 for p,hit in ops.items()] for i,ops in commands.items()},
                      residual=residual,forms=forms))
    font=[]
    for char,(top,encoded) in batch.FONT.items():
        rows=bytes.fromhex(encoded)
        width=max(rows).bit_length()
        font.append([char,top,[format(row,f'0{max(1,width)}b').translate(str.maketrans('01','.#')) for row in rows]])
    check(cart[cartridge.FINAL_WIDTHS:cartridge.FINAL_WIDTHS+len(batch.WIDTHS)]==batch.WIDTHS and
          cart[cartridge.TRIAL_MASKS:cartridge.TRIAL_MASKS+len(batch.MASKS)]==batch.MASKS,"Wrong font")
    emit("bold",font)
    messages,bindings=translation_sources.bindings()
    rows=json.loads(Path("work/phase7a/rows.json").read_text())
    check(len(rows)==len(messages)==len({r['line'] for r in rows}),"Record identity")
    with closing(sqlite3.connect(Path("work/rs3.sqlite").resolve().as_uri()+"?mode=ro",uri=True)) as conn:
        conn.row_factory=sqlite3.Row
        db={r['line']:dict(r) for r in conn.execute("select line,last_line,label,context,kind,ja,en from messages")
            if r['line'] in messages}
        for row in rows:
            n=row['line']
            check(db[n]['en']==messages[n],"Source record")
            db[n].update(bindings=bindings[n],comparison=row)
        emit("associations",db)
        slots=[dict(row) for row in conn.execute("select category,slot,offset,decoded,archive_ja,archive_en,"
                 "unity_ja,unity_en,status from slots order by category,slot")]
        emit("terms",slots)
        print("Associations",len(db),"fixed slots",len(slots))
    texts,letters=field_lettering.read(cart)
    emit("lettering",letters)
    from tools import hoard
    emit("items",list(hoard.titles()))
    emit("readings",texts)


if __name__=="__main__":
    DEST=Path(sys.argv[1])/"collected"
    DEST.mkdir(exist_ok=True)
    export()
